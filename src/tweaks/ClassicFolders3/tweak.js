// DropletFolder / ClassicFolders 3 (Liquid Glass Morphing) — jinsb JavaScript Plugin for iOS 27+ (v1.0.19)
// Seamless iOS 27 Liquid Glass In-Place Morphing ("液态玻璃原地膨胀"):
//   - Zero blurry/sharp folder-icon flash: captures a razor-sharp GPU snapshot of SBFolderIconImageView
//     placed ABOVE backdropView inside contentCardView, hides the underlying real SBIconView immediately
//     at t=0 (so the real folder icon NEVER sits behind UIGlassEffect getting blurred!), cross-fades the
//     crisp snapshot out (1 -> 0) into the blooming App grid on open, cross-fades it sharply back in
//     (0 -> 1) on close, and performs a 1-frame atomic pixel-identical handoff back to SBIconView!
//   - Exact pixel alignment: converts SBFolderIconImageView.bounds directly into SBFloatyFolderView
//     coordinates and reads the real icon squircle radius (~0.235 * size) for zero jump at Frame 0/N.
//   - Simpler, faster glass stack: single backdropView (UIGlassEffectStyleClear, alpha=1.0 ALWAYS) +
//     rimOverlayView (subtle glass sheen + 0.75pt luminous highlight edge smoothly fading 0 <-> 1).
//   - 120Hz CASpringAnimation container morph (k=280, c=22.2, v0=1.2 -> ~5.5% damped overshoot) +
//     trailing parallax content spring (0.22 -> 1.0, k=235, c=20.8) + delayed fade-in + radial Home push.
//   - Zero @? block-bearing hooks (24 block-free hooks total) + scoped 3x3 closed folder icon preservation.

