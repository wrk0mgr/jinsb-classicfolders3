// ClassicFolders3 (Modern Mode) adapted for jinsb on iOS 27+.
// Based on ClassicFolders 3 OSS (CoolStar / Lizynz), redesigned for jinsb's cross-process bridge:
//   - Modern mode only, rendered procedurally with UIVisualEffectView + CAShapeLayer (zero PNG assets).
//   - Subclasses SBFloatyFolderView (instead of SBFolderView) so all iOS 27 SBFloatyFolderController
//     selectors and dead-man fallbacks remain intact.
//   - Uses SBHIconManager.rootFolderController, SBRootFolderView.scrollAccessoryView, and
//     SBIconListView (SBIconLocationFolder) verified against live iOS 27.0.1 SpringBoardHome.
//   - Keeps all per-folder state in local jinsb memory and shifts Home Screen views with saved
//     CGAffineTransforms inside native UIView animations to avoid hot-path IPC hooks.

#import "CF3Headers.h"
#import "CF3Prefs.h"
#import <objc/runtime.h>
#import <math.h>

#define CF3_LOG(fmt, ...) NSLog(@"[ClassicFolders3] " fmt, ##__VA_ARGS__)

static const CGFloat kCF3ArrowHeight = 12.0;
static const CGFloat kCF3ArrowWidth = 34.0;
static const CGFloat kCF3CornerRadius = 18.0;
static const CGFloat kCF3TitleAreaHeight = 36.0;
static const CGFloat kCF3BottomPadding = 12.0;
static const CGFloat kCF3PageDotsHeight = 20.0;

// ---------------- local state objects (stay in jinsb's process: zero IPC overhead) ----------------

@interface CF3SavedViewState : NSObject
@property (nonatomic, strong) UIView *view;
@property (nonatomic, assign) CGAffineTransform transform;
@property (nonatomic, assign) CGFloat alpha;
@end
@implementation CF3SavedViewState
@end

@interface CF3TextFieldDelegate : NSObject <UITextFieldDelegate>
@property (nonatomic, strong) CSClassicFolderView *folderView;
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation CF3TextFieldDelegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    @try {
        [textField resignFirstResponder];
        NSString *name = textField.text ?: @"";
        if (self.folderView && [self.folderView respondsToSelector:@selector(_setFolderName:)]) {
            [self.folderView _setFolderName:name];
        }
        if (self.titleLabel) {
            self.titleLabel.text = name;
        }
    } @catch (NSException *e) {
        CF3_LOG(@"textFieldShouldReturn error: %@", e);
    }
    return NO;
}
@end

@interface CF3FolderState : NSObject
@property (nonatomic, assign) BOOL isOpen;
@property (nonatomic, assign) BOOL isClosing;
@property (nonatomic, assign) BOOL isInDock;
@property (nonatomic, assign) BOOL viewsSetup;
@property (nonatomic, assign) CGFloat magnificationFraction;
@property (nonatomic, assign) CGRect originIconRect;
@property (nonatomic, assign) CGRect wantedFrame;
@property (nonatomic, assign) CGFloat yShift;
@property (nonatomic, assign) CGSize lastPathSize;
@property (nonatomic, assign) CGFloat lastArrowX;
@property (nonatomic, assign) BOOL lastPathFlipped;
@property (nonatomic, assign) CGRect lastScrollFrame;

@property (nonatomic, strong) SBFolderController *folderController;
@property (nonatomic, strong) SBIconView *folderIconView;
@property (nonatomic, strong) SBRootFolderView *rootFolderView;

@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) UIView *contentHolder;
@property (nonatomic, strong) UIVisualEffectView *backdropView;
@property (nonatomic, strong) CAShapeLayer *maskLayer;
@property (nonatomic, strong) CAShapeLayer *borderLayer;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UITextField *editField;
@property (nonatomic, strong) CF3TextFieldDelegate *textFieldDelegate;
@property (nonatomic, strong) UIView *gestureView;
@property (nonatomic, strong) UIVisualEffectView *wallBlurView;
@property (nonatomic, strong) NSMutableArray<CF3SavedViewState *> *savedViews;
@end

@implementation CF3FolderState
@end

static NSMapTable *gStates;
static CSClassicFolderView *gActiveFolderView;
static Class gCF3FolderViewClass;

// Cached stock folder grid configuration (restored automatically on app exit via rl_when_app_gone)
static id gConfiguredFolderCfg;
static NSUInteger gAppliedCols;
static NSUInteger gStockCols;
static NSUInteger gStockRows;
static BOOL gStockSaved;

static CF3FolderState *CF3StateForView(CSClassicFolderView *view, BOOL create) {
    if (!view) return nil;
    if (!gStates) gStates = [NSMapTable strongToStrongObjectsMapTable];
    CF3FolderState *st = [gStates objectForKey:view];
    if (!st && create) {
        st = [CF3FolderState new];
        st.savedViews = [NSMutableArray array];
        [gStates setObject:st forKey:view];
    }
    return st;
}

// ---------------- SpringBoardHome helpers (iOS 27 verified) ----------------

static SBHIconManager *CF3IconManager(void) {
    Class icCls = objc_getClass("SBIconController");
    id ic = icCls ? [icCls sharedInstance] : nil;
    if (ic && [ic respondsToSelector:@selector(iconManager)]) {
        return [ic iconManager];
    }
    return nil;
}

static SBRootFolderController *CF3RootFolderController(void) {
    SBHIconManager *im = CF3IconManager();
    if (im && [im respondsToSelector:@selector(rootFolderController)]) {
        return [im rootFolderController];
    }
    return nil;
}

static SBRootFolderView *CF3RootFolderView(void) {
    SBRootFolderController *rfc = CF3RootFolderController();
    if (!rfc) return nil;
    if ([rfc respondsToSelector:@selector(rootFolderView)]) {
        SBRootFolderView *v = [rfc rootFolderView];
        if (v) return v;
    }
    if ([rfc respondsToSelector:@selector(folderView)]) {
        return (SBRootFolderView *)[rfc folderView];
    }
    if ([rfc respondsToSelector:@selector(contentView)]) {
        return (SBRootFolderView *)[rfc contentView];
    }
    return nil;
}

