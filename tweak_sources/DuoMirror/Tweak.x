// DuoMirror - the two-display iPhone (iPhone19,4, iOS 27.1) for the left hand, and Reachability.
//
// 1. The dock. On this phone the dock is the floating dock, a vertical strip on the right edge under the status
//    cluster (bell, clock, battery ring). SpringBoard can put it on any edge itself:
//        -[SBFloatingDockController setDockEdge:animated:]     (UIRectEdge; right = 8 is what the phone ships with)
//        -[SBRootFolderView setDockEdge:]                      (the home screen pages follow)
//    Both are asked for the left edge (2). Nothing is hooked: the values are looked at again every few seconds, on
//    the views found once, because SpringBoard sets the edge anew now and then (unlock, the other display).
//
// 2. The icon grid. On the cover display the pages keep a column free on the right for the cluster and the dock
//    (list layout insets {54, 27, 70, 115}). With the dock on the left, the left inset has to take the dock and the
//    right one still the cluster, which stays where it is - so does the Dynamic Island. The four columns move
//    closer together; rows and icon count stay, so no icon changes its page.
//
// 3. Reachability, as iOS 27.3 gives it to this phone (27.1 has none for it: no window scene has an
//    SBReachabilityController, and -initWithWindowScene: returns nil even after -[SBReachabilitySettings
//    setAllowOnAllDevices:]). In 27.3 it is on the cover display with the phone closed, and it moves the screen
//    sideways: a short swipe to the left at the left edge moves the content to the left, a short swipe to the right
//    at the right edge moves it to the right, so the far side comes under the thumb; what the content leaves is
//    black; a tap there, or the opposite swipe, brings it back. Numbers from 27.3's SpringBoard (24C65):
//        offset       x = -152 pt / +152 pt, y = +24 pt          (_horizontalReachabilityOffsetForDirection:)
//        transform    that translation, then a scale of 0.84     (_reachabilityAffineTransformForOffset:)
//        swipe zone   75 pt from the side edge, not the top 84 pt or the bottom 44 pt   (SBReachabilitySettings)
//        returns      after 8 s by itself                        (reachabilityDefaultKeepAlive)
//    Here the transform is put on the windows of the cover display's scene. The trigger is not 27.3's swipe (see
//    dmReachability) but two taps on a side edge; the screen goes to the side that was tapped. "Down" in the
//    settings is the form of other iPhones.
//
// Settings: the app's "Tweaks" tab (jinsb/Prefs.m).
#import <UIKit/UIKit.h>

@interface NSObject (DuoMirrorPrivate)
- (id)floatingDockController;                           // SBWindowScene
- (id)reachabilityController;
- (NSUInteger)dockEdge;                                  // SBFloatingDockController, SBRootFolderView
- (void)setDockEdge:(NSUInteger)edge animated:(BOOL)animated;
- (void)setDockEdge:(NSUInteger)edge;
- (NSArray *)iconListViews;                              // SBFolderView
- (id)layout;                                            // SBIconListView
- (id)layoutConfiguration;                               // SBIconListFlowLayout
- (UIEdgeInsets)portraitLayoutInsets;                    // SBIconListGridLayoutConfiguration
- (void)setPortraitLayoutInsets:(UIEdgeInsets)insets;
- (void)setIconsNeedLayout;
- (void)layoutIconsNow;
+ (id)rootSettings;                                      // SBReachabilityDomain
- (BOOL)allowOnAllDevices;                               // SBReachabilitySettings
- (void)setAllowOnAllDevices:(BOOL)allow;
- (double)yOffsetFactor;
- (void)setYOffsetFactor:(double)factor;
- (double)reachabilityDefaultKeepAlive;
- (void)setReachabilityDefaultKeepAlive:(double)seconds;
- (id)initWithWindowScene:(id)scene;                     // SBReachabilityController
- (BOOL)reachabilityEnabled;
- (void)setReachabilityEnabled:(BOOL)enabled;
- (BOOL)reachabilityModeActive;
- (void)toggleReachability;
- (void)deactivateReachability;
- (NSInteger)currentPageIndex;                           // SBFolderView
- (BOOL)setCurrentPageIndex:(NSInteger)index animated:(BOOL)animated;
@end

