// ClassicFolders 3 (Modern Mode) — jinsb JavaScript Plugin for iOS 27+ (v1.0.1)
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), adapted for jinsb's Script.m runtime:
//   - ZERO hooks on methods with ObjC block (@?) parameters (avoids jinsb Bridge.m block over-release crash).
//   - Mounts directly on full-screen SBFloatyFolderView (never scalingView) for pixel-exact alignment.
//   - Gives SBIconListView full 4-row grid height clipped by scrollView so icons stay 100% native size.
//   - Uses a dedicated left-aligned UILabel for the folder title (reveals native SBFolderTitleTextField only in wiggle mode).
//   - Suppresses both inner & outer SBFolderContainerView / SBFolderControllerBackgroundView full-screen blur.
//   - Catches outside taps with a full-screen invisible dismissView + UITapGestureRecognizer (zero touch leak to Home Screen).

(function () {
  "use strict";

  const ARROW_H = 12.0;
  const ARROW_W = 34.0;
  const CORNER_R = 18.0;
  const TITLE_H = 38.0;
  const BOTTOM_PAD = 12.0;
  const DOTS_H = 20.0;
  const GRID_ROWS = 4;
  const ROW_H = 94.0;
  const TOP_INSET = 6.0;
  const BOTTOM_INSET = 10.0;
  const SIDE_INSET = 18.0;
  const FULL_LIST_H = TOP_INSET + GRID_ROWS * ROW_H + BOTTOM_INSET; // 392pt -> full 4-row height, zero icon shrinking

  const CF3_TAG_BASE = 848640; // 0xCF300
  let nextTag = CF3_TAG_BASE;

  const states = new Map();
  let activeState = null;
  let pendingOpen = null;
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

  function isClassicTargetController(fc) {
    if (!fc) return false;
    const floatyCls = cls("SBFloatyFolderController");
    if (floatyCls && !tryCall(() => fc.isKindOfClass_(floatyCls), false)) return false;
    let loc = "";
    if (responds(fc, "originatingIconLocation")) {
      loc = tryCall(() => String(fc.originatingIconLocation() || ""), "");
    }
    if (!loc && responds(fc, "folderIconView")) {
      const iv = tryCall(() => fc.folderIconView(), null);
      if (iv && responds(iv, "location")) loc = tryCall(() => String(iv.location() || ""), "");
    }
    if (!loc) return true; // Default SBFloatyFolderController from Home Screen if location not set yet
    if (loc.indexOf("AppLibrary") !== -1) return false;
    return loc.indexOf("Root") !== -1 || loc.indexOf("Dock") !== -1;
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
      cfg.setNumberOfPortraitRows_(GRID_ROWS);
      cfg.setNumberOfLandscapeColumns_(Math.max(wantCols, 4));
      cfg.setNumberOfLandscapeRows_(Math.max(stockGrid.pRows, 3));
      cfg.setPortraitLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      cfg.setLandscapeLayoutInsets_([TOP_INSET, SIDE_INSET, BOTTOM_INSET, SIDE_INSET]);
      appliedCols = wantCols;
      log("folder grid updated:", wantCols, "cols x", GRID_ROWS, "rows");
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
    // UIBlurEffectStyle: 7 = SystemThinMaterial, 8 = SystemMaterial, 13 = SystemMaterialLight, 18 = SystemMaterialDark
    let blurStyle = 8;
    if (material === "轻薄") blurStyle = 7;
    else if (material === "浅色") blurStyle = 13;
    else if (material === "深色") blurStyle = 18;
    return cls("UIBlurEffect").effectWithStyle_(blurStyle);
  }

  function isLightTitle(labelPref, material) {
    if (labelPref === "白色") return true;
    if (labelPref === "黑色") return false;
    // Match iOS Home Screen white icon labels unless Light material is explicitly selected
    return material !== "浅色";
  }

  function makeTitleColor(labelPref, material) {
    const UIColor = cls("UIColor");
    return isLightTitle(labelPref, material) ? UIColor.whiteColor() : UIColor.blackColor();
  }

  function makeBorderColor(material) {
    const UIColor = cls("UIColor");
    if (material === "浅色") return UIColor.colorWithWhite_alpha_(0.0, 0.14);
    return UIColor.colorWithWhite_alpha_(1.0, 0.28);
  }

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

  // ---------------- state management & stock chrome suppression ----------------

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
      dismissView: null,
      tapRecognizer: null,
      containerView: null,
      contentHolder: null,
      backdropView: null,
      maskLayer: null,
      borderLayer: null,
      titleLabel: null,
      titleField: null,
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
      let seen = false;
      for (const h of st.hiddenBackdrops) {
        if (sameObj(h.view, v)) { seen = true; break; }
      }
      if (!seen) {
        st.hiddenBackdrops.push({ view: v, alpha: tryCall(() => v.alpha(), 1.0), hidden: tryCall(() => !!v.isHidden(), false) });
      }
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

  function hideStockChrome(fv, st, logBackdrops) {
    // 1. Hide stock square folder background clip view & scaling view
    const clip = tryCall(() => fv.valueForKey_("_scrollClipView"), null);
    if (clip) { clip.setHidden_(true); clip.setAlpha_(0.0); }

    const scaling = responds(fv, "scalingView") ? tryCall(() => fv.scalingView(), null) : null;
    if (scaling && !sameObj(scaling, fv)) {
      scaling.setHidden_(true);
      scaling.setAlpha_(0.0);
    }

    for (const v of toArr(fv.subviews())) {
      const cn = classNameOf(v);
      if (cn === "SBFloatyFolderBackgroundClipView") {
        v.setHidden_(true);
        v.setAlpha_(0.0);
      }
    }

    // 2. Walk superview chain (inner & outer SBFolderContainerView + SBIconContentView) to suppress stock folder blur
    let cur = tryCall(() => fv.superview(), null);
    const foundNames = [];
    for (let depth = 0; depth < 4 && cur; depth++) {
      const cn = classNameOf(cur);
      if (cn === "SBFolderContainerView" && responds(cur, "backgroundView")) {
        const bg = tryCall(() => cur.backgroundView(), null);
        if (bg) {
          suppressBackdropView(bg, st);
          if (logBackdrops) foundNames.push("containerBg:" + classNameOf(bg));
        }
      }
      // Check sibling backdrop/blur views at SBFolderContainerView / SBIconContentView / SBHomeScreenView levels
      if (cn === "SBFolderContainerView" || cn === "SBIconContentView" || cn === "SBHomeScreenView") {
        for (const sib of toArr(cur.subviews())) {
          if (sameObj(sib, fv)) continue;
          const scn = classNameOf(sib);
          if (scn.indexOf("FolderControllerBackground") !== -1 ||
              scn.indexOf("HomeScreenBackdrop") !== -1 ||
              scn.indexOf("FolderBackground") !== -1 ||
              scn.indexOf("FolderBlur") !== -1) {
            suppressBackdropView(sib, st);
            if (logBackdrops) foundNames.push("sib:" + scn);
          } else if (logBackdrops && !tryCall(() => sib.isHidden(), true) && tryCall(() => sib.alpha(), 0) > 0.01) {
            const sf = tryCall(() => sib.frame(), [0, 0, 0, 0]);
            if (sf[2] >= device.width - 10 && sf[3] >= device.height - 10 &&
                scn !== "SBFolderContainerView" && scn !== "SBRootFolderView" && scn !== "SBIconContentView") {
              foundNames.push("full:" + scn);
            }
          }
        }
      }
      cur = tryCall(() => cur.superview(), null);
    }

    // 3. Global sweep for any active SBFolderControllerBackgroundView
    for (const bgv of views("SBFolderControllerBackgroundView")) {
      suppressBackdropView(bgv, st);
    }

    if (logBackdrops && foundNames.length) {
      log("backdrops:", foundNames.join(", "));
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

    // Always mount directly on full-screen SBFloatyFolderView (never scalingView!)
    const bounds = fv.bounds();
    const bw = (bounds && bounds[2] > 1) ? bounds[2] : device.width;
    const bh = (bounds && bounds[3] > 1) ? bounds[3] : device.height;

    // Full-screen invisible hit-catcher below containerView so taps outside NEVER leak to Home Screen
    const dismissView = UIView.alloc().initWithFrame_([0, 0, bw, bh]);
    dismissView.setAutoresizingMask_(18); // FlexibleWidth | FlexibleHeight
    dismissView.setBackgroundColor_(UIColor.colorWithWhite_alpha_(0.0, 0.004));
    dismissView.setUserInteractionEnabled_(true);
    st.dismissView = dismissView;
    fv.addSubview_(dismissView);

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

    // Dedicated crisp left-aligned UILabel for folder title (no SBFolderTitleTextField 31pt inset!)
    const titleFont = UIFont.systemFontOfSize_weight_(20.0, 0.3);
    const titleLabel = cls("UILabel").alloc().initWithFrame_([0, 0, 0, 0]);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    titleLabel.setText_(folderName);
    titleLabel.setFont_(titleFont);
    titleLabel.setTextAlignment_(0);
    contentHolder.addSubview_(titleLabel);
    st.titleLabel = titleLabel;

    // Keep native SBFolderTitleTextField hidden until wiggle-mode editing
    const titleField = responds(fv, "_titleTextField")
      ? tryCall(() => fv._titleTextField(), null)
      : tryCall(() => fv.valueForKey_("_titleTextField"), null);
    if (titleField) {
      titleField.setHidden_(true);
      titleField.setAlpha_(0.0);
      titleField.setFont_(titleFont);
      titleField.setTextAlignment_(0);
      contentHolder.addSubview_(titleField);
      st.titleField = titleField;
    }

    applyLiveStyleToState(st);

    const scrollView = responds(fv, "scrollView") ? fv.scrollView() : null;
    if (scrollView) {
      scrollView.setClipsToBounds_(true);
      scrollView.setShowsHorizontalScrollIndicator_(false);
      scrollView.setTransform_([1, 0, 0, 1, 0, 0]);
      contentHolder.addSubview_(scrollView);
    }

    const pageControl = responds(fv, "pageControl") ? fv.pageControl() : null;
    if (pageControl) {
      contentHolder.addSubview_(pageControl);
    }

    fv.addSubview_(containerView);
    hideStockChrome(fv, st, false);
  }

  function attachDismissTap(st, innerFC) {
    if (!st || !st.dismissView || st.tapRecognizer || !innerFC) return;
    tryCall(() => {
      const tap = cls("UITapGestureRecognizer").alloc().initWithTarget_action_(innerFC, "_closeFolder");
      tap.setNumberOfTapsRequired_(1);
      tap.setNumberOfTouchesRequired_(1);
      st.dismissView.addGestureRecognizer_(tap);
      st.tapRecognizer = tap;
    });
  }

  function applyLiveStyleToState(st) {
    if (!st || !st.viewsSetup) return;
    const UIColor = cls("UIColor");
    const material = getMaterial();
    const labelPref = getLabelColorPref();
    const lightText = isLightTitle(labelPref, material);
    const titleColor = makeTitleColor(labelPref, material);

    if (st.backdropView) st.backdropView.setEffect_(makeVisualEffect(material));
    if (st.borderLayer) st.borderLayer.setStrokeColor_(makeBorderColor(material).CGColor());
    if (st.titleLabel) {
      st.titleLabel.setTextColor_(titleColor);
      st.titleLabel.setShadowColor_(lightText ? UIColor.colorWithWhite_alpha_(0.0, 0.28) : UIColor.clearColor());
      st.titleLabel.setShadowOffset_([0.0, 0.5]);
    }
    if (st.titleField) {
      st.titleField.setTextColor_(titleColor);
    }
  }

  // ---------------- layout ----------------

  function layoutClassicFolder(fv, st) {
    if (!st || !st.containerView || !st.contentHolder) return;

    hideStockChrome(fv, st, false);

    let bounds = fv.bounds();
    if (!bounds || bounds[2] < 1.0 || bounds[3] < 1.0) {
      bounds = [0, 0, device.width, device.height];
    }
    const bw = bounds[2];
    const bh = bounds[3];

    if (st.dismissView) {
      st.dismissView.setFrame_([0, 0, bw, bh]);
    }

    const cols = Math.max(1, getColumns());
    const lists = toArr(responds(fv, "iconListViews") ? fv.iconListViews() : null);
    const editing = !!(responds(fv, "isEditing") && fv.isEditing());
    let maxRows = 1;
    if (editing) {
      maxRows = GRID_ROWS;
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
        if (r > GRID_ROWS) r = GRID_ROWS;
        if (r > maxRows) maxRows = r;
      }
    }

    const showDots = lists.length > 1;
    const hMargin = bw > 500.0 ? 40.0 : 11.0;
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
      const dockView = (st.rootFolderView && responds(st.rootFolderView, "dockView"))
        ? st.rootFolderView.dockView() : null;
      const dockTop = dockView ? dockView.frame()[1] : (bh - safe[2] - 96.0);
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

    // Ensure containerView stays directly in fv above dismissView
    if (!sameObj(tryCall(() => st.containerView.superview(), null), fv)) {
      fv.addSubview_(st.containerView);
    }
    fv.bringSubviewToFront_(st.containerView);

    st.containerView.setFrame_(targetContainerFrame);
    st.containerView.setClipsToBounds_(st.magnificationFraction === 0.0);

    const holderY = st.isInDock ? (targetContainerFrame[3] - panelH) : 0.0;
    st.contentHolder.setFrame_([0.0, holderY, panelW, panelH]);
    st.backdropView.setFrame_([0.0, 0.0, panelW, panelH]);

    const arrowX = (origR[0] + origR[2] * 0.5) - openFrame[0];
    updateBackdropPath(st, panelW, panelH, arrowX, st.isInDock);

    const bodyTop = st.isInDock ? 0.0 : ARROW_H;
    if (st.titleLabel) {
      st.titleLabel.setFrame_([20.0, bodyTop + 10.0, panelW - 40.0, 26.0]);
      st.titleLabel.setAlpha_(editing ? 0.0 : (1.0 - st.magnificationFraction));
    }
    if (st.titleField) {
      if (!sameObj(tryCall(() => st.titleField.superview(), null), st.contentHolder)) {
        st.contentHolder.addSubview_(st.titleField);
      }
      st.titleField.setHidden_(!editing);
      st.titleField.setAlpha_(editing ? 1.0 : 0.0);
      st.titleField.setFrame_([12.0, bodyTop + 4.0, panelW - 24.0, 36.0]);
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
        // Always give SBIconListView full 4-row height (FULL_LIST_H) so iOS never shrinks icons!
        const lf = [i * panelW, 0.0, panelW, FULL_LIST_H];
        if (responds(lv, "setIconContentScale:")) {
          tryCall(() => { if (Math.abs(lv.iconContentScale() - 1.0) > 0.01) lv.setIconContentScale_(1.0); });
        }
        lv.setTransform_([1, 0, 0, 1, 0, 0]);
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

  // ---------------- open & close orchestration (100% block-free!) ----------------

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
    st.outerFC = outerFC || (responds(innerFC, "outerFolderController") ? innerFC.outerFolderController() : getRootFolderController());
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

    applyLiveStyleToState(st);
    const folderName = tryCall(() => fv.folder().displayName(), "") || "";
    if (st.titleLabel) st.titleLabel.setText_(folderName);

    // Lay out closed state (height = 0) before animating open
    st.isOpen = false;
    layoutClassicFolder(fv, st);

    const sv = tryCall(() => fv.superview(), null);
    if (sv) sv.setClipsToBounds_(false);

    if (getBlurWallpaper() && !st.wallBlurView && st.containerView) {
      const blur = cls("UIVisualEffectView").alloc().initWithEffect_(
        cls("UIBlurEffect").effectWithStyle_(6) // SystemUltraThinMaterial
      );
      blur.setFrame_(fv.bounds());
      blur.setAutoresizingMask_(18);
      blur.setAlpha_(0.0);
      blur.setUserInteractionEnabled_(false);
      fv.insertSubview_belowSubview_(blur, st.containerView);
      st.wallBlurView = blur;
    }

    st.isOpen = true;
    const duration = animated ? 0.28 * getSpeed() : 0.0;
    log("open:", folderName, "inDock=" + st.isInDock, "cols=" + getColumns(),
        "origin=" + JSON.stringify(st.originIconRect.map(Math.round)),
        "panel=" + JSON.stringify(st.wantedFrame.map(Math.round)));

    animate(duration, () => {
      captureAndApplyHomeShift(st);
      layoutClassicFolder(fv, st);
      if (st.wallBlurView) st.wallBlurView.setAlpha_(0.85);
    }, () => {
      if (st.isOpen) {
        keepFolderIconVisible(st.folderIconView);
        hideStockChrome(fv, st, false);
      }
    });

    // Post-open pass: ensure source icon stays visible, backdrops stay hidden, and log any unexpected blur layer
    after(0.05, () => {
      if (st.isOpen) {
        keepFolderIconVisible(st.folderIconView);
        hideStockChrome(fv, st, true);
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
    const duration = animated ? 0.24 * getSpeed() : 0.0;
    log("close: animated=" + !!animated);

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
    if (!st || !st.isOpen || st.isClosing) return;
    const outer = st.outerFC || getRootFolderController();
    closeClassicFolder(st.fv, st, animated, () => {
      // Safe: popFolderAnimated:completion: is NOT hooked, and completion is null (zero block bridging!)
      if (outer && responds(outer, "popFolderAnimated:completion:")) {
        outer.popFolderAnimated_completion_(false, null);
      } else {
        const im = getIconManager();
        if (im && responds(im, "closeFolderAnimated:withCompletion:")) {
          im.closeFolderAnimated_withCompletion_(false, null);
        }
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
      animate(0.22 * getSpeed(), () => { restoreHomeShift(st); });
    } else {
      restoreHomeShift(st);
    }
    cleanupFolderState(fv, st);
  }

  // ---------------- verify target classes ----------------

  if (!cls("SBFloatyFolderView") || !cls("SBFloatyFolderController") || !cls("SBFolderController")) {
    log("SBFloatyFolder classes not found on this iOS version - skipping");
    return;
  }

  // ---------------- install 100% block-free hooks ----------------

  const setNoFade = always("SBFolderController", "_homescreenAndDockShouldFade", 0);

  // Skip stock zoom-blur animator for Root & Dock folders (no @? block arg!)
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

  hook("SBFolderController", "folderControllerWillOpen:", (self, orig, fc) => {
    if (tweakOn && isClassicTargetController(fc)) {
      preparePendingOpen(self, fc);
    }
    orig();
  });

  hook("SBFolderController", "folderControllerDidOpen:", (self, orig, fc) => {
    orig();
    if (tweakOn && isClassicTargetController(fc)) {
      const fv = responds(fc, "folderView") ? fc.folderView() : fc.contentView();
      if (fv) openClassicFolder(fv, fc, self, true);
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

  hook("SBFolderController", "folderControllerWillClose:", (self, orig, fc) => {
    handleExternalClose(fc, true);
    orig();
  });

  hook("SBFolderController", "folderControllerDidClose:", (self, orig, fc) => {
    orig();
    handleExternalClose(fc, false);
  });

  // Target selector for dismissView's UITapGestureRecognizer (0-arg, zero blocks!)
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

  // Block-free autoClose hook when user taps an app icon inside the open folder
  hook("SBFolderController", "iconViewDidHandleTap:", (self, orig, iconView) => {
    orig();
    if (getAutoClose() && activeState && activeState.isOpen && sameObj(self, activeState.folderController)) {
      after(0.15, () => closeActiveFolder(true));
    }
  });

  hook("SBFolderController", "viewWillTransitionToSize:forOperation:withTransitionCoordinator:", (self, orig, size, op, coord) => {
    orig();
    if (activeState && activeState.isOpen && activeState.folderIconView) {
      keepFolderIconVisible(activeState.folderIconView);
    }
  });

  // Suppress full-screen blur on BOTH inner and outer SBFolderContainerView
  hook("SBFolderContainerView", "layoutSubviews", (self, orig) => {
    orig();
    if (!activeState && !pendingOpen) return;
    const bg = responds(self, "backgroundView") ? self.backgroundView() : null;
    if (bg) suppressBackdropView(bg, activeState);
  });

  // Suppress SBFolderControllerBackgroundView directly if SpringBoard re-activates it
  if (cls("SBFolderControllerBackgroundView")) {
    hook("SBFolderControllerBackgroundView", "layoutSubviews", (self, orig) => {
      orig();
      if (activeState || pendingOpen) {
        suppressBackdropView(self, activeState);
      }
    });
  }

  // SBFloatyFolderView hooks (all block-free; class_replaceMethod leaves SBRootFolderView untouched)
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
    if (st && st.viewsSetup) return [pageRect[0], pageRect[1], pageRect[2], FULL_LIST_H];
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
    if (!editing && st.titleLabel) {
      st.titleLabel.setText_(tryCall(() => self.folder().displayName(), "") || "");
    }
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
    if (st.titleLabel) st.titleLabel.setAlpha_(tryCall(() => self.isEditing(), false) ? 0.0 : alpha);
  });

  hook("SBFloatyFolderView", "fadeContentForMagnificationFraction:", (self, orig, frac) => {
    orig();
    const st = stateFor(self);
    if (!st) return;
    st.magnificationFraction = frac;
    const a = 1.0 - frac;
    if (st.backdropView) st.backdropView.setAlpha_(a);
    if (st.borderLayer) st.borderLayer.setOpacity_(a);
    if (st.titleLabel) st.titleLabel.setAlpha_(tryCall(() => self.isEditing(), false) ? 0.0 : a);
    if (st.containerView) st.containerView.setClipsToBounds_(frac === 0.0);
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

  log("ClassicFolders 3 Modern mode v1.0.1 ready (cols=" + getColumns() + ", material=" + getMaterial() + ")");
})();
