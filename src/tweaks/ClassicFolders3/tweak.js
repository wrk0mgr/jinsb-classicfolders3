// ClassicFolders 3 (Modern Mode) — jinsb JavaScript Plugin for iOS 27+
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), adapted for jinsb's Script.m runtime:
//   - Modern mode only, rendered procedurally with UIVisualEffectView + CAShapeLayer (zero PNGs).
//   - Hooks SBFloatyFolderView directly (no %subclass needed); App Library pods stay untouched.
//   - Uses native SBFolderTitleTextField for folder title & wiggle-mode renaming, and native
//     locationCountsAsInsideFolder: for tap-outside dismissal.
//   - Shifts Home Screen & Dock icons with composed CGAffineTransforms (compatible with AtriaLite)
//     via block-free UIView animations, and restores all state cleanly on close or switch-off.

(function () {
  "use strict";

  const ARROW_H = 12.0;
  const ARROW_W = 34.0;
  const CORNER_R = 18.0;
  const TITLE_H = 36.0;
  const BOTTOM_PAD = 12.0;
  const DOTS_H = 20.0;

  const CF3_TAG_BASE = 848640; // 0xCF300
  let nextTag = CF3_TAG_BASE;

  // Per-open-folder state keyed by unique UIView tag assigned to SBFloatyFolderView
  const states = new Map();
  let activeState = null;
  let pendingOpen = null;
  let bypassPop = false;
  let tweakOn = true;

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

  function classNameOf(obj) {
    return obj ? tryCall(() => String(obj.class()), "") : "";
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

  function animate(duration, fn, onDone) {
    const UIView = cls("UIView");
    const canAnimate = duration > 0.001 && UIView && responds(UIView, "beginAnimations:context:");
    if (canAnimate) {
      UIView.beginAnimations_context_(null, 0);
      UIView.setAnimationDuration_(duration);
      UIView.setAnimationCurve_(0); // UIViewAnimationCurveEaseInOut
      if (responds(UIView, "setAnimationBeginsFromCurrentState:")) {
        UIView.setAnimationBeginsFromCurrentState_(true);
      }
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

  // ---------------- SpringBoardHome accessors (iOS 27 verified) ----------------

  function getIconManager() {
    const icCls = cls("SBIconController");
    const ic = icCls ? tryCall(() => icCls.sharedInstance(), null) : null;
    if (ic && responds(ic, "iconManager")) return ic.iconManager();
    return null;
  }

  function getRootFolderController() {
    const im = getIconManager();
    if (im && responds(im, "rootFolderController")) return im.rootFolderController();
    return null;
  }

  function getRootFolderView() {
    const rfc = getRootFolderController();
    if (!rfc) return null;
    if (responds(rfc, "rootFolderView")) {
      const v = rfc.rootFolderView();
      if (v) return v;
    }
    if (responds(rfc, "folderView")) return rfc.folderView();
    if (responds(rfc, "contentView")) return rfc.contentView();
    return null;
  }

  function setIconLabelAlpha(iconView, alpha) {
    if (!iconView) return;
    if (responds(iconView, "setIconLabelAlpha:")) {
      iconView.setIconLabelAlpha_(alpha);
    } else if (responds(iconView, "_applyIconLabelAlpha:")) {
      iconView._applyIconLabelAlpha_(alpha);
    }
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
      if (!provider || !responds(provider, "layoutForIconLocation:")) return;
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
        log("restored stock folder grid:", stockGrid.pCols + "x" + stockGrid.pRows);
        return;
      }

      const wantCols = getColumns();
      if (appliedCols === wantCols) return;

      cfg.setNumberOfPortraitColumns_(wantCols);
      cfg.setNumberOfPortraitRows_(Math.max(stockGrid.pRows, 4));
      cfg.setNumberOfLandscapeColumns_(Math.max(wantCols, 4));
      cfg.setNumberOfLandscapeRows_(Math.max(stockGrid.pRows, 3));
      cfg.setPortraitLayoutInsets_([4.0, 14.0, 10.0, 14.0]);
      cfg.setLandscapeLayoutInsets_([4.0, 14.0, 10.0, 14.0]);
      appliedCols = wantCols;
      log("folder grid updated:", wantCols, "cols x", Math.max(stockGrid.pRows, 4), "rows");
    });
  }

  // ---------------- Modern Mode procedural visuals ----------------

  function makeVisualEffect(material) {
    if (material === "液态玻璃") {
      const glassCls = cls("UIGlassEffect");
      if (glassCls) {
        const eff = tryCall(() => glassCls.alloc().init(), null);
        if (eff) return eff;
      }
    }
    // UIBlurEffectStyle raw values:
    // 7 = SystemThinMaterial, 8 = SystemMaterial, 13 = SystemMaterialLight, 18 = SystemMaterialDark
    let blurStyle = 8;
    if (material === "轻薄") blurStyle = 7;
    else if (material === "浅色") blurStyle = 13;
    else if (material === "深色") blurStyle = 18;
    return cls("UIBlurEffect").effectWithStyle_(blurStyle);
  }

  function makeTitleColor(labelPref, material) {
    const UIColor = cls("UIColor");
    if (labelPref === "白色") return UIColor.whiteColor();
    if (labelPref === "黑色") return UIColor.blackColor();
    if (material === "深色") return UIColor.whiteColor();
    if (material === "浅色") return UIColor.blackColor();
    return UIColor.labelColor();
  }

  function makeBorderColor(material) {
    const UIColor = cls("UIColor");
    if (material === "浅色") return UIColor.colorWithWhite_alpha_(0.0, 0.14);
    return UIColor.colorWithWhite_alpha_(1.0, 0.24);
  }

  // Builds a single continuous rounded-rectangle + rounded-tip triangle notch UIBezierPath.
  function buildModernFolderPath(w, h, arrowCenterX, flipped) {
    const W = Math.max(w, 60.0);
    const H = Math.max(h, ARROW_H + 2.0 * CORNER_R + 4.0);
    const r = Math.min(CORNER_R, (H - ARROW_H) * 0.45);
    const halfW = ARROW_W * 0.5;
    const minAX = r + halfW + 4.0;
    const maxAX = W - r - halfW - 4.0;
    const ax = maxAX > minAX ? Math.max(minAX, Math.min(maxAX, arrowCenterX)) : W * 0.5;

    const p = cls("UIBezierPath").bezierPath();
    const PI = Math.PI;
    const HALF_PI = PI * 0.5;

    if (!flipped) {
      // Notch on TOP edge pointing UP to y = 0; body from y = ARROW_H to H
      const top = ARROW_H;
      p.moveToPoint_([r, top]);
      p.addLineToPoint_([ax - halfW, top]);
      p.addLineToPoint_([ax - 2.5, 2.0]);
      p.addQuadCurveToPoint_controlPoint_([ax + 2.5, 2.0], [ax, 0.0]);
      p.addLineToPoint_([ax + halfW, top]);
      p.addLineToPoint_([W - r, top]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [W - r, top + r], r, -HALF_PI, 0.0, true);
      p.addLineToPoint_([W, H - r]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [W - r, H - r], r, 0.0, HALF_PI, true);
      p.addLineToPoint_([r, H]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [r, H - r], r, HALF_PI, PI, true);
      p.addLineToPoint_([0.0, top + r]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [r, top + r], r, PI, 3.0 * HALF_PI, true);
      p.closePath();
    } else {
      // Notch on BOTTOM edge pointing DOWN to y = H; body from y = 0 to H - ARROW_H
      const bot = H - ARROW_H;
      p.moveToPoint_([r, 0.0]);
      p.addLineToPoint_([W - r, 0.0]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [W - r, r], r, -HALF_PI, 0.0, true);
      p.addLineToPoint_([W, bot - r]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [W - r, bot - r], r, 0.0, HALF_PI, true);
      p.addLineToPoint_([ax + halfW, bot]);
      p.addLineToPoint_([ax + 2.5, H - 2.0]);
      p.addQuadCurveToPoint_controlPoint_([ax - 2.5, H - 2.0], [ax, H]);
      p.addLineToPoint_([ax - halfW, bot]);
      p.addLineToPoint_([r, bot]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [r, bot - r], r, HALF_PI, PI, true);
      p.addLineToPoint_([0.0, r]);
      p.call("addArcWithCenter:radius:startAngle:endAngle:clockwise:", [r, r], r, PI, 3.0 * HALF_PI, true);
      p.closePath();
    }
    return p;
  }

  function updateBackdropPath(st, w, h, arrowCenterX, flipped) {
    if (!st.maskLayer || w < 40.0 || h < 40.0) return;
    if (Math.abs(st.lastPathW - w) < 0.5 &&
        Math.abs(st.lastPathH - h) < 0.5 &&
        Math.abs(st.lastArrowX - arrowCenterX) < 0.5 &&
        st.lastPathFlipped === flipped) {
      return;
    }
    const path = buildModernFolderPath(w, h, arrowCenterX, flipped);
    const cgPath = path.CGPath();
    const b = [0.0, 0.0, w, h];
    st.maskLayer.setFrame_(b);
    st.maskLayer.setPath_(cgPath);
    if (st.borderLayer) {
      st.borderLayer.setFrame_(b);
      st.borderLayer.setPath_(cgPath);
    }
    st.lastPathW = w;
    st.lastPathH = h;
    st.lastArrowX = arrowCenterX;
    st.lastPathFlipped = flipped;
  }

  // ---------------- state management ----------------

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
      yShift: 0.0,
      lastPathW: 0,
      lastPathH: 0,
      lastArrowX: -999,
      lastPathFlipped: false,
      lastScrollFrame: null,
      outerFC: null,
      folderController: null,
      folderIconView: null,
      rootFolderView: null,
      hostView: null,
      containerView: null,
      contentHolder: null,
      backdropView: null,
      maskLayer: null,
      borderLayer: null,
      titleField: null,
      fallbackLabel: null,
      wallBlurView: null,
      savedViews: []
    };
    states.set(tag, st);
    return st;
  }

  function hideStockChrome(fv, host) {
    const clip = tryCall(() => fv.valueForKey_("_scrollClipView"), null);
    if (clip) {
      clip.setHidden_(true);
      clip.setAlpha_(0.0);
    }
    for (const v of toArr(fv.subviews())) {
      if (classNameOf(v) === "SBFloatyFolderBackgroundClipView") {
        v.setHidden_(true);
        v.setAlpha_(0.0);
      }
    }
    if (host && !sameObj(host, fv)) {
      for (const v of toArr(host.subviews())) {
        if (classNameOf(v) === "SBFloatyFolderBackgroundClipView") {
          v.setHidden_(true);
          v.setAlpha_(0.0);
        }
      }
    }
    const sv = tryCall(() => fv.superview(), null);
    if (sv && classNameOf(sv) === "SBFolderContainerView" && responds(sv, "backgroundView")) {
      const bg = sv.backgroundView();
      if (bg) {
        bg.setAlpha_(0.0);
        bg.setHidden_(true);
      }
    }
  }

  function setupFolderViews(fv, st) {
    if (st.viewsSetup) return;
    st.viewsSetup = true;

    const UIView = cls("UIView");
    const UIColor = cls("UIColor");
    const CAShapeLayer = cls("CAShapeLayer");
    const UIFont = cls("UIFont");
    const material = getMaterial();
    const labelPref = getLabelColorPref();

    // Only use scalingView if it is actually mounted inside fv; otherwise mount directly in fv.
    let host = fv;
    const scaling = responds(fv, "scalingView") ? tryCall(() => fv.scalingView(), null) : null;
    if (scaling && sameObj(tryCall(() => scaling.superview(), null), fv)) {
      host = scaling;
    }
    st.hostView = host;

    hideStockChrome(fv, host);

    const containerView = UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    containerView.setClipsToBounds_(true);
    containerView.setBackgroundColor_(UIColor.clearColor());
    st.containerView = containerView;

    const contentHolder = UIView.alloc().initWithFrame_([0, 0, 0, 0]);
    contentHolder.setBackgroundColor_(UIColor.clearColor());
    st.contentHolder = contentHolder;
    containerView.addSubview_(contentHolder);

    const backdropView = cls("UIVisualEffectView").alloc().initWithEffect_(makeVisualEffect(material));
    backdropView.setClipsToBounds_(true);
    const maskLayer = CAShapeLayer.layer();
    backdropView.layer().setMask_(maskLayer);
    st.backdropView = backdropView;
    st.maskLayer = maskLayer;
    contentHolder.addSubview_(backdropView);

    const borderLayer = CAShapeLayer.layer();
    borderLayer.setFillColor_(0);
    borderLayer.setStrokeColor_(makeBorderColor(material).CGColor());
    borderLayer.setLineWidth_(0.75);
    contentHolder.layer().addSublayer_(borderLayer);
    st.borderLayer = borderLayer;

    const titleColor = makeTitleColor(labelPref, material);
    const titleFont = UIFont.systemFontOfSize_weight_(20.0, 0.3);

    // Reuse SpringBoard's native SBFolderTitleTextField so both title display and wiggle-mode rename work natively
    const titleField = responds(fv, "_titleTextField")
      ? tryCall(() => fv._titleTextField(), null)
      : tryCall(() => fv.valueForKey_("_titleTextField"), null);

    if (titleField) {
      titleField.setHidden_(false);
      titleField.setAlpha_(1.0);
      titleField.setTextAlignment_(0); // Left
      titleField.setFont_(titleFont);
      titleField.setTextColor_(titleColor);
      contentHolder.addSubview_(titleField);
      st.titleField = titleField;
    } else {
      const lbl = cls("UILabel").alloc().initWithFrame_([0, 0, 0, 0]);
      const folderName = tryCall(() => fv.folder().displayName(), "") || "";
      lbl.setText_(folderName);
      lbl.setTextColor_(titleColor);
      lbl.setFont_(titleFont);
      contentHolder.addSubview_(lbl);
      st.fallbackLabel = lbl;
    }

    const scrollView = responds(fv, "scrollView") ? fv.scrollView() : null;
    if (scrollView) {
      scrollView.setClipsToBounds_(true);
      scrollView.setShowsHorizontalScrollIndicator_(false);
      contentHolder.addSubview_(scrollView);
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      contentHolder.addSubview_(pageControl);
    }

    host.addSubview_(containerView);
  }

  function applyLiveStyleToState(st) {
    if (!st || !st.viewsSetup) return;
    const material = getMaterial();
    const labelPref = getLabelColorPref();
    const titleColor = makeTitleColor(labelPref, material);
    if (st.backdropView) st.backdropView.setEffect_(makeVisualEffect(material));
    if (st.borderLayer) st.borderLayer.setStrokeColor_(makeBorderColor(material).CGColor());
    if (st.titleField) st.titleField.setTextColor_(titleColor);
    if (st.fallbackLabel) st.fallbackLabel.setTextColor_(titleColor);
  }

  // ---------------- layout ----------------

  function layoutClassicFolder(fv, st) {
    if (!st || !st.containerView || !st.contentHolder) return;

    hideStockChrome(fv, st.hostView);

    let bounds = fv.bounds();
    if (!bounds || bounds[2] < 1.0 || bounds[3] < 1.0) {
      bounds = [0, 0, device.width, device.height];
    }
    const bw = bounds[2];
    const bh = bounds[3];

    const cols = Math.max(1, getColumns());
    const lists = toArr(responds(fv, "iconListViews") ? fv.iconListViews() : null);
    let maxRows = 1;
    if (responds(fv, "isEditing") && fv.isEditing()) {
      maxRows = 4;
    } else {
      for (const lv of lists) {
        let cnt = 0;
        const model = responds(lv, "model") ? lv.model() : null;
        if (model && responds(model, "numberOfIcons")) {
          cnt = model.numberOfIcons();
        } else if (responds(lv, "visibleIcons")) {
          cnt = toArr(lv.visibleIcons()).length;
        }
        let r = cnt > 0 ? Math.ceil(cnt / cols) : 1;
        if (r > 4) r = 4;
        if (r > maxRows) maxRows = r;
      }
    }

    const showDots = lists.length > 1;
    const rowH = maxRows === 1 ? 88.0 : 94.0;
    const hMargin = bw > 500.0 ? 40.0 : 11.0;
    const panelW = bw - hMargin * 2.0;
    const dotsH = showDots ? DOTS_H : 0.0;
    let panelH = ARROW_H + TITLE_H + rowH * maxRows + dotsH + BOTTOM_PAD;

    const safe = tryCall(() => fv.safeAreaInsets(), [59, 0, 34, 0]) || [59, 0, 34, 0];
    const maxAllowedH = bh - safe[0] - safe[2] - 130.0;
    if (maxAllowedH > 180.0 && panelH > maxAllowedH) panelH = maxAllowedH;

    let yPos = 0.0;
    let yShift = 0.0;
    const origR = st.originIconRect;
    if (st.isInDock) {
      const dockView = (st.rootFolderView && responds(st.rootFolderView, "dockView"))
        ? st.rootFolderView.dockView() : null;
      const dockTop = dockView ? dockView.frame()[1] : (bh - safe[2] - 96.0);
      yPos = dockTop - panelH - 4.0;
      if (yPos < safe[0] + 8.0) yPos = safe[0] + 8.0;
    } else {
      yPos = origR[1] + origR[3] + 8.0;
      if (yPos < safe[0] + 60.0) yPos = safe[0] + 60.0;
      const bottomLimit = bh - safe[2] - 16.0;
      if (yPos + panelH > bottomLimit) {
        yShift = bottomLimit - (yPos + panelH);
      }
    }

    st.wantedFrame = [hMargin, yPos, panelW, panelH];
    st.yShift = yShift;

    const openFrame = [hMargin, yPos + yShift, panelW, panelH];
    let targetContainerFrame;
    if (st.isOpen) {
      targetContainerFrame = openFrame;
    } else {
      const closedY = st.isInDock ? (yPos + panelH) : yPos;
      targetContainerFrame = [hMargin, closedY, panelW, 0.0];
    }

    st.containerView.setFrame_(targetContainerFrame);
    st.containerView.setClipsToBounds_(st.magnificationFraction === 0.0);

    const holderY = st.isInDock ? (targetContainerFrame[3] - panelH) : 0.0;
    st.contentHolder.setFrame_([0.0, holderY, panelW, panelH]);
    st.backdropView.setFrame_([0.0, 0.0, panelW, panelH]);

    const arrowX = (origR[0] + origR[2] * 0.5) - openFrame[0];
    updateBackdropPath(st, panelW, panelH, arrowX, st.isInDock);

    const bodyTop = st.isInDock ? 0.0 : ARROW_H;
    if (st.titleField) {
      if (!sameObj(tryCall(() => st.titleField.superview(), null), st.contentHolder)) {
        st.contentHolder.addSubview_(st.titleField);
      }
      st.titleField.setFrame_([18.0, bodyTop + 6.0, panelW - 36.0, 32.0]);
    } else if (st.fallbackLabel) {
      st.fallbackLabel.setFrame_([20.0, bodyTop + 10.0, panelW - 40.0, 26.0]);
    }

    const scrollView = responds(fv, "scrollView") ? fv.scrollView() : null;
    if (scrollView) {
      if (!sameObj(tryCall(() => scrollView.superview(), null), st.contentHolder)) {
        st.contentHolder.addSubview_(scrollView);
      }
      const scrollTop = bodyTop + TITLE_H;
      const scrollH = Math.max(60.0, panelH - ARROW_H - TITLE_H - dotsH - BOTTOM_PAD);
      const scrollFrame = [0.0, scrollTop, panelW, scrollH];
      scrollView.setFrame_(scrollFrame);
      scrollView.setContentSize_([panelW * Math.max(1, lists.length), scrollH]);

      const changed = !rectEqual(st.lastScrollFrame, scrollFrame);
      st.lastScrollFrame = scrollFrame;
      for (let i = 0; i < lists.length; i++) {
        const lv = lists[i];
        const lf = [i * panelW, 0.0, panelW, scrollH];
        if (!rectEqual(lv.frame(), lf)) lv.setFrame_(lf);
        if (changed) {
          if (responds(lv, "setIconsNeedLayout")) lv.setIconsNeedLayout();
          if (responds(lv, "layoutIconsNow")) lv.layoutIconsNow();
        }
      }
    }

    const pc = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pc) {
      pc.setHidden_(!showDots);
      if (showDots) {
        if (!sameObj(tryCall(() => pc.superview(), null), st.contentHolder)) {
          st.contentHolder.addSubview_(pc);
        }
        const pcY = panelH - (st.isInDock ? ARROW_H : 0.0) - BOTTOM_PAD - DOTS_H + 2.0;
        pc.setFrame_([0.0, pcY, panelW, DOTS_H]);
      }
    }
  }

  // ---------------- Home Screen view shifting & clean restoration ----------------

  function translateTransform(t, dy) {
    // CGAffineTransformConcat(t, CGAffineTransformMakeTranslation(0, dy))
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
    const iconCls = cls("SBIconView");
    const origMaxY = st.originIconRect[1] + st.originIconRect[3];

    const currentList = responds(rfv, "currentIconListView") ? rfv.currentIconListView() : null;
    if (currentList) {
      for (const sub of toArr(currentList.subviews())) {
        if (iconCls && !tryCall(() => sub.isKindOfClass_(iconCls), false)) continue;
        const savedT = sub.transform();
        const savedA = sub.alpha();
        st.savedViews.push({ view: sub, transform: savedT, alpha: savedA });

        let dy = 0.0;
        if (st.isInDock) {
          dy = -H;
        } else {
          const r = sub.convertRect_toView_(sub.bounds(), rfv);
          dy = shift;
          if (r[1] + r[3] * 0.5 > origMaxY + 4.0) {
            dy += H;
          }
        }
        sub.setTransform_(translateTransform(savedT, dy));
        if (!sameObj(sub, st.folderIconView)) {
          sub.setAlpha_(dimAlpha);
        }
      }
    }

    const dockView = responds(rfv, "dockView") ? rfv.dockView() : null;
    if (!st.isInDock && dockView) {
      const savedT = dockView.transform();
      const savedA = dockView.alpha();
      st.savedViews.push({ view: dockView, transform: savedT, alpha: savedA });
      dockView.setTransform_(translateTransform(savedT, H + shift));
      if (dimIcons) dockView.setAlpha_(0.65);
    } else if (st.isInDock) {
      const dockList = responds(rfv, "dockListView") ? rfv.dockListView() : null;
      if (dockList) {
        for (const sub of toArr(dockList.subviews())) {
          if (iconCls && !tryCall(() => sub.isKindOfClass_(iconCls), false)) continue;
          if (sameObj(sub, st.folderIconView)) continue;
          const savedT = sub.transform();
          const savedA = sub.alpha();
          st.savedViews.push({ view: sub, transform: savedT, alpha: savedA });
          sub.setAlpha_(dimAlpha);
        }
      }
    }

    const accessory = responds(rfv, "scrollAccessoryView") ? rfv.scrollAccessoryView() : null;
    if (accessory) {
      st.savedViews.push({ view: accessory, transform: accessory.transform(), alpha: accessory.alpha() });
      accessory.setAlpha_(0.0);
    }

    keepFolderIconVisible(st.folderIconView);
  }

  function restoreHomeShift(st) {
    if (!st) return;
    for (const sv of st.savedViews) {
      tryCall(() => {
        sv.view.setTransform_(sv.transform);
        sv.view.setAlpha_(sv.alpha);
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
    tryCall(() => {
      const sv = fv ? fv.superview() : null;
      if (sv) sv.setClipsToBounds_(true);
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

  function openClassicFolder(fv, innerFC, outerFC, iconView, originRect, locStr, animated) {
    const st = createStateFor(fv);
    if (st.isOpen) return;

    if (activeState && activeState !== st) {
      closeClassicFolder(activeState.fv, activeState, false, null);
    }
    activeState = st;

    applyFolderGridLayout(true);
    setupFolderViews(fv, st);

    const rfv = getRootFolderView();
    st.folderController = innerFC;
    st.outerFC = outerFC;
    st.folderIconView = iconView;
    st.rootFolderView = rfv;
    st.isInDock = (locStr && locStr.indexOf("Dock") !== -1) ||
                  (iconView && responds(iconView, "location") && String(iconView.location()).indexOf("Dock") !== -1);
    if (originRect && originRect[2] > 5) {
      st.originIconRect = originRect;
    } else if (iconView && rfv) {
      st.originIconRect = iconView.convertRect_toView_(iconView.bounds(), rfv);
    }

    applyLiveStyleToState(st);
    if (st.fallbackLabel) {
      st.fallbackLabel.setText_(tryCall(() => fv.folder().displayName(), "") || "");
    }

    // Closed initial geometry (height = 0) before animating open
    st.isOpen = false;
    layoutClassicFolder(fv, st);

    const sv = tryCall(() => fv.superview(), null);
    if (sv) sv.setClipsToBounds_(false);

    if (getBlurWallpaper() && !st.wallBlurView && st.hostView && st.containerView) {
      const blur = cls("UIVisualEffectView").alloc().initWithEffect_(
        cls("UIBlurEffect").effectWithStyle_(6) // UIBlurEffectStyleSystemUltraThinMaterial
      );
      blur.setFrame_(fv.bounds());
      blur.setAutoresizingMask_(18); // FlexibleWidth | FlexibleHeight
      blur.setAlpha_(0.0);
      blur.setUserInteractionEnabled_(false);
      st.hostView.insertSubview_belowSubview_(blur, st.containerView);
      st.wallBlurView = blur;
    }

    st.isOpen = true;
    const duration = animated ? 0.30 * getSpeed() : 0.0;
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    log("open:", folderName, "inDock=" + st.isInDock, "cols=" + getColumns(),
        "origin=" + JSON.stringify(st.originIconRect.map(Math.round)),
        "panel=" + JSON.stringify(st.wantedFrame.map(Math.round)));

    animate(duration, () => {
      captureAndApplyHomeShift(st);
      layoutClassicFolder(fv, st);
      if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
    }, () => {
      if (st.isOpen) keepFolderIconVisible(st.folderIconView);
    });

    // Guard against SpringBoard hiding the source icon right after push finishes
    after(0.03, () => {
      if (st.isOpen) {
        keepFolderIconVisible(st.folderIconView);
        hideStockChrome(fv, st.hostView);
      }
    });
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
    const duration = animated ? 0.26 * getSpeed() : 0.0;

    animate(duration, () => {
      layoutClassicFolder(fv, st);
      restoreHomeShift(st);
      if (st.wallBlurView) st.wallBlurView.setAlpha_(0.0);
    }, () => {
      cleanupFolderState(fv, st);
      if (onFinished) onFinished();
    });
  }

  function closeActiveFolder(animated) {
    const st = activeState;
    if (!st || !st.isOpen) return;
    const outer = st.outerFC || (st.folderController && responds(st.folderController, "outerFolderController")
      ? st.folderController.outerFolderController() : null);
    closeClassicFolder(st.fv, st, animated, () => {
      if (outer && responds(outer, "popFolderAnimated:completion:")) {
        bypassPop = true;
        try { outer.popFolderAnimated_completion_(false, null); } finally { bypassPop = false; }
      } else {
        const im = getIconManager();
        if (im && responds(im, "closeFolderAnimated:withCompletion:")) {
          bypassPop = true;
          try { im.closeFolderAnimated_withCompletion_(false, null); } finally { bypassPop = false; }
        }
      }
    });
  }

  // ---------------- verify target classes ----------------

  if (!cls("SBFloatyFolderView") || !cls("SBFloatyFolderController") || !cls("SBFolderController")) {
    log("SBFloatyFolder classes not found on this iOS version - skipping");
    return;
  }

  // ---------------- install hooks ----------------

  // Zero-IPC native replacement: keep Home Screen & Dock visible while folder is open
  const setNoFade = always("SBFolderController", "_homescreenAndDockShouldFade", 0);

  // 1. SBFolderController open / close lifecycle
  hook("SBFolderController", "pushFolderIcon:location:animated:completion:", (self, orig, folderIcon, location, animated, completion) => {
    const locStr = location ? String(location) : "";
    const isHomeOrDock = locStr.indexOf("Root") !== -1 || locStr.indexOf("Dock") !== -1;
    if (!tweakOn || !folderIcon || !isHomeOrDock || !tryCall(() => self.shouldOpenFolderIcon_(folderIcon), false)) {
      orig();
      return;
    }

    const folder = tryCall(() => folderIcon.folder(), null);
    const fcClass = folder ? tryCall(() => self.controllerClassForFolder_(folder), null) : null;
    const floatyCls = cls("SBFloatyFolderController");
    if (!fcClass || (floatyCls && !tryCall(() => fcClass.isSubclassOfClass_(floatyCls), false))) {
      orig();
      return;
    }

    const rfv = getRootFolderView();
    const tappedIconView = responds(self, "firstIconViewForIcon:") ? tryCall(() => self.firstIconViewForIcon_(folderIcon), null) : null;
    const originRect = (tappedIconView && rfv)
      ? tryCall(() => tappedIconView.convertRect_toView_(tappedIconView.bounds(), rfv), null)
      : null;

    pendingOpen = { location: locStr, iconView: tappedIconView, originRect: originRect, rfv: rfv };
    try {
      // Omit the 4th arg so Script.m keeps SpringBoard's original completion block intact!
      orig(folderIcon, location, false);
    } finally {
      pendingOpen = null;
    }

    const inner = responds(self, "innerFolderController") ? self.innerFolderController() : null;
    if (inner) {
      const fv = responds(inner, "folderView") ? inner.folderView() : inner.contentView();
      const fiv = (responds(inner, "folderIconView") && inner.folderIconView()) || tappedIconView;
      if (fv) {
        openClassicFolder(fv, inner, self, fiv, originRect, locStr, !!animated);
      }
    }
  });

  hook("SBFolderController", "popFolderAnimated:completion:", (self, orig, animated, completion) => {
    if (bypassPop) {
      orig();
      return;
    }
    const inner = responds(self, "innerFolderController") ? self.innerFolderController() : null;
    if (!inner) {
      orig();
      return;
    }
    if (responds(inner, "innerFolderController") && inner.innerFolderController()) {
      orig();
      return;
    }

    const fv = responds(inner, "folderView") ? inner.folderView() : inner.contentView();
    const st = stateFor(fv);
    if (!st || !st.isOpen) {
      orig();
      return;
    }
    if (st.isClosing) return;

    log("close: animated=" + !!animated + " hasCompletion=" + !!completion);

    if (animated && !completion) {
      closeClassicFolder(fv, st, true, () => {
        bypassPop = true;
        try {
          self.popFolderAnimated_completion_(false, null);
        } finally {
          bypassPop = false;
        }
      });
      return;
    }

    // Immediate dismiss OR caller supplied a completion block that must execute without deadlock:
    // animate Home Screen restoration smoothly while letting orig(false) run SpringBoard's completion.
    st.isOpen = false;
    st.isClosing = true;
    if (activeState === st) activeState = null;
    tryCall(() => fv.endEditing_(true));
    if (animated) {
      animate(0.22 * getSpeed(), () => { restoreHomeShift(st); });
    } else {
      restoreHomeShift(st);
    }
    cleanupFolderState(fv, st);
    orig(false);
  });

  hook("SBFolderController", "popNestedViewControllerAnimated:withCompletion:", (self, orig, animated, completion) => {
    const inner = responds(self, "innerFolderController") ? self.innerFolderController() : null;
    orig();
    if (inner && !sameObj(inner, responds(self, "innerFolderController") ? self.innerFolderController() : null)) {
      const fv = responds(inner, "folderView") ? inner.folderView() : inner.contentView();
      const st = stateFor(fv);
      if (st && (st.isOpen || st.savedViews.length)) {
        restoreHomeShift(st);
        cleanupFolderState(fv, st);
      }
    }
  });

  hook("SBFolderController", "folderControllerDidClose:", (self, orig, fc) => {
    orig();
    if (fc) {
      const fv = responds(fc, "folderView") ? fc.folderView() : (responds(fc, "contentView") ? fc.contentView() : null);
      const st = stateFor(fv);
      if (st && (st.isOpen || st.savedViews.length)) {
        restoreHomeShift(st);
        cleanupFolderState(fv, st);
      }
    }
  });

  hook("SBFolderController", "viewWillTransitionToSize:forOperation:withTransitionCoordinator:", (self, orig, size, op, coord) => {
    orig();
    if (activeState && activeState.isOpen && activeState.folderIconView) {
      keepFolderIconVisible(activeState.folderIconView);
    }
  });

  hook("SBFolderController", "prepareToLaunchTappedIcon:completionHandler:", (self, orig, icon, handler) => {
    orig();
    if (getAutoClose() && activeState && activeState.isOpen) {
      const floatyCls = cls("SBFloatyFolderController");
      if (floatyCls && tryCall(() => self.isKindOfClass_(floatyCls), false)) {
        after(0.15, () => closeActiveFolder(true));
      }
    }
  });

  // 2. SBFolderContainerView: suppress full-screen wallpaper blur/dim only for ClassicFolders
  hook("SBFolderContainerView", "layoutSubviews", (self, orig) => {
    orig();
    if (!states.size) return;
    const fv = responds(self, "folderView") ? self.folderView() : null;
    if (fv && stateFor(fv)) {
      const bg = responds(self, "backgroundView") ? self.backgroundView() : null;
      if (bg) {
        bg.setAlpha_(0.0);
        bg.setHidden_(true);
      }
    }
  });

  // 3. SBFloatyFolderView: Modern mode layout, paging, editing & tap-outside hit test
  // (Hooked directly on SBFloatyFolderView; class_replaceMethod keeps SBRootFolderView untouched!)
  hook("SBFloatyFolderView", "_layoutSubviews", (self, orig) => {
    let st = stateFor(self);
    if (!st && pendingOpen) {
      st = createStateFor(self);
      setupFolderViews(self, st);
    }
    if (st) return; // Suppress stock square layout
    orig();
  });

  hook("SBFloatyFolderView", "layoutSubviews", (self, orig) => {
    let st = stateFor(self);
    if (!st && pendingOpen) {
      st = createStateFor(self);
      setupFolderViews(self, st);
    }
    orig();
    if (st) {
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
    if (st && st.viewsSetup) return pageRect;
    return orig();
  });

  hook("SBFloatyFolderView", "_titleFontSize", (self, orig) => {
    if (stateFor(self)) return 20.0;
    return orig();
  });

  hook("SBFloatyFolderView", "setEditing:animated:", (self, orig, editing, animated) => {
    orig();
    const st = stateFor(self);
    if (!st || !st.viewsSetup) return;
    const dur = animated ? 0.25 : 0.0;
    animate(dur, () => {
      layoutClassicFolder(self, st);
    });
  });

  hook("SBFloatyFolderView", "setBackgroundAlpha:", (self, orig, alpha) => {
    const st = stateFor(self);
    if (!st) {
      orig();
      return;
    }
    if (st.backdropView) st.backdropView.setAlpha_(alpha);
    if (st.borderLayer) st.borderLayer.setOpacity_(alpha);
    if (st.titleField) st.titleField.setAlpha_(alpha);
    if (st.fallbackLabel) st.fallbackLabel.setAlpha_(alpha);
  });

  hook("SBFloatyFolderView", "fadeContentForMagnificationFraction:", (self, orig, frac) => {
    orig();
    const st = stateFor(self);
    if (!st) return;
    st.magnificationFraction = frac;
    const a = 1.0 - frac;
    if (st.backdropView) st.backdropView.setAlpha_(a);
    if (st.borderLayer) st.borderLayer.setOpacity_(a);
    if (st.titleField) st.titleField.setAlpha_(a);
    if (st.fallbackLabel) st.fallbackLabel.setAlpha_(a);
    if (st.containerView) st.containerView.setClipsToBounds_(frac === 0.0);
  });

  hook("SBFloatyFolderView", "locationCountsAsInsideFolder:", (self, orig, pt) => {
    const st = stateFor(self);
    if (st && st.containerView) {
      let f = st.containerView.frame();
      const sv = tryCall(() => st.containerView.superview(), null);
      if (sv && !sameObj(sv, self)) {
        f = self.convertRect_fromView_(f, sv);
      }
      const pad = 10.0;
      return pt[0] >= f[0] - pad && pt[0] <= f[0] + f[2] + pad &&
             pt[1] >= f[1] - pad && pt[1] <= f[1] + f[3] + pad;
    }
    return orig();
  });

  hook("SBFloatyFolderView", "scrollViewDidEndDecelerating:", (self, orig, sv) => {
    orig();
    const st = stateFor(self);
    if (st && st.isOpen) layoutClassicFolder(self, st);
  });

  hook("SBFloatyFolderView", "scrollViewDidEndDragging:willDecelerate:", (self, orig, sv, decel) => {
    orig();
    if (!decel) {
      const st = stateFor(self);
      if (st && st.isOpen) layoutClassicFolder(self, st);
    }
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
    if (tweakOn) applyFolderGridLayout(true);
  });

  log("ClassicFolders 3 Modern mode ready (cols=" + getColumns() + ", material=" + getMaterial() + ")");
})();