static id CF3ReadIvarObject(id obj, const char *name) {
    if (!obj || !name) return nil;
    Ivar iv = class_getInstanceVariable(object_getClass(obj), name);
    if (!iv) return nil;
    return object_getIvar(obj, iv);
}

static void CF3SetIconLabelAlpha(SBIconView *iconView, CGFloat alpha) {
    if (!iconView) return;
    if ([iconView respondsToSelector:@selector(setIconLabelAlpha:)]) {
        [iconView setIconLabelAlpha:alpha];
    } else if ([iconView respondsToSelector:@selector(_applyIconLabelAlpha:)]) {
        [iconView _applyIconLabelAlpha:alpha];
    }
}

// ---------------- Folder grid layout (zero hot-path hooks) ----------------

static void CF3ApplyFolderGridLayout(void) {
    @try {
        SBRootFolderView *rfv = CF3RootFolderView();
        if (!rfv || ![rfv respondsToSelector:@selector(listLayoutProvider)]) return;
        id provider = [rfv listLayoutProvider];
        if (!provider || ![provider respondsToSelector:@selector(layoutForIconLocation:)]) return;
        id layout = [(SBHDefaultIconListLayoutProvider *)provider layoutForIconLocation:@"SBIconLocationFolder"];
        if (!layout || ![layout respondsToSelector:@selector(layoutConfiguration)]) return;
        SBIconListGridLayoutConfiguration *cfg = [(SBIconListFlowLayout *)layout layoutConfiguration];
        if (!cfg) return;

        NSUInteger wantCols = [CF3Prefs shared].columns;
        if (gConfiguredFolderCfg == cfg && gAppliedCols == wantCols) return;

        if (!gStockSaved || gConfiguredFolderCfg != cfg) {
            gStockCols = cfg.numberOfPortraitColumns ?: 3;
            gStockRows = cfg.numberOfPortraitRows ?: 3;
            gStockSaved = YES;
#ifdef RL_TWEAK_H
            rl_when_app_gone(cfg, @selector(setNumberOfPortraitColumns:), gStockCols);
            rl_when_app_gone(cfg, @selector(setNumberOfPortraitRows:), gStockRows);
            rl_when_app_gone(cfg, @selector(setNumberOfLandscapeColumns:), cfg.numberOfLandscapeColumns ?: gStockCols);
            rl_when_app_gone(cfg, @selector(setNumberOfLandscapeRows:), cfg.numberOfLandscapeRows ?: gStockRows);
#endif
        }

        cfg.numberOfPortraitColumns = wantCols;
        cfg.numberOfPortraitRows = MAX(gStockRows, (NSUInteger)4);
        cfg.numberOfLandscapeColumns = MAX(wantCols, (NSUInteger)4);
        cfg.numberOfLandscapeRows = MAX(gStockRows, (NSUInteger)3);
        cfg.portraitLayoutInsets = UIEdgeInsetsMake(4.0, 14.0, 10.0, 14.0);
        cfg.landscapeLayoutInsets = UIEdgeInsetsMake(4.0, 14.0, 10.0, 14.0);

        gConfiguredFolderCfg = cfg;
        gAppliedCols = wantCols;
        CF3_LOG(@"folder grid updated: %lu cols x %lu rows", (unsigned long)cfg.numberOfPortraitColumns, (unsigned long)cfg.numberOfPortraitRows);
    } @catch (NSException *e) {
        CF3_LOG(@"folder grid update failed: %@", e);
    }
}

// ---------------- Procedural Modern Mode rendering (zero external PNGs) ----------------

static UIVisualEffect *CF3MakeVisualEffect(CF3MaterialStyle style) {
    if (style == CF3MaterialGlass) {
        @try {
            Class glassCls = NSClassFromString(@"UIGlassEffect");
            if (glassCls) {
                id effect = [[glassCls alloc] init];
                if (effect) return (UIVisualEffect *)effect;
            }
        } @catch (NSException *e) {
            CF3_LOG(@"UIGlassEffect fallback: %@", e);
        }
    }
    UIBlurEffectStyle blurStyle = UIBlurEffectStyleSystemMaterial;
    switch (style) {
        case CF3MaterialThin:  blurStyle = UIBlurEffectStyleSystemThinMaterial; break;
        case CF3MaterialDark:  blurStyle = UIBlurEffectStyleSystemMaterialDark; break;
        case CF3MaterialLight: blurStyle = UIBlurEffectStyleSystemMaterialLight; break;
        case CF3MaterialAuto:
        case CF3MaterialGlass:
        default:               blurStyle = UIBlurEffectStyleSystemMaterial; break;
    }
    return [UIBlurEffect effectWithStyle:blurStyle];
}

static UIColor *CF3TitleColor(CF3LabelColorMode mode, CF3MaterialStyle material) {
    if (mode == CF3LabelColorWhite) return [UIColor whiteColor];
    if (mode == CF3LabelColorBlack) return [UIColor blackColor];
    if (material == CF3MaterialDark) return [UIColor whiteColor];
    if (material == CF3MaterialLight) return [UIColor blackColor];
    return [UIColor labelColor];
}

