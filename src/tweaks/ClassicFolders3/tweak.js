// ClassicFolders 3 (Modern Mode) — jinsb JavaScript Plugin for iOS 27+ (v1.0.13)
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), redesigned for iOS 27 native Liquid Glass:
//   - True iOS 27 Liquid Glass water-droplet spring pop-open & tuck-back ("液态玻璃水滴弹开"):
//     * Full-screen UIGlassContainerEffect (spacing=18pt, alpha=1.0 ALWAYS) morphs backdropView smoothly
//       between a spherical 56x56 water droplet at the folder icon and the full rounded folder card,
//       while fusing a liquid-glass droplet meniscus neck to the folder icon with zero flicker/diamond split.
//     * 120Hz GPU CASpringAnimation liquid jelly elasticity (vertical axis leads horizontal slightly with
//       ~3.5-3.8% water-droplet bloom overshoot), tactile folder-icon launch & absorb ripples, and
//       atomic CATransaction commit with shared additive CASpringAnimation Home Screen icon shifting.
//     * Clean tuck-back on close: content dissolves fast while the plump Liquid Glass droplet zips straight
//       back into the folder icon and pinches to sub-pixel inside it (zero bar, zero 1px line, zero square).
//   - Blocks SpringBoard from hiding/fading the tapped folder icon during open so the folder icon never flashes.
//   - Automatically expands upward or downward based on available space above/below the folder icon.
//   - Scoped SBHCustomIconListLayoutProvider ONLY on open SBFloatyFolderView (closed folder icons stay 3x3).
//   - Edit mode fixes: unclipped delete (-) badges + working folder title rename.
//   - Zero @? block-bearing hooks (24 block-free hooks total) + cached SpringBoard references.