(function () {
  "use strict";

  const IDENTITY = [1.0, 0.0, 0.0, 1.0, 0.0, 0.0];
  const OPEN_CORNER_R = 36.0;    // lush iOS 27 Liquid Glass floating container continuous squircle
  const BLUR_RADIUS_MAX = 8.0;   // gentle optical focus pull ONLY on open App grid (never on closed icon!)
  const TITLE_H_NORMAL = 38.0;
  const TITLE_H_EDIT = 50.0;
  const DOTS_H = 22.0;
  const GRID_ROWS = 4;
  const ICON_H = 61.0;
  const ROW_STRIDE = 94.0;
  // 14pt top inset & 16pt side inset keep edit-mode delete (-) badges (which extend ~10pt outside icons) 100% unclipped
  const TOP_INSET = 14.0;
  const BOTTOM_INSET = 32.0;
  const SIDE_INSET = 16.0;
  // Exact 4-row height so SBIconListView computes stride = (389 - 14 - 32 - 61) / 3 = 94.0pt
  const FULL_LIST_H = TOP_INSET + (GRID_ROWS - 1) * ROW_STRIDE + ICON_H + BOTTOM_INSET; // 389pt
  // Extra vertical room below last row's text (~80pt from row top) so _UILegibilityView shadow never clips
  const LABEL_TAIL_CLEARANCE = 14.0;

  const CF3_TAG_BASE = 848640; // 0xCF300
  let nextTag = CF3_TAG_BASE;

  const states = new Map();
  let activeState = null;
  let pendingOpen = null;
  let suppressLayout = false;
  let tweakOn = true;
  let loggedProviderStatus = false;
  let loggedGlassStatus = false;
  let loggedSpringStatus = false;
  let loggedBurstDiag = false;
  let loggedBlurStatus = false;
  let animSeq = 0;

  // Cached SpringBoard classes & long-lived views (avoids repeated IPC on every folder tap)
  const C = {
    NSDictionary: cls("NSDictionary"),
    CATransaction: cls("CATransaction"),
    CASpringAnimation: cls("CASpringAnimation"),
    CABasicAnimation: cls("CABasicAnimation"),
    CAMediaTimingFunction: cls("CAMediaTimingFunction"),
    CAFilter: cls("CAFilter"),
    UIView: cls("UIView"),
    UIColor: cls("UIColor"),
    UIFont: cls("UIFont"),
    UILabel: cls("UILabel"),
    UIBlurEffect: cls("UIBlurEffect"),
    UIGlassEffect: cls("UIGlassEffect"),
    UIVisualEffectView: cls("UIVisualEffectView"),
    UITapGestureRecognizer: cls("UITapGestureRecognizer"),
    SBIconController: cls("SBIconController"),
    SBIconView: cls("SBIconView"),
    SBFloatyFolderController: cls("SBFloatyFolderController"),
    SBFloatyFolderView: cls("SBFloatyFolderView"),
    SBFolderController: cls("SBFolderController"),
    SBFolderControllerBackgroundView: cls("SBFolderControllerBackgroundView"),
    SBIconListFlowLayout: cls("SBIconListFlowLayout"),
    SBHCustomIconListLayoutProvider: cls("SBHCustomIconListLayoutProvider")
  };

  let cachedIM = null;
  let cachedRFC = null;
  let cachedRFV = null;
  let cachedDockView = null;
  let cachedAccessoryView = null;
  let cachedHomeBackdrops = [];
  let cachedCornerR = 0.0;
  let canUIViewAnimate = null;
  let iconLabelSel = null; // cached selector on SBIconView to avoid repeated responds() IPCs
  let cachedEaseOutTF = null;

  // Scoped per-column custom layout provider (leaves global SBIconLocationFolder at stock 3x3!)
  let cachedCustomProvider = null;
  let cachedCustomProviderCols = 0;

  // Fallback-only global grid backup (only used if SBHCustomIconListLayoutProvider cannot be constructed)
  let fallbackGlobalCfg = null;
  let fallbackStockGrid = null;
  let fallbackGlobalActive = false;

  // ---------------- utility helpers ----------------

  function tryCall(fn, fallback) {
    try { return fn(); } catch (e) { return fallback; }
  }

  function responds(obj, sel) {
    return !!(obj && tryCall(() => obj.respondsToSelector_(sel), false));
  }

  function toArr(x) {
    if (!x) return [];
    if (Array.isArray(x)) return x;
    if (responds(x, "count") && responds(x, "objectAtIndex:")) {
      const n = x.count();
      const out = [];
      for (let i = 0; i < n; i++) out.push(x.objectAtIndex_(i));
      return out;
    }
    return [];
  }

  function sameObj(a, b) {
    if (!a || !b) return false;
    return tryCall(() => !!a.isEqual_(b), false);
  }

  function rectEqual(a, b) {
    if (!a || !b) return false;
    return Math.abs(a[0] - b[0]) < 0.5 &&
           Math.abs(a[1] - b[1]) < 0.5 &&
           Math.abs(a[2] - b[2]) < 0.5 &&
           Math.abs(a[3] - b[3]) < 0.5;
  }

  function animate(duration, curve, fn, onDone, fromCurrent, delay) {
    const UIView = C.UIView;
    if (canUIViewAnimate === null) {
      canUIViewAnimate = !!(UIView && responds(UIView, "beginAnimations:context:"));
    }
    const d = delay > 0.001 ? delay : 0.0;
    if (duration > 0.001 && canUIViewAnimate) {
      UIView.beginAnimations_context_(null, 0);
      UIView.setAnimationDuration_(duration);
      if (d > 0.0 && responds(UIView, "setAnimationDelay:")) UIView.setAnimationDelay_(d);
      UIView.setAnimationCurve_(curve); // 0=EaseInOut, 1=EaseIn, 2=EaseOut
      UIView.setAnimationBeginsFromCurrentState_(fromCurrent !== false);
      try {
        fn();
      } finally {
        UIView.commitAnimations();
      }
      if (onDone) after(d + duration + 0.01, onDone);
    } else {
      fn();
      if (onDone) onDone();
    }
  }

  function withTransaction(fn) {
    if (!C.CATransaction) {
      fn();
      return;
    }
    C.CATransaction.begin();
    try {
      fn();
    } finally {
      C.CATransaction.commit();
    }
  }

  function flushTransaction() {
    if (C.CATransaction && responds(C.CATransaction, "flush")) {
      tryCall(() => C.CATransaction.flush());
    }
  }

  // Real 120Hz GPU CASpringAnimation helper (logs error once instead of swallowing silently)
  function makeSpring(keyPath, fromVal, toVal, stiffness, damping, v0, additive, speedMult) {
    if (!C.CASpringAnimation) return null;
    const s = speedMult > 0.1 ? speedMult : 1.0;
    try {
      const a = C.CASpringAnimation.animationWithKeyPath_(keyPath);
      a.setMass_(1.0);
      a.setStiffness_(stiffness / (s * s));
      a.setDamping_(damping / s);
      a.setInitialVelocity_(v0 / s);
      a.setFromValue_(fromVal);
      a.setToValue_(toVal);
      if (additive) a.setAdditive_(true);
      const settle = tryCall(() => Number(a.settlingDuration()), 0.42 * s);
      a.setDuration_(Number.isFinite(settle) && settle > 0.05 ? settle : 0.42 * s);
      if (!loggedSpringStatus) {
        loggedSpringStatus = true;
        log("CASpringAnimation OK (" + keyPath + ", settle=" + (Math.round(settle * 1000) / 1000) + "s)");
      }
      return a;
    } catch (e) {
      if (!loggedSpringStatus) {
        loggedSpringStatus = true;
        log("CASpringAnimation error:", String(e));
      }
      return null;
    }
  }

  function addSpring(layer, keyPath, fromVal, toVal, stiffness, damping, v0, additive, key, speedMult) {
    if (!layer) return false;
    const a = makeSpring(keyPath, fromVal, toVal, stiffness, damping, v0, additive, speedMult);
    if (!a) return false;
    try {
      layer.addAnimation_forKey_(a, key);
      return true;
    } catch (e) {
      log("addAnimation error:", keyPath, String(e));
      return false;
    }
  }

  function getEaseOutTF() {
    if (cachedEaseOutTF) return cachedEaseOutTF;
    if (!C.CAMediaTimingFunction) return null;
    cachedEaseOutTF = tryCall(() => C.CAMediaTimingFunction.functionWithName_("easeOut"), null);
    return cachedEaseOutTF;
  }

  // Upgrades every geometric CABasicAnimation generated by UIView.beginAnimations across a view's layer
  // AND its sublayers (up to maxDepth) into genuine 120Hz CASpringAnimation inside the open CATransaction!
  function upgradeLayerTreeToSpring(layer, stiffness, damping, v0, speedMult, depth, maxDepth, outKeys) {
    if (!layer || !C.CASpringAnimation || !C.CABasicAnimation || depth > maxDepth) return 0;
    const s = speedMult > 0.1 ? speedMult : 1.0;
    let count = 0;
    const keys = toArr(tryCall(() => layer.animationKeys(), null));
    for (let i = 0; i < keys.length; i++) {
      const k = String(keys[i]);
      const oldAnim = tryCall(() => layer.animationForKey_(k), null);
      if (!oldAnim) continue;
      if (tryCall(() => oldAnim.isKindOfClass_(C.CASpringAnimation), false)) continue;
      if (!tryCall(() => oldAnim.isKindOfClass_(C.CABasicAnimation), false)) continue;
      const kp = String(tryCall(() => oldAnim.keyPath(), "") || "");
      if (!kp || kp === "opacity" || kp === "backgroundColor" || kp === "contents" || kp.indexOf("filters.") === 0) continue;
      try {
        const spr = C.CASpringAnimation.animationWithKeyPath_(kp);
        spr.setMass_(1.0);
        spr.setStiffness_(stiffness / (s * s));
        spr.setDamping_(damping / s);
        spr.setInitialVelocity_(v0 / s);
        const fv = oldAnim.fromValue();
        const tv = oldAnim.toValue();
        const bv = responds(oldAnim, "byValue") ? oldAnim.byValue() : null;
        if (fv !== null && fv !== undefined) spr.setFromValue_(fv);
        if (tv !== null && tv !== undefined) spr.setToValue_(tv);
        if (bv !== null && bv !== undefined) spr.setByValue_(bv);
        if (responds(oldAnim, "isAdditive") && oldAnim.isAdditive()) spr.setAdditive_(true);
        if (responds(oldAnim, "fillMode")) {
          const fm = oldAnim.fillMode();
          if (fm) spr.setFillMode_(fm);
        }
        const settle = tryCall(() => Number(spr.settlingDuration()), 0.45 * s);
        spr.setDuration_(Number.isFinite(settle) && settle > 0.05 ? settle : 0.45 * s);
        layer.addAnimation_forKey_(spr, k);
        count++;
        if (outKeys && outKeys.length < 12) outKeys.push(kp);
      } catch (e) {
        if (!loggedBurstDiag) log("upgradeSpring err (" + kp + "):", String(e));
      }
    }
    if (depth < maxDepth) {
      const subs = toArr(tryCall(() => layer.sublayers(), null));
      for (let i = 0; i < subs.length; i++) {
        count += upgradeLayerTreeToSpring(subs[i], stiffness, damping, v0, speedMult, depth + 1, maxDepth, outKeys);
      }
    }
    return count;
  }

  // Morphs cornerRadius smoothly (96pt egg/oval <-> 36pt squircle) across a layer & any rounded internal glass sublayers
  function setCornerRadiusDeep(layer, radius, depth) {
    if (!layer || depth > 3) return;
    if (depth === 0 || tryCall(() => Number(layer.cornerRadius()) > 1.0, false)) {
      tryCall(() => {
        layer.setCornerRadius_(radius);
        if (responds(layer, "setCornerCurve:")) layer.setCornerCurve_("continuous");
      });
    }
    const subs = toArr(tryCall(() => layer.sublayers(), null));
    for (let i = 0; i < subs.length; i++) {
      setCornerRadiusDeep(subs[i], radius, depth + 1);
    }
  }

  function animateCornerRadiusSpringDeep(layer, fromR, toR, stiffness, damping, v0, speedMult, depth, tmpl) {
    if (!layer || depth > 3) return;
    const isTarget = (depth === 0) || tryCall(() => Number(layer.cornerRadius()) > 1.0, false);
    if (isTarget) {
      const a = tmpl || makeSpring("cornerRadius", fromR, toR, stiffness, damping, v0, false, speedMult);
      tryCall(() => {
        layer.setCornerRadius_(toR);
        if (responds(layer, "setCornerCurve:")) layer.setCornerCurve_("continuous");
        if (a) layer.addAnimation_forKey_(a, "cf3CornerR");
      });
      tmpl = a;
    }
    const subs = toArr(tryCall(() => layer.sublayers(), null));
    for (let i = 0; i < subs.length; i++) {
      animateCornerRadiusSpringDeep(subs[i], fromR, toR, stiffness, damping, v0, speedMult, depth + 1, tmpl);
    }
  }

  // Optical Liquid Glass focus blur on foreground content (14 -> 0 on open, 0 -> 14 on close, cleared at rest!)
  function animateContentBlur(layer, fromR, toR, duration, keepFinal) {
    if (!layer || !C.CAFilter || !C.CABasicAnimation) return;
    try {
      const f = responds(C.CAFilter, "filterWithType:")
        ? C.CAFilter.filterWithType_("gaussianBlur")
        : (responds(C.CAFilter, "filterWithName:") ? C.CAFilter.filterWithName_("gaussianBlur") : null);
      if (!f) return;
      f.setValue_forKey_("cf3Blur", "name");
      f.setValue_forKey_(toR, "inputRadius");
      layer.setFilters_([f]);
      if (duration > 0.001) {
        const a = C.CABasicAnimation.animationWithKeyPath_("filters.cf3Blur.inputRadius");
        a.setFromValue_(fromR);
        a.setToValue_(toR);
        a.setDuration_(duration);
        const tf = getEaseOutTF();
        if (tf) a.setTimingFunction_(tf);
        if (keepFinal) {
          a.setFillMode_("forwards");
          a.setRemovedOnCompletion_(false);
        }
        layer.addAnimation_forKey_(a, "cf3BlurAnim");
      }
      if (!loggedBlurStatus) {
        loggedBlurStatus = true;
        log("CAFilter gaussianBlur OK");
      }
    } catch (e) {
      if (!loggedBlurStatus) {
        loggedBlurStatus = true;
        log("CAFilter gaussianBlur error:", String(e));
      }
    }
  }

  function clearContentBlur(layer) {
    if (!layer) return;
    tryCall(() => {
      layer.removeAnimationForKey_("cf3BlurAnim");
      layer.setFilters_(null);
    });
  }

  // ---------------- preferences ----------------

  function getMaterial() {
    const v = pref("material");
    if (typeof v !== "string" || !v.length) return "液态玻璃";
    if (v === "自动") return "液态玻璃";
    if (v === "轻薄") return "通透玻璃";
    return v;
  }

  function isGlassMaterial(material) {
    return (material === "液态玻璃" || material === "通透玻璃" || material === "磨砂玻璃") && !!C.UIGlassEffect;
  }

  function getLabelColorPref() {
    const v = pref("labelColor");
    return (typeof v === "string" && v.length) ? v : "自动";
  }

  function getColumns() {
    const v = pref("columns");
    if (typeof v === "string" && v.indexOf("3") === 0) return 3;
    return 4;
  }

  function getDimIcons() {
    const v = pref("dimIcons");
    return v === null || v === undefined ? true : !!v;
  }

  function getBlurWallpaper() {
    return !!pref("blurWallpaper");
  }

  function getAutoClose() {
    return !!pref("autoClose");
  }

  function getSpeed() {
    const v = Number(pref("speed"));
    if (!Number.isFinite(v) || v < 0.2 || v > 4.0) return 1.0;
    return v;
  }

  // ---------------- cached SpringBoardHome accessors ----------------

  function getCornerRadius() {
    if (cachedCornerR > 1.0) return cachedCornerR;
    cachedCornerR = OPEN_CORNER_R;
    return cachedCornerR;
  }

  function warmCaches() {
    tryCall(() => {
      getCornerRadius();
      if (!cachedIM && C.SBIconController) {
        const ic = C.SBIconController.sharedInstance();
        if (ic && responds(ic, "iconManager")) cachedIM = ic.iconManager();
      }
      if (!cachedRFC && cachedIM && responds(cachedIM, "rootFolderController")) {
        cachedRFC = cachedIM.rootFolderController();
      }
      if (!cachedRFV && cachedRFC) {
        if (responds(cachedRFC, "rootFolderView")) cachedRFV = cachedRFC.rootFolderView();
        if (!cachedRFV && responds(cachedRFC, "folderView")) cachedRFV = cachedRFC.folderView();
      }
      if (cachedRFV) {
        if (!cachedDockView && responds(cachedRFV, "dockView")) cachedDockView = cachedRFV.dockView();
        if (!cachedAccessoryView && responds(cachedRFV, "scrollAccessoryView")) cachedAccessoryView = cachedRFV.scrollAccessoryView();
      }
      if (!cachedHomeBackdrops.length) {
        cachedHomeBackdrops = views("SBHomeScreenBackdropView");
      }
    });
  }

  function getRootFolderView() {
    if (!cachedRFV) warmCaches();
    return cachedRFV;
  }

  function isClassicTargetController(fc) {
    if (!fc) return false;
    if (C.SBFloatyFolderController && !tryCall(() => fc.isKindOfClass_(C.SBFloatyFolderController), false)) return false;
    let loc = "";
    if (responds(fc, "originatingIconLocation")) {
      loc = tryCall(() => String(fc.originatingIconLocation() || ""), "");
    }
    if (!loc) return true;
    if (loc.indexOf("AppLibrary") !== -1) return false;
    return loc.indexOf("Root") !== -1 || loc.indexOf("Dock") !== -1;
  }

  function setIconLabelAlpha(iconView, alpha) {
    if (!iconView) return;
    if (iconLabelSel === null) {
      if (responds(iconView, "setIconLabelAlpha:")) iconLabelSel = "setIconLabelAlpha:";
      else if (responds(iconView, "_applyIconLabelAlpha:")) iconLabelSel = "_applyIconLabelAlpha:";
      else iconLabelSel = "";
    }
    if (iconLabelSel === "setIconLabelAlpha:") iconView.setIconLabelAlpha_(alpha);
    else if (iconLabelSel === "_applyIconLabelAlpha:") iconView._applyIconLabelAlpha_(alpha);
  }

  function keepFolderIconVisible(iconView) {
    if (!iconView) return;
    tryCall(() => {
      iconView.setHidden_(false);
      iconView.setAlpha_(1.0);
      if (responds(iconView, "setIconImageAlpha:")) iconView.setIconImageAlpha_(1.0);
      if (responds(iconView, "setAllIconElementsButLabelHidden:")) iconView.setAllIconElementsButLabelHidden_(false);
      setIconLabelAlpha(iconView, 0.0);
    });
  }

  // ---------------- scoped open-folder grid provider (preserves stock 3x3 closed folder icons!) ----------------

  function getCustomFolderLayoutProvider(wantCols) {
    if (cachedCustomProvider && cachedCustomProviderCols === wantCols) {
      return cachedCustomProvider;
    }
    const provider = tryCall(() => {
      if (!C.SBIconListFlowLayout || !C.SBHCustomIconListLayoutProvider || !C.NSDictionary) return null;
      const rfv = getRootFolderView();
      if (!rfv || !responds(rfv, "listLayoutProvider")) return null;
      const baseProvider = rfv.listLayoutProvider();
      if (!baseProvider) return null;
      const baseLayout = baseProvider.layoutForIconLocation_("SBIconLocationFolder");
      if (!baseLayout || !responds(baseLayout, "layoutConfiguration")) return null;
      const baseCfg = baseLayout.layoutConfiguration();
      if (!baseCfg || !responds(baseCfg, "copy")) return null;

      // Clone configuration so global SBIconLocationFolder stays 100% untouched stock 3x3
      const cfg = baseCfg.copy();
      if (!cfg) return null;
      const stockRows = baseCfg.numberOfPortraitRows() || 3;
      cfg.setNumberOfPortraitColumns_(wantCols);
      cfg.setNumberOfPortraitRows_(GRID_ROWS);
      cfg.setNumberOfLandscapeColumns_(Math.max(wantCols, 4));
      cfg.setNumberOfLandscapeRows_(Math.max(stockRows, 3));
      cfg.setPortraitLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      cfg.setLandscapeLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);

      const flowAlloc = C.SBIconListFlowLayout.alloc();
      if (!responds(flowAlloc, "initWithLayoutConfiguration:")) return null;
      const customLayout = flowAlloc.initWithLayoutConfiguration_(cfg);
      if (!customLayout) return null;

      const dict = C.NSDictionary.dictionaryWithObject_forKey_(customLayout, "SBIconLocationFolder");
      const provAlloc = C.SBHCustomIconListLayoutProvider.alloc();
      let customProv = null;
      if (responds(provAlloc, "initWithListLayouts:defaultLayout:")) {
        customProv = provAlloc.initWithListLayouts_defaultLayout_(dict, customLayout);
      } else if (responds(provAlloc, "initWithListLayouts:")) {
        customProv = provAlloc.initWithListLayouts_(dict);
      }
      return customProv;
    }, null);

    if (!loggedProviderStatus) {
      loggedProviderStatus = true;
      log("scoped folder layout provider:", provider ? ("OK (" + wantCols + "x" + GRID_ROWS + ", closed icons stay 3x3)") : "fallback");
    }

    if (provider) {
      cachedCustomProvider = provider;
      cachedCustomProviderCols = wantCols;
    }
    return provider;
  }

  function applyFallbackGlobalGrid(enable) {
    tryCall(() => {
      const rfv = getRootFolderView();
      if (!rfv || !responds(rfv, "listLayoutProvider")) return;
      const baseProvider = rfv.listLayoutProvider();
      if (!baseProvider) return;
      const layout = baseProvider.layoutForIconLocation_("SBIconLocationFolder");
      if (!layout || !responds(layout, "layoutConfiguration")) return;
      const cfg = layout.layoutConfiguration();
      if (!cfg) return;

      if (!fallbackStockGrid || !sameObj(fallbackGlobalCfg, cfg)) {
        fallbackStockGrid = {
          pCols: cfg.numberOfPortraitColumns() || 3,
          pRows: cfg.numberOfPortraitRows() || 3,
          lCols: cfg.numberOfLandscapeColumns() || 3,
          lRows: cfg.numberOfLandscapeRows() || 3,
          pInsets: cfg.portraitLayoutInsets(),
          lInsets: cfg.landscapeLayoutInsets()
        };
        fallbackGlobalCfg = cfg;
        whenGone(cfg, "setNumberOfPortraitColumns:", fallbackStockGrid.pCols);
        whenGone(cfg, "setNumberOfPortraitRows:", fallbackStockGrid.pRows);
        whenGone(cfg, "setNumberOfLandscapeColumns:", fallbackStockGrid.lCols);
        whenGone(cfg, "setNumberOfLandscapeRows:", fallbackStockGrid.lRows);
      }

      if (!enable) {
        if (!fallbackGlobalActive) return;
        cfg.setNumberOfPortraitColumns_(fallbackStockGrid.pCols);
        cfg.setNumberOfPortraitRows_(fallbackStockGrid.pRows);
        cfg.setNumberOfLandscapeColumns_(fallbackStockGrid.lCols);
        cfg.setNumberOfLandscapeRows_(fallbackStockGrid.lRows);
        if (fallbackStockGrid.pInsets) cfg.setPortraitLayoutInsets_(fallbackStockGrid.pInsets);
        if (fallbackStockGrid.lInsets) cfg.setLandscapeLayoutInsets_(fallbackStockGrid.lInsets);
        fallbackGlobalActive = false;
        return;
      }

      const wantCols = getColumns();
      cfg.setNumberOfPortraitColumns_(wantCols);
      cfg.setNumberOfPortraitRows_(GRID_ROWS);
      cfg.setNumberOfLandscapeColumns_(Math.max(wantCols, 4));
      cfg.setNumberOfLandscapeRows_(Math.max(fallbackStockGrid.pRows, 3));
      cfg.setPortraitLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      cfg.setLandscapeLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      fallbackGlobalActive = true;
    });
  }

  function applyScopedLayoutToFolderView(fv, st) {
    if (!fv) return;
    const wantCols = getColumns();
    if (st && st.appliedCols === wantCols) return;

    const customProv = getCustomFolderLayoutProvider(wantCols);
    if (customProv) {
      tryCall(() => {
        if (responds(fv, "setListLayoutProvider:animated:")) {
          fv.setListLayoutProvider_animated_(customProv, false);
        } else if (responds(fv, "setListLayoutProvider:")) {
          fv.setListLayoutProvider_(customProv);
        }
        const lists = toArr(responds(fv, "iconListViews") ? fv.iconListViews() : null);
        for (let i = 0; i < lists.length; i++) {
          const lv = lists[i];
          if (responds(lv, "setLayoutProvider:")) lv.setLayoutProvider_(customProv);
        }
      });
      if (st) {
        st.appliedCols = wantCols;
        st.laidOutOnce = false;
      }
      return;
    }

    // Fallback only if custom provider was unavailable on an older OS
    applyFallbackGlobalGrid(true);
    if (st) {
      st.appliedCols = wantCols;
      st.laidOutOnce = false;
    }
  }

  // ---------------- Native iOS 27 Liquid Glass & material helpers ----------------

  function applyRoundedCorners(v, radius) {
    if (!v) return;
    tryCall(() => {
      v.setClipsToBounds_(true);
      const layer = v.layer();
      if (layer) {
        layer.setCornerRadius_(radius);
        if (responds(layer, "setCornerCurve:")) layer.setCornerCurve_("continuous");
      }
    });
  }

  function makeGlassEffect(style) {
    if (!C.UIGlassEffect) return null;
    if (responds(C.UIGlassEffect, "effectWithStyle:")) {
      const eff = tryCall(() => C.UIGlassEffect.effectWithStyle_(style), null);
      if (eff) return eff;
    }
    return tryCall(() => C.UIGlassEffect.alloc().init(), null);
  }

  function makeVisualEffect(material) {
    if (material === "液态玻璃" || material === "通透玻璃") {
      // UIGlassEffectStyleClear (1): crystal-clear refractive Liquid Glass matching iOS 27 widgets/folders
      const clearGlass = makeGlassEffect(1);
      if (clearGlass) return clearGlass;
    }
    if (material === "磨砂玻璃") {
      // UIGlassEffectStyleRegular (0): richer frosted Liquid Glass
      const regGlass = makeGlassEffect(0);
      if (regGlass) return regGlass;
    }
    // UIBlurEffectStyle: 8=SystemMaterial, 13=SystemMaterialLight, 18=SystemMaterialDark
    let blurStyle = 8;
    if (material === "浅色") blurStyle = 13;
    else if (material === "深色") blurStyle = 18;
    return C.UIBlurEffect.effectWithStyle_(blurStyle);
  }

  function isLightTitle(labelPref, material) {
    if (labelPref === "白色") return true;
    if (labelPref === "黑色") return false;
    return material !== "浅色";
  }

  function makeTitleColor(labelPref, material) {
    return isLightTitle(labelPref, material) ? C.UIColor.whiteColor() : C.UIColor.blackColor();
  }

  function makeRimHighlightColor(material) {
    if (material === "浅色") return C.UIColor.colorWithWhite_alpha_(0.0, 0.14);
    if (material === "深色") return C.UIColor.colorWithWhite_alpha_(1.0, 0.24);
    if (material === "磨砂玻璃") return C.UIColor.colorWithWhite_alpha_(1.0, 0.30);
    return C.UIColor.colorWithWhite_alpha_(1.0, 0.34);
  }

  function makeSheenColor(material) {
    if (material === "液态玻璃" || material === "通透玻璃") return C.UIColor.colorWithWhite_alpha_(1.0, 0.06);
    if (material === "磨砂玻璃") return C.UIColor.colorWithWhite_alpha_(1.0, 0.08);
    return C.UIColor.clearColor();
  }

  function getDropletOrigin(st) {
    const r = st.originIconRect;
    const w = Math.max(48.0, Math.min(72.0, r[2] || 60.8));
    const h = Math.max(48.0, Math.min(72.0, r[3] || 60.8));
    const iconR = (st.iconCornerR && st.iconCornerR >= 10.0 && st.iconCornerR <= 24.0)
      ? st.iconCornerR
      : Math.round(Math.min(w, h) * 0.235 * 10.0) / 10.0;
    return { x: r[0], y: r[1], w: w, h: h, cx: r[0] + w * 0.5, cy: r[1] + h * 0.5, r: iconR };
  }

  function getIconImageView(iconView) {
    if (!iconView) return null;
    if (responds(iconView, "iconImageView")) {
      const iv = tryCall(() => iconView.iconImageView(), null);
      if (iv) return iv;
    }
    return iconView;
  }

  function isProtectedFolderIconView(iv) {
    if (!tweakOn || !iv) return false;
    if (pendingOpen && pendingOpen.iconView && sameObj(pendingOpen.iconView, iv)) return true;
    if (activeState && activeState.folderIconView && sameObj(activeState.folderIconView, iv)) return true;
    return false;
  }

  function iconsContainActiveFolderIcon(icons) {
    const arr = toArr(icons);
    if (!arr.length) return false;
    const pIcon = pendingOpen ? pendingOpen.folderIcon : null;
    const aIcon = activeState ? activeState.folderIcon : null;
    if (!pIcon && !aIcon) return false;
    for (let i = 0; i < arr.length; i++) {
      if ((pIcon && sameObj(arr[i], pIcon)) || (aIcon && sameObj(arr[i], aIcon))) return true;
    }
    return false;
  }

  function applyOpenVisualFrame(st, vf) {
    if (!st || !vf) return;
    const panelW = vf[2];
    const panelH = vf[3];
    const cx = vf[0] + panelW * 0.5;
    const cy = vf[1] + panelH * 0.5;

    if (st.backdropView) {
      st.backdropView.setBounds_([0.0, 0.0, panelW, panelH]);
      st.backdropView.setCenter_([cx, cy]);
      st.backdropView.setAlpha_(1.0);
    }

    if (st.rimOverlayView) {
      st.rimOverlayView.setBounds_([0.0, 0.0, panelW, panelH]);
      st.rimOverlayView.setCenter_([cx, cy]);
    }

    if (st.contentCardView) {
      st.contentCardView.setBounds_([0.0, 0.0, panelW, panelH]);
      st.contentCardView.setCenter_([cx, cy]);
    }
    if (st.iconSnapView) {
      const drop = getDropletOrigin(st);
      st.iconSnapView.setBounds_([0.0, 0.0, drop.w, drop.h]);
      st.iconSnapView.setCenter_([panelW * 0.5, panelH * 0.5]);
      st.iconSnapView.setTransform_([panelW / drop.w, 0.0, 0.0, panelH / drop.h, 0.0, 0.0]);
    }
    if (st.contentInnerView) {
      st.contentInnerView.setTransform_(IDENTITY);
      st.contentInnerView.setBounds_([0.0, 0.0, panelW, panelH]);
      st.contentInnerView.setCenter_([panelW * 0.5, panelH * 0.5]);
    }
  }

  function clearOpenSprings(st) {
    if (!st) return;
    const targets = [st.backdropView, st.rimOverlayView, st.contentCardView, st.iconSnapView, st.contentInnerView];
    for (let i = 0; i < targets.length; i++) {
      const v = targets[i];
      if (!v) continue;
      const l = v.layer();
      if (!l) continue;
      tryCall(() => l.removeAnimationForKey_("cf3SX"));
      tryCall(() => l.removeAnimationForKey_("cf3SY"));
      tryCall(() => l.removeAnimationForKey_("cf3CornerR"));
    }
  }

  function clearAllDropletAnimations(st) {
    if (!st) return;
    tryCall(() => { if (st.backdropView) st.backdropView.layer().removeAllAnimations(); });
    tryCall(() => { if (st.rimOverlayView) st.rimOverlayView.layer().removeAllAnimations(); });
    tryCall(() => { if (st.contentCardView) st.contentCardView.layer().removeAllAnimations(); });
    tryCall(() => { if (st.iconSnapView) st.iconSnapView.layer().removeAllAnimations(); });
    tryCall(() => {
      if (st.contentInnerView) {
        st.contentInnerView.layer().removeAllAnimations();
        clearContentBlur(st.contentInnerView.layer());
      }
    });
  }

  // ---------------- state management & fast backdrop suppression ----------------

  function stateFor(fv) {
    if (!fv) return null;
    const tag = tryCall(() => fv.tag(), 0);
    return tag >= CF3_TAG_BASE ? (states.get(tag) || null) : null;
  }

  function createStateFor(fv) {
    const existing = stateFor(fv);
    if (existing) return existing;
    const tag = ++nextTag;
    fv.setTag_(tag);
    const st = {
      tag: tag,
      fv: fv,
      openSeq: 0,
      isOpen: false,
      isOpening: false,
      isClosing: false,
      isInDock: false,
      isEditingTitle: false,
      viewsSetup: false,
      appliedCols: 0,
      magnificationFraction: 0.0,
      originIconRect: [device.width * 0.5 - 30.4, 200, 60.8, 60.8],
      iconCornerR: 14.3,
      wantedFrame: [0, 0, 0, 0],
      openFrame: [0, 0, 0, 0],
      titleH: TITLE_H_NORMAL,
      laidOutOnce: false,
      outerFC: null,
      folderController: null,
      folderIcon: null,
      folderIconView: null,
      rootFolderView: null,
      dismissView: null,
      tapRecognizer: null,
      contentCardView: null,
      iconSnapView: null,
      contentInnerView: null,
      backdropView: null,
      rimOverlayView: null,
      titleLabel: null,
      titleField: null,
      scrollView: null,
      pageControl: null,
      wallBlurView: null,
      savedViews: [],
      hiddenBackdrops: []
    };
    states.set(tag, st);
    return st;
  }

  function suppressBackdropView(v, st) {
    if (!v) return;
    if (st) {
      for (let i = 0; i < st.hiddenBackdrops.length; i++) {
        if (sameObj(st.hiddenBackdrops[i].view, v)) {
          v.setHidden_(true);
          return;
        }
      }
      st.hiddenBackdrops.push({ view: v, alpha: tryCall(() => v.alpha(), 1.0), hidden: tryCall(() => !!v.isHidden(), false) });
    }
    tryCall(() => {
      v.setAlpha_(0.0);
      v.setHidden_(true);
    });
  }

  function restoreBackdrops(st) {
    if (!st || !st.hiddenBackdrops.length) return;
    for (const h of st.hiddenBackdrops) {
      tryCall(() => {
        h.view.setHidden_(h.hidden);
        h.view.setAlpha_(h.alpha);
      });
    }
    st.hiddenBackdrops = [];
  }

  // Fast O(1) stock chrome suppression — zero full-window scans!
  function hideStockChromeFast(fv, st) {
    const clip = tryCall(() => fv.valueForKey_("_scrollClipView"), null);
    if (clip) {
      clip.setHidden_(true);
      clip.setAlpha_(0.0);
    }

    const scaling = responds(fv, "scalingView") ? tryCall(() => fv.scalingView(), null) : null;
    if (scaling && !sameObj(scaling, fv)) {
      scaling.setHidden_(true);
      scaling.setAlpha_(0.0);
    }

    let cur = tryCall(() => fv.superview(), null);
    for (let i = 0; i < 2 && cur; i++) {
      if (responds(cur, "backgroundView")) {
        const bg = tryCall(() => cur.backgroundView(), null);
        if (bg) suppressBackdropView(bg, st);
      }
      cur = tryCall(() => cur.superview(), null);
    }

    for (let i = 0; i < cachedHomeBackdrops.length; i++) {
      suppressBackdropView(cachedHomeBackdrops[i], st);
    }
  }

  function setupFolderViews(fv, st) {
    if (st.viewsSetup) return;
    st.viewsSetup = true;

    applyScopedLayoutToFolderView(fv, st);

    const bounds = fv.bounds();
    const bw = (bounds && bounds[2] > 1) ? bounds[2] : device.width;
    const bh = (bounds && bounds[3] > 1) ? bounds[3] : device.height;
    const material = getMaterial();
    const cornerR = getCornerRadius();

    // Full-screen invisible hit-catcher below contentCardView (blocks touch leak to Home Screen)
    const dismissView = C.UIView.alloc().initWithFrame_([0, 0, bw, bh]);
    dismissView.setAutoresizingMask_(18);
    dismissView.setBackgroundColor_(C.UIColor.colorWithWhite_alpha_(0.0, 0.004));
    dismissView.setUserInteractionEnabled_(true);
    st.dismissView = dismissView;
    fv.addSubview_(dismissView);

    // Single direct Liquid Glass / Blur container (alpha=1.0 ALWAYS -> zero flicker, zero extra full-screen pass!)
    const backdropView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    applyRoundedCorners(backdropView, cornerR);
    backdropView.setUserInteractionEnabled_(false);
    backdropView.setAlpha_(1.0);
    backdropView.setHidden_(true);
    if (responds(backdropView, "setTintAdjustmentMode:")) backdropView.setTintAdjustmentMode_(1);
    fv.addSubview_(backdropView);
    st.backdropView = backdropView;

    // Delicate Liquid Glass sheen + luminous edge highlight rim (smoothly fades 0 <-> 1 independently of glass!)
    const rimOverlayView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    applyRoundedCorners(rimOverlayView, cornerR);
    rimOverlayView.setUserInteractionEnabled_(false);
    rimOverlayView.setAlpha_(0.0);
    rimOverlayView.setHidden_(true);
    fv.addSubview_(rimOverlayView);
    st.rimOverlayView = rimOverlayView;

    // Foreground clipping card mirroring backdropView's exact frame & continuous cornerRadius
    // Stays at alpha=1.0 so iconSnapView (closed icon) and contentInnerView (open apps) cross-fade crisply ABOVE glass!
    const contentCardView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    applyRoundedCorners(contentCardView, cornerR);
    contentCardView.setBackgroundColor_(C.UIColor.clearColor());
    contentCardView.setAlpha_(1.0);
    contentCardView.setHidden_(true);
    if (responds(contentCardView, "setTintAdjustmentMode:")) contentCardView.setTintAdjustmentMode_(1);
    st.contentCardView = contentCardView;

    // Inner full-size content host centered inside contentCardView (fades & scales independently of iconSnapView!)
    const contentInnerView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    contentInnerView.setClipsToBounds_(false);
    contentInnerView.setBackgroundColor_(C.UIColor.clearColor());
    contentInnerView.setAlpha_(0.0);
    contentCardView.addSubview_(contentInnerView);
    st.contentInnerView = contentInnerView;

    // Clean left-aligned folder title label
    const titleFont = C.UIFont.systemFontOfSize_weight_(19.0, 0.25);
    const titleLabel = C.UILabel.alloc().initWithFrame_([0, 0, 0, 0]);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    titleLabel.setText_(folderName);
    titleLabel.setFont_(titleFont);
    titleLabel.setTextAlignment_(0);
    titleLabel.setUserInteractionEnabled_(false);
    contentInnerView.addSubview_(titleLabel);
    st.titleLabel = titleLabel;

    const scrollView = responds(fv, "scrollView") ? fv.scrollView() : null;
    if (scrollView) {
      scrollView.setClipsToBounds_(true);
      scrollView.setShowsHorizontalScrollIndicator_(false);
      scrollView.setTransform_(IDENTITY);
      const sLayer = scrollView.layer();
      if (sLayer && responds(sLayer, "setMaskedCorners:")) {
        sLayer.setCornerRadius_(cornerR);
        sLayer.setMaskedCorners_(12); // bottom-left (4) | bottom-right (8)
        if (responds(sLayer, "setCornerCurve:")) sLayer.setCornerCurve_("continuous");
      }
      contentInnerView.addSubview_(scrollView);
      st.scrollView = scrollView;
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      contentInnerView.addSubview_(pageControl);
      st.pageControl = pageControl;
    }

    // Native SBFolderTitleTextField added LAST (topmost z-order) so taps in edit mode always reach it cleanly
    const titleField = responds(fv, "_titleTextField")
      ? tryCall(() => fv._titleTextField(), null)
      : tryCall(() => fv.valueForKey_("_titleTextField"), null);
    if (titleField) {
      titleField.setHidden_(true);
      titleField.setAlpha_(0.0);
      titleField.setFont_(titleFont);
      titleField.setTextAlignment_(0);
      contentInnerView.addSubview_(titleField);
      st.titleField = titleField;
    }

    applyLiveStyleToState(st);

    fv.addSubview_(contentCardView);
    hideStockChromeFast(fv, st);
  }

  function attachDismissTap(st, innerFC) {
    if (!st || !st.dismissView || st.tapRecognizer || !innerFC) return;
    tryCall(() => {
      const tap = C.UITapGestureRecognizer.alloc().initWithTarget_action_(innerFC, "_closeFolder");
      tap.setNumberOfTapsRequired_(1);
      tap.setNumberOfTouchesRequired_(1);
      st.dismissView.addGestureRecognizer_(tap);
      st.tapRecognizer = tap;
    });
  }

  function applyLiveStyleToState(st) {
    if (!st || !st.viewsSetup) return;
    const material = getMaterial();
    const labelPref = getLabelColorPref();
    const lightText = isLightTitle(labelPref, material);
    const titleColor = makeTitleColor(labelPref, material);

    if (!loggedGlassStatus) {
      loggedGlassStatus = true;
      log("Liquid Glass morph style: material=" + material + ", glass=" + isGlassMaterial(material));
    }

    const eff = makeVisualEffect(material);
    if (st.backdropView) {
      st.backdropView.setEffect_(eff);
      st.backdropView.setAlpha_(1.0);
      st.backdropView.layer().setBorderWidth_(0.0);
    }
    if (st.rimOverlayView) {
      st.rimOverlayView.setBackgroundColor_(makeSheenColor(material));
      const rLayer = st.rimOverlayView.layer();
      if (rLayer) {
        rLayer.setBorderWidth_(0.75);
        rLayer.setBorderColor_(makeRimHighlightColor(material).CGColor());
      }
    }
    if (st.titleLabel) {
      st.titleLabel.setTextColor_(titleColor);
      st.titleLabel.setShadowColor_(lightText ? C.UIColor.colorWithWhite_alpha_(0.0, 0.18) : C.UIColor.clearColor());
      st.titleLabel.setShadowOffset_([0.0, 0.5]);
    }
    if (st.titleField) {
      st.titleField.setTextColor_(titleColor);
    }
  }

  // ---------------- layout (centered directly over the tapped folder icon!) ----------------

  function computeMetrics(fv, st) {
    let bounds = fv.bounds();
    if (!bounds || bounds[2] < 1.0 || bounds[3] < 1.0) {
      bounds = [0, 0, device.width, device.height];
    }
    const bw = bounds[2];
    const bh = bounds[3];

    const cols = Math.max(1, getColumns());
    const lists = toArr(responds(fv, "iconListViews") ? fv.iconListViews() : null);
    const editing = !!(responds(fv, "isEditing") && fv.isEditing());
    let maxRows = 1;
    let maxCount = 0;
    for (let i = 0; i < lists.length; i++) {
      const lv = lists[i];
      let cnt = 0;
      const model = responds(lv, "model") ? lv.model() : null;
      if (model && responds(model, "numberOfIcons")) cnt = model.numberOfIcons();
      else if (responds(lv, "visibleIcons")) cnt = toArr(lv.visibleIcons()).length;
      if (cnt > maxCount) maxCount = cnt;
      let r = cnt > 0 ? Math.ceil(cnt / cols) : 1;
      if (r > GRID_ROWS) r = GRID_ROWS;
      if (r > maxRows) maxRows = r;
    }
    if (editing && maxCount >= maxRows * cols && maxRows < GRID_ROWS) {
      maxRows += 1;
    }

    const titleH = editing ? TITLE_H_EDIT : TITLE_H_NORMAL;
    const showDots = lists.length > 1;
    const hMargin = bw > 500.0 ? 40.0 : 14.0;
    const panelW = bw - hMargin * 2.0;
    const dotsH = showDots ? DOTS_H : 0.0;
    const scrollVisibleH = TOP_INSET + maxRows * ROW_STRIDE + LABEL_TAIL_CLEARANCE;
    let panelH = titleH + scrollVisibleH + dotsH;

    const safe = tryCall(() => fv.safeAreaInsets(), [59, 0, 34, 0]) || [59, 0, 34, 0];
    const topLimit = safe[0] + 12.0;
    const bottomLimit = bh - safe[2] - 10.0;
    const maxAllowedH = bottomLimit - topLimit - 24.0;
    if (maxAllowedH > 180.0 && panelH > maxAllowedH) panelH = maxAllowedH;

    // Expand centered directly over the tapped folder icon ("以自身为圆心向外扩散，覆盖文件夹自身")
    const drop = getDropletOrigin(st);
    let yPos = drop.cy - panelH * 0.5;
    if (yPos < topLimit) yPos = topLimit;
    if (yPos + panelH > bottomLimit) yPos = bottomLimit - panelH;
    if (yPos < topLimit) yPos = topLimit;

    return { bw, bh, hMargin, panelW, panelH, titleH, yPos, lists, showDots, dotsH, editing };
  }

  function layoutClassicFolder(fv, st) {
    if (!st || !st.contentCardView || !st.backdropView) return;

    const m = computeMetrics(fv, st);
    st.wantedFrame = [m.hMargin, m.yPos, m.panelW, m.panelH];
    st.openFrame = [m.hMargin, m.yPos, m.panelW, m.panelH];
    st.titleH = m.titleH;
    st.scrollH = Math.max(80.0, m.panelH - m.titleH - m.dotsH);
    st.showDots = m.showDots;
    st.editing = m.editing;

    if (st.backdropView) fv.bringSubviewToFront_(st.backdropView);
    if (st.rimOverlayView) fv.bringSubviewToFront_(st.rimOverlayView);
    fv.bringSubviewToFront_(st.contentCardView);

    if (st.isOpen) {
      let targetVisualFrame = st.openFrame;
      if (st.isEditingTitle && targetVisualFrame[1] > 220.0) {
        targetVisualFrame = [targetVisualFrame[0], 196.0, targetVisualFrame[2], targetVisualFrame[3]];
      }
      applyOpenVisualFrame(st, targetVisualFrame);
      setCornerRadiusDeep(st.backdropView.layer(), OPEN_CORNER_R, 0);
      if (st.rimOverlayView) {
        setCornerRadiusDeep(st.rimOverlayView.layer(), OPEN_CORNER_R, 0);
        st.rimOverlayView.setAlpha_(1.0 - st.magnificationFraction);
      }
      setCornerRadiusDeep(st.contentCardView.layer(), OPEN_CORNER_R, 0);
      st.contentCardView.setAlpha_(1.0);
      if (st.contentInnerView) st.contentInnerView.setAlpha_(1.0 - st.magnificationFraction);
      if (st.iconSnapView) st.iconSnapView.setAlpha_(0.0);
    } else {
      // Exact folder-icon starting frame & real continuous squircle radius (zero snap, zero offset!)
      const drop = getDropletOrigin(st);
      const openCX = st.openFrame[0] + st.openFrame[2] * 0.5;
      const openCY = st.openFrame[1] + st.openFrame[3] * 0.5;
      const pxOff = (drop.cx - openCX) * 0.12;
      const pyOff = (drop.cy - openCY) * 0.12;

      st.backdropView.setTransform_(IDENTITY);
      st.backdropView.setBounds_([0.0, 0.0, drop.w, drop.h]);
      st.backdropView.setCenter_([drop.cx, drop.cy]);
      setCornerRadiusDeep(st.backdropView.layer(), drop.r, 0);
      st.backdropView.setAlpha_(1.0);

      if (st.rimOverlayView) {
        st.rimOverlayView.setTransform_(IDENTITY);
        st.rimOverlayView.setBounds_([0.0, 0.0, drop.w, drop.h]);
        st.rimOverlayView.setCenter_([drop.cx, drop.cy]);
        setCornerRadiusDeep(st.rimOverlayView.layer(), drop.r, 0);
        st.rimOverlayView.setAlpha_(0.0);
      }

      st.contentCardView.setTransform_(IDENTITY);
      st.contentCardView.setBounds_([0.0, 0.0, drop.w, drop.h]);
      st.contentCardView.setCenter_([drop.cx, drop.cy]);
      setCornerRadiusDeep(st.contentCardView.layer(), drop.r, 0);
      st.contentCardView.setAlpha_(1.0);

      if (st.iconSnapView) {
        st.iconSnapView.setTransform_(IDENTITY);
        st.iconSnapView.setBounds_([0.0, 0.0, drop.w, drop.h]);
        st.iconSnapView.setCenter_([drop.w * 0.5, drop.h * 0.5]);
        st.iconSnapView.setAlpha_(1.0);
      }

      if (st.contentInnerView) {
        st.contentInnerView.setBounds_([0.0, 0.0, m.panelW, m.panelH]);
        st.contentInnerView.setCenter_([drop.w * 0.5 + pxOff, drop.h * 0.5 + pyOff]);
        st.contentInnerView.setTransform_([0.22, 0.0, 0.0, 0.22, 0.0, 0.0]);
        st.contentInnerView.setAlpha_(0.0);
      }
    }

    if (st.titleLabel) {
      st.titleLabel.setFrame_([22.0, 13.0, m.panelW - 44.0, 24.0]);
      st.titleLabel.setAlpha_(m.editing ? 0.0 : 1.0);
    }
    if (st.titleField) {
      st.titleField.setHidden_(!m.editing);
      st.titleField.setAlpha_(m.editing ? 1.0 : 0.0);
      st.titleField.setUserInteractionEnabled_(m.editing);
      st.titleField.setEnabled_(m.editing);
      if (m.editing) {
        if (responds(st.titleField, "setAllowsEditing:")) {
          tryCall(() => st.titleField.setAllowsEditing_(true));
        }
        if (responds(st.titleField, "setShowsEditUI:animated:")) {
          tryCall(() => st.titleField.setShowsEditUI_animated_(true, false));
        }
        if (st.contentInnerView) st.contentInnerView.bringSubviewToFront_(st.titleField);
      } else if (responds(st.titleField, "setAllowsEditing:")) {
        tryCall(() => st.titleField.setAllowsEditing_(false));
      }
      st.titleField.setFrame_([18.0, 10.0, m.panelW - 36.0, 38.0]);
    }

    const scrollView = st.scrollView;
    if (scrollView) {
      const scrollTop = m.titleH;
      const scrollH = st.scrollH;
      const sLayer = scrollView.layer();
      if (sLayer && responds(sLayer, "setMaskedCorners:")) {
        sLayer.setCornerRadius_(m.showDots ? 0.0 : getCornerRadius());
      }
      scrollView.setFrame_([0.0, scrollTop, m.panelW, scrollH]);
      scrollView.setAlpha_(1.0);
      scrollView.setContentSize_([m.panelW * Math.max(1, m.lists.length), scrollH]);

      if (!st.laidOutOnce || m.editing) {
        st.laidOutOnce = true;
        for (let i = 0; i < m.lists.length; i++) {
          const lv = m.lists[i];
          const lf = [i * m.panelW, 0.0, m.panelW, FULL_LIST_H];
          if (responds(lv, "setIconContentScale:")) {
            tryCall(() => { if (Math.abs(lv.iconContentScale() - 1.0) > 0.01) lv.setIconContentScale_(1.0); });
          }
          lv.setClipsToBounds_(false);
          lv.setTransform_(IDENTITY);
          if (!rectEqual(lv.frame(), lf)) lv.setFrame_(lf);
          if (responds(lv, "setIconsNeedLayout")) lv.setIconsNeedLayout();
          if (responds(lv, "layoutIconsNow")) lv.layoutIconsNow();
        }
      }
    }

    const pc = st.pageControl;
    if (pc) {
      pc.setHidden_(!m.showDots);
      if (m.showDots) {
        const pcY = m.panelH - DOTS_H - 2.0;
        pc.setFrame_([0.0, pcY, m.panelW, DOTS_H]);
        pc.setAlpha_(1.0);
      }
    }
  }

  // ---------------- radial water-ripple Home Screen icon displacement! ----------------

  function translateTransformXY(t, dx, dy) {
    return [t[0], t[1], t[2], t[3], t[4] + dx, t[5] + dy];
  }

  function captureRadialHomePush(st) {
    st.savedViews = [];
    const rfv = st.rootFolderView;
    if (!rfv) return;

    const dimIcons = getDimIcons();
    const dimAlpha = dimIcons ? 0.55 : 1.0;
    const drop = getDropletOrigin(st);
    const cardX = st.openFrame[0];
    const cardY = st.openFrame[1];
    const cardMaxX = cardX + st.openFrame[2];
    const cardMaxY = cardY + st.openFrame[3];

    const currentList = responds(rfv, "currentIconListView") ? rfv.currentIconListView() : null;
    if (currentList) {
      const listOrigin = currentList.convertPoint_toView_([0, 0], rfv);
      const lx = listOrigin[0];
      const ly = listOrigin[1];
      const subs = toArr(currentList.subviews());

      const items = [];
      let maxAboveBot = -1e9;
      let minBelowTop = 1e9;
      let maxLeftRight = -1e9;
      let minRightLeft = 1e9;

      for (let i = 0; i < subs.length; i++) {
        const sub = subs[i];
        const f = sub.frame();
        if (f[2] < 24 || f[3] < 24) continue;
        const x0 = lx + f[0];
        const y0 = ly + f[1];
        const x1 = x0 + f[2];
        const y1 = y0 + f[3];
        const cx = (x0 + x1) * 0.5;
        const cy = (y0 + y1) * 0.5;
        if (!st.isInDock && Math.abs(cx - drop.cx) < 14 && Math.abs(cy - drop.cy) < 14) continue;

        let zone = 0; // -1=above, 1=below, -2=same-left, 2=same-right
        if (st.isInDock) {
          zone = -1;
          if (y1 > maxAboveBot) maxAboveBot = y1;
        } else if (cy < drop.cy - 30.0) {
          zone = -1;
          if (y1 > maxAboveBot) maxAboveBot = y1;
        } else if (cy > drop.cy + 30.0) {
          zone = 1;
          if (y0 < minBelowTop) minBelowTop = y0;
        } else if (cx < drop.cx) {
          zone = -2;
          if (x1 > maxLeftRight) maxLeftRight = x1;
        } else {
          zone = 2;
          if (x0 < minRightLeft) minRightLeft = x0;
        }
        items.push({ view: sub, w: f[2], cx: cx, cy: cy, zone: zone });
      }

      const upPush = maxAboveBot > -1e8 ? Math.max(18.0, (maxAboveBot + 14.0) - cardY) : 0.0;
      const downPush = minBelowTop < 1e8 ? Math.max(18.0, (cardMaxY + 14.0) - minBelowTop) : 0.0;
      const leftPush = maxLeftRight > -1e8 ? Math.max(44.0, (maxLeftRight + 14.0) - cardX) : 0.0;
      const rightPush = minRightLeft < 1e8 ? Math.max(44.0, (cardMaxX + 14.0) - minRightLeft) : 0.0;

      for (let i = 0; i < items.length; i++) {
        const it = items[i];
        let dx = 0.0;
        let dy = 0.0;
        let alpha = dimAlpha;

        if (it.zone === -1) {
          dy = -upPush;
          if (it.w < 140.0) {
            const vx = it.cx - drop.cx;
            dx = (vx > 8.0 ? 1.0 : (vx < -8.0 ? -1.0 : 0.0)) * 12.0;
          }
        } else if (it.zone === 1) {
          dy = downPush;
          if (it.w < 140.0) {
            const vx = it.cx - drop.cx;
            dx = (vx > 8.0 ? 1.0 : (vx < -8.0 ? -1.0 : 0.0)) * 12.0;
          }
        } else if (it.zone === -2) {
          dx = -leftPush;
          alpha = 0.0; // same-row siblings part smoothly off-edge without leaving slivers
        } else if (it.zone === 2) {
          dx = rightPush;
          alpha = 0.0;
        }

        const moved = Math.abs(dx) > 0.5 || Math.abs(dy) > 0.5;
        const dimmed = alpha < 0.99;
        if (!moved && !dimmed) continue;
        const savedT = moved ? it.view.transform() : null;
        st.savedViews.push({ view: it.view, transform: savedT, dx: dx, dy: dy, moved: moved, dimmed: dimmed, targetAlpha: alpha });
      }
    }

    // Dock clearing (radial push down if card approaches Dock, or part Dock siblings if folder is in Dock)
    if (!st.isInDock && cachedDockView) {
      const dockFrame = tryCall(() => cachedDockView.frame(), null);
      const dockTop = (dockFrame && dockFrame[1] > 100.0) ? dockFrame[1] : (device.height - 130.0);
      const dockDy = Math.max(0.0, (cardMaxY + 14.0) - dockTop);
      const dockMoved = dockDy > 0.5;
      const dockAlpha = dimIcons ? 0.60 : 1.0;
      if (dockMoved || dockAlpha < 0.99) {
        const savedT = dockMoved ? cachedDockView.transform() : null;
        st.savedViews.push({ view: cachedDockView, transform: savedT, dx: 0.0, dy: dockDy, moved: dockMoved, dimmed: dockAlpha < 0.99, targetAlpha: dockAlpha });
      }
    } else if (st.isInDock) {
      const dockList = responds(rfv, "dockListView") ? rfv.dockListView() : null;
      if (dockList) {
        const dockOrigin = dockList.convertPoint_toView_([0, 0], rfv);
        const subs = toArr(dockList.subviews());
        for (let i = 0; i < subs.length; i++) {
          const sub = subs[i];
          const f = sub.frame();
          if (f[2] < 24 || f[3] < 24) continue;
          const cx = dockOrigin[0] + f[0] + f[2] * 0.5;
          if (Math.abs(cx - drop.cx) < 14) continue;
          const dx = cx < drop.cx ? -140.0 : 140.0;
          const savedT = sub.transform();
          st.savedViews.push({ view: sub, transform: savedT, dx: dx, dy: 0.0, moved: true, dimmed: true, targetAlpha: 0.0 });
        }
      }
    }

    if (cachedAccessoryView) {
      st.savedViews.push({ view: cachedAccessoryView, transform: null, dx: 0.0, dy: 0.0, moved: false, dimmed: true, targetAlpha: 0.0 });
    }
  }

  function applyHomeDimAlpha(st, open) {
    if (!st) return;
    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      if (sv.dimmed) tryCall(() => sv.view.setAlpha_(open ? sv.targetAlpha : 1.0));
    }
  }

  function applyRadialHomeShift(st, open, animated, speedMult) {
    if (!st || !st.savedViews.length) return;
    const useSpring = animated && !!C.CASpringAnimation;
    const xTemplates = useSpring ? new Map() : null;
    const yTemplates = useSpring ? new Map() : null;
    const seq = ++animSeq;
    const keyX = "cf3RX_" + seq;
    const keyY = "cf3RY_" + seq;
    const stiffness = open ? 270.0 : 350.0;
    const damping = open ? 22.0 : 28.5;

    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      if (!sv.moved || !sv.transform) continue;
      tryCall(() => {
        sv.view.setTransform_(open ? translateTransformXY(sv.transform, sv.dx, sv.dy) : sv.transform);
        if (useSpring) {
          const layer = sv.view.layer();
          if (!layer) return;
          if (Math.abs(sv.dx) > 0.5) {
            const fromX = open ? -sv.dx : sv.dx;
            const bx = Math.round(fromX * 2.0);
            let tx = xTemplates.get(bx);
            if (!tx) {
              tx = makeSpring("transform.translation.x", fromX, 0.0, stiffness, damping, 0.0, true, speedMult);
              if (tx) xTemplates.set(bx, tx);
            }
            if (tx) layer.addAnimation_forKey_(tx, keyX);
          }
          if (Math.abs(sv.dy) > 0.5) {
            const fromY = open ? -sv.dy : sv.dy;
            const by = Math.round(fromY * 2.0);
            let ty = yTemplates.get(by);
            if (!ty) {
              ty = makeSpring("transform.translation.y", fromY, 0.0, stiffness, damping, 0.0, true, speedMult);
              if (ty) yTemplates.set(by, ty);
            }
            if (ty) layer.addAnimation_forKey_(ty, keyY);
          }
        }
      });
    }
  }

  function restoreHomeImmediate(st) {
    if (!st) return;
    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      tryCall(() => {
        if (sv.moved && sv.transform) sv.view.setTransform_(sv.transform);
        if (sv.dimmed) sv.view.setAlpha_(1.0);
      });
    }
  }

  function restoreFolderIconVisibility(iconView) {
    if (!iconView) return;
    tryCall(() => {
      iconView.setHidden_(false);
      iconView.setAlpha_(1.0);
      if (responds(iconView, "setIconImageAlpha:")) iconView.setIconImageAlpha_(1.0);
      if (responds(iconView, "setAllIconElementsButLabelHidden:")) iconView.setAllIconElementsButLabelHidden_(false);
      setIconLabelAlpha(iconView, 1.0);
    });
  }

  function cleanupFolderState(fv, st) {
    if (!st) return;
    restoreBackdrops(st);
    restoreFolderIconVisibility(st.folderIconView);
    if (fallbackGlobalActive) applyFallbackGlobalGrid(false);
    tryCall(() => {
      clearAllDropletAnimations(st);
      if (st.backdropView) st.backdropView.setHidden_(true);
      if (st.rimOverlayView) st.rimOverlayView.setHidden_(true);
      if (st.contentCardView) st.contentCardView.setHidden_(true);
      if (st.iconSnapView) {
        st.iconSnapView.removeFromSuperview();
        st.iconSnapView = null;
      }
      const sv = fv ? fv.superview() : null;
      if (sv) sv.setClipsToBounds_(true);
      if (st.dismissView && st.tapRecognizer) {
        st.dismissView.removeGestureRecognizer_(st.tapRecognizer);
        st.tapRecognizer = null;
      }
      if (st.dismissView) {
        st.dismissView.removeFromSuperview();
        st.dismissView = null;
      }
      if (st.wallBlurView) {
        st.wallBlurView.removeFromSuperview();
        st.wallBlurView = null;
      }
      st.savedViews = [];
      st.isClosing = false;
      st.isOpening = false;
      st.isOpen = false;
      st.isEditingTitle = false;
    });
    states.delete(st.tag);
    if (activeState === st) activeState = null;
  }

  // ---------------- open & close orchestration ----------------

  function preparePendingOpen(outerFC, innerFC) {
    if (!tweakOn || !isClassicTargetController(innerFC)) return false;
    if (pendingOpen && sameObj(pendingOpen.innerFC, innerFC)) return true;

    const rfv = getRootFolderView();
    const folder = responds(innerFC, "folder") ? tryCall(() => innerFC.folder(), null) : null;
    const folderIcon = folder && responds(folder, "icon") ? tryCall(() => folder.icon(), null) : null;
    let iconView = responds(innerFC, "folderIconView") ? tryCall(() => innerFC.folderIconView(), null) : null;
    if (!iconView && outerFC && folderIcon && responds(outerFC, "firstIconViewForIcon:")) {
      iconView = tryCall(() => outerFC.firstIconViewForIcon_(folderIcon), null);
    }
    const locStr = responds(innerFC, "originatingIconLocation")
      ? tryCall(() => String(innerFC.originatingIconLocation() || ""), "")
      : "";
    const imgView = getIconImageView(iconView);
    const originRect = (imgView && rfv)
      ? tryCall(() => imgView.convertRect_toView_(imgView.bounds(), rfv), null)
      : null;

    pendingOpen = {
      outerFC: outerFC,
      innerFC: innerFC,
      folderIcon: folderIcon,
      iconView: iconView,
      originRect: originRect,
      locStr: locStr
    };

    return true;
  }

  function openClassicFolder(fv, innerFC, outerFC, animated) {
    if (!fv || !tweakOn) return;
    const st = createStateFor(fv);
    if (st.isOpen) return;

    if (activeState && activeState !== st) {
      restoreHomeImmediate(activeState);
      cleanupFolderState(activeState.fv, activeState);
    }
    activeState = st;

    // Ensure SpringBoard considers the folder controller open (required for title renaming in edit mode!)
    if (innerFC && responds(innerFC, "isOpen") && !tryCall(() => !!innerFC.isOpen(), true)) {
      if (responds(innerFC, "setOpen:")) tryCall(() => innerFC.setOpen_(true));
      else tryCall(() => innerFC.setValue_forKey_(true, "open"));
    }

    applyScopedLayoutToFolderView(fv, st);
    setupFolderViews(fv, st);
    attachDismissTap(st, innerFC);

    const rfv = getRootFolderView();
    const p = (pendingOpen && sameObj(pendingOpen.innerFC, innerFC)) ? pendingOpen : null;
    const iconView = (p && p.iconView) ||
      (responds(innerFC, "folderIconView") ? tryCall(() => innerFC.folderIconView(), null) : null);
    const locStr = (p && p.locStr) ||
      (responds(innerFC, "originatingIconLocation") ? tryCall(() => String(innerFC.originatingIconLocation() || ""), "") : "");

    st.folderController = innerFC;
    st.outerFC = outerFC || cachedRFC;
    st.folderIcon = (p && p.folderIcon) ||
      (responds(innerFC, "folder") ? tryCall(() => innerFC.folder().icon(), null) : null);
    st.folderIconView = iconView;
    st.rootFolderView = rfv;
    st.isInDock = (locStr.indexOf("Dock") !== -1) ||
                  (iconView && responds(iconView, "location") && String(iconView.location()).indexOf("Dock") !== -1);

    // Pixel-exact icon image frame directly in SBFloatyFolderView coordinates + real squircle corner radius!
    const imgView = getIconImageView(iconView);
    let exactRect = (imgView && fv)
      ? tryCall(() => fv.convertRect_fromView_(imgView.bounds(), imgView), null)
      : null;
    if (!exactRect || exactRect[2] < 20 || exactRect[3] < 20) {
      exactRect = (p && p.originRect && p.originRect[2] > 5) ? p.originRect : null;
    }
    if (!exactRect && imgView && rfv) {
      exactRect = tryCall(() => imgView.convertRect_toView_(imgView.bounds(), rfv), null);
    }
    if (exactRect && exactRect[2] > 5) st.originIconRect = exactRect;

    const rawIconR = imgView ? tryCall(() => Number(imgView.layer().cornerRadius()), 0) : 0;
    st.iconCornerR = (rawIconR >= 10.0 && rawIconR <= 24.0)
      ? rawIconR
      : Math.round(Math.min(st.originIconRect[2], st.originIconRect[3]) * 0.235 * 10.0) / 10.0;
    pendingOpen = null;

    const sv = tryCall(() => fv.superview(), null);
    if (sv) sv.setClipsToBounds_(false);

    if (getBlurWallpaper() && !st.wallBlurView && st.backdropView) {
      const blur = C.UIVisualEffectView.alloc().initWithEffect_(C.UIBlurEffect.effectWithStyle_(6));
      blur.setFrame_(fv.bounds());
      blur.setAutoresizingMask_(18);
      blur.setAlpha_(0.0);
      blur.setUserInteractionEnabled_(false);
      fv.insertSubview_belowSubview_(blur, st.backdropView);
      st.wallBlurView = blur;
    }

    // Capture a razor-sharp GPU snapshot of SBFolderIconImageView WHILE it is still visible (alpha=1.0),
    // mount it ABOVE backdropView inside contentCardView, then hide the underlying real SBIconView immediately
    // so the real folder icon NEVER sits behind UIGlassEffect getting blurred/flashing!
    if (st.iconSnapView) {
      tryCall(() => st.iconSnapView.removeFromSuperview());
      st.iconSnapView = null;
    }
    if (imgView && st.contentCardView && responds(imgView, "snapshotViewAfterScreenUpdates:")) {
      const snap = tryCall(() => imgView.snapshotViewAfterScreenUpdates_(false), null);
      if (snap) {
        snap.setUserInteractionEnabled_(false);
        snap.setAlpha_(1.0);
        // Place BELOW contentInnerView so the closed folder's dark glass backdrop NEVER veils/darkens open App icons!
        if (st.contentInnerView) {
          st.contentCardView.insertSubview_belowSubview_(snap, st.contentInnerView);
        } else {
          st.contentCardView.addSubview_(snap);
        }
        st.iconSnapView = snap;
      }
    }

    // Seamless iOS 27 Liquid Glass In-Place Morphing ("液态玻璃原地膨胀"):
    const mySeq = ++st.openSeq;
    const speed = getSpeed();
    const drop = getDropletOrigin(st);

    suppressLayout = true;
    try {
      clearAllDropletAnimations(st);
      st.isOpen = false;
      st.isOpening = animated;
      layoutClassicFolder(fv, st);
      captureRadialHomePush(st);

      // Atomic Frame-0 swap: unhide morph container (with crisp iconSnapView at alpha=1.0) AND hide real
      // folderIconView underneath in the exact same flush -> 0.0px jump, ZERO blurry/sharp flash!
      if (st.backdropView) st.backdropView.setHidden_(false);
      if (st.rimOverlayView) st.rimOverlayView.setHidden_(false);
      if (st.contentCardView) st.contentCardView.setHidden_(false);
      if (st.folderIconView) tryCall(() => st.folderIconView.setAlpha_(0.0));
      if (st.backdropView) tryCall(() => st.backdropView.layoutIfNeeded());
      if (st.rimOverlayView) tryCall(() => st.rimOverlayView.layoutIfNeeded());
      if (st.contentCardView) tryCall(() => st.contentCardView.layoutIfNeeded());
      flushTransaction();

      st.isOpen = true;
      const morphDur = animated ? 0.36 * speed : 0.0;
      const rimFadeDur = animated ? 0.24 * speed : 0.0;
      const snapFadeDur = animated ? 0.13 * speed : 0.0;
      const contentDelay = animated ? 0.045 * speed : 0.0;
      const contentFadeDur = animated ? 0.22 * speed : 0.0;

      withTransaction(() => {
        // Container & internal UIGlass sublayer frame morph (from flushed exact icon frame -> openFrame)
        animate(morphDur, 2, () => {
          applyOpenVisualFrame(st, st.openFrame);
          if (st.backdropView) tryCall(() => st.backdropView.layoutIfNeeded());
          if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
          applyHomeDimAlpha(st, true);
          if (!C.CASpringAnimation) applyRadialHomeShift(st, true, false, speed);
        }, null, false, 0.0);

        // Upgrade every geometric animation atomically inside the SAME CATransaction before RenderServer sees it!
        if (animated && C.CASpringAnimation) {
          const sampleKeys = [];
          const bLayer = st.backdropView ? st.backdropView.layer() : null;
          const rLayer = st.rimOverlayView ? st.rimOverlayView.layer() : null;
          const cLayer = st.contentCardView ? st.contentCardView.layer() : null;
          const sLayer = st.iconSnapView ? st.iconSnapView.layer() : null;
          const iLayer = st.contentInnerView ? st.contentInnerView.layer() : null;

          // Primary Liquid Glass morph spring (k=280, c=22.2, v0=1.2 -> zeta=0.66, clean ~5.5% damped overshoot!)
          const upB = upgradeLayerTreeToSpring(bLayer, 280.0, 22.2, 1.2, speed, 0, 5, sampleKeys);
          upgradeLayerTreeToSpring(rLayer, 280.0, 22.2, 1.2, speed, 0, 0, null);
          const upC = upgradeLayerTreeToSpring(cLayer, 280.0, 22.2, 1.2, speed, 0, 0, null);
          if (sLayer) upgradeLayerTreeToSpring(sLayer, 280.0, 22.2, 1.2, speed, 0, 0, null);
          // Trailing parallax spring for internal App icon grid (k=235, c=20.8, v0=0.4 -> slight organic lag!)
          const upI = upgradeLayerTreeToSpring(iLayer, 235.0, 20.8, 0.4, speed, 0, 0, null);

          // Continuous cornerRadius spring interpolation (real icon squircle -> 36pt Liquid Glass squircle!)
          animateCornerRadiusSpringDeep(bLayer, drop.r, OPEN_CORNER_R, 250.0, 22.0, 0.8, speed, 0, null);
          animateCornerRadiusSpringDeep(rLayer, drop.r, OPEN_CORNER_R, 250.0, 22.0, 0.8, speed, 0, null);
          animateCornerRadiusSpringDeep(cLayer, drop.r, OPEN_CORNER_R, 250.0, 22.0, 0.8, speed, 0, null);

          if (upB === 0) {
            addSpring(bLayer, "transform.scale.x", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SX", speed);
            addSpring(bLayer, "transform.scale.y", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SY", speed);
            addSpring(rLayer, "transform.scale.x", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SX", speed);
            addSpring(rLayer, "transform.scale.y", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SY", speed);
            addSpring(cLayer, "transform.scale.x", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SX", speed);
            addSpring(cLayer, "transform.scale.y", 0.84, 1.0, 280.0, 22.2, 1.2, false, "cf3SY", speed);
          }

          if (!loggedBurstDiag) {
            loggedBurstDiag = true;
            log("morph spring upgrade: b=" + upB + " c=" + upC + " inner=" + upI + " snap=" + (!!st.iconSnapView) + " iconR=" + drop.r + " keys=" + sampleKeys.join(","));
          }
        } else {
          if (st.backdropView) setCornerRadiusDeep(st.backdropView.layer(), OPEN_CORNER_R, 0);
          if (st.rimOverlayView) setCornerRadiusDeep(st.rimOverlayView.layer(), OPEN_CORNER_R, 0);
          if (st.contentCardView) setCornerRadiusDeep(st.contentCardView.layer(), OPEN_CORNER_R, 0);
        }

        // Smooth glass sheen & luminous edge highlight rim opacity transition (0 -> 1)
        animate(rimFadeDur, 2, () => {
          if (st.rimOverlayView) st.rimOverlayView.setAlpha_(1.0);
        }, null, false, 0.0);

        // Crisp closed-icon snapshot smoothly cross-fades out ABOVE the glass (zero glass blur!)
        animate(snapFadeDur, 2, () => {
          if (st.iconSnapView) st.iconSnapView.setAlpha_(0.0);
        }, null, false, 0.0);

        // Delayed open App-grid fade-in (45ms delay -> morphs seamlessly out of the dissolving mini-icons!)
        animate(contentFadeDur, 2, () => {
          if (st.contentInnerView) st.contentInnerView.setAlpha_(1.0);
        }, null, false, contentDelay);

        // Gentle optical focus pull ONLY on open App grid (never on closed folder icon!)
        if (animated && st.contentInnerView) {
          animateContentBlur(st.contentInnerView.layer(), BLUR_RADIUS_MAX, 0.0, 0.22 * speed, false);
        }

        // Surrounding Home Screen icons glide radially outward on synchronized 120Hz springs!
        if (C.CASpringAnimation) {
          applyRadialHomeShift(st, true, animated, speed);
        }
      });

      if (animated) {
        after(0.28 * speed, () => {
          if (st.openSeq === mySeq && st.isOpen && !st.isClosing && st.contentInnerView) {
            clearContentBlur(st.contentInnerView.layer());
          }
        });
        after(Math.max(0.45, 0.48 * speed), () => {
          if (st.openSeq === mySeq) st.isOpening = false;
        });
      }
    } finally {
      suppressLayout = false;
    }
  }

  function closeClassicFolder(fv, st, animated, onFinished) {
    if (!st || !st.isOpen || st.isClosing) {
      if (onFinished) onFinished();
      return;
    }
    const wasEditing = st.editing || st.isEditingTitle;
    const iconToRestore = st.folderIconView;
    st.openSeq++;
    st.isOpening = false;
    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;

    if (wasEditing) tryCall(() => fv.endEditing_(true));
    const speed = getSpeed();
    const closeDur = animated ? 0.27 * speed : 0.0;
    const rimFadeDur = animated ? 0.16 * speed : 0.0;
    const contentFadeDelay = animated ? 0.04 * speed : 0.0;
    const contentFadeDur = animated ? 0.13 * speed : 0.0;
    const snapInDelay = animated ? 0.10 * speed : 0.0;
    const snapInDur = animated ? Math.max(0.10, closeDur - snapInDelay - 0.015 * speed) : 0.0;
    const drop = getDropletOrigin(st);

    suppressLayout = true;
    try {
      clearOpenSprings(st);

      withTransaction(() => {
        // Container springs smoothly back into the exact SBFolderIconImageView frame & real icon squircle!
        // Real folderIconView stays alpha=0.0 underneath the ENTIRE time so UIGlassEffect NEVER blurs it!
        animate(closeDur, 2, () => {
          if (st.backdropView) {
            st.backdropView.setBounds_([0.0, 0.0, drop.w, drop.h]);
            st.backdropView.setCenter_([drop.cx, drop.cy]);
            tryCall(() => st.backdropView.layoutIfNeeded());
          }
          if (st.rimOverlayView) {
            st.rimOverlayView.setBounds_([0.0, 0.0, drop.w, drop.h]);
            st.rimOverlayView.setCenter_([drop.cx, drop.cy]);
          }
          if (st.contentCardView) {
            st.contentCardView.setBounds_([0.0, 0.0, drop.w, drop.h]);
            st.contentCardView.setCenter_([drop.cx, drop.cy]);
          }
          if (st.iconSnapView) {
            st.iconSnapView.setBounds_([0.0, 0.0, drop.w, drop.h]);
            st.iconSnapView.setCenter_([drop.w * 0.5, drop.h * 0.5]);
            st.iconSnapView.setTransform_(IDENTITY);
          }
          if (st.contentInnerView) {
            st.contentInnerView.setCenter_([drop.w * 0.5, drop.h * 0.5]);
            st.contentInnerView.setTransform_([0.24, 0.0, 0.0, 0.24, 0.0, 0.0]);
          }
          if (st.wallBlurView) st.wallBlurView.setAlpha_(0.0);
          applyHomeDimAlpha(st, false);
          if (!C.CASpringAnimation) applyRadialHomeShift(st, false, false, speed);
        }, () => {
          // Atomic pixel-identical handoff: show real folderIconView (with label fade-in) & hide morph views together!
          withTransaction(() => {
            if (iconToRestore) {
              tryCall(() => {
                iconToRestore.setHidden_(false);
                iconToRestore.setAlpha_(1.0);
                if (responds(iconToRestore, "setIconImageAlpha:")) iconToRestore.setIconImageAlpha_(1.0);
                if (responds(iconToRestore, "setAllIconElementsButLabelHidden:")) iconToRestore.setAllIconElementsButLabelHidden_(false);
                setIconLabelAlpha(iconToRestore, animated ? 0.0 : 1.0);
              });
            }
            if (st.backdropView) st.backdropView.setHidden_(true);
            if (st.rimOverlayView) st.rimOverlayView.setHidden_(true);
            if (st.contentCardView) st.contentCardView.setHidden_(true);
          });
          if (animated && iconToRestore) {
            animate(0.12 * speed, 2, () => {
              tryCall(() => setIconLabelAlpha(iconToRestore, 1.0));
            }, null, true, 0.0);
          }
          // Skip redundant label reset in cleanupFolderState while label fades gently in
          st.folderIconView = null;
          cleanupFolderState(fv, st);
          if (onFinished) onFinished();
        }, true, 0.0);

        if (animated && C.CASpringAnimation) {
          const bLayer = st.backdropView ? st.backdropView.layer() : null;
          const rLayer = st.rimOverlayView ? st.rimOverlayView.layer() : null;
          const cLayer = st.contentCardView ? st.contentCardView.layer() : null;
          const sLayer = st.iconSnapView ? st.iconSnapView.layer() : null;
          const iLayer = st.contentInnerView ? st.contentInnerView.layer() : null;

          // Snappy critically-damped spring retraction (k=420, c=37.5 -> fast, silky tuck-back with zero wobble!)
          upgradeLayerTreeToSpring(bLayer, 420.0, 37.5, 0.0, speed, 0, 5, null);
          upgradeLayerTreeToSpring(rLayer, 420.0, 37.5, 0.0, speed, 0, 0, null);
          upgradeLayerTreeToSpring(cLayer, 420.0, 37.5, 0.0, speed, 0, 0, null);
          if (sLayer) upgradeLayerTreeToSpring(sLayer, 420.0, 37.5, 0.0, speed, 0, 0, null);
          upgradeLayerTreeToSpring(iLayer, 420.0, 37.5, 0.0, speed, 0, 0, null);

          animateCornerRadiusSpringDeep(bLayer, OPEN_CORNER_R, drop.r, 380.0, 34.0, 0.0, speed, 0, null);
          animateCornerRadiusSpringDeep(rLayer, OPEN_CORNER_R, drop.r, 380.0, 34.0, 0.0, speed, 0, null);
          animateCornerRadiusSpringDeep(cLayer, OPEN_CORNER_R, drop.r, 380.0, 34.0, 0.0, speed, 0, null);
        }

        // Smooth edge rim highlight & sheen fade-out
        animate(rimFadeDur, 2, () => {
          if (st.rimOverlayView) st.rimOverlayView.setAlpha_(0.0);
        }, null, true, 0.0);

        // Keep folder icons at full brightness while shrinking (EaseIn + 40ms hold, NO premultiplied-black blur!)
        animate(contentFadeDur, 1, () => {
          if (st.contentInnerView) st.contentInnerView.setAlpha_(0.0);
        }, null, true, contentFadeDelay);

        // Crisp closed-icon snapshot fades in BELOW contentInnerView once container nears icon size
        animate(snapInDur, 2, () => {
          if (st.iconSnapView) st.iconSnapView.setAlpha_(1.0);
        }, null, true, snapInDelay);

        // All radially pushed Home Screen icons spring smoothly back into place!
        if (C.CASpringAnimation) {
          applyRadialHomeShift(st, false, animated, speed);
        }
      });
    } finally {
      suppressLayout = false;
    }
  }

  function closeActiveFolder(animated) {
    const st = activeState;
    if (!st || !st.isOpen || st.isClosing) return;
    const outer = st.outerFC || cachedRFC;
    closeClassicFolder(st.fv, st, animated, () => {
      if (outer && responds(outer, "popFolderAnimated:completion:")) {
        outer.popFolderAnimated_completion_(false, null);
      } else if (cachedIM && responds(cachedIM, "closeFolderAnimated:withCompletion:")) {
        cachedIM.closeFolderAnimated_withCompletion_(false, null);
      }
    });
  }

  function handleExternalClose(fc, animated) {
    if (!fc) return;
    const fv = responds(fc, "folderView") ? tryCall(() => fc.folderView(), null)
      : (responds(fc, "contentView") ? tryCall(() => fc.contentView(), null) : null);
    const st = stateFor(fv);
    if (!st || (!st.isOpen && !st.savedViews.length)) return;
    if (st.isClosing) return;

    const wasEditing = st.editing || st.isEditingTitle;
    st.openSeq++;
    st.isOpening = false;
    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;
    if (wasEditing) tryCall(() => fv.endEditing_(true));
    if (animated) {
      const speed = getSpeed();
      animate(0.18 * speed, 2, () => {
        applyHomeDimAlpha(st, false);
        restoreFolderIconVisibility(st.folderIconView);
        if (!C.CASpringAnimation) applyRadialHomeShift(st, false, false, speed);
      });
      if (C.CASpringAnimation) applyRadialHomeShift(st, false, true, speed);
    } else {
      restoreHomeImmediate(st);
      restoreFolderIconVisibility(st.folderIconView);
    }
    cleanupFolderState(fv, st);
  }

  // ---------------- verify target classes ----------------

  if (!C.SBFloatyFolderView || !C.SBFloatyFolderController || !C.SBFolderController) {
    log("SBFloatyFolder classes not found - skipping");
    return;
  }

  // ---------------- install lean block-free hooks (21 total, 0 block hooks) ----------------

  const setNoFade = always("SBFolderController", "_homescreenAndDockShouldFade", 0);

  hook("SBFolderController", "nestingViewController:animationControllerForOperation:onViewController:animated:", (self, orig, nvc, op, vc, animated) => {
    if (tweakOn && isClassicTargetController(vc)) {
      if (op === 1) {
        preparePendingOpen(self, vc);
        after(0.04, () => {
          if (pendingOpen && sameObj(pendingOpen.innerFC, vc)) {
            const fv = responds(vc, "folderView") ? tryCall(() => vc.folderView(), null)
              : (responds(vc, "contentView") ? tryCall(() => vc.contentView(), null) : null);
            if (fv) openClassicFolder(fv, vc, self, true);
          }
        });
      }
      return null;
    }
    return orig();
  });

  hook("SBFolderController", "_innerFolderControllerWillBeginOpening:", (self, orig, innerFC) => {
    const target = tweakOn && isClassicTargetController(innerFC);
    if (target) {
      preparePendingOpen(self, innerFC);
    }
    orig();
    if (target && pendingOpen && pendingOpen.iconView) {
      keepFolderIconVisible(pendingOpen.iconView);
    }
  });

  // Prevent SpringBoard from hiding the tapped folder icon via layout-hiding assertion (eliminates tap flash!)
  hook("SBFolderController", "beginHidingIconsFromLayout:reason:options:", (self, orig, icons, reason, options) => {
    if (tweakOn && (pendingOpen || activeState) && iconsContainActiveFolderIcon(icons)) {
      return null;
    }
    return orig();
  });

  if (C.SBIconView) {
    hook("SBIconView", "setAllIconElementsButLabelHidden:", (self, orig, hidden) => {
      if (hidden && isProtectedFolderIconView(self)) return;
      orig();
    });

    hook("SBIconView", "setIconImageAlpha:", (self, orig, alpha) => {
      if (alpha < 0.99 && isProtectedFolderIconView(self)) return;
      orig();
    });
  }

  hook("SBFolderController", "_innerFolderControllerDidFinishOpening:", (self, orig, innerFC) => {
    orig();
    if (tweakOn && isClassicTargetController(innerFC)) {
      const fv = responds(innerFC, "folderView") ? innerFC.folderView() : innerFC.contentView();
      if (fv) openClassicFolder(fv, innerFC, self, true);
    }
  });

  hook("SBFolderController", "_innerFolderControllerWillBeginClosing:", (self, orig, innerFC) => {
    handleExternalClose(innerFC, true);
    orig();
  });

  hook("SBFolderController", "_innerFolderControllerDidFinishClosing:", (self, orig, innerFC) => {
    handleExternalClose(innerFC, false);
    orig();
  });

  hook("SBFolderController", "_closeFolder", (self, orig) => {
    if (activeState && activeState.isOpen && sameObj(self, activeState.folderController)) {
      if (activeState.isEditingTitle ||
          (activeState.editing && activeState.titleField && tryCall(() => !!activeState.titleField.isFirstResponder(), false))) {
        tryCall(() => activeState.fv.endEditing_(true));
        return;
      }
      if (activeState.editing) {
        const outer = activeState.outerFC;
        if (outer && responds(outer, "folderControllerShouldEndEditing:")) {
          outer.folderControllerShouldEndEditing_(self);
          return;
        }
      }
      closeActiveFolder(true);
      return;
    }
    orig();
  });

  hook("SBFolderController", "iconViewDidHandleTap:", (self, orig, iconView) => {
    orig();
    if (getAutoClose() && activeState && activeState.isOpen && sameObj(self, activeState.folderController)) {
      after(0.12, () => closeActiveFolder(true));
    }
  });

  hook("SBFolderContainerView", "layoutSubviews", (self, orig) => {
    orig();
    if (!activeState && !pendingOpen) return;
    const bg = responds(self, "backgroundView") ? self.backgroundView() : null;
    if (bg) suppressBackdropView(bg, activeState);
  });

  if (C.SBFolderControllerBackgroundView) {
    hook("SBFolderControllerBackgroundView", "layoutSubviews", (self, orig) => {
      orig();
      if (activeState || pendingOpen) {
        suppressBackdropView(self, activeState);
      }
    });
  }

  hook("SBFloatyFolderView", "_layoutSubviews", (self, orig) => {
    let st = stateFor(self);
    if (!st && pendingOpen) {
      st = createStateFor(self);
      setupFolderViews(self, st);
    }
    if (st) return;
    orig();
  });

  hook("SBFloatyFolderView", "layoutSubviews", (self, orig) => {
    let st = stateFor(self);
    if (!st && pendingOpen) {
      st = createStateFor(self);
      setupFolderViews(self, st);
    }
    orig();
    if (st && !suppressLayout && !st.isClosing && !st.isOpening) {
      tryCall(() => layoutClassicFolder(self, st));
    }
  });

  hook("SBFloatyFolderView", "_pageWidth", (self, orig) => {
    const st = stateFor(self);
    if (st && st.wantedFrame[2] > 1.0) return st.wantedFrame[2];
    return orig();
  });

  hook("SBFloatyFolderView", "_pageSpacing", (self, orig) => {
    const st = stateFor(self);
    if (st && st.viewsSetup) return 0.0;
    return orig();
  });

  hook("SBFloatyFolderView", "_iconListFrameForPageRect:atIndex:", (self, orig, pageRect, index) => {
    const st = stateFor(self);
    if (st && st.viewsSetup) return [pageRect[0], pageRect[1], pageRect[2], FULL_LIST_H];
    return orig();
  });

  hook("SBFloatyFolderView", "setEditing:animated:", (self, orig, editing, animated) => {
    orig();
    const st = stateFor(self);
    if (!st || !st.viewsSetup) return;
    st.isOpening = false;
    if (editing && st.folderController) {
      if (responds(st.folderController, "setOpen:")) tryCall(() => st.folderController.setOpen_(true));
      else tryCall(() => st.folderController.setValue_forKey_(true, "open"));
    }
    if (!editing) {
      st.isEditingTitle = false;
      tryCall(() => self.endEditing_(true));
      const name = tryCall(() => self.folder().displayName(), "") || "";
      if (st.titleLabel) st.titleLabel.setText_(name);
    }
    const dur = animated ? 0.22 : 0.0;
    suppressLayout = true;
    try {
      animate(dur, 2, () => { layoutClassicFolder(self, st); });
    } finally {
      suppressLayout = false;
    }
  });

  hook("SBFloatyFolderView", "textFieldShouldBeginEditing:", (self, orig, tf) => {
    const st = stateFor(self);
    if (st && st.viewsSetup && responds(self, "isEditing") && self.isEditing()) {
      return true;
    }
    return orig();
  });

  hook("SBFloatyFolderView", "textFieldDidBeginEditing:", (self, orig, tf) => {
    orig();
    const st = stateFor(self);
    if (!st || !st.viewsSetup) return;
    st.isOpening = false;
    st.isEditingTitle = true;
    if (st.openFrame[1] > 220.0) {
      const raised = [st.openFrame[0], 196.0, st.openFrame[2], st.openFrame[3]];
      animate(0.24, 2, () => { applyOpenVisualFrame(st, raised); });
    }
  });

  hook("SBFloatyFolderView", "textFieldDidEndEditing:", (self, orig, tf) => {
    orig();
    const st = stateFor(self);
    if (!st || !st.viewsSetup) return;
    st.isEditingTitle = false;
    const edited = tf ? tryCall(() => String(tf.text() || ""), "") : "";
    const curName = tryCall(() => String(self.folder().displayName() || ""), "");
    if (edited.length && edited !== curName && responds(self, "_setFolderName:")) {
      tryCall(() => self._setFolderName_(edited));
    }
    const finalName = tryCall(() => String(self.folder().displayName() || ""), "") || edited;
    if (st.titleLabel) st.titleLabel.setText_(finalName);
    if (st.isOpen) {
      animate(0.22, 2, () => { applyOpenVisualFrame(st, st.openFrame); });
    }
  });

  hook("SBFloatyFolderView", "folderDisplayNameDidChange:", (self, orig, folder) => {
    orig();
    const st = stateFor(self);
    if (!st || !st.viewsSetup) return;
    const name = tryCall(() => String(self.folder().displayName() || ""), "");
    if (st.titleLabel) st.titleLabel.setText_(name);
    if (st.titleField && !tryCall(() => !!st.titleField.isFirstResponder(), false)) {
      st.titleField.setText_(name);
    }
  });

  hook("SBFloatyFolderView", "locationCountsAsInsideFolder:", (self, orig, pt) => {
    const st = stateFor(self);
    if (st && st.contentCardView) {
      const f = st.contentCardView.frame();
      const pad = 8.0;
      return pt[0] >= f[0] - pad && pt[0] <= f[0] + f[2] + pad &&
             pt[1] >= f[1] - pad && pt[1] <= f[1] + f[3] + pad;
    }
    return orig();
  });

  // ---------------- lifecycle & live prefs ----------------

  onPrefs(() => {
    if (!tweakOn) return;
    if (activeState && activeState.isOpen) {
      activeState.isOpening = false;
      applyScopedLayoutToFolderView(activeState.fv, activeState);
      applyLiveStyleToState(activeState);
      layoutClassicFolder(activeState.fv, activeState);
    }
  });

  onSwitch((on) => {
    tweakOn = !!on;
    setNoFade(tweakOn);
    if (!tweakOn) {
      closeActiveFolder(false);
      if (fallbackGlobalActive) applyFallbackGlobalGrid(false);
    }
  });

  after(0.8, () => {
    warmCaches();
    if (tweakOn) getCustomFolderLayoutProvider(getColumns());
  });

  log("DropletFolder v1.0.19 ready (cols=" + getColumns() + ", material=" + getMaterial() + ")");
})();
