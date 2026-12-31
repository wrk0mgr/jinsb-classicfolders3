// ClassicFolders 3 (Modern Mode) — jinsb JavaScript Plugin for iOS 27+ (v1.0.11)
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), tuned for iOS 27 native Liquid Glass:
//   - Zero-alpha-touch architecture: containerView, cardView, glassContainer, backdropView, and arrowGlassView
//     ALL stay permanently at alpha=1.0 so UIGlassContainerEffect NEVER breaks fusion into a diamond or flickers.
//   - containerView (clipsToBounds=true) animates height 0 <-> panelH in lockstep with cardView's pure vertical
//     scaleY fold (scaleX=1.0, full width) so close hits exact 0.0pt GPU clip height with zero 1px line linger.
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
  const CLIP_PAD_X = 4.0;
  const UNFOLD_START_SY = 0.002;
  const FOLD_END_SY = 0.001;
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
    const canAnimate = duration > 0.001 && UIView && responds(UIView, "beginAnimations:context:");
    if (canAnimate) {
      UIView.beginAnimations_context_(null, 0);
      UIView.setAnimationDuration_(duration);
      UIView.setAnimationCurve_(curve); // 0=EaseInOut, 2=EaseOut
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

  function animateDelayed(delay, duration, curve, fn) {
    const UIView = C.UIView;
    if (duration > 0.001 && UIView && responds(UIView, "beginAnimations:context:")) {
      UIView.beginAnimations_context_(null, 0);
      if (delay > 0.001 && responds(UIView, "setAnimationDelay:")) UIView.setAnimationDelay_(delay);
      UIView.setAnimationDuration_(duration);
      UIView.setAnimationCurve_(curve);
      UIView.setAnimationBeginsFromCurrentState_(true);
      try {
        fn();
      } finally {
        UIView.commitAnimations();
      }
    } else {
      fn();
    }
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
    if (responds(iconView, "setIconLabelAlpha:")) iconView.setIconLabelAlpha_(alpha);
    else if (responds(iconView, "_applyIconLabelAlpha:")) iconView._applyIconLabelAlpha_(alpha);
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
      if (eff && responds(eff, "setSpacing:")) eff.setSpacing_(12.0);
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

  // Pure vertical drawer fold transform anchored at local y=0 inside clip-host containerView.
  // Works identically for BOTH downward and upward expansion because containerView's top edge
  // tracks the moving top of the card while height animates 0.0 <-> panelH.
  function computeFoldTransform(panelH, sy) {
    return [1.0, 0.0, 0.0, sy, 0.0, -(1.0 - sy) * panelH * 0.5];
  }

  function containerRectFor(frame, collapsed, flipped) {
    const x = frame[0] - CLIP_PAD_X;
    const w = frame[2] + CLIP_PAD_X * 2.0;
    if (!collapsed) return [x, frame[1], w, frame[3]];
    const y = flipped ? (frame[1] + frame[3]) : frame[1];
    return [x, y, w, 0.0];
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

  function updateArrowLayout(st, panelW, panelH, bodyTop, bodyH, flipped) {
    const ax = computeArrowX(st, panelW);
    st.arrowX = ax;

    if (st.useGlassContainer) {
      if (st.arrowClipView) st.arrowClipView.setHidden_(true);
      if (st.arrowGlassView) {
        st.arrowGlassView.setHidden_(!st.showArrow);
        if (st.showArrow) {
          // Permanently pinned at the anchored edge at alpha=1.0 inside UIGlassContainerEffect
          const openCY = flipped ? (bodyH - 1.5) : (bodyTop + 1.5);
          st.arrowGlassView.setCenter_([ax, openCY]);
        }
      }
      return;
    }

    // Classic UIBlurEffect fallback (clipped cleanly at card edge)
    if (st.arrowGlassView) st.arrowGlassView.setHidden_(true);
    if (!st.arrowClipView || !st.arrowBlurView) return;
    if (!st.showArrow || panelW < 60.0 || panelH < 40.0) {
      st.arrowClipView.setHidden_(true);
      return;
    }
    st.arrowClipView.setHidden_(false);
    if (!flipped) {
      st.arrowClipView.setFrame_([0.0, 0.0, panelW, ARROW_H_ON]);
      st.arrowBlurView.setCenter_([ax, ARROW_H_ON + 0.5]);
    } else {
      st.arrowClipView.setFrame_([0.0, panelH - ARROW_H_ON, panelW, ARROW_H_ON]);
      st.arrowBlurView.setCenter_([ax, -0.5]);
    }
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
      containerView: null,
      cardView: null,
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

    // Full-screen invisible hit-catcher below containerView (blocks touch leak to Home Screen)
    const dismissView = C.UIView.alloc().initWithFrame_([0, 0, bw, bh]);
    dismissView.setAutoresizingMask_(18);
    dismissView.setBackgroundColor_(C.UIColor.colorWithWhite_alpha_(0.0, 0.004));
    dismissView.setUserInteractionEnabled_(true);
    st.dismissView = dismissView;
    fv.addSubview_(dismissView);

    // Outer GPU clip-host animates height 0.0 <-> panelH (clipsToBounds=true, alpha=1.0 ALWAYS)
    // so close clips cleanly to 0px on the render server without ever touching Liquid Glass alpha!
    const containerView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    containerView.setClipsToBounds_(true);
    containerView.setBackgroundColor_(C.UIColor.clearColor());
    containerView.setAlpha_(1.0);
    containerView.setHidden_(true);
    st.containerView = containerView;

    // Inner cardView unfolds vertically at full width (scaleX=1.0) at alpha=1.0 ALWAYS
    const cardView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    cardView.setClipsToBounds_(false);
    cardView.setBackgroundColor_(C.UIColor.clearColor());
    cardView.setAlpha_(1.0);
    containerView.addSubview_(cardView);
    st.cardView = cardView;

    // UIGlassContainerEffect view merges backdropView + arrowGlassView into ONE seamless Liquid Glass shape
    const glassContainerEff = makeGlassContainerEffect();
    const glassContainer = C.UIVisualEffectView.alloc().initWithEffect_(isGlassMaterial(material) ? glassContainerEff : null);
    glassContainer.setClipsToBounds_(false);
    glassContainer.setUserInteractionEnabled_(false);
    glassContainer.setAlpha_(1.0);
    if (responds(glassContainer, "setTintAdjustmentMode:")) glassContainer.setTintAdjustmentMode_(1);
    cardView.addSubview_(glassContainer);
    st.glassContainer = glassContainer;

    const glassHost = responds(glassContainer, "contentView") ? glassContainer.contentView() : glassContainer;
    if (glassHost) glassHost.setClipsToBounds_(false);

    // Main continuous-squircle Liquid Glass / Blur card (always at final frame & alpha=1.0)
    const backdropView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    applyRoundedCorners(backdropView, cornerR);
    backdropView.setUserInteractionEnabled_(false);
    backdropView.setAlpha_(1.0);
    if (responds(backdropView, "setTintAdjustmentMode:")) backdropView.setTintAdjustmentMode_(1);
    glassHost.addSubview_(backdropView);
    st.backdropView = backdropView;

    // Fused Liquid Glass arrow (direct sibling inside glassContainer.contentView at alpha=1.0 always)
    const arrowGlassView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    arrowGlassView.setBounds_([0.0, 0.0, ARROW_BOX_GLASS, ARROW_BOX_GLASS]);
    applyRoundedCorners(arrowGlassView, 5.0);
    arrowGlassView.setTransform_(ARROW_ROT);
    arrowGlassView.setUserInteractionEnabled_(false);
    arrowGlassView.setAlpha_(1.0);
    if (responds(arrowGlassView, "setTintAdjustmentMode:")) arrowGlassView.setTintAdjustmentMode_(1);
    glassHost.addSubview_(arrowGlassView);
    st.arrowGlassView = arrowGlassView;

    // Classic UIBlurEffect arrow (clipped cleanly at card edge when Light/Dark blur is chosen)
    const arrowClipView = C.UIView.alloc().initWithFrame_([0, 0, 0, ARROW_H_ON]);
    arrowClipView.setClipsToBounds_(true);
    arrowClipView.setBackgroundColor_(C.UIColor.clearColor());
    arrowClipView.setUserInteractionEnabled_(false);
    arrowClipView.setAlpha_(1.0);
    const arrowBlurView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    arrowBlurView.setBounds_([0.0, 0.0, ARROW_BOX_BLUR, ARROW_BOX_BLUR]);
    applyRoundedCorners(arrowBlurView, 3.5);
    arrowBlurView.setTransform_(ARROW_ROT);
    arrowBlurView.setUserInteractionEnabled_(false);
    arrowClipView.addSubview_(arrowBlurView);
    cardView.addSubview_(arrowClipView);
    st.arrowClipView = arrowClipView;
    st.arrowBlurView = arrowBlurView;

    // Clean left-aligned folder title label
    const titleFont = C.UIFont.systemFontOfSize_weight_(19.0, 0.25);
    const titleLabel = C.UILabel.alloc().initWithFrame_([0, 0, 0, 0]);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    titleLabel.setText_(folderName);
    titleLabel.setFont_(titleFont);
    titleLabel.setTextAlignment_(0);
    titleLabel.setUserInteractionEnabled_(false);
    cardView.addSubview_(titleLabel);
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
      cardView.addSubview_(scrollView);
      st.scrollView = scrollView;
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      cardView.addSubview_(pageControl);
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
      cardView.addSubview_(titleField);
      st.titleField = titleField;
    }

    applyLiveStyleToState(st);

    fv.addSubview_(containerView);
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
      st.arrowClipView.setAlpha_(1.0);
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
    if (!st || !st.containerView || !st.backdropView) return;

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

    // Keep card raised above the keyboard while the user is actively typing a new folder name
    let targetVisualFrame = st.isOpen ? st.openFrame : st.wantedFrame;
    if (st.isOpen && st.isEditingTitle && targetVisualFrame[1] > 220.0) {
      targetVisualFrame = [targetVisualFrame[0], 196.0, targetVisualFrame[2], targetVisualFrame[3]];
    }
    st.containerView.setFrame_(containerRectFor(targetVisualFrame, !st.isOpen, flipped));
    fv.bringSubviewToFront_(st.containerView);

    if (st.cardView) {
      st.cardView.setBounds_([0.0, 0.0, m.panelW, m.panelH]);
      st.cardView.setCenter_([m.panelW * 0.5 + CLIP_PAD_X, m.panelH * 0.5]);
      st.cardView.setTransform_(st.isOpen ? IDENTITY : computeFoldTransform(m.panelH, UNFOLD_START_SY));
    }

    if (st.glassContainer) {
      st.glassContainer.setFrame_([0.0, 0.0, m.panelW, m.panelH]);
      st.glassContainer.setAlpha_(1.0);
    }

    // Keep backdropView & arrowGlassView permanently at final full geometry & alpha=1.0
    st.backdropView.setFrame_([0.0, bodyTop, m.panelW, bodyH]);
    st.backdropView.setAlpha_(1.0);
    updateArrowLayout(st, m.panelW, m.panelH, bodyTop, bodyH, flipped);

    const contentAlpha = st.isOpen ? (1.0 - st.magnificationFraction) : 0.0;

    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 12.0, m.panelW - 40.0, 24.0]);
      st.titleLabel.setAlpha_(m.editing ? 0.0 : contentAlpha);
    }
    if (st.titleField) {
      st.titleField.setHidden_(!m.editing);
      st.titleField.setAlpha_(m.editing ? contentAlpha : 0.0);
      st.titleField.setUserInteractionEnabled_(m.editing);
      st.titleField.setEnabled_(m.editing);
      if (m.editing) {
        if (responds(st.titleField, "setAllowsEditing:")) {
          tryCall(() => st.titleField.setAllowsEditing_(true));
        }
        if (responds(st.titleField, "setShowsEditUI:animated:")) {
          tryCall(() => st.titleField.setShowsEditUI_animated_(true, false));
        }
        if (st.cardView) st.cardView.bringSubviewToFront_(st.titleField);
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
      scrollView.setAlpha_(contentAlpha);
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
          lv.setTransform_([1, 0, 0, 1, 0, 0]);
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
        pc.setAlpha_(contentAlpha);
      }
    }
  }

  // Full-width vertical drawer unfold: clip height 0 -> panelH + cardView scaleY 0.002 -> 1.0 (zero alpha change on glass!)
  function applyExpandedVisuals(st) {
    if (st.containerView) st.containerView.setFrame_(containerRectFor(st.openFrame, false, st.expandUpward));
    if (st.cardView) st.cardView.setTransform_(IDENTITY);
    if (st.titleLabel) st.titleLabel.setAlpha_(st.editing ? 0.0 : 1.0);
    if (st.titleField) st.titleField.setAlpha_(st.editing ? 1.0 : 0.0);
    if (st.scrollView) st.scrollView.setAlpha_(1.0);
    if (st.pageControl && st.showDots) st.pageControl.setAlpha_(1.0);
    if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
  }

  // Full-width vertical drawer fold: clip height panelH -> 0.0 + cardView scaleY 1.0 -> 0.001 (zero alpha change -> zero diamond, zero 1px line!)
  function applyCollapsedVisuals(st) {
    const panelH = st.openFrame[3];
    if (st.containerView) st.containerView.setFrame_(containerRectFor(st.wantedFrame, true, st.expandUpward));
    if (st.cardView) st.cardView.setTransform_(computeFoldTransform(panelH, FOLD_END_SY));
    if (st.wallBlurView) st.wallBlurView.setAlpha_(0.0);
  }

  function fadeOutInnerContent(st, duration) {
    animateDelayed(0.0, duration, 1, () => {
      if (st.titleLabel) st.titleLabel.setAlpha_(0.0);
      if (st.titleField) st.titleField.setAlpha_(0.0);
      if (st.scrollView) st.scrollView.setAlpha_(0.0);
      if (st.pageControl) st.pageControl.setAlpha_(0.0);
    });
  }

  // ---------------- fast Home Screen view shifting ----------------

  function translateTransform(t, dy) {
    return [t[0], t[1], t[2], t[3], t[4], t[5] + dy];
  }

  function captureAndApplyHomeShift(st) {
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
        st.savedViews.push({ view: sub, transform: savedT, moved: moved, dimmed: dimmed });

        if (moved) sub.setTransform_(translateTransform(savedT, dy));
        if (dimmed) sub.setAlpha_(dimAlpha);
      }
    }

    if (!st.isInDock && cachedDockView) {
      const dockDy = st.expandUpward ? shift : (H + shift);
      const dockMoved = Math.abs(dockDy) > 0.5;
      if (dockMoved || dimIcons) {
        const savedT = dockMoved ? cachedDockView.transform() : null;
        st.savedViews.push({ view: cachedDockView, transform: savedT, moved: dockMoved, dimmed: dimIcons });
        if (dockMoved) cachedDockView.setTransform_(translateTransform(savedT, dockDy));
        if (dimIcons) cachedDockView.setAlpha_(0.65);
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
          st.savedViews.push({ view: sub, transform: null, moved: false, dimmed: true });
          sub.setAlpha_(dimAlpha);
        }
      }
    }

    if (cachedAccessoryView) {
      st.savedViews.push({ view: cachedAccessoryView, transform: null, moved: false, dimmed: true });
      cachedAccessoryView.setAlpha_(0.0);
    }

    keepFolderIconVisible(st.folderIconView);
  }

  function restoreHomeShift(st) {
    if (!st) return;
    for (let i = 0; i < st.savedViews.length; i++) {
      const sv = st.savedViews[i];
      tryCall(() => {
        if (sv.moved && sv.transform) sv.view.setTransform_(sv.transform);
        if (sv.dimmed) sv.view.setAlpha_(1.0);
      });
    }
    if (st.folderIconView) {
      tryCall(() => {
        st.folderIconView.setHidden_(false);
        st.folderIconView.setAlpha_(1.0);
        if (responds(st.folderIconView, "setIconImageAlpha:")) st.folderIconView.setIconImageAlpha_(1.0);
        if (responds(st.folderIconView, "setAllIconElementsButLabelHidden:")) st.folderIconView.setAllIconElementsButLabelHidden_(false);
        setIconLabelAlpha(st.folderIconView, 1.0);
      });
    }
  }

  function cleanupFolderState(fv, st) {
    if (!st) return;
    restoreBackdrops(st);
    if (fallbackGlobalActive) applyFallbackGlobalGrid(false);
    tryCall(() => {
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
      restoreHomeShift(activeState);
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

    if (getBlurWallpaper() && !st.wallBlurView && st.containerView) {
      const blur = C.UIVisualEffectView.alloc().initWithEffect_(C.UIBlurEffect.effectWithStyle_(6));
      blur.setFrame_(fv.bounds());
      blur.setAutoresizingMask_(18);
      blur.setAlpha_(0.0);
      blur.setUserInteractionEnabled_(false);
      fv.insertSubview_belowSubview_(blur, st.containerView);
      st.wallBlurView = blur;
    }

    // Prepare collapsed initial frame without re-entrant layoutSubviews
    suppressLayout = true;
    try {
      st.isOpen = false;
      layoutClassicFolder(fv, st);
      if (st.containerView) st.containerView.setHidden_(false);

      st.isOpen = true;
      const duration = animated ? 0.22 * getSpeed() : 0.0;
      animate(duration, 2, () => {
        captureAndApplyHomeShift(st);
        applyExpandedVisuals(st);
      }, () => {
        if (st.isOpen) keepFolderIconVisible(st.folderIconView);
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
    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;

    tryCall(() => fv.endEditing_(true));
    const duration = animated ? 0.16 * getSpeed() : 0.0;

    suppressLayout = true;
    try {
      animate(duration, 1, () => {
        applyCollapsedVisuals(st);
        restoreHomeShift(st);
      }, () => {
        if (st.containerView) tryCall(() => st.containerView.setHidden_(true));
        cleanupFolderState(fv, st);
        if (onFinished) onFinished();
      });
      // Fade ONLY inner non-glass content (title/icons); NEVER touch alpha on cardView/containerView/glass!
      fadeOutInnerContent(st, duration * 0.45);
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

    st.isOpen = false;
    st.isClosing = true;
    st.isEditingTitle = false;
    if (activeState === st) activeState = null;
    tryCall(() => fv.endEditing_(true));
    if (animated) {
      const dur = 0.16 * getSpeed();
      animate(dur, 1, () => {
        applyCollapsedVisuals(st);
        restoreHomeShift(st);
      });
      fadeOutInnerContent(st, dur * 0.45);
    } else {
      restoreHomeShift(st);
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
      // If user is currently typing a folder name, tapping outside commits & dismisses the keyboard first
      const tfFocused = activeState.isEditingTitle ||
        (activeState.titleField && tryCall(() => !!activeState.titleField.isFirstResponder(), false));
      if (tfFocused) {
        tryCall(() => activeState.fv.endEditing_(true));
        return;
      }
      if (responds(activeState.fv, "isEditing") && activeState.fv.isEditing()) {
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
    if (st.containerView && st.openFrame[1] > 220.0) {
      const raised = [st.openFrame[0], 196.0, st.openFrame[2], st.openFrame[3]];
      animate(0.24, 2, () => { st.containerView.setFrame_(containerRectFor(raised, false, st.expandUpward)); });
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
    if (st.containerView && st.isOpen) {
      animate(0.22, 2, () => { st.containerView.setFrame_(containerRectFor(st.openFrame, false, st.expandUpward)); });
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
    if (st && st.containerView) {
      const f = st.containerView.frame();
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

  log("ClassicFolders 3 Modern mode v1.0.11 ready (cols=" + getColumns() + ", material=" + getMaterial() + ", arrow=" + getShowArrow() + ")");
})();