// Builds one continuous rounded-rectangle + rounded-tip triangle notch path (no seam between notch and body).
static UIBezierPath *CF3ModernFolderPath(CGSize size, CGFloat arrowCenterX, BOOL flipped) {
    CGFloat w = MAX(size.width, 60.0);
    CGFloat h = MAX(size.height, kCF3ArrowHeight + 2.0 * kCF3CornerRadius + 4.0);
    CGFloat r = MIN(kCF3CornerRadius, (h - kCF3ArrowHeight) * 0.45);
    CGFloat halfW = kCF3ArrowWidth * 0.5;
    CGFloat minAX = r + halfW + 4.0;
    CGFloat maxAX = w - r - halfW - 4.0;
    CGFloat ax = (maxAX > minAX) ? MAX(minAX, MIN(maxAX, arrowCenterX)) : (w * 0.5);

    UIBezierPath *p = [UIBezierPath bezierPath];
    if (!flipped) {
        // Notch on TOP edge pointing UP to y = 0; body from y = kCF3ArrowHeight to h
        CGFloat top = kCF3ArrowHeight;
        [p moveToPoint:CGPointMake(r, top)];
        [p addLineToPoint:CGPointMake(ax - halfW, top)];
        [p addLineToPoint:CGPointMake(ax - 2.5, 2.0)];
        [p addQuadCurveToPoint:CGPointMake(ax + 2.5, 2.0) controlPoint:CGPointMake(ax, 0.0)];
        [p addLineToPoint:CGPointMake(ax + halfW, top)];
        [p addLineToPoint:CGPointMake(w - r, top)];
        [p addArcWithCenter:CGPointMake(w - r, top + r) radius:r startAngle:(CGFloat)-M_PI_2 endAngle:0.0 clockwise:YES];
        [p addLineToPoint:CGPointMake(w, h - r)];
        [p addArcWithCenter:CGPointMake(w - r, h - r) radius:r startAngle:0.0 endAngle:(CGFloat)M_PI_2 clockwise:YES];
        [p addLineToPoint:CGPointMake(r, h)];
        [p addArcWithCenter:CGPointMake(r, h - r) radius:r startAngle:(CGFloat)M_PI_2 endAngle:(CGFloat)M_PI clockwise:YES];
        [p addLineToPoint:CGPointMake(0.0, top + r)];
        [p addArcWithCenter:CGPointMake(r, top + r) radius:r startAngle:(CGFloat)M_PI endAngle:(CGFloat)(3.0 * M_PI_2) clockwise:YES];
        [p closePath];
    } else {
        // Notch on BOTTOM edge pointing DOWN to y = h; body from y = 0 to h - kCF3ArrowHeight
        CGFloat bot = h - kCF3ArrowHeight;
        [p moveToPoint:CGPointMake(r, 0.0)];
        [p addLineToPoint:CGPointMake(w - r, 0.0)];
        [p addArcWithCenter:CGPointMake(w - r, r) radius:r startAngle:(CGFloat)-M_PI_2 endAngle:0.0 clockwise:YES];
        [p addLineToPoint:CGPointMake(w, bot - r)];
        [p addArcWithCenter:CGPointMake(w - r, bot - r) radius:r startAngle:0.0 endAngle:(CGFloat)M_PI_2 clockwise:YES];
        [p addLineToPoint:CGPointMake(ax + halfW, bot)];
        [p addLineToPoint:CGPointMake(ax + 2.5, h - 2.0)];
        [p addQuadCurveToPoint:CGPointMake(ax - 2.5, h - 2.0) controlPoint:CGPointMake(ax, h)];
        [p addLineToPoint:CGPointMake(ax - halfW, bot)];
        [p addLineToPoint:CGPointMake(r, bot)];
        [p addArcWithCenter:CGPointMake(r, bot - r) radius:r startAngle:(CGFloat)M_PI_2 endAngle:(CGFloat)M_PI clockwise:YES];
        [p addLineToPoint:CGPointMake(0.0, r)];
        [p addArcWithCenter:CGPointMake(r, r) radius:r startAngle:(CGFloat)M_PI endAngle:(CGFloat)(3.0 * M_PI_2) clockwise:YES];
        [p closePath];
    }
    return p;
}

static void CF3UpdateBackdropPath(CF3FolderState *st, CGSize size, CGFloat arrowCenterX, BOOL flipped) {
    if (!st.maskLayer || size.width < 40.0 || size.height < 40.0) return;
    if (fabs(st.lastPathSize.width - size.width) < 0.5 &&
        fabs(st.lastPathSize.height - size.height) < 0.5 &&
        fabs(st.lastArrowX - arrowCenterX) < 0.5 &&
        st.lastPathFlipped == flipped) {
        return;
    }
    UIBezierPath *path = CF3ModernFolderPath(size, arrowCenterX, flipped);
    CGPathRef cgPath = path.CGPath;
    CGRect b = CGRectMake(0.0, 0.0, size.width, size.height);
    st.maskLayer.frame = b;
    st.maskLayer.path = cgPath;
    if (st.borderLayer) {
        st.borderLayer.frame = b;
        st.borderLayer.path = cgPath;
    }
    st.lastPathSize = size;
    st.lastArrowX = arrowCenterX;
    st.lastPathFlipped = flipped;
}

// ---------------- Home Screen view shifting & clean restoration ----------------