@interface UIWindow (DuoMirrorTap)
- (void)dm_reachTapped:(id)gesture;
- (void)dm_reachEdgeTapped:(UIGestureRecognizer *)gesture;
- (void)dm_reachGo:(NSInteger)direction;
@end

#define DM "DuoMirror"
#define DM_LEFT  2          // UIRectEdgeLeft
#define DM_RIGHT 8          // UIRectEdgeRight
#define DM_TAG   0x444D52   // of this tweak's own windows

static dispatch_source_t dmTimer;
static NSArray *dmDocks, *dmRoots, *dmStatus; static CFAbsoluteTime dmSearched;
static NSMapTable *dmStockInsets;           // layout configuration -> the insets it came with

static BOOL dmSameInsets(UIEdgeInsets a, UIEdgeInsets b) {
    return fabs(a.top - b.top) < 0.5 && fabs(a.left - b.left) < 0.5 && fabs(a.bottom - b.bottom) < 0.5 && fabs(a.right - b.right) < 0.5;
}

// The room the status cluster needs at the right edge of that window scene's screen (0 = none found there).
static CGFloat dmClusterWidth(id scene, CGFloat screenWidth) {
    for (UIView *fg in dmStatus) {
        @try {
            UIWindow *w = fg.window; if (!w || w.windowScene != scene || w.hidden) continue;
            CGRect f = [fg convertRect:fg.bounds toView:nil];
            if (f.size.width > 0 && f.size.width < 140 && CGRectGetMaxX(f) > screenWidth - 4) return screenWidth - f.origin.x;
        } @catch (NSException *e) {}
    }
    return 0;
}

static void dmGrid(UIView *root, BOOL left) {
    UIWindow *window = root.window; if (!window) return;
    CGRect screen = window.bounds; if (screen.size.width > screen.size.height) return;       // the pages of the wide display are placed by the root folder view itself
    BOOL move = left && rl_pref_bool(DM, "moveGrid");
    NSMutableSet *seen = [NSMutableSet set];
    for (UIView *list in [root iconListViews]) {
        @try {
            id config = [[list layout] layoutConfiguration]; if (!config) continue;
            NSValue *token = [NSValue valueWithNonretainedObject:config];
            if ([seen containsObject:token]) continue; [seen addObject:token];            // (the pages share one configuration)
            UIEdgeInsets now = [config portraitLayoutInsets];
            NSValue *kept = [dmStockInsets objectForKey:config];
            if (!kept) {
                if (now.right - now.left < 40) continue;                                  // no column kept free on the right: not this kind of page
                kept = [NSValue valueWithUIEdgeInsets:now]; [dmStockInsets setObject:kept forKey:config];
            }
            UIEdgeInsets stock = kept.UIEdgeInsetsValue, want = stock;
            if (move) {
                CGFloat cluster = dmClusterWidth(window.windowScene, screen.size.width);
                want.left = stock.right - 15;                                             // the dock's column, as far from its edge as it was on the right
                want.right = MAX(stock.left, (cluster > 0 ? cluster : 88) + 4);
            }
            if (dmSameInsets(now, want)) continue;
            [config setPortraitLayoutInsets:want];
            for (UIView *l in [root iconListViews]) { [l setIconsNeedLayout]; [l layoutIconsNow]; }
            NSLog(@"[DuoMirror] grid insets {%.0f, %.0f, %.0f, %.0f} -> {%.0f, %.0f, %.0f, %.0f}", now.top, now.left, now.bottom, now.right, want.top, want.left, want.bottom, want.right);
        } @catch (NSException *e) { NSLog(@"[DuoMirror] grid: %@", e); }
    }
}

