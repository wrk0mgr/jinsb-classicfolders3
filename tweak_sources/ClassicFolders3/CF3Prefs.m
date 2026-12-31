// CF3Prefs.m - Reads ClassicFolders3 settings from jinsb's Tweaks tab (Prefs.m).
#import "CF3Prefs.h"

#define CF3_TWEAK "ClassicFolders3"

@implementation CF3Prefs

+ (instancetype)shared {
    static CF3Prefs *instance;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        instance = [[self alloc] init];
    });
    return instance;
}

- (instancetype)init {
    if ((self = [super init])) {
        [self reload];
    }
    return self;
}

- (void)reload {
#ifdef RL_TWEAK_H
    int mat = rl_pref_choice(CF3_TWEAK, "material");
    _materialStyle = (mat >= CF3MaterialAuto && mat <= CF3MaterialGlass) ? (CF3MaterialStyle)mat : CF3MaterialAuto;

    int lbl = rl_pref_choice(CF3_TWEAK, "labelColor");
    _labelColorMode = (lbl >= CF3LabelColorAuto && lbl <= CF3LabelColorBlack) ? (CF3LabelColorMode)lbl : CF3LabelColorAuto;

    _blurWallpaper = rl_pref_bool(CF3_TWEAK, "blurWallpaper");
    _dimIcons = rl_pref_bool(CF3_TWEAK, "dimIcons");
    _autoCloseFolders = rl_pref_bool(CF3_TWEAK, "autoClose");

    int colChoice = rl_pref_choice(CF3_TWEAK, "columns");
    _columns = (colChoice == 1) ? 3 : 4;

    double spd = rl_pref_double(CF3_TWEAK, "speed");
    _speedMultiplier = (spd >= 0.2 && spd <= 2.5) ? (CGFloat)spd : 1.0;
#else
    _materialStyle = CF3MaterialAuto;
    _labelColorMode = CF3LabelColorAuto;
    _blurWallpaper = NO;
    _dimIcons = YES;
    _autoCloseFolders = NO;
    _columns = 4;
    _speedMultiplier = 1.0;
#endif
}

@end