static void CF3CaptureAndApplyHomeShift(CF3FolderState *st) {
    [st.savedViews removeAllObjects];
    SBRootFolderView *rfv = st.rootFolderView;
    if (!rfv) return;

    CGFloat H = st.wantedFrame.size.height;
    CGFloat shift = st.yShift;
    BOOL dimIcons = [CF3Prefs shared].dimIcons;
    CGFloat dimAlpha = dimIcons ? 0.45 : 1.0;

    SBIconListView *currentList = [rfv currentIconListView];
    Class iconViewCls = objc_getClass("SBIconView");
    if (currentList) {
        for (UIView *sub in currentList.subviews) {
            if (iconViewCls && ![sub isKindOfClass:iconViewCls]) continue;
            CF3SavedViewState *sv = [CF3SavedViewState new];
            sv.view = sub;
            sv.transform = sub.transform;
            sv.alpha = sub.alpha;
            [st.savedViews addObject:sv];

            CGFloat dy = 0.0;
            if (st.isInDock) {
                dy = -H;
            } else {
                CGRect r = [sub convertRect:sub.bounds toView:rfv];
                dy = shift;
                if (CGRectGetMidY(r) > CGRectGetMaxY(st.originIconRect) + 4.0) {
                    dy += H;
                }
            }
            sub.transform = CGAffineTransformConcat(sv.transform, CGAffineTransformMakeTranslation(0.0, dy));
            if (sub != st.folderIconView) {
                sub.alpha = dimAlpha;
            }
        }
    }

    UIView *dockView = [rfv respondsToSelector:@selector(dockView)] ? [rfv dockView] : nil;
    if (!st.isInDock && dockView) {
        CF3SavedViewState *sv = [CF3SavedViewState new];
        sv.view = dockView;
        sv.transform = dockView.transform;
        sv.alpha = dockView.alpha;
        [st.savedViews addObject:sv];
        dockView.transform = CGAffineTransformConcat(sv.transform, CGAffineTransformMakeTranslation(0.0, H + shift));
        if (dimIcons) dockView.alpha = 0.65;
    } else if (st.isInDock) {
        SBIconListView *dockList = [rfv respondsToSelector:@selector(dockListView)] ? [rfv dockListView] : nil;
        if (dockList) {
            for (UIView *sub in dockList.subviews) {
                if (iconViewCls && ![sub isKindOfClass:iconViewCls]) continue;
                if (sub == st.folderIconView) continue;
                CF3SavedViewState *sv = [CF3SavedViewState new];
                sv.view = sub;
                sv.transform = sub.transform;
                sv.alpha = sub.alpha;
                [st.savedViews addObject:sv];
                sub.alpha = dimAlpha;
            }
        }
    }

    UIView *scrollAccessory = [rfv respondsToSelector:@selector(scrollAccessoryView)] ? [rfv scrollAccessoryView] : nil;
    if (scrollAccessory) {
        CF3SavedViewState *sv = [CF3SavedViewState new];
        sv.view = scrollAccessory;
        sv.transform = scrollAccessory.transform;
        sv.alpha = scrollAccessory.alpha;
        [st.savedViews addObject:sv];
        scrollAccessory.alpha = 0.0;
    }

    CF3SetIconLabelAlpha(st.folderIconView, 0.0);
}

static void CF3RestoreHomeShift(CF3FolderState *st) {
    for (CF3SavedViewState *sv in st.savedViews) {
        @try {
            sv.view.transform = sv.transform;
            sv.view.alpha = sv.alpha;
        } @catch (NSException *e) {}
    }
    CF3SetIconLabelAlpha(st.folderIconView, 1.0);
}

// ---------------- CSClassicFolderView : SBFloatyFolderView ----------------

%group CF3Hooks

%subclass CSClassicFolderView : SBFloatyFolderView

- (instancetype)initWithConfiguration:(id)configuration {
    self = %orig;
    if (self) {
        @try {
            [self cf3_setupViews];
        } @catch (NSException *e) {
            CF3_LOG(@"initWithConfiguration setup error: %@", e);
        }
    }
    return self;
}

%new
- (void)cf3_setupViews {
    CF3FolderState *st = CF3StateForView(self, YES);
    if (st.viewsSetup) return;
    st.viewsSetup = YES;

    CF3Prefs *prefs = [CF3Prefs shared];

    UIView *scalingView = [self respondsToSelector:@selector(scalingView)] ? [self scalingView] : nil;
    if (!scalingView) scalingView = CF3ReadIvarObject(self, "_scalingView");
    UIView *host = scalingView ?: (UIView *)self;

    // Hide stock iOS 27 big-square folder chrome
    UIView *scrollClip = CF3ReadIvarObject(self, "_scrollClipView");
    if (scrollClip) {
        scrollClip.hidden = YES;
        scrollClip.alpha = 0.0;
    }
    UIView *stockTitle = [self respondsToSelector:@selector(_titleTextField)] ? [self _titleTextField] : CF3ReadIvarObject(self, "_titleTextField");
    if (stockTitle) {
        stockTitle.hidden = YES;
        stockTitle.alpha = 0.0;
    }

    UIView *containerView = [[UIView alloc] initWithFrame:CGRectZero];
    containerView.clipsToBounds = YES;
    containerView.backgroundColor = [UIColor clearColor];
    st.containerView = containerView;

    // Rigid inner holder so opening/closing from Dock unzips cleanly from the bottom notch
    UIView *contentHolder = [[UIView alloc] initWithFrame:CGRectZero];
    contentHolder.backgroundColor = [UIColor clearColor];
    st.contentHolder = contentHolder;
    [containerView addSubview:contentHolder];

    UIVisualEffectView *backdropView = [[UIVisualEffectView alloc] initWithEffect:CF3MakeVisualEffect(prefs.materialStyle)];
    backdropView.clipsToBounds = YES;
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    backdropView.layer.mask = maskLayer;
    st.backdropView = backdropView;
    st.maskLayer = maskLayer;
    [contentHolder addSubview:backdropView];

    CAShapeLayer *borderLayer = [CAShapeLayer layer];
    borderLayer.fillColor = nil;
    borderLayer.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.22].CGColor;
    borderLayer.lineWidth = 0.75;
    [contentHolder.layer addSublayer:borderLayer];
    st.borderLayer = borderLayer;

    NSString *folderName = [[self folder] displayName] ?: @"";
    UIColor *titleColor = CF3TitleColor(prefs.labelColorMode, prefs.materialStyle);

    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    titleLabel.text = folderName;
    titleLabel.textColor = titleColor;
    titleLabel.font = [UIFont systemFontOfSize:20.0 weight:UIFontWeightSemibold];
    st.titleLabel = titleLabel;
    [contentHolder addSubview:titleLabel];

    UITextField *editField = [[UITextField alloc] initWithFrame:CGRectZero];
    editField.text = folderName;
    editField.textColor = titleColor;
    editField.font = [UIFont systemFontOfSize:20.0 weight:UIFontWeightSemibold];
    editField.backgroundColor = [UIColor colorWithWhite:(prefs.labelColorMode == CF3LabelColorBlack ? 0.0 : 1.0) alpha:0.18];
    editField.layer.cornerRadius = 8.0;
    editField.clipsToBounds = YES;
    editField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 10, 1)];
    editField.leftViewMode = UITextFieldViewModeAlways;
    editField.clearButtonMode = UITextFieldViewModeAlways;
    editField.returnKeyType = UIReturnKeyDone;
    editField.alpha = 0.0;

    CF3TextFieldDelegate *tfDel = [CF3TextFieldDelegate new];
    tfDel.folderView = self;
    tfDel.titleLabel = titleLabel;
    st.textFieldDelegate = tfDel;
    editField.delegate = tfDel;
    st.editField = editField;
    [contentHolder addSubview:editField];

    UIScrollView *scrollView = [self scrollView];
    if (scrollView) {
        scrollView.clipsToBounds = YES;
        scrollView.showsHorizontalScrollIndicator = NO;
        [contentHolder addSubview:scrollView];
    }

    SBIconListPageControl *pageControl = [self pageControl];
    if (pageControl) {
        [contentHolder addSubview:pageControl];
    }

    [host addSubview:containerView];
}

