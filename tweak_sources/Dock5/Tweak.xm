// Dock5 - five icons in the dock of the two-display iPhone (iOS 27.1), with a longer dock instead of smaller icons.
//
// The dock there is the floating dock, a vertical strip: SBFloatingDockView > SBFloatingDockPlatterView (72 x 264) >
// SBFloatingDockIconListView (48 x 240, icon location SBIconLocationFloatingDock). Its size follows the icon list;
// the list's capacity comes from two places, and both say four:
//   * the list layout's SBIconListGridLayoutConfiguration: 4 x 1 (portrait numbers) and 1 x 4 (landscape numbers);
//   * the dock's SBIconListModel: grid size 4 x 1 (ivar _gridSize), from which maxNumberOfIcons is computed.
// Both are changed in place to five - nothing is hooked, SpringBoard lays the longer dock out itself (one more icon
// pitch, 60 pt). SpringBoard hands out new layouts now and then (screen type changes, unlock), so the two values are
// looked at every five seconds (on the dock views found once, not by a new search) and put back to five.
//
// Placement: SpringBoard centres the platter on the dock's edge. On a landscape-shaped screen the longer dock is
// moved down by half of what it grew, so its top stays where the four-icon dock's top was and it grows downwards;
// on a portrait-shaped screen it stays centred.
#import <UIKit/UIKit.h>
#import <substrate.h>

struct SBHIconGridSize { uint16_t width; uint16_t height; };

@interface NSObject (Dock5Private)
- (NSString *)iconLocation;                 // SBIconListView
- (id)layout;
- (id)layoutConfiguration;                  // SBIconListFlowLayout
- (id)model;
- (void)setIconsNeedLayout;
- (void)layoutIconsNow;
- (NSUInteger)maxNumberOfIcons;             // SBIconListModel
- (NSUInteger)numberOfPortraitColumns;      // SBIconListGridLayoutConfiguration
- (NSUInteger)numberOfPortraitRows;
- (NSUInteger)numberOfLandscapeColumns;
- (NSUInteger)numberOfLandscapeRows;
- (void)setNumberOfPortraitColumns:(NSUInteger)n;
- (void)setNumberOfLandscapeRows:(NSUInteger)n;
@end

#define D5_STOCK   4
#define D5_ICONS   5
#define D5_STOCK_LENGTH 264.0           // the platter's length with four icons

#ifdef RL_TWEAK_H
extern "C" NSArray *rl_find_views(const char *class_name);       // jinsb: the views of that class in SpringBoard's windows
#endif

static dispatch_source_t d5Timer;
static NSMapTable *d5Shift;             // platter -> the shift it has now

// The whole view tree of SpringBoard is searched only when needed: a search is thousands of calls, and doing it every
// few seconds kept both processes busy (2026-11-21: the phone got hot). The dock's views are kept; a new search is made
// when one of them has left its window, and otherwise once in five minutes.
static NSArray *d5Lists, *d5Platters; static CFAbsoluteTime d5Searched;
static void d5Apply(void) {
    BOOL search = !d5Lists.count || !d5Platters.count || CFAbsoluteTimeGetCurrent() - d5Searched > 300.0;
    if (!search) { @try { for (UIView *v in d5Platters) if (!v.window) { search = YES; break; } } @catch (NSException *e) { search = YES; } }
    if (search) {
#ifdef RL_TWEAK_H
        d5Lists = rl_find_views("SBFloatingDockIconListView"); d5Platters = rl_find_views("SBFloatingDockPlatterView");
#endif
        d5Searched = CFAbsoluteTimeGetCurrent(); [d5Shift removeAllObjects];
        NSLog(@"[Dock5] dock views found: %lu lists, %lu platters", (unsigned long)d5Lists.count, (unsigned long)d5Platters.count);
    }
    NSArray *lists = d5Lists, *platters = d5Platters;
    for (UIView *list in lists) {
        @try {
            if (![[list iconLocation] isEqualToString:@"SBIconLocationFloatingDock"]) continue;
            BOOL changed = NO;
            id config = [[list layout] layoutConfiguration];
            if (config) {
                if ([config numberOfPortraitRows] == 1 && [config numberOfPortraitColumns] == D5_STOCK) { [config setNumberOfPortraitColumns:D5_ICONS]; changed = YES; }
                if ([config numberOfLandscapeColumns] == 1 && [config numberOfLandscapeRows] == D5_STOCK) { [config setNumberOfLandscapeRows:D5_ICONS]; changed = YES; }
            }
            id model = [list model];
            if (model && [model maxNumberOfIcons] == D5_STOCK) {
                struct SBHIconGridSize grid = MSHookIvar<struct SBHIconGridSize>(model, "_gridSize");
                if (grid.width == D5_STOCK && grid.height == 1) grid.width = D5_ICONS;
                else if (grid.height == D5_STOCK && grid.width == 1) grid.height = D5_ICONS;
                else { NSLog(@"[Dock5] unexpected dock grid %u x %u - left alone", grid.width, grid.height); continue; }
                MSHookIvar<struct SBHIconGridSize>(model, "_gridSize") = grid;
                NSLog(@"[Dock5] dock model: grid %u x %u, room for %lu icons", grid.width, grid.height, (unsigned long)[model maxNumberOfIcons]);
                changed = YES;
            }
            if (changed) { [list setIconsNeedLayout]; [list layoutIconsNow]; NSLog(@"[Dock5] dock list set to %d icons", D5_ICONS); }
        } @catch (NSException *e) { NSLog(@"[Dock5] list: %@", e); }
    }
    for (UIView *platter in platters) {
        @try {
            UIWindow *window = platter.window; if (!window) continue;
            CGRect screen = window.bounds, frame = platter.bounds;
            BOOL vertical = frame.size.height > frame.size.width, landscape = screen.size.width > screen.size.height;
            CGFloat grown = frame.size.height - D5_STOCK_LENGTH;
            CGFloat want = (vertical && landscape && grown > 1.0) ? floor(grown / 2.0) : 0.0;
            NSNumber *has = [d5Shift objectForKey:platter];
            if (has ? fabs(has.doubleValue - want) < 0.5 : want == 0.0) continue;
            platter.transform = want ? CGAffineTransformMakeTranslation(0, want) : CGAffineTransformIdentity;
            [d5Shift setObject:@(want) forKey:platter];
            NSLog(@"[Dock5] dock %.0f x %.0f on a %.0f x %.0f screen: moved down by %.0f", frame.size.width, frame.size.height, screen.size.width, screen.size.height, want);
        } @catch (NSException *e) { NSLog(@"[Dock5] platter: %@", e); }
    }
}

%ctor {
    d5Shift = [NSMapTable strongToStrongObjectsMapTable];
    d5Timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
    dispatch_source_set_timer(d5Timer, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), 5 * NSEC_PER_SEC, NSEC_PER_SEC);
    dispatch_source_set_event_handler(d5Timer, ^{ d5Apply(); });
    dispatch_resume(d5Timer);
}