(function () {
  "use strict";

  const ARROW_H_ON = 11.0;
  const ARROW_BOX_GLASS = 18.0;
  const ARROW_BOX_BLUR = 16.0;
  const ARROW_ROT = [0.70710678, 0.70710678, -0.70710678, 0.70710678, 0.0, 0.0]; // 45 deg
  const IDENTITY = [1.0, 0.0, 0.0, 1.0, 0.0, 0.0];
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

  // Cached SpringBoard classes & long-lived views (avoids repeated IPC on every folder tap)
  const C = {
    NSDictionary: cls("NSDictionary"),
    CATransaction: cls("CATransaction"),
    CASpringAnimation: cls("CASpringAnimation"),
    CABasicAnimation: cls("CABasicAnimation"),
    CAMediaTimingFunction: cls("CAMediaTimingFunction"),
    UIView: cls("UIView"),
    UIColor: cls("UIColor"),
    UIFont: cls("UIFont"),
    UILabel: cls("UILabel"),
    UIBlurEffect: cls("UIBlurEffect"),
    UIGlassEffect: cls("UIGlassEffect"),
    UIGlassContainerEffect: cls("UIGlassContainerEffect"),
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
  let cachedPinchTF = null;
  let cachedEaseInOutTF = null;
  let animSeq = 0;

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

  function animate(duration, curve, fn, onDone) {
    const UIView = C.UIView;
    if (canUIViewAnimate === null) {
      canUIViewAnimate = !!(UIView && responds(UIView, "beginAnimations:context:"));
    }
    if (duration > 0.001 && canUIViewAnimate) {
      UIView.beginAnimations_context_(null, 0);
      UIView.setAnimationDuration_(duration);
      UIView.setAnimationCurve_(curve); // 0=EaseInOut, 1=EaseIn, 2=EaseOut
      UIView.setAnimationBeginsFromCurrentState_(true);
      try {
        fn();
      } finally {
        UIView.commitAnimations();
      }
      if (onDone) after(duration + 0.005, onDone);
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

  function setDisableActions(flag) {
    if (C.CATransaction) C.CATransaction.setDisableActions_(!!flag);
  }

  function getPinchTimingFn() {
    if (cachedPinchTF) return cachedPinchTF;
    if (!C.CAMediaTimingFunction) return null;
    cachedPinchTF = tryCall(() => C.CAMediaTimingFunction.call("functionWithControlPoints::::", 0.45, 0.0, 0.85, 0.25), null) ||
                    tryCall(() => C.CAMediaTimingFunction.functionWithName_("easeIn"), null);
    return cachedPinchTF;
  }

  function getEaseInOutTimingFn() {
    if (cachedEaseInOutTF) return cachedEaseInOutTF;
    if (!C.CAMediaTimingFunction) return null;
    cachedEaseInOutTF = tryCall(() => C.CAMediaTimingFunction.functionWithName_("easeInEaseOut"), null);
    return cachedEaseInOutTF;
  }

  // Real 120Hz GPU CASpringAnimation helper (scales stiffness/damping cleanly by speedMult while preserving bounce ratio)
  function makeSpring(keyPath, fromVal, toVal, stiffness, damping, v0, additive, speedMult) {
    if (!C.CASpringAnimation) return null;
    const s = speedMult > 0.1 ? speedMult : 1.0;
    return tryCall(() => {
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
      return a;
    }, null);
  }

  function addSpring(layer, keyPath, fromVal, toVal, stiffness, damping, v0, additive, key, speedMult) {
    if (!layer) return;
    const a = makeSpring(keyPath, fromVal, toVal, stiffness, damping, v0, additive, speedMult);
    if (a) tryCall(() => layer.addAnimation_forKey_(a, key));
  }

  function addBasicAnim(layer, keyPath, fromVal, toVal, duration, timingFn, keepFinal, key) {
    if (!layer || !C.CABasicAnimation || duration <= 0.001) return;
    tryCall(() => {
      const a = C.CABasicAnimation.animationWithKeyPath_(keyPath);
      a.setFromValue_(fromVal);
      a.setToValue_(toVal);
      a.setDuration_(duration);
      if (timingFn) a.setTimingFunction_(timingFn);
      if (keepFinal) {
        a.setFillMode_("forwards");
        a.setRemovedOnCompletion_(false);
      }
      layer.addAnimation_forKey_(a, key);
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

  function getShowArrow() {
    const v = pref("showArrow");
    return v === null || v === undefined ? true : !!v;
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
    let r = 30.0;
    if (C.SBFloatyFolderView && responds(C.SBFloatyFolderView, "defaultCornerRadius")) {
      const stockR = tryCall(() => Number(C.SBFloatyFolderView.defaultCornerRadius()), 0);
      if (Number.isFinite(stockR) && stockR >= 20.0 && stockR <= 48.0) {
        r = Math.max(26.0, Math.min(32.0, stockR));
      }
    }
    cachedCornerR = r;
    return r;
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
      if (responds(v, "setCornerRadius:")) v.setCornerRadius_(radius);
      const layer = v.layer();
      if (layer) {
        layer.setCornerRadius_(radius);
        if (responds(layer, "setCornerCurve:")) layer.setCornerCurve_("continuous");
      }
      if (responds(v, "_setContinuousCornerRadius:")) v._setContinuousCornerRadius_(radius);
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

  function makeGlassContainerEffect() {
    if (!C.UIGlassContainerEffect) return null;
    return tryCall(() => {
      const eff = C.UIGlassContainerEffect.alloc().init();
      // 18pt proximity threshold produces an organic liquid-glass water-droplet meniscus between card & pointer
      if (eff && responds(eff, "setSpacing:")) eff.setSpacing_(18.0);
      return eff;
    }, null);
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

  function makeBorderColor(material) {
    if (material === "浅色") return C.UIColor.colorWithWhite_alpha_(0.0, 0.12);
    return C.UIColor.colorWithWhite_alpha_(1.0, 0.22);
  }

  function computeArrowX(st, panelW) {
    const cornerR = getCornerRadius();
    const minAX = cornerR + 12.0;
    const maxAX = panelW - cornerR - 12.0;
    const rawX = (st.originIconRect[0] + st.originIconRect[2] * 0.5) - st.openFrame[0];
    return maxAX > minAX ? Math.max(minAX, Math.min(maxAX, rawX)) : panelW * 0.5;
  }

  function getDropletOrigin(st) {
    const r = st.originIconRect;
    const cx = r[0] + r[2] * 0.5;
    const cy = r[1] + r[3] * 0.5;
    const sz = Math.max(44.0, Math.min(58.0, Math.min(r[2], r[3]) - 4.0));
    return { cx: cx, cy: cy, size: sz };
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
    const arrowH = st.arrowH || 0.0;
    const flipped = st.expandUpward;
    const bodyTop = flipped ? 0.0 : arrowH;
    const bodyH = panelH - arrowH;
    const ax = computeArrowX(st, panelW);
    st.arrowX = ax;

    if (st.backdropView) {
      st.backdropView.setBounds_([0.0, 0.0, panelW, bodyH]);
      st.backdropView.setCenter_([vf[0] + panelW * 0.5, vf[1] + bodyTop + bodyH * 0.5]);
      st.backdropView.setAlpha_(1.0);
    }

    if (st.useGlassContainer) {
      if (st.arrowClipView) st.arrowClipView.setHidden_(true);
      if (st.arrowGlassView) {
        st.arrowGlassView.setHidden_(!st.showArrow);
        if (st.showArrow) {
          const openCY = vf[1] + (flipped ? (bodyH - 1.5) : (bodyTop + 1.5));
          st.arrowGlassView.setBounds_([0.0, 0.0, ARROW_BOX_GLASS, ARROW_BOX_GLASS]);
          st.arrowGlassView.setCenter_([vf[0] + ax, openCY]);
          st.arrowGlassView.setAlpha_(1.0);
        }
      }
    } else {
      if (st.arrowGlassView) st.arrowGlassView.setHidden_(true);
      if (st.arrowClipView && st.arrowBlurView) {
        const showBlur = st.showArrow && panelW >= 60.0 && panelH >= 40.0;
        st.arrowClipView.setHidden_(!showBlur);
        if (showBlur) {
          if (!flipped) {
            st.arrowClipView.setFrame_([vf[0], vf[1], panelW, ARROW_H_ON]);
            st.arrowBlurView.setCenter_([ax, ARROW_H_ON + 0.5]);
          } else {
            st.arrowClipView.setFrame_([vf[0], vf[1] + panelH - ARROW_H_ON, panelW, ARROW_H_ON]);
            st.arrowBlurView.setCenter_([ax, -0.5]);
          }
        }
      }
    }

    if (st.contentCardView) {
      st.contentCardView.setBounds_([0.0, 0.0, panelW, panelH]);
      st.contentCardView.setCenter_([vf[0] + panelW * 0.5, vf[1] + panelH * 0.5]);
    }
  }

  function clearOpenSprings(st) {
    if (!st) return;
    if (st.backdropView) {
      const bL = st.backdropView.layer();
      if (bL) {
        tryCall(() => bL.removeAnimationForKey_("cf3SX"));
        tryCall(() => bL.removeAnimationForKey_("cf3SY"));
        tryCall(() => bL.removeAnimationForKey_("cf3CloseScale"));
      }
    }
    if (st.contentCardView) {
      const cL = st.contentCardView.layer();
      if (cL) {
        tryCall(() => cL.removeAnimationForKey_("cf3CSX"));
        tryCall(() => cL.removeAnimationForKey_("cf3CSY"));
        tryCall(() => cL.removeAnimationForKey_("cf3CTX"));
        tryCall(() => cL.removeAnimationForKey_("cf3CTY"));
        tryCall(() => cL.removeAnimationForKey_("cf3CloseCS"));
        tryCall(() => cL.removeAnimationForKey_("cf3CloseCTX"));
        tryCall(() => cL.removeAnimationForKey_("cf3CloseCTY"));
      }
    }
  }

  function clearAllDropletAnimations(st) {
    if (!st) return;
    tryCall(() => { if (st.backdropView) st.backdropView.layer().removeAllAnimations(); });
    tryCall(() => { if (st.arrowGlassView) st.arrowGlassView.layer().removeAllAnimations(); });
    tryCall(() => { if (st.contentCardView) st.contentCardView.layer().removeAllAnimations(); });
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
      isOpen: false,
      isClosing: false,
      isInDock: false,
      expandUpward: false,
      isEditingTitle: false,
      viewsSetup: false,
      showArrow: true,
      useGlassContainer: false,
      appliedCols: 0,
      magnificationFraction: 0.0,
      originIconRect: [device.width * 0.5 - 30, 200, 60, 60],
      wantedFrame: [0, 0, 0, 0],
      openFrame: [0, 0, 0, 0],
      yShift: 0.0,
      arrowH: ARROW_H_ON,
      arrowX: 60.0,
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
      glassContainer: null,
      backdropView: null,
      arrowGlassView: null,
      arrowClipView: null,
      arrowBlurView: null,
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

    // Full-screen UIGlassContainerEffect view (alpha=1.0 ALWAYS, userInteractionEnabled=false):
    // holds backdropView + arrowGlassView in screen coordinates so the Liquid Glass water droplet can
    // launch directly out of the folder icon and fuse an organic meniscus neck with zero clipping/flicker!
    const glassContainerEff = makeGlassContainerEffect();
    const glassContainer = C.UIVisualEffectView.alloc().initWithEffect_(isGlassMaterial(material) ? glassContainerEff : null);
    glassContainer.setFrame_([0, 0, bw, bh]);
    glassContainer.setAutoresizingMask_(18);
    glassContainer.setClipsToBounds_(false);
    glassContainer.setUserInteractionEnabled_(false);
    glassContainer.setAlpha_(1.0);
    glassContainer.setHidden_(true);
    if (responds(glassContainer, "setTintAdjustmentMode:")) glassContainer.setTintAdjustmentMode_(1);
    fv.addSubview_(glassContainer);
    st.glassContainer = glassContainer;

    const glassHost = responds(glassContainer, "contentView") ? glassContainer.contentView() : glassContainer;
    if (glassHost) glassHost.setClipsToBounds_(false);

    // Main continuous-squircle Liquid Glass / Blur droplet card (morphs 56x56 droplet <-> full folder card)
    const backdropView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    applyRoundedCorners(backdropView, cornerR);
    backdropView.setUserInteractionEnabled_(false);
    backdropView.setAlpha_(1.0);
    if (responds(backdropView, "setTintAdjustmentMode:")) backdropView.setTintAdjustmentMode_(1);
    glassHost.addSubview_(backdropView);
    st.backdropView = backdropView;

    // Fused Liquid Glass droplet pointer (direct sibling inside glassContainer.contentView at alpha=1.0 always)
    const arrowGlassView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    arrowGlassView.setBounds_([0.0, 0.0, ARROW_BOX_GLASS, ARROW_BOX_GLASS]);
    applyRoundedCorners(arrowGlassView, 5.5);
    arrowGlassView.setTransform_(ARROW_ROT);
    arrowGlassView.setUserInteractionEnabled_(false);
    arrowGlassView.setAlpha_(1.0);
    if (responds(arrowGlassView, "setTintAdjustmentMode:")) arrowGlassView.setTintAdjustmentMode_(1);
    glassHost.addSubview_(arrowGlassView);
    st.arrowGlassView = arrowGlassView;

    // Classic UIBlurEffect arrow (only shown when non-glass Light/Dark blur is selected)
    const arrowClipView = C.UIView.alloc().initWithFrame_([0, 0, 0, ARROW_H_ON]);
    arrowClipView.setClipsToBounds_(true);
    arrowClipView.setBackgroundColor_(C.UIColor.clearColor());
    arrowClipView.setUserInteractionEnabled_(false);
    arrowClipView.setAlpha_(0.0);
    const arrowBlurView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    arrowBlurView.setBounds_([0.0, 0.0, ARROW_BOX_BLUR, ARROW_BOX_BLUR]);
    applyRoundedCorners(arrowBlurView, 3.5);
    arrowBlurView.setTransform_(ARROW_ROT);
    arrowBlurView.setUserInteractionEnabled_(false);
    arrowClipView.addSubview_(arrowBlurView);
    fv.addSubview_(arrowClipView);
    st.arrowClipView = arrowClipView;
    st.arrowBlurView = arrowBlurView;

    // Transparent foreground card holding title, icons, page dots, and edit title field
    // (decoupled from glassContainer so content can fade/spring independently without touching glass alpha!)
    const contentCardView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    contentCardView.setClipsToBounds_(false);
    contentCardView.setBackgroundColor_(C.UIColor.clearColor());
    contentCardView.setAlpha_(0.0);
    contentCardView.setHidden_(true);
    st.contentCardView = contentCardView;

    // Clean left-aligned folder title label
    const titleFont = C.UIFont.systemFontOfSize_weight_(19.0, 0.25);
    const titleLabel = C.UILabel.alloc().initWithFrame_([0, 0, 0, 0]);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    titleLabel.setText_(folderName);
    titleLabel.setFont_(titleFont);
    titleLabel.setTextAlignment_(0);
    titleLabel.setUserInteractionEnabled_(false);
    contentCardView.addSubview_(titleLabel);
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
      contentCardView.addSubview_(scrollView);
      st.scrollView = scrollView;
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      contentCardView.addSubview_(pageControl);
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
      contentCardView.addSubview_(titleField);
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
    const glass = isGlassMaterial(material);
    const hasGlassContainer = glass && !!C.UIGlassContainerEffect;

    st.showArrow = getShowArrow();
    st.useGlassContainer = hasGlassContainer;
    if (!loggedGlassStatus) {
      loggedGlassStatus = true;
      log("glass container:", hasGlassContainer, "material=" + material, "arrow=" + st.showArrow);
    }

    if (st.glassContainer) {
      st.glassContainer.setEffect_(hasGlassContainer ? makeGlassContainerEffect() : null);
      st.glassContainer.setAlpha_(1.0);
    }

    const eff = makeVisualEffect(material);
    if (st.backdropView) {
      st.backdropView.setEffect_(eff);
      st.backdropView.setAlpha_(1.0);
      const bLayer = st.backdropView.layer();
      if (glass) {
        bLayer.setBorderWidth_(0.0);
      } else {
        bLayer.setBorderWidth_(0.5);
        bLayer.setBorderColor_(makeBorderColor(material).CGColor());
      }
    }
    if (st.arrowGlassView) {
      st.arrowGlassView.setEffect_(eff);
      st.arrowGlassView.layer().setBorderWidth_(0.0);
      st.arrowGlassView.setHidden_(!(hasGlassContainer && st.showArrow));
      st.arrowGlassView.setAlpha_(1.0);
    }
    if (st.arrowClipView && st.arrowBlurView) {
      st.arrowBlurView.setEffect_(eff);
      const aLayer = st.arrowBlurView.layer();
      if (glass) {
        aLayer.setBorderWidth_(0.0);
      } else {
        aLayer.setBorderWidth_(0.5);
        aLayer.setBorderColor_(makeBorderColor(material).CGColor());
      }
      const showBlurArrow = !hasGlassContainer && st.showArrow;
      st.arrowClipView.setHidden_(!showBlurArrow);
      st.arrowClipView.setAlpha_(st.isOpen && showBlurArrow ? 1.0 : 0.0);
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

  // ---------------- layout ----------------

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
    // In edit mode, keep folder compact instead of blowing up to 4 empty rows:
    // add 1 extra drop row only when all slots in the current rows are full.
    if (editing && maxCount >= maxRows * cols && maxRows < GRID_ROWS) {
      maxRows += 1;
    }

    const showArrow = getShowArrow();
    const arrowH = showArrow ? ARROW_H_ON : 0.0;
    const titleH = editing ? TITLE_H_EDIT : TITLE_H_NORMAL;
    const showDots = lists.length > 1;
    // 14pt horizontal margin + 16pt SIDE_INSET = 30pt icon edge (aligns pixel-for-pixel with Home Screen icons)
    const hMargin = bw > 500.0 ? 40.0 : 14.0;
    const panelW = bw - hMargin * 2.0;
    const dotsH = showDots ? DOTS_H : 0.0;
    const scrollVisibleH = TOP_INSET + maxRows * ROW_STRIDE + LABEL_TAIL_CLEARANCE;
    let panelH = arrowH + titleH + scrollVisibleH + dotsH;

    const safe = tryCall(() => fv.safeAreaInsets(), [59, 0, 34, 0]) || [59, 0, 34, 0];
    const topLimit = safe[0] + 10.0;
    const bottomLimit = bh - safe[2] - 16.0;
    const maxAllowedH = bh - safe[0] - safe[2] - 116.0;
    if (maxAllowedH > 180.0 && panelH > maxAllowedH) panelH = maxAllowedH;

    const origR = st.originIconRect;
    const iconGap = showArrow ? 3.0 : 8.0;
    const dockTop = (cachedDockView && tryCall(() => cachedDockView.frame()[1], 0) > 100.0)
      ? cachedDockView.frame()[1]
      : (bh - safe[2] - 96.0);

    // Automatically decide upward vs downward expansion based on available space above/below the folder icon
    let expandUpward = st.isInDock;
    if (!st.isInDock) {
      const dockBoundary = dockTop - 8.0;
      const spaceBelowDock = dockBoundary - (origR[1] + origR[3] + iconGap);
      const spaceAbove = (origR[1] - iconGap) - topLimit;
      if (panelH > spaceBelowDock && spaceAbove > spaceBelowDock) {
        expandUpward = true;
      }
    }

    let yPos = 0.0;
    let yShift = 0.0;
    if (st.isInDock) {
      yPos = dockTop - panelH - 6.0;
      if (yPos < topLimit) yPos = topLimit;
    } else if (expandUpward) {
      yPos = origR[1] - iconGap - panelH;
      if (yPos < topLimit) {
        yShift = topLimit - yPos;
      }
    } else {
      yPos = origR[1] + origR[3] + iconGap;
      if (yPos < topLimit + 50.0) yPos = topLimit + 50.0;
      if (yPos + panelH > bottomLimit) {
        yShift = bottomLimit - (yPos + panelH);
      }
    }

    return { bw, bh, hMargin, panelW, panelH, arrowH, titleH, showArrow, expandUpward, yPos, yShift, lists, showDots, dotsH, editing };
  }

  function layoutClassicFolder(fv, st) {
    if (!st || !st.contentCardView || !st.backdropView) return;

    const m = computeMetrics(fv, st);
    st.wantedFrame = [m.hMargin, m.yPos, m.panelW, m.panelH];
    st.yShift = m.yShift;
    st.openFrame = [m.hMargin, m.yPos + m.yShift, m.panelW, m.panelH];
    st.arrowH = m.arrowH;
    st.titleH = m.titleH;
    st.showArrow = m.showArrow;
    st.expandUpward = m.expandUpward;
    st.scrollH = Math.max(80.0, m.panelH - m.arrowH - m.titleH - m.dotsH);
    st.showDots = m.showDots;
    st.editing = m.editing;

    const flipped = st.expandUpward;
    const bodyTop = flipped ? 0.0 : m.arrowH;
    const bodyH = m.panelH - m.arrowH;

    if (st.glassContainer) {
      st.glassContainer.setFrame_([0.0, 0.0, m.bw, m.bh]);
      st.glassContainer.setAlpha_(1.0);
      fv.bringSubviewToFront_(st.glassContainer);
    }
    if (st.arrowClipView) fv.bringSubviewToFront_(st.arrowClipView);
    fv.bringSubviewToFront_(st.contentCardView);

    if (st.isOpen) {
      let targetVisualFrame = st.openFrame;
      if (st.isEditingTitle && targetVisualFrame[1] > 220.0) {
        targetVisualFrame = [targetVisualFrame[0], 196.0, targetVisualFrame[2], targetVisualFrame[3]];
      }
      applyOpenVisualFrame(st, targetVisualFrame);
      st.contentCardView.setAlpha_(1.0 - st.magnificationFraction);
      if (st.arrowClipView && !st.useGlassContainer) {
        st.arrowClipView.setAlpha_(st.showArrow ? (1.0 - st.magnificationFraction) : 0.0);
      }
    } else {
      // Collapsed water-droplet resting right inside the tapped folder icon
      const drop = getDropletOrigin(st);
      st.arrowX = computeArrowX(st, m.panelW);
      st.backdropView.setTransform_(IDENTITY);
      st.backdropView.setBounds_([0.0, 0.0, drop.size, drop.size]);
      st.backdropView.setCenter_([drop.cx, drop.cy]);
      st.backdropView.setAlpha_(1.0);
      if (st.useGlassContainer) {
        if (st.arrowClipView) st.arrowClipView.setHidden_(true);
        if (st.arrowGlassView) {
          st.arrowGlassView.setHidden_(!st.showArrow);
          st.arrowGlassView.setBounds_([0.0, 0.0, 2.0, 2.0]);
          st.arrowGlassView.setCenter_([drop.cx, drop.cy]);
          st.arrowGlassView.setAlpha_(1.0);
        }
      } else {
        if (st.arrowGlassView) st.arrowGlassView.setHidden_(true);
        if (st.arrowClipView && st.arrowBlurView) {
          const showBlur = st.showArrow && m.panelW >= 60.0 && m.panelH >= 40.0;
          st.arrowClipView.setHidden_(!showBlur);
          st.arrowClipView.setAlpha_(0.0);
          if (showBlur) {
            if (!flipped) {
              st.arrowClipView.setFrame_([st.openFrame[0], st.openFrame[1], m.panelW, ARROW_H_ON]);
              st.arrowBlurView.setCenter_([st.arrowX, ARROW_H_ON + 0.5]);
            } else {
              st.arrowClipView.setFrame_([st.openFrame[0], st.openFrame[1] + m.panelH - ARROW_H_ON, m.panelW, ARROW_H_ON]);
              st.arrowBlurView.setCenter_([st.arrowX, -0.5]);
            }
          }
        }
      }
      st.contentCardView.setTransform_(IDENTITY);
      st.contentCardView.setBounds_([0.0, 0.0, m.panelW, m.panelH]);
      st.contentCardView.setCenter_([st.openFrame[0] + m.panelW * 0.5, st.openFrame[1] + m.panelH * 0.5]);
      st.contentCardView.setAlpha_(0.0);
    }

    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 12.0, m.panelW - 40.0, 24.0]);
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
        st.contentCardView.bringSubviewToFront_(st.titleField);
      } else if (responds(st.titleField, "setAllowsEditing:")) {
        tryCall(() => st.titleField.setAllowsEditing_(false));
      }
      st.titleField.setFrame_([14.0, bodyTop + 8.0, m.panelW - 28.0, 38.0]);
    }

    const scrollView = st.scrollView;
    if (scrollView) {
      const scrollTop = bodyTop + m.titleH;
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
        const pcY = bodyTop + bodyH - DOTS_H - 2.0;
        pc.setFrame_([0.0, pcY, m.panelW, DOTS_H]);
        pc.setAlpha_(1.0);
      }
    }
  }

  // ---------------- fast Home Screen view shifting (shared 120Hz additive CASpringAnimation!) ----------------

  function translateTransform(t, dy) {
    return [t[0], t[1], t[2], t[3], t[4], t[5] + dy];
  }

  function captureHomeShiftTargets(st) {
    st.savedViews = [];
    const rfv = st.rootFolderView;
    if (!rfv) return;

    const H = st.wantedFrame[3] + 10.0;
    const shift = st.yShift;
    const dimIcons = getDimIcons();
    const dimAlpha = dimIcons ? 0.50 : 1.0;
    const origR = st.originIconRect;
    const origCX = origR[0] + origR[2] * 0.5;
    const origCY = origR[1] + origR[3] * 0.5;
    const origMinY = origR[1];
    const origMaxY = origR[1] + origR[3];

    const currentList = responds(rfv, "currentIconListView") ? rfv.currentIconListView() : null;
    if (currentList) {
      const listOrigin = currentList.convertPoint_toView_([0, 0], rfv);
      const listY = listOrigin[1];
      const listX = listOrigin[0];
      const subs = toArr(currentList.subviews());

      for (let i = 0; i < subs.length; i++) {
        const sub = subs[i];
        const f = sub.frame();
        if (f[2] < 24 || f[3] < 24) continue;

        const cx = listX + f[0] + f[2] * 0.5;
        const cy = listY + f[1] + f[3] * 0.5;
        const isTapped = !st.isInDock && Math.abs(cx - origCX) < 14 && Math.abs(cy - origCY) < 14;

        let dy = 0.0;
        if (st.isInDock) {
          dy = -H;
        } else if (st.expandUpward) {
          dy = shift;
          if (cy < origMinY - 4.0) dy -= H;
        } else {
          dy = shift;
          if (cy > origMaxY + 4.0) dy += H;
        }

        const moved = Math.abs(dy) > 0.5;
        const dimmed = dimIcons && !isTapped;
        if (!moved && !dimmed) continue;

        const savedT = moved ? sub.transform() : null;
        st.savedViews.push({ view: sub, transform: savedT, dy: dy, moved: moved, dimmed: dimmed, targetAlpha: dimAlpha });
      }
    }

    if (!st.isInDock && cachedDockView) {
      const dockDy = st.expandUpward ? shift : (H + shift);
      const dockMoved = Math.abs(dockDy) > 0.5;
      if (dockMoved || dimIcons) {
        const savedT = dockMoved ? cachedDockView.transform() : null;
        st.savedViews.push({ view: cachedDockView, transform: savedT, dy: dockDy, moved: dockMoved, dimmed: dimIcons, targetAlpha: 0.65 });
      }
    } else if (st.isInDock) {
      const dockList = responds(rfv, "dockListView") ? rfv.dockListView() : null;
      if (dockList && dimIcons) {
        const dockOrigin = dockList.convertPoint_toView_([0, 0], rfv);
        const subs = toArr(dockList.subviews());
        for (let i = 0; i < subs.length; i++) {
          const sub = subs[i];
          const f = sub.frame();
          if (f[2] < 24 || f[3] < 24) continue;
          const cx = dockOrigin[0] + f[0] + f[2] * 0.5;
          if (Math.abs(cx - origCX) < 14) continue;
          st.savedViews.push({ view: sub, transform: null, dy: 0.0, moved: false, dimmed: true, targetAlpha: dimAlpha });
        }
      }
    }

    if (cachedAccessoryView) {
      st.savedViews.push({ view: cachedAccessoryView, transform: null, dy: 0.0, moved: false, dimmed: true, targetAlpha: 0.0 });
    }
  }

  function applyHomeDimAlpha(st, open) {
    if (!st) return;
    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      if (sv.dimmed) tryCall(() => sv.view.setAlpha_(open ? sv.targetAlpha : 1.0));
    }
    if (open) {
      keepFolderIconVisible(st.folderIconView);
    } else if (st.folderIconView) {
      tryCall(() => setIconLabelAlpha(st.folderIconView, 1.0));
    }
  }

  // Applies Home Screen Y-shifts with 1-2 shared additive CASpringAnimation templates (8x fewer IPCs, interruptible 120Hz!)
  function applyHomeShiftSpring(st, open, animated, speedMult) {
    if (!st || !st.savedViews.length) return;
    const useSpring = animated && !!C.CASpringAnimation;
    const templates = useSpring ? new Map() : null;
    const key = "cf3Shift_" + (++animSeq);
    const stiffness = open ? 310.0 : 380.0;
    const damping = open ? 24.5 : 30.0;

    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      if (!sv.moved || !sv.transform) continue;
      tryCall(() => {
        sv.view.setTransform_(open ? translateTransform(sv.transform, sv.dy) : sv.transform);
        if (useSpring) {
          const fromDy = open ? -sv.dy : sv.dy;
          const bucket = Math.round(fromDy * 2.0);
          let tmpl = templates.get(bucket);
          if (!tmpl) {
            tmpl = makeSpring("transform.translation.y", fromDy, 0.0, stiffness, damping, 0.0, true, speedMult);
            if (tmpl) templates.set(bucket, tmpl);
          }
          if (tmpl) {
            const layer = sv.view.layer();
            if (layer) layer.addAnimation_forKey_(tmpl, key);
          }
        }
      });
    }
  }

  function restoreHomeShiftImmediate(st) {
    if (!st) return;
    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      tryCall(() => {
        if (sv.moved && sv.transform) sv.view.setTransform_(sv.transform);
        if (sv.dimmed) sv.view.setAlpha_(1.0);
      });
    }
    if (st.folderIconView) {
      tryCall(() => setIconLabelAlpha(st.folderIconView, 1.0));
    }
  }

  function cleanupFolderState(fv, st) {
    if (!st) return;
    restoreBackdrops(st);
    if (fallbackGlobalActive) applyFallbackGlobalGrid(false);
    tryCall(() => {
      clearAllDropletAnimations(st);
      if (st.glassContainer) st.glassContainer.setHidden_(true);
      if (st.contentCardView) st.contentCardView.setHidden_(true);
      if (st.arrowClipView) st.arrowClipView.setHidden_(true);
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
    const originRect = (iconView && rfv)
      ? tryCall(() => iconView.convertRect_toView_(iconView.bounds(), rfv), null)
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
      restoreHomeShiftImmediate(activeState);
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

    if (p && p.originRect && p.originRect[2] > 5) {
      st.originIconRect = p.originRect;
    } else if (iconView && rfv) {
      st.originIconRect = iconView.convertRect_toView_(iconView.bounds(), rfv);
    }
    pendingOpen = null;

    const sv = tryCall(() => fv.superview(), null);
    if (sv) sv.setClipsToBounds_(false);

    if (getBlurWallpaper() && !st.wallBlurView && st.glassContainer) {
      const blur = C.UIVisualEffectView.alloc().initWithEffect_(C.UIBlurEffect.effectWithStyle_(6));
      blur.setFrame_(fv.bounds());
      blur.setAutoresizingMask_(18);
      blur.setAlpha_(0.0);
      blur.setUserInteractionEnabled_(false);
      fv.insertSubview_belowSubview_(blur, st.glassContainer);
      st.wallBlurView = blur;
    }

    // Atomic single-VSync water-droplet spring pop-open!
    suppressLayout = true;
    try {
      withTransaction(() => {
        clearAllDropletAnimations(st);
        setDisableActions(true);
        st.isOpen = false;
        layoutClassicFolder(fv, st);
        captureHomeShiftTargets(st);
        if (st.glassContainer) st.glassContainer.setHidden_(false);
        if (st.contentCardView) st.contentCardView.setHidden_(false);
        if (st.backdropView) tryCall(() => st.backdropView.layoutIfNeeded());
        if (st.arrowGlassView && st.useGlassContainer) tryCall(() => st.arrowGlassView.layoutIfNeeded());
        setDisableActions(false);

        st.isOpen = true;
        const speed = getSpeed();
        const morphDur = animated ? 0.25 * speed : 0.0;
        const contentFadeDur = animated ? 0.18 * speed : 0.0;
        const drop = getDropletOrigin(st);
        const openCardCX = st.openFrame[0] + st.openFrame[2] * 0.5;
        const openCardCY = st.openFrame[1] + st.openFrame[3] * 0.5;

        // Channel 1: Native UIKit shape morph (56x56 spherical droplet -> full 30pt rounded Liquid Glass card)
        animate(morphDur, 2, () => {
          applyOpenVisualFrame(st, st.openFrame);
          if (st.backdropView) tryCall(() => st.backdropView.layoutIfNeeded());
          if (st.arrowGlassView && st.useGlassContainer) tryCall(() => st.arrowGlassView.layoutIfNeeded());
          if (st.arrowClipView && !st.useGlassContainer && st.showArrow) st.arrowClipView.setAlpha_(1.0);
          if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
          applyHomeDimAlpha(st, true);
        }, () => {
          if (st.isOpen) keepFolderIconVisible(st.folderIconView);
        });

        // Content crisp fade-in (decoupled from Liquid Glass alpha!)
        animate(contentFadeDur, 2, () => {
          if (st.contentCardView) st.contentCardView.setAlpha_(1.0);
        });

        // Channel 2: 120Hz GPU CASpringAnimation liquid-droplet elasticity + Home Screen spring shift
        applyHomeShiftSpring(st, true, animated, speed);

        if (animated && C.CASpringAnimation) {
          if (st.backdropView) {
            const bL = st.backdropView.layer();
            // Vertical axis leads slightly ahead of horizontal -> authentic liquid water-droplet stretch & ~3.8% bounce!
            addSpring(bL, "transform.scale.x", 0.66, 1.0, 300.0, 19.5, 3.5, false, "cf3SX", speed);
            addSpring(bL, "transform.scale.y", 0.60, 1.0, 370.0, 20.0, 5.5, false, "cf3SY", speed);
          }
          if (st.contentCardView) {
            const cL = st.contentCardView.layer();
            addSpring(cL, "transform.scale.x", 0.72, 1.0, 300.0, 21.0, 3.0, false, "cf3CSX", speed);
            addSpring(cL, "transform.scale.y", 0.68, 1.0, 350.0, 21.5, 4.5, false, "cf3CSY", speed);
            addSpring(cL, "transform.translation.x", (drop.cx - openCardCX) * 0.42, 0.0, 310.0, 22.5, 0.0, false, "cf3CTX", speed);
            addSpring(cL, "transform.translation.y", (drop.cy - openCardCY) * 0.48, 0.0, 340.0, 23.0, 0.0, false, "cf3CTY", speed);
          }
          if (st.folderIconView) {
            const fiL = tryCall(() => st.folderIconView.layer(), null);
            // Tactile iOS 27 Liquid Glass launch ripple on the tapped folder icon
            addSpring(fiL, "transform.scale", 0.88, 1.0, 480.0, 19.0, 2.0, false, "cf3IconPop", speed);
          }
        }
      });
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
    const absorbIcon = st.folderIconView;
    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;

    if (wasEditing) tryCall(() => fv.endEditing_(true));
    const speed = getSpeed();
    const closeDur = animated ? 0.24 * speed : 0.0;
    const contentFadeDur = animated ? 0.10 * speed : 0.0;
    const drop = getDropletOrigin(st);
    const openCardCX = st.openFrame[0] + st.openFrame[2] * 0.5;
    const openCardCY = st.openFrame[1] + st.openFrame[3] * 0.5;

    suppressLayout = true;
    try {
      withTransaction(() => {
        clearOpenSprings(st);

        // Channel 1: Liquid Glass card morphs back into a plump 56x56 water droplet straight into the folder icon
        animate(closeDur, 2, () => {
          if (st.backdropView) {
            st.backdropView.setBounds_([0.0, 0.0, drop.size, drop.size]);
            st.backdropView.setCenter_([drop.cx, drop.cy]);
            tryCall(() => st.backdropView.layoutIfNeeded());
          }
          if (st.useGlassContainer && st.arrowGlassView) {
            st.arrowGlassView.setBounds_([0.0, 0.0, 0.0, 0.0]);
            st.arrowGlassView.setCenter_([drop.cx, drop.cy]);
            tryCall(() => st.arrowGlassView.layoutIfNeeded());
          }
          if (st.wallBlurView) st.wallBlurView.setAlpha_(0.0);
          applyHomeDimAlpha(st, false);
        }, () => {
          cleanupFolderState(fv, st);
          if (onFinished) onFinished();
        });

        // Rapid content dissolve so you watch pure Liquid Glass zip back into the folder icon
        animate(contentFadeDur, 2, () => {
          if (st.contentCardView) st.contentCardView.setAlpha_(0.0);
          if (st.arrowClipView) st.arrowClipView.setAlpha_(0.0);
        });

        // Channel 2: Smooth droplet pinch to sub-pixel inside the folder icon + Home Screen spring return
        applyHomeShiftSpring(st, false, animated, speed);

        if (animated) {
          const pinchTF = getPinchTimingFn();
          const eioTF = getEaseInOutTimingFn();
          if (st.backdropView) {
            addBasicAnim(st.backdropView.layer(), "transform.scale", 1.0, 0.01, closeDur, pinchTF, true, "cf3CloseScale");
          }
          if (st.contentCardView) {
            const cL = st.contentCardView.layer();
            const cDur = 0.13 * speed;
            addBasicAnim(cL, "transform.scale", 1.0, 0.78, cDur, eioTF, true, "cf3CloseCS");
            addBasicAnim(cL, "transform.translation.x", 0.0, (drop.cx - openCardCX) * 0.35, cDur, eioTF, true, "cf3CloseCTX");
            addBasicAnim(cL, "transform.translation.y", 0.0, (drop.cy - openCardCY) * 0.35, cDur, eioTF, true, "cf3CloseCTY");
          }
        }
      });

      // Subtle liquid absorption ripple on the folder icon as the water droplet merges back inside it
      if (animated && absorbIcon && C.CASpringAnimation) {
        after(Math.max(0.08, closeDur * 0.54), () => {
          if (!activeState && absorbIcon) {
            const fiL = tryCall(() => absorbIcon.layer(), null);
            addSpring(fiL, "transform.scale", 1.06, 1.0, 440.0, 19.0, 1.5, false, "cf3IconAbsorb", speed);
          }
        });
      }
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
    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;
    if (wasEditing) tryCall(() => fv.endEditing_(true));
    if (animated) {
      const speed = getSpeed();
      withTransaction(() => {
        animate(0.20 * speed, 2, () => applyHomeDimAlpha(st, false));
        applyHomeShiftSpring(st, false, true, speed);
      });
    } else {
      restoreHomeShiftImmediate(st);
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
    if (st && !suppressLayout && !st.isClosing) {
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

  log("ClassicFolders 3 Modern mode v1.0.13 ready (cols=" + getColumns() + ", material=" + getMaterial() + ", arrow=" + getShowArrow() + ")");
})();