%new
- (BOOL)cf3_isOpen {
    CF3FolderState *st = CF3StateForView(self, NO);
    return st ? st.isOpen : NO;
}

- (double)_pageWidth {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st && st.wantedFrame.size.width > 1.0) {
        return st.wantedFrame.size.width;
    }
    return %orig;
}

- (double)_pageSpacing {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st && st.viewsSetup) {
        return 0.0;
    }
    return %orig;
}

- (CGRect)_iconListFrameForPageRect:(CGRect)pageRect atIndex:(NSUInteger)index {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st && st.viewsSetup) {
        return pageRect;
    }
    return %orig;
}

- (void)_layoutSubviews {
    // Suppress stock SBFloatyFolderView square layout so it never pulls scrollView back into _scrollClipView.
}

- (void)layoutSubviews {
    %orig;
    @try {
        [self cf3_layoutFolder];
    } @catch (NSException *e) {
        CF3_LOG(@"layoutSubviews error: %@", e);
    }
}

%new
- (void)cf3_layoutFolder {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (!st || !st.containerView || !st.contentHolder) return;

    // Keep stock chrome hidden
    UIView *scrollClip = CF3ReadIvarObject(self, "_scrollClipView");
    if (scrollClip && !scrollClip.hidden) { scrollClip.hidden = YES; scrollClip.alpha = 0.0; }
    UIView *stockTitle = [self respondsToSelector:@selector(_titleTextField)] ? [self _titleTextField] : nil;
    if (stockTitle && !stockTitle.hidden) { stockTitle.hidden = YES; stockTitle.alpha = 0.0; }

    CGRect bounds = self.bounds;
    if (bounds.size.width < 1.0 || bounds.size.height < 1.0) {
        bounds = UIScreen.mainScreen.bounds;
    }

    NSUInteger cols = MAX((NSUInteger)1, [CF3Prefs shared].columns);
    NSUInteger maxRows = 1;
    NSArray<SBIconListView *> *lists = [self iconListViews];
    if ([self isEditing]) {
        maxRows = 4;
    } else {
        for (SBIconListView *lv in lists) {
            NSUInteger cnt = 0;
            SBIconListModel *m = [lv respondsToSelector:@selector(model)] ? [lv model] : nil;
            if (m && [m respondsToSelector:@selector(numberOfIcons)]) {
                cnt = [m numberOfIcons];
            } else {
                cnt = [[lv visibleIcons] count];
            }
            NSUInteger r = (cnt > 0) ? ((cnt + cols - 1) / cols) : 1;
            if (r > 4) r = 4;
            if (r > maxRows) maxRows = r;
        }
    }

    BOOL showPageDots = (lists.count > 1);
    CGFloat rowHeight = (maxRows == 1) ? 88.0 : 94.0;
    CGFloat horizontalMargin = (bounds.size.width > 500.0) ? 40.0 : 11.0;
    CGFloat panelW = bounds.size.width - horizontalMargin * 2.0;
    CGFloat dotsH = showPageDots ? kCF3PageDotsHeight : 0.0;
    CGFloat panelH = kCF3ArrowHeight + kCF3TitleAreaHeight + (rowHeight * (CGFloat)maxRows) + dotsH + kCF3BottomPadding;

    // Clamp max height so folder always fits comfortably on screen
    UIEdgeInsets safe = self.safeAreaInsets;
    CGFloat maxAllowedH = bounds.size.height - safe.top - safe.bottom - 130.0;
    if (maxAllowedH > 180.0 && panelH > maxAllowedH) {
        panelH = maxAllowedH;
    }

    CGFloat yPos = 0.0;
    CGFloat yShift = 0.0;
    if (st.isInDock) {
        UIView *dockView = (st.rootFolderView && [st.rootFolderView respondsToSelector:@selector(dockView)]) ? [st.rootFolderView dockView] : nil;
        CGFloat dockTop = dockView ? dockView.frame.origin.y : (bounds.size.height - safe.bottom - 96.0);
        yPos = dockTop - panelH - 4.0;
        if (yPos < safe.top + 8.0) yPos = safe.top + 8.0;
    } else {
        yPos = CGRectGetMaxY(st.originIconRect) + 8.0;
        if (yPos < safe.top + 60.0) yPos = safe.top + 60.0;
        CGFloat bottomLimit = bounds.size.height - safe.bottom - 16.0;
        if (yPos + panelH > bottomLimit) {
            yShift = bottomLimit - (yPos + panelH);
        }
    }

    CGRect wanted = CGRectMake(horizontalMargin, yPos, panelW, panelH);
    st.wantedFrame = wanted;
    st.yShift = yShift;

    CGRect openFrame = wanted;
    openFrame.origin.y += yShift;

    CGRect targetContainerFrame = openFrame;
    if (!st.isOpen) {
        // Start/end drawer cleanly attached to the unshifted icon edge
        targetContainerFrame = wanted;
        if (st.isInDock) {
            targetContainerFrame.origin.y = CGRectGetMaxY(wanted);
        }
        targetContainerFrame.size.height = 0.0;
    }
    st.containerView.frame = targetContainerFrame;
    st.containerView.clipsToBounds = (st.magnificationFraction == 0.0);

    CGFloat holderY = st.isInDock ? (targetContainerFrame.size.height - openFrame.size.height) : 0.0;
    st.contentHolder.frame = CGRectMake(0.0, holderY, openFrame.size.width, openFrame.size.height);
    st.backdropView.frame = st.contentHolder.bounds;

    CGFloat arrowX = CGRectGetMidX(st.originIconRect) - openFrame.origin.x;
    CF3UpdateBackdropPath(st, openFrame.size, arrowX, st.isInDock);

    CGFloat bodyTop = st.isInDock ? 0.0 : kCF3ArrowHeight;
    CGRect titleFrame = CGRectMake(20.0, bodyTop + 10.0, openFrame.size.width - 40.0, 26.0);
    st.titleLabel.frame = titleFrame;
    st.editField.frame = CGRectMake(12.0, bodyTop + 6.0, openFrame.size.width - 24.0, 34.0);

    UIScrollView *scrollView = [self scrollView];
    if (scrollView) {
        if (scrollView.superview != st.contentHolder) {
            [st.contentHolder addSubview:scrollView];
        }
        CGFloat scrollTop = bodyTop + kCF3TitleAreaHeight;
        CGFloat scrollH = MAX(60.0, openFrame.size.height - kCF3ArrowHeight - kCF3TitleAreaHeight - dotsH - kCF3BottomPadding);
        CGRect scrollFrame = CGRectMake(0.0, scrollTop, openFrame.size.width, scrollH);
        scrollView.frame = scrollFrame;
        scrollView.contentSize = CGSizeMake(openFrame.size.width * MAX((NSUInteger)1, lists.count), scrollH);

        BOOL frameChanged = !CGRectEqualToRect(st.lastScrollFrame, scrollFrame);
        st.lastScrollFrame = scrollFrame;
        for (NSUInteger i = 0; i < lists.count; i++) {
            SBIconListView *lv = lists[i];
            CGRect lf = CGRectMake((CGFloat)i * openFrame.size.width, 0.0, openFrame.size.width, scrollH);
            if (!CGRectEqualToRect(lv.frame, lf)) {
                lv.frame = lf;
            }
            if (frameChanged) {
                [lv setIconsNeedLayout];
                [lv layoutIconsNow];
            }
        }
    }

    SBIconListPageControl *pc = [self pageControl];
    if (pc) {
        pc.hidden = !showPageDots;
        if (showPageDots) {
            if (pc.superview != st.contentHolder) [st.contentHolder addSubview:pc];
            CGFloat pcY = openFrame.size.height - (st.isInDock ? kCF3ArrowHeight : 0.0) - kCF3BottomPadding - kCF3PageDotsHeight + 2.0;
            pc.frame = CGRectMake(0.0, pcY, openFrame.size.width, kCF3PageDotsHeight);
        }
    }
}

