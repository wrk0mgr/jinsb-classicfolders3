// ClassicFolders 3 (Modern Mode) — jinsb JavaScript Plugin for iOS 27+ (v1.0.2)
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), tuned for iOS 27 Liquid Glass & low-latency jinsb IPC:
//   - Native continuous squircle UIVisualEffectView (no broken layer.mask square box on UIGlassEffect).
//   - Natural expanding unfold/collapse animation (keeps all 4 corners smoothly rounded at every frame).
//   - Lean 16 block-free hooks + cached SpringBoard references (eliminates open/close stutter).
//   - Full 4-row SBIconListView height clipped by scrollView (100% native icon size & spacing).

(function () {
  "use strict";

  const ARROW_H = 10.0;
  const ARROW_W = 24.0;
  const CORNER_R = 24.0;
  const TITLE_H = 38.0;
  const BOTTOM_PAD = 12.0;
  const DOTS_H = 20.0;
  const GRID_ROWS = 4;
  const ROW_H = 94.0;
  const TOP_INSET = 6.0;
  const BOTTOM_INSET = 10.0;
  const SIDE_INSET = 18.0;
  const FULL_LIST_H = TOP_INSET + GRID_ROWS * ROW_H + BOTTOM_INSET; // 392pt

  const CF3_TAG_BASE = 848640; // 0xCF300
  let nextTag = CF3_TAG_BASE;

  const states = new Map();
  let activeState = null;
  let pendingOpen = null;
  let suppressLayout = false;
  let tweakOn = true;

  // Cached SpringBoard classes & long-lived views (avoids repeated IPC on every folder tap)
  const C = {
    UIView: cls("UIView"),
    UIColor: cls("UIColor"),
    UIFont: cls("UIFont"),
    UILabel: cls("UILabel"),
    UIBlurEffect: cls("UIBlurEffect"),
    UIGlassEffect: cls("UIGlassEffect"),
    UIVisualEffectView: cls("UIVisualEffectView"),
    CAShapeLayer: cls("CAShapeLayer"),
    UIBezierPath: cls("UIBezierPath"),
    UITapGestureRecognizer: cls("UITapGestureRecognizer"),
    SBIconController: cls("SBIconController"),
    SBFloatyFolderController: cls("SBFloatyFolderController"),
    SBFloatyFolderView: cls("SBFloatyFolderView"),
    SBFolderController: cls("SBFolderController"),
    SBFolderControllerBackgroundView: cls("SBFolderControllerBackgroundView")
  };

  let cachedIM = null;
  let cachedRFC = null;
  let cachedRFV = null;
  let cachedDockView = null;
  let cachedAccessoryView = null;
  let cachedHomeBackdrops = [];

  // Saved stock SBIconLocationFolder grid configuration
  let configuredGridCfg = null;
  let stockGrid = null;
  let appliedCols = 0;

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
      if (onDone) after(duration + 0.02, onDone);
    } else {
      fn();
      if (onDone) onDone();
    }
  }

  // ---------------- preferences ----------------

  function getMaterial() {
    const v = pref("material");
    return (typeof v === "string" && v.length) ? v : "自动";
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

  function warmCaches() {
    tryCall(() => {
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

  // ---------------- folder grid configuration ----------------

  function applyFolderGridLayout(enable) {
    tryCall(() => {
      const rfv = getRootFolderView();
      if (!rfv || !responds(rfv, "listLayoutProvider")) return;
      const provider = rfv.listLayoutProvider();
      if (!provider) return;
      const layout = provider.layoutForIconLocation_("SBIconLocationFolder");
      if (!layout || !responds(layout, "layoutConfiguration")) return;
      const cfg = layout.layoutConfiguration();
      if (!cfg) return;

      if (!stockGrid || !sameObj(configuredGridCfg, cfg)) {
        const sCols = cfg.numberOfPortraitColumns() || 3;
        const sRows = cfg.numberOfPortraitRows() || 3;
        const sLCols = cfg.numberOfLandscapeColumns() || sCols;
        const sLRows = cfg.numberOfLandscapeRows() || sRows;
        stockGrid = {
          pCols: sCols,
          pRows: sRows,
          lCols: sLCols,
          lRows: sLRows,
          pInsets: cfg.portraitLayoutInsets(),
          lInsets: cfg.landscapeLayoutInsets()
        };
        configuredGridCfg = cfg;
        whenGone(cfg, "setNumberOfPortraitColumns:", sCols);
        whenGone(cfg, "setNumberOfPortraitRows:", sRows);
        whenGone(cfg, "setNumberOfLandscapeColumns:", sLCols);
        whenGone(cfg, "setNumberOfLandscapeRows:", sLRows);
      }

      if (!enable) {
        cfg.setNumberOfPortraitColumns_(stockGrid.pCols);
        cfg.setNumberOfPortraitRows_(stockGrid.pRows);
        cfg.setNumberOfLandscapeColumns_(stockGrid.lCols);
        cfg.setNumberOfLandscapeRows_(stockGrid.lRows);
        if (stockGrid.pInsets) cfg.setPortraitLayoutInsets_(stockGrid.pInsets);
        if (stockGrid.lInsets) cfg.setLandscapeLayoutInsets_(stockGrid.lInsets);
        appliedCols = 0;
        return;
      }

      const wantCols = getColumns();
      if (appliedCols === wantCols) return;

      cfg.setNumberOfPortraitColumns_(wantCols);
      cfg.setNumberOfPortraitRows_(GRID_ROWS);
      cfg.setNumberOfLandscapeColumns_(Math.max(wantCols, 4));
      cfg.setNumberOfLandscapeRows_(Math.max(stockGrid.pRows, 3));
      cfg.setPortraitLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      cfg.setLandscapeLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      appliedCols = wantCols;
      log("folder grid updated:", wantCols, "cols x", GRID_ROWS, "rows");
    });
  }

  // ---------------- Modern Mode native squircle visuals ----------------

  function makeVisualEffect(material) {
    if (material === "液态玻璃" && C.UIGlassEffect) {
      const eff = tryCall(() => C.UIGlassEffect.alloc().init(), null);
      if (eff) return eff;
    }
    // UIBlurEffectStyle: 7=SystemThinMaterial, 8=SystemMaterial, 13=SystemMaterialLight, 18=SystemMaterialDark
    let blurStyle = 8;
    if (material === "轻薄") blurStyle = 7;
    else if (material === "浅色") blurStyle = 13;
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

  function makeNotchFillColor(material) {
    if (material === "浅色") return C.UIColor.colorWithWhite_alpha_(0.96, 0.72);
    if (material === "深色") return C.UIColor.colorWithWhite_alpha_(0.12, 0.65);
    if (material === "液态玻璃") return C.UIColor.colorWithWhite_alpha_(1.0, 0.30);
    return C.UIColor.colorWithWhite_alpha_(0.95, 0.42);
  }

  function makeBorderColor(material) {
    if (material === "浅色") return C.UIColor.colorWithWhite_alpha_(0.0, 0.12);
    return C.UIColor.colorWithWhite_alpha_(1.0, 0.24);
  }

  // Clean vector rounded-tip pointer triangle (no square bounding box!)
  function buildNotchPath(arrowCenterX, panelW, panelH, flipped) {
    const halfW = ARROW_W * 0.5;
    const minAX = CORNER_R + halfW + 2.0;
    const maxAX = panelW - CORNER_R - halfW - 2.0;
    const ax = maxAX > minAX ? Math.max(minAX, Math.min(maxAX, arrowCenterX)) : panelW * 0.5;

    const p = C.UIBezierPath.bezierPath();
    if (!flipped) {
      // Sits cleanly atop backdropView (y = 1..ARROW_H+1) pointing UP
      const base = ARROW_H + 1.0;
      p.moveToPoint_([ax - halfW, base]);
      p.addLineToPoint_([ax - 2.2, 2.2]);
      p.addQuadCurveToPoint_controlPoint_([ax + 2.2, 2.2], [ax, 0.5]);
      p.addLineToPoint_([ax + halfW, base]);
      p.closePath();
    } else {
      // Sits cleanly beneath backdropView pointing DOWN
      const base = panelH - ARROW_H - 1.0;
      p.moveToPoint_([ax - halfW, base]);
      p.addLineToPoint_([ax - 2.2, panelH - 2.2]);
      p.addQuadCurveToPoint_controlPoint_([ax + 2.2, panelH - 2.2], [ax, panelH - 0.5]);
      p.addLineToPoint_([ax + halfW, base]);
      p.closePath();
    }
    return p;
  }

  function updateNotchPath(st, panelW, panelH, arrowCenterX, flipped) {
    if (!st.arrowLayer || panelW < 60.0 || panelH < 40.0) return;
    if (Math.abs(st.lastPanelW - panelW) < 0.5 &&
        Math.abs(st.lastPanelH - panelH) < 0.5 &&
        Math.abs(st.lastArrowX - arrowCenterX) < 0.5 &&
        st.lastFlipped === flipped) {
      return;
    }
    const p = buildNotchPath(arrowCenterX, panelW, panelH, flipped);
    st.arrowLayer.setFrame_([0, 0, panelW, panelH]);
    st.arrowLayer.setPath_(p.CGPath());
    st.lastPanelW = panelW;
    st.lastPanelH = panelH;
    st.lastArrowX = arrowCenterX;
    st.lastFlipped = flipped;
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
      viewsSetup: false,
      magnificationFraction: 0.0,
      originIconRect: [device.width * 0.5 - 30, 200, 60, 60],
      wantedFrame: [0, 0, 0, 0],
      openFrame: [0, 0, 0, 0],
      yShift: 0.0,
      lastPanelW: 0,
      lastPanelH: 0,
      lastArrowX: -999,
      lastFlipped: false,
      laidOutOnce: false,
      outerFC: null,
      folderController: null,
      folderIconView: null,
      rootFolderView: null,
      dismissView: null,
      tapRecognizer: null,
      containerView: null,
      backdropView: null,
      arrowLayer: null,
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
    if (clip) { clip.setHidden_(true); clip.setAlpha_(0.0); }

    const scaling = responds(fv, "scalingView") ? tryCall(() => fv.scalingView(), null) : null;
    if (scaling && !sameObj(scaling, fv)) {
      scaling.setHidden_(true);
      scaling.setAlpha_(0.0);
    }

    // Inner & outer SBFolderContainerView.backgroundView (at most 2 hops)
    let cur = tryCall(() => fv.superview(), null);
    for (let i = 0; i < 2 && cur; i++) {
      if (responds(cur, "backgroundView")) {
        const bg = tryCall(() => cur.backgroundView(), null);
        if (bg) suppressBackdropView(bg, st);
      }
      cur = tryCall(() => cur.superview(), null);
    }

    // Cached SBHomeScreenBackdropView (captured once at startup)
    for (let i = 0; i < cachedHomeBackdrops.length; i++) {
      suppressBackdropView(cachedHomeBackdrops[i], st);
    }
  }

  function setupFolderViews(fv, st) {
    if (st.viewsSetup) return;
    st.viewsSetup = true;

    const bounds = fv.bounds();
    const bw = (bounds && bounds[2] > 1) ? bounds[2] : device.width;
    const bh = (bounds && bounds[3] > 1) ? bounds[3] : device.height;
    const material = getMaterial();

    // Full-screen invisible hit-catcher below containerView (blocks touch leak to Home Screen)
    const dismissView = C.UIView.alloc().initWithFrame_([0, 0, bw, bh]);
    dismissView.setAutoresizingMask_(18);
    dismissView.setBackgroundColor_(C.UIColor.colorWithWhite_alpha_(0.0, 0.004));
    dismissView.setUserInteractionEnabled_(true);
    st.dismissView = dismissView;
    fv.addSubview_(dismissView);

    // Unclipped outer container holds backdropView (rounded squircle) + arrowLayer + content
    const containerView = C.UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    containerView.setClipsToBounds_(false);
    containerView.setBackgroundColor_(C.UIColor.clearColor());
    st.containerView = containerView;

    // Native continuous-squircle UIVisualEffectView (NO layer.mask — renders authentic iOS 27 Liquid Glass!)
    const backdropView = C.UIVisualEffectView.alloc().initWithEffect_(makeVisualEffect(material));
    backdropView.setClipsToBounds_(true);
    const bLayer = backdropView.layer();
    bLayer.setCornerRadius_(CORNER_R);
    if (responds(bLayer, "setCornerCurve:")) bLayer.setCornerCurve_("continuous");
    if (responds(backdropView, "_setContinuousCornerRadius:")) backdropView._setContinuousCornerRadius_(CORNER_R);
    st.backdropView = backdropView;
    containerView.addSubview_(backdropView);

    // Clean vector pointer notch tucked against backdropView edge
    const arrowLayer = C.CAShapeLayer.layer();
    arrowLayer.setFillColor_(makeNotchFillColor(material).CGColor());
    containerView.layer().addSublayer_(arrowLayer);
    st.arrowLayer = arrowLayer;

    // Dedicated left-aligned UILabel for folder title
    const titleFont = C.UIFont.systemFontOfSize_weight_(20.0, 0.3);
    const titleLabel = C.UILabel.alloc().initWithFrame_([0, 0, 0, 0]);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    titleLabel.setText_(folderName);
    titleLabel.setFont_(titleFont);
    titleLabel.setTextAlignment_(0);
    containerView.addSubview_(titleLabel);
    st.titleLabel = titleLabel;

    // Native SBFolderTitleTextField kept hidden until wiggle-mode rename
    const titleField = responds(fv, "_titleTextField")
      ? tryCall(() => fv._titleTextField(), null)
      : tryCall(() => fv.valueForKey_("_titleTextField"), null);
    if (titleField) {
      titleField.setHidden_(true);
      titleField.setAlpha_(0.0);
      titleField.setFont_(titleFont);
      titleField.setTextAlignment_(0);
      containerView.addSubview_(titleField);
      st.titleField = titleField;
    }

    applyLiveStyleToState(st);

    const scrollView = responds(fv, "scrollView") ? fv.scrollView() : null;
    if (scrollView) {
      scrollView.setClipsToBounds_(true);
      scrollView.setShowsHorizontalScrollIndicator_(false);
      scrollView.setTransform_([1, 0, 0, 1, 0, 0]);
      containerView.addSubview_(scrollView);
      st.scrollView = scrollView;
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      containerView.addSubview_(pageControl);
      st.pageControl = pageControl;
    }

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

    if (st.backdropView) {
      st.backdropView.setEffect_(makeVisualEffect(material));
      const bLayer = st.backdropView.layer();
      if (material === "液态玻璃") {
        // Liquid Glass renders its own specular rim natively
        bLayer.setBorderWidth_(0.0);
      } else {
        bLayer.setBorderWidth_(0.5);
        bLayer.setBorderColor_(makeBorderColor(material).CGColor());
      }
    }
    if (st.arrowLayer) {
      st.arrowLayer.setFillColor_(makeNotchFillColor(material).CGColor());
    }
    if (st.titleLabel) {
      st.titleLabel.setTextColor_(titleColor);
      st.titleLabel.setShadowColor_(lightText ? C.UIColor.colorWithWhite_alpha_(0.0, 0.25) : C.UIColor.clearColor());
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
    if (editing) {
      maxRows = GRID_ROWS;
    } else {
      for (let i = 0; i < lists.length; i++) {
        const lv = lists[i];
        let cnt = 0;
        const model = responds(lv, "model") ? lv.model() : null;
        if (model && responds(model, "numberOfIcons")) cnt = model.numberOfIcons();
        else if (responds(lv, "visibleIcons")) cnt = toArr(lv.visibleIcons()).length;
        let r = cnt > 0 ? Math.ceil(cnt / cols) : 1;
        if (r > GRID_ROWS) r = GRID_ROWS;
        if (r > maxRows) maxRows = r;
      }
    }

    const showDots = lists.length > 1;
    const hMargin = bw > 500.0 ? 40.0 : 12.0;
    const panelW = bw - hMargin * 2.0;
    const dotsH = showDots ? DOTS_H : 0.0;
    const scrollVisibleH = TOP_INSET + maxRows * ROW_H + (maxRows === GRID_ROWS ? BOTTOM_INSET : 4.0);
    let panelH = ARROW_H + TITLE_H + scrollVisibleH + dotsH + BOTTOM_PAD;

    const safe = tryCall(() => fv.safeAreaInsets(), [59, 0, 34, 0]) || [59, 0, 34, 0];
    const maxAllowedH = bh - safe[0] - safe[2] - 120.0;
    if (maxAllowedH > 180.0 && panelH > maxAllowedH) panelH = maxAllowedH;

    let yPos = 0.0;
    let yShift = 0.0;
    const origR = st.originIconRect;
    if (st.isInDock) {
      const dockTop = cachedDockView ? cachedDockView.frame()[1] : (bh - safe[2] - 96.0);
      yPos = dockTop - panelH - 4.0;
      if (yPos < safe[0] + 8.0) yPos = safe[0] + 8.0;
    } else {
      yPos = origR[1] + origR[3] + 6.0;
      if (yPos < safe[0] + 60.0) yPos = safe[0] + 60.0;
      const bottomLimit = bh - safe[2] - 16.0;
      if (yPos + panelH > bottomLimit) {
        yShift = bottomLimit - (yPos + panelH);
      }
    }

    return { bw, bh, hMargin, panelW, panelH, yPos, yShift, lists, showDots, dotsH, editing };
  }

  function layoutClassicFolder(fv, st) {
    if (!st || !st.containerView || !st.backdropView) return;

    const m = computeMetrics(fv, st);
    st.wantedFrame = [m.hMargin, m.yPos, m.panelW, m.panelH];
    st.yShift = m.yShift;
    st.openFrame = [m.hMargin, m.yPos + m.yShift, m.panelW, m.panelH];
    st.scrollH = Math.max(60.0, m.panelH - ARROW_H - TITLE_H - m.dotsH - BOTTOM_PAD);
    st.showDots = m.showDots;
    st.editing = m.editing;

    const bodyTop = st.isInDock ? 0.0 : ARROW_H;
    const bodyH = m.panelH - ARROW_H;

    st.containerView.setFrame_(st.isOpen ? st.openFrame : st.wantedFrame);
    fv.bringSubviewToFront_(st.containerView);

    const arrowX = (st.originIconRect[0] + st.originIconRect[2] * 0.5) - st.openFrame[0];
    updateNotchPath(st, m.panelW, m.panelH, arrowX, st.isInDock);

    if (st.isOpen) {
      st.backdropView.setFrame_([0.0, bodyTop, m.panelW, bodyH]);
      st.backdropView.setAlpha_(1.0);
      if (st.arrowLayer) st.arrowLayer.setOpacity_(1.0);
    } else {
      // Collapsed pill state anchored at the icon edge — all 4 corners stay smoothly rounded during unfold!
      const collapsedH = 14.0;
      const collapsedY = st.isInDock ? (bodyH - collapsedH) : bodyTop;
      st.backdropView.setFrame_([0.0, collapsedY, m.panelW, collapsedH]);
      st.backdropView.setAlpha_(0.0);
      if (st.arrowLayer) st.arrowLayer.setOpacity_(0.0);
    }

    const contentAlpha = st.isOpen ? (1.0 - st.magnificationFraction) : 0.0;
    const contentShiftY = st.isOpen ? 0.0 : (st.isInDock ? 10.0 : -10.0);

    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 10.0 + contentShiftY, m.panelW - 40.0, 26.0]);
      st.titleLabel.setAlpha_(m.editing ? 0.0 : contentAlpha);
    }
    if (st.titleField) {
      st.titleField.setHidden_(!m.editing);
      st.titleField.setAlpha_(m.editing ? contentAlpha : 0.0);
      st.titleField.setFrame_([12.0, bodyTop + 4.0, m.panelW - 24.0, 36.0]);
    }

    const scrollView = st.scrollView;
    if (scrollView) {
      const scrollTop = bodyTop + TITLE_H;
      const scrollH = st.scrollH;
      scrollView.setFrame_([0.0, scrollTop + contentShiftY, m.panelW, scrollH]);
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
        const pcY = m.panelH - (st.isInDock ? ARROW_H : 0.0) - BOTTOM_PAD - DOTS_H + 2.0;
        pc.setFrame_([0.0, pcY, m.panelW, DOTS_H]);
        pc.setAlpha_(contentAlpha);
      }
    }
  }

  // Fast open-only animation target (zero redundant layout queries!)
  function applyExpandedVisuals(st) {
    const panelW = st.openFrame[2];
    const panelH = st.openFrame[3];
    const bodyTop = st.isInDock ? 0.0 : ARROW_H;
    const bodyH = panelH - ARROW_H;
    if (Math.abs(st.yShift) > 0.5 && st.containerView) st.containerView.setFrame_(st.openFrame);
    if (st.backdropView) {
      st.backdropView.setFrame_([0.0, bodyTop, panelW, bodyH]);
      st.backdropView.setAlpha_(1.0);
    }
    if (st.arrowLayer) st.arrowLayer.setOpacity_(1.0);
    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 10.0, panelW - 40.0, 26.0]);
      st.titleLabel.setAlpha_(st.editing ? 0.0 : 1.0);
    }
    if (st.scrollView) {
      st.scrollView.setFrame_([0.0, bodyTop + TITLE_H, panelW, st.scrollH]);
      st.scrollView.setAlpha_(1.0);
    }
    if (st.pageControl && st.showDots) st.pageControl.setAlpha_(1.0);
    if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
  }

  // Fast close-only animation update (zero layout queries!)
  function applyCollapsedVisuals(st) {
    const panelW = st.openFrame[2];
    const panelH = st.openFrame[3];
    const bodyTop = st.isInDock ? 0.0 : ARROW_H;
    const bodyH = panelH - ARROW_H;
    const collapsedH = 14.0;
    const collapsedY = st.isInDock ? (bodyH - collapsedH) : bodyTop;
    const shiftY = st.isInDock ? 10.0 : -10.0;

    if (Math.abs(st.yShift) > 0.5 && st.containerView) st.containerView.setFrame_(st.wantedFrame);
    if (st.backdropView) {
      st.backdropView.setFrame_([0.0, collapsedY, panelW, collapsedH]);
      st.backdropView.setAlpha_(0.0);
    }
    if (st.arrowLayer) st.arrowLayer.setOpacity_(0.0);
    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 10.0 + shiftY, panelW - 40.0, 26.0]);
      st.titleLabel.setAlpha_(0.0);
    }
    if (st.titleField) st.titleField.setAlpha_(0.0);
    if (st.scrollView) {
      st.scrollView.setFrame_([0.0, bodyTop + TITLE_H + shiftY, panelW, st.scrollH]);
      st.scrollView.setAlpha_(0.0);
    }
    if (st.pageControl) st.pageControl.setAlpha_(0.0);
    if (st.wallBlurView) st.wallBlurView.setAlpha_(0.0);
  }

  // ---------------- fast Home Screen view shifting ----------------

  function translateTransform(t, dy) {
    return [t[0], t[1], t[2], t[3], t[4], t[5] + dy];
  }

  function captureAndApplyHomeShift(st) {
    st.savedViews = [];
    const rfv = st.rootFolderView;
    if (!rfv) return;

    const H = st.wantedFrame[3];
    const shift = st.yShift;
    const dimIcons = getDimIcons();
    const dimAlpha = dimIcons ? 0.45 : 1.0;
    const origR = st.originIconRect;
    const origCX = origR[0] + origR[2] * 0.5;
    const origCY = origR[1] + origR[3] * 0.5;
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
      const savedT = cachedDockView.transform();
      st.savedViews.push({ view: cachedDockView, transform: savedT, moved: true, dimmed: dimIcons });
      cachedDockView.setTransform_(translateTransform(savedT, H + shift));
      if (dimIcons) cachedDockView.setAlpha_(0.65);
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
    });
    states.delete(st.tag);
    if (activeState === st) activeState = null;
  }

  // ---------------- open & close orchestration ----------------

  function preparePendingOpen(outerFC, innerFC) {
    if (!tweakOn || !isClassicTargetController(innerFC)) return false;
    if (pendingOpen && sameObj(pendingOpen.innerFC, innerFC)) return true;

    const rfv = getRootFolderView();
    let iconView = responds(innerFC, "folderIconView") ? tryCall(() => innerFC.folderIconView(), null) : null;
    if (!iconView && outerFC && responds(outerFC, "firstIconViewForIcon:")) {
      const folder = responds(innerFC, "folder") ? tryCall(() => innerFC.folder(), null) : null;
      const icon = folder && responds(folder, "icon") ? tryCall(() => folder.icon(), null) : null;
      if (icon) iconView = tryCall(() => outerFC.firstIconViewForIcon_(icon), null);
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
      iconView: iconView,
      originRect: originRect,
      locStr: locStr
    };

    if (responds(innerFC, "setBackgroundEffect:")) tryCall(() => innerFC.setBackgroundEffect_(0));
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

    applyFolderGridLayout(true);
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
    if (activeState === st) activeState = null;

    tryCall(() => fv.endEditing_(true));
    const duration = animated ? 0.18 * getSpeed() : 0.0;

    suppressLayout = true;
    try {
      animate(duration, 0, () => {
        applyCollapsedVisuals(st);
        restoreHomeShift(st);
      }, () => {
        cleanupFolderState(fv, st);
        if (onFinished) onFinished();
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

    st.isOpen = false;
    st.isClosing = true;
    if (activeState === st) activeState = null;
    tryCall(() => fv.endEditing_(true));
    if (animated) {
      animate(0.18 * getSpeed(), 0, () => {
        applyCollapsedVisuals(st);
        restoreHomeShift(st);
      });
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

  // ---------------- install lean block-free hooks (16 total) ----------------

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
    if (tweakOn && isClassicTargetController(innerFC)) {
      preparePendingOpen(self, innerFC);
    }
    orig();
  });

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
    if (!editing && st.titleLabel) {
      st.titleLabel.setText_(tryCall(() => self.folder().displayName(), "") || "");
    }
    const dur = animated ? 0.22 : 0.0;
    suppressLayout = true;
    try {
      animate(dur, 2, () => { layoutClassicFolder(self, st); });
    } finally {
      suppressLayout = false;
    }
  });

  hook("SBFloatyFolderView", "locationCountsAsInsideFolder:", (self, orig, pt) => {
    const st = stateFor(self);
    if (st && st.containerView) {
      const f = st.openFrame;
      const pad = 8.0;
      return pt[0] >= f[0] - pad && pt[0] <= f[0] + f[2] + pad &&
             pt[1] >= f[1] - pad && pt[1] <= f[1] + f[3] + pad;
    }
    return orig();
  });

  // ---------------- lifecycle & live prefs ----------------

  onPrefs(() => {
    if (!tweakOn) return;
    applyFolderGridLayout(true);
    if (activeState && activeState.isOpen) {
      applyLiveStyleToState(activeState);
      layoutClassicFolder(activeState.fv, activeState);
    }
  });

  onSwitch((on) => {
    tweakOn = !!on;
    setNoFade(tweakOn);
    if (!tweakOn) {
      closeActiveFolder(false);
      applyFolderGridLayout(false);
    } else {
      applyFolderGridLayout(true);
    }
  });

  after(0.8, () => {
    warmCaches();
    if (tweakOn) applyFolderGridLayout(true);
  });

  log("ClassicFolders 3 Modern mode v1.0.2 ready (cols=" + getColumns() + ", material=" + getMaterial() + ")");
})();