// ---- Reachability ----
#define DM_SLIDE_X 152.0            // iOS 27.3: horizontalSlideDistance
#define DM_SLIDE_Y 24.0             //           verticalSlideDistance
#define DM_SCALE   0.84             //           horizontalScale
#define DM_EDGE    75.0             //           horizontalActivationEdgeWidth
#define DM_TOP     84.0             //           horizontalActivationTopInset
#define DM_BOTTOM  44.0             //           horizontalActivationBottomInset
static NSArray *dmMoved;                    // the windows that have the transform now
static int dmMovedDirection;                // -1 towards the left, +1 towards the right, 0 down
static UIWindow *dmCatcher;                 // over the vacated part: a tap there returns the screen
static UIImageView *dmArrow;                // in it: which way the screen goes back
static UIWindow *dmBlack;                   // behind everything: what the content leaves is black
static NSMapTable *dmStrips;                // window scene -> the two strips on its side edges
static unsigned dmReachGeneration;

static void dmReachEnd(BOOL animated) {
    dmReachGeneration++;
    NSArray *windows = dmMoved; dmMoved = nil; dmMovedDirection = 0;
    @try { dmCatcher.hidden = YES; } @catch (NSException *e) {}
    if (!windows.count) { @try { dmBlack.hidden = YES; } @catch (NSException *e) {} return; }
    UIWindow *black = dmBlack;
    void (^back)(void) = ^{ for (UIWindow *w in windows) { @try { w.transform = CGAffineTransformIdentity; } @catch (NSException *e) {} } };
    @try {
        if (animated) [UIView animateWithDuration:0.4 delay:0 usingSpringWithDamping:0.9 initialSpringVelocity:0 options:0 animations:back completion:^(BOOL done) { if (!dmMoved.count) black.hidden = YES; }];
        else { back(); black.hidden = YES; }
    } @catch (NSException *e) { back(); }
    NSLog(@"[DuoMirror] Reachability: back");
}

// direction: -1 the screen goes towards the left, +1 towards the right, 0 = down (the form of other iPhones)
static void dmReachBegin(UIWindowScene *scene, int direction) {
    if (dmMoved.count) { dmReachEnd(YES); return; }                // asked again: back
    if (!scene || !rl_pref_bool(DM, "reach")) return;
    NSMutableArray *windows = [NSMutableArray array]; CGRect screen = CGRectZero;
    for (UIWindow *w in scene.windows) {
        if (w.hidden || w.tag == DM_TAG) continue;
        if (w.windowLevel >= 9999999) continue;                    // secure windows are not touched
        if (CGRectIsEmpty(screen)) screen = w.bounds;
        [windows addObject:w];
    }
    if (!windows.count) return;
    CGFloat W = screen.size.width, H = screen.size.height; CGAffineTransform t; CGRect vacated;
    if (W > H) { NSLog(@"[DuoMirror] Reachability: not on the wide display (as in iOS 27.3)"); return; }
    if (direction) {
        CGFloat tx = direction < 0 ? -DM_SLIDE_X : DM_SLIDE_X;
        t = CGAffineTransformScale(CGAffineTransformMakeTranslation(tx, DM_SLIDE_Y), DM_SCALE, DM_SCALE);
        // where the content's edge is now (it is scaled about the middle of the screen, then moved)
        CGFloat edge = direction < 0 ? W / 2 + DM_SCALE * W / 2 + tx : W / 2 - DM_SCALE * W / 2 + tx;
        vacated = direction < 0 ? CGRectMake(edge, 0, W - edge, H) : CGRectMake(0, 0, edge, H);
    } else {
        double amount = rl_pref_double(DM, "reachAmount"); if (amount < 10 || amount > 80) amount = 40;
        CGFloat ty = round(H * amount / 100.0);
        t = CGAffineTransformMakeTranslation(0, ty); vacated = CGRectMake(0, 0, W, ty);
    }
    if (!dmBlack) {
        dmBlack = [[UIWindow alloc] initWithWindowScene:scene];
        dmBlack.windowLevel = -100000; dmBlack.backgroundColor = [UIColor blackColor]; dmBlack.tag = DM_TAG; dmBlack.userInteractionEnabled = NO;
        rl_when_app_gone(dmBlack, @selector(setHidden:), YES);
    }
    if (!dmCatcher) {
        dmCatcher = [[UIWindow alloc] initWithWindowScene:scene];
        dmCatcher.windowLevel = 1100; dmCatcher.backgroundColor = [UIColor clearColor]; dmCatcher.tag = DM_TAG;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:dmCatcher action:@selector(dm_reachTapped:)];
        [dmCatcher addGestureRecognizer:tap];
        dmArrow = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 28, 28)];
        dmArrow.tintColor = [UIColor colorWithWhite:1 alpha:0.55]; dmArrow.contentMode = UIViewContentModeScaleAspectFit;
        [dmCatcher addSubview:dmArrow];
        rl_when_app_gone(dmCatcher, @selector(setHidden:), YES);
    }
    if (dmBlack.windowScene != scene) dmBlack.windowScene = scene;
    if (dmCatcher.windowScene != scene) dmCatcher.windowScene = scene;
    dmBlack.frame = screen; dmBlack.hidden = NO;
    dmCatcher.frame = vacated;
    dmArrow.image = [UIImage systemImageNamed:direction < 0 ? @"chevron.right" : direction > 0 ? @"chevron.left" : @"chevron.up"];      // the way back
    dmArrow.center = CGPointMake(vacated.size.width / 2, vacated.size.height / 2);
    dmCatcher.hidden = NO;
    dmMoved = windows; dmMovedDirection = direction;
    [UIView animateWithDuration:0.45 delay:0 usingSpringWithDamping:0.86 initialSpringVelocity:0 options:0 animations:^{ for (UIWindow *w in windows) w.transform = t; } completion:nil];
    unsigned generation = ++dmReachGeneration; double keep = rl_pref_double(DM, "reachTimeout"); if (keep < 1) keep = 8;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(keep * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ if (generation == dmReachGeneration) dmReachEnd(YES); });
    NSLog(@"[DuoMirror] Reachability: %lu window(s) moved %@ on a %.0f x %.0f screen", (unsigned long)windows.count, direction < 0 ? @"to the left" : direction > 0 ? @"to the right" : @"down", W, H);
}