%new
- (void)cf3_openFolderAnimated:(BOOL)animated controller:(SBFolderController *)controller iconView:(SBIconView *)iconView completion:(void (^)(BOOL finished))completion {
    CF3FolderState *st = CF3StateForView(self, YES);
    if (st.isOpen) {
        if (completion) completion(YES);
        return;
    }

    // Ensure no stale open folder state remains
    if (gActiveFolderView && gActiveFolderView != self) {
        [gActiveFolderView cf3_closeFolderAnimated:NO completion:nil];
    }
    gActiveFolderView = self;

    CF3ApplyFolderGridLayout();
    [self cf3_setupViews];

    SBRootFolderView *rfv = CF3RootFolderView();
    st.folderController = controller;
    st.folderIconView = iconView;
    st.rootFolderView = rfv;
    st.isInDock = [[iconView location] containsString:@"Dock"];
    st.originIconRect = (iconView && rfv) ? [iconView convertRect:iconView.bounds toView:rfv] : CGRectMake(20, 200, 60, 60);

    // Refresh title & style in case settings changed
    CF3Prefs *prefs = [CF3Prefs shared];
    NSString *name = [[self folder] displayName] ?: @"";
    st.titleLabel.text = name;
    st.editField.text = name;
    UIColor *tc = CF3TitleColor(prefs.labelColorMode, prefs.materialStyle);
    st.titleLabel.textColor = tc;
    st.editField.textColor = tc;
    st.backdropView.effect = CF3MakeVisualEffect(prefs.materialStyle);

    // Lay out initial closed state (height = 0) before animating open
    st.isOpen = NO;
    [self cf3_layoutFolder];

    UIView *scalingView = [self respondsToSelector:@selector(scalingView)] ? [self scalingView] : nil;
    UIView *host = scalingView ?: (UIView *)self;
    self.superview.clipsToBounds = NO;

    if (prefs.blurWallpaper && !st.wallBlurView) {
        UIVisualEffectView *blur = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterial]];
        blur.frame = self.bounds;
        blur.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        blur.alpha = 0.0;
        blur.userInteractionEnabled = NO;
        [host insertSubview:blur belowSubview:st.containerView];
        st.wallBlurView = blur;
    }

    if (!st.gestureView) {
        UIView *gv = [[UIView alloc] initWithFrame:self.bounds];
        gv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        gv.backgroundColor = [UIColor clearColor];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(cf3_handleDismissTap:)];
        tap.numberOfTapsRequired = 1;
        tap.numberOfTouchesRequired = 1;
        [gv addGestureRecognizer:tap];
        [host insertSubview:gv belowSubview:st.containerView];
        st.gestureView = gv;
    }

    st.isOpen = YES;
    CGFloat duration = animated ? (0.30 * prefs.speedMultiplier) : 0.0;

    void (^applyOpen)(void) = ^{
        CF3CaptureAndApplyHomeShift(st);
        [self cf3_layoutFolder];
        if (st.wallBlurView) st.wallBlurView.alpha = 0.85;
    };

    if (duration > 0.001) {
        [UIView animateWithDuration:duration delay:0.0 options:UIViewAnimationOptionCurveEaseInOut animations:applyOpen completion:completion];
    } else {
        applyOpen();
        if (completion) completion(YES);
    }
}

%new
- (void)cf3_closeFolderAnimated:(BOOL)animated completion:(void (^)(BOOL finished))completion {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (!st || !st.isOpen || st.isClosing) {
        if (completion) completion(YES);
        return;
    }

    st.isOpen = NO;
    st.isClosing = YES;
    if (gActiveFolderView == self) gActiveFolderView = nil;

    [self endEditing:YES];
    CGFloat duration = animated ? (0.26 * [CF3Prefs shared].speedMultiplier) : 0.0;

    void (^applyClose)(void) = ^{
        [self cf3_layoutFolder];
        CF3RestoreHomeShift(st);
        if (st.wallBlurView) st.wallBlurView.alpha = 0.0;
    };

    void (^cleanup)(BOOL) = ^(BOOL finished) {
        self.superview.clipsToBounds = YES;
        [st.gestureView removeFromSuperview];
        st.gestureView = nil;
        [st.wallBlurView removeFromSuperview];
        st.wallBlurView = nil;
        st.textFieldDelegate.folderView = nil;
        st.textFieldDelegate.titleLabel = nil;
        [st.savedViews removeAllObjects];
        st.isClosing = NO;
        [gStates removeObjectForKey:self];
        if (completion) completion(finished);
    };

    if (duration > 0.001) {
        [UIView animateWithDuration:duration delay:0.0 options:UIViewAnimationOptionCurveEaseInOut animations:applyClose completion:cleanup];
    } else {
        applyClose();
        cleanup(YES);
    }
}

%new
- (void)cf3_handleDismissTap:(UITapGestureRecognizer *)gesture {
    @try {
        CF3FolderState *st = CF3StateForView(self, NO);
        SBFolderController *fc = st.folderController;
        SBFolderController *parent = [fc outerFolderController];
        if ([self isEditing] && [parent respondsToSelector:@selector(folderControllerShouldEndEditing:)]) {
            [parent folderControllerShouldEndEditing:fc];
            return;
        }
        if (parent && [parent respondsToSelector:@selector(popFolderAnimated:completion:)]) {
            [parent popFolderAnimated:YES completion:nil];
        } else {
            SBHIconManager *im = CF3IconManager();
            if (im && [im respondsToSelector:@selector(closeFolderAnimated:withCompletion:)]) {
                [im closeFolderAnimated:YES withCompletion:nil];
            }
        }
    } @catch (NSException *e) {
        CF3_LOG(@"dismiss tap error: %@", e);
    }
}

- (void)setEditing:(BOOL)editing animated:(BOOL)animated {
    %orig;
    CF3FolderState *st = CF3StateForView(self, NO);
    if (!st || !st.contentHolder) return;
    [st.contentHolder bringSubviewToFront:st.editField];
    if (editing) {
        st.editField.text = [[self folder] displayName] ?: @"";
    }
    CGFloat dur = animated ? 0.25 : 0.0;
    [UIView animateWithDuration:dur animations:^{
        st.titleLabel.alpha = editing ? 0.0 : 1.0;
        st.editField.alpha = editing ? 1.0 : 0.0;
        [self cf3_layoutFolder];
    } completion:^(BOOL finished) {
        if (!editing) [self endEditing:YES];
    }];
}

- (void)setBackgroundAlpha:(CGFloat)alpha {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st) {
        st.backdropView.alpha = alpha;
        st.titleLabel.alpha = [self isEditing] ? 0.0 : alpha;
        st.borderLayer.opacity = (float)alpha;
    }
}

- (void)fadeContentForMagnificationFraction:(CGFloat)magnificationFraction {
    %orig;
    CF3FolderState *st = CF3StateForView(self, NO);
    if (!st) return;
    st.magnificationFraction = magnificationFraction;
    CGFloat a = 1.0 - magnificationFraction;
    st.backdropView.alpha = a;
    st.titleLabel.alpha = [self isEditing] ? 0.0 : a;
    st.borderLayer.opacity = (float)a;
    st.containerView.clipsToBounds = (magnificationFraction == 0.0);
}

- (BOOL)locationCountsAsInsideFolder:(CGPoint)location {
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st && st.containerView) {
        CGRect expanded = CGRectInset(st.containerView.frame, -10.0, -10.0);
        return CGRectContainsPoint(expanded, location);
    }
    return %orig;
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    %orig;
    CF3FolderState *st = CF3StateForView(self, NO);
    if (st && st.isOpen) {
        [self cf3_layoutFolder];
    }
}

- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate {
    %orig;
    if (!decelerate) {
        CF3FolderState *st = CF3StateForView(self, NO);
        if (st && st.isOpen) {
            [self cf3_layoutFolder];
        }
    }
}

%end

// ---------------- SBFloatyFolderController: use CSClassicFolderView ----------------

%hook SBFloatyFolderController

+ (Class)_contentViewClass {
    return gCF3FolderViewClass ?: %orig;
}

%end

// ---------------- SBFolderController: open / close lifecycle ----------------

%hook SBFolderController