%hook UIWindow
%new
- (void)dm_reachTapped:(id)gesture { dmReachEnd(YES); }
// Two taps on a side edge: the screen goes to that side (or down, if the settings say so); again: back.
%new
- (void)dm_reachEdgeTapped:(UIGestureRecognizer *)gesture {
    @try {
        if (dmMoved.count) { dmReachEnd(YES); return; }
        int side = self.frame.origin.x < 1 ? -1 : 1;
        dmReachBegin(self.windowScene, rl_pref_choice(DM, "reachStyle") == 1 ? 0 : side);
    } @catch (NSException *e) { NSLog(@"[DuoMirror] reachability: %@", e); }
}
// (for tests: the same as a recognised gesture)
%new
- (void)dm_reachGo:(NSInteger)direction { @try { dmReachBegin(self.windowScene, (int)direction); } @catch (NSException *e) { NSLog(@"[DuoMirror] reachability: %@", e); } }
%end

// The trigger. iOS 27.3 starts it with a short swipe at a side edge, recognised by SpringBoard's system gesture
// manager; that recogniser belongs to its Reachability controller, which 27.1 does not make for this model. A
// recogniser on SpringBoard's own windows was tried (2026-12-30): on the home screen the page scroll wins over it,
// and over an app SpringBoard's windows get no touches at all. So: two taps on a side edge. A transparent strip
// along each side edge of the cover display (not the top 84 pt, not the bottom 44 pt - 27.3's zone) takes them,
// over the home screen and over an app alike. The strip is narrow: it takes every touch that begins on it.
static void dmReachability(NSSet *scenes) {
    BOOL on = rl_pref_bool(DM, "reach");
    double width = rl_pref_double(DM, "reachEdge"); if (width < 6 || width > 40) width = 16;
    @try {
        if (!on && dmMoved.count) dmReachEnd(YES);
        for (UIWindowScene *scene in scenes) {
            NSArray *strips = [dmStrips objectForKey:scene];
            if (!strips && on) {
                CGRect screen = CGRectZero; for (UIWindow *w in scene.windows) { screen = w.bounds; break; }
                if (CGRectIsEmpty(screen) || screen.size.width > screen.size.height) continue;      // the cover display only, as in 27.3
                NSMutableArray *made = [NSMutableArray array];
                for (int side = 0; side < 2; side++) {
                    UIWindow *strip = [[UIWindow alloc] initWithWindowScene:scene];
                    strip.windowLevel = 1099; strip.backgroundColor = [UIColor clearColor]; strip.tag = DM_TAG;
                    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:strip action:@selector(dm_reachEdgeTapped:)];
                    tap.numberOfTapsRequired = 2;
                    [strip addGestureRecognizer:tap];
                    rl_when_app_gone(strip, @selector(setHidden:), YES);
                    [made addObject:strip];
                }
                strips = made; [dmStrips setObject:strips forKey:scene];
                NSLog(@"[DuoMirror] Reachability: two taps on a side edge of the %.0f x %.0f screen", screen.size.width, screen.size.height);
            }
            for (NSUInteger side = 0; side < strips.count; side++) {
                UIWindow *strip = strips[side]; CGRect screen = CGRectZero; for (UIWindow *w in scene.windows) { if (w.tag != DM_TAG) { screen = w.bounds; break; } }
                if (CGRectIsEmpty(screen)) continue;
                CGRect want = CGRectMake(side ? screen.size.width - width : 0, DM_TOP, width, screen.size.height - DM_TOP - DM_BOTTOM);
                if (!CGRectEqualToRect(strip.frame, want)) strip.frame = want;
                if (strip.hidden == on) strip.hidden = !on;
            }
        }
    } @catch (NSException *e) { NSLog(@"[DuoMirror] reachability: %@", e); }
}