- (void)pushFolderIcon:(SBFolderIcon *)folderIcon location:(NSString *)location animated:(BOOL)animated completion:(void (^)(BOOL finished))completion {
    // Only replace Root and Dock folders; leave App Library pods & other folders untouched.
    BOOL isHomeOrDock = [location containsString:@"Root"] || [location containsString:@"Dock"];
    if (!folderIcon || !isHomeOrDock || ![self shouldOpenFolderIcon:folderIcon] ||
        ![self respondsToSelector:@selector(pushNestedViewController:animated:withCompletion:)]) {
        %orig;
        return;
    }

    SBFolder *folder = [folderIcon folder];
    Class fcClass = [self controllerClassForFolder:folder];
    Class floatyCls = objc_getClass("SBFloatyFolderController");
    if (!fcClass || (floatyCls && ![fcClass isSubclassOfClass:floatyCls])) {
        %orig;
        return;
    }

    @try {
        Class cfgClass = [fcClass configurationClass];
        SBFolderControllerConfiguration *cfg = (SBFolderControllerConfiguration *)[[cfgClass alloc] init];
        cfg.folder = folder;
        cfg.originatingIconLocation = location;
        [self configureInnerFolderControllerConfiguration:cfg];

        SBFolderController *inner = [(SBFolderController *)[fcClass alloc] initWithConfiguration:cfg];
        SBIconView *tappedIconView = [self respondsToSelector:@selector(firstIconViewForIcon:)] ? [self firstIconViewForIcon:folderIcon] : nil;

        [self pushNestedViewController:inner animated:NO withCompletion:^(BOOL finished) {
            @try {
                UIView *fv = [inner respondsToSelector:@selector(folderView)] ? (UIView *)[inner folderView] : [inner contentView];
                SBIconView *fiv = inner.folderIconView ?: tappedIconView;
                if ([fv respondsToSelector:@selector(cf3_openFolderAnimated:controller:iconView:completion:)]) {
                    [(CSClassicFolderView *)fv cf3_openFolderAnimated:animated controller:inner iconView:fiv completion:completion];
                    return;
                }
            } @catch (NSException *e) {
                CF3_LOG(@"open completion error: %@", e);
            }
            if (completion) completion(finished);
        }];
    } @catch (NSException *e) {
        CF3_LOG(@"pushFolderIcon fallback to stock: %@", e);
        %orig;
    }
}

- (void)popFolderAnimated:(BOOL)animated completion:(void (^)(BOOL finished))completion {
    SBFolderController *inner = [self innerFolderController];
    if (!inner) {
        %orig;
        return;
    }
    if ([inner innerFolderController] != nil) {
        [inner popFolderAnimated:animated completion:completion];
        return;
    }

    UIView *fv = [inner respondsToSelector:@selector(folderView)] ? (UIView *)[inner folderView] : [inner contentView];
    if ([fv respondsToSelector:@selector(cf3_isOpen)] && [(CSClassicFolderView *)fv cf3_isOpen]) {
        [(CSClassicFolderView *)fv cf3_closeFolderAnimated:animated completion:^(BOOL finished) {
            [self popNestedViewControllerAnimated:NO withCompletion:completion];
        }];
        return;
    }
    %orig;
}

- (void)popNestedViewControllerAnimated:(BOOL)animated withCompletion:(void (^)(BOOL finished))completion {
    SBFolderController *inner = [self innerFolderController];
    %orig;
    if (inner && inner != [self innerFolderController]) {
        UIView *fv = [inner respondsToSelector:@selector(folderView)] ? (UIView *)[inner folderView] : [inner contentView];
        if ([fv respondsToSelector:@selector(cf3_isOpen)] && [(CSClassicFolderView *)fv cf3_isOpen]) {
            [(CSClassicFolderView *)fv cf3_closeFolderAnimated:NO completion:nil];
        }
    }
}

- (BOOL)_homescreenAndDockShouldFade {
    return NO;
}

- (void)viewWillTransitionToSize:(CGSize)size forOperation:(NSInteger)operation withTransitionCoordinator:(id)coordinator {
    %orig;
    SBIconView *iconView = [self folderIconView];
    if (iconView && [iconView respondsToSelector:@selector(setAllIconElementsButLabelHidden:)]) {
        [iconView setAllIconElementsButLabelHidden:NO];
    }
}

- (void)prepareToLaunchTappedIcon:(SBIcon *)icon completionHandler:(id)completion {
    %orig;
    if ([CF3Prefs shared].autoCloseFolders && [self isKindOfClass:objc_getClass("SBFloatyFolderController")] && [self isOpen]) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            SBHIconManager *im = CF3IconManager();
            if (im && [im respondsToSelector:@selector(closeFolderAnimated:withCompletion:)]) {
                [im closeFolderAnimated:YES withCompletion:nil];
            }
        });
    }
}

%end

// ---------------- SBFolderContainerView: suppress default full-screen folder dim/blur ----------------

%hook SBFolderContainerView

- (void)layoutSubviews {
    %orig;
    if (gCF3FolderViewClass && [self.folderView isKindOfClass:gCF3FolderViewClass]) {
        self.backgroundView.alpha = 0.0;
    }
}

%end

%end // CF3Hooks

// ---------------- Constructor ----------------

%ctor {
    @autoreleasepool {
        if (!objc_getClass("SBFloatyFolderView") || !objc_getClass("SBFloatyFolderController")) {
            CF3_LOG(@"SBFloatyFolder classes not found - skipping");
            return;
        }

        [CF3Prefs shared];
        %init(CF3Hooks);
        gCF3FolderViewClass = objc_getClass("CSClassicFolderView");

        CF3_LOG(@"Modern mode initialized (class=%@, cols=%lu, style=%ld)",
                gCF3FolderViewClass ? @"CSClassicFolderView" : @"MISSING",
                (unsigned long)[CF3Prefs shared].columns,
                (long)[CF3Prefs shared].materialStyle);

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            CF3ApplyFolderGridLayout();
        });

#ifdef RL_TWEAK_H
        rl_pref_changed("ClassicFolders3", ^{
            [[CF3Prefs shared] reload];
            CF3ApplyFolderGridLayout();
        });
#endif
    }
}