// The whole view tree of SpringBoard is searched only when needed (see Dock5): the views are kept, and looked for
// again when one of them has left its window, and otherwise once in five minutes.
static void dmApply(void) {
    BOOL search = !dmDocks.count || !dmRoots.count || CFAbsoluteTimeGetCurrent() - dmSearched > 300.0;
    if (!search) { @try { for (UIView *v in dmDocks) if (!v.window) { search = YES; break; } } @catch (NSException *e) { search = YES; } }
    if (search) {
        dmDocks = rl_find_views("SBFloatingDockView"); dmRoots = rl_find_views("SBRootFolderView"); dmStatus = rl_find_views("STUIStatusBarForegroundView");
        dmSearched = CFAbsoluteTimeGetCurrent();
        NSLog(@"[DuoMirror] found %lu dock(s), %lu home screen(s), %lu status cluster(s)", (unsigned long)dmDocks.count, (unsigned long)dmRoots.count, (unsigned long)dmStatus.count);
    }
    BOOL left = rl_pref_bool(DM, "leftHanded"); NSUInteger want = left ? DM_LEFT : DM_RIGHT;
    NSMutableSet *scenes = [NSMutableSet set];
    for (UIView *dock in dmDocks) {
        @try {
            id scene = dock.window.windowScene; if (!scene) continue; [scenes addObject:scene];
            id ctl = [scene floatingDockController]; if (!ctl) continue;
            NSUInteger now = [ctl dockEdge];
            if (now == want || (now != DM_LEFT && now != DM_RIGHT)) continue;             // a dock at the bottom (another model) is left alone
            [ctl setDockEdge:want animated:YES];
            NSLog(@"[DuoMirror] dock edge %lu -> %lu", (unsigned long)now, (unsigned long)want);
        } @catch (NSException *e) { NSLog(@"[DuoMirror] dock: %@", e); }
    }
    for (UIView *root in dmRoots) {
        @try {
            if (!root.window) continue;
            NSUInteger now = [root dockEdge];
            if (now != want && (now == DM_LEFT || now == DM_RIGHT)) { [root setDockEdge:want]; [root setNeedsLayout]; }
            dmGrid(root, left);
        } @catch (NSException *e) { NSLog(@"[DuoMirror] home screen: %@", e); }
    }
    dmReachability(scenes);
}

%ctor {
    dmStockInsets = [NSMapTable strongToStrongObjectsMapTable];
    dmStrips = [NSMapTable strongToStrongObjectsMapTable];
    dmTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(dmTimer, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), 4 * NSEC_PER_SEC, NSEC_PER_SEC);
    dispatch_source_set_event_handler(dmTimer, ^{ dmApply(); });
    dispatch_resume(dmTimer);
    rl_pref_changed(DM, ^{ dmApply(); });
    %init;
}
