// CF3Prefs.h - ClassicFolders3 Modern preferences backed by jinsb Prefs.m (rl_pref_*).
#ifndef CF3_PREFS_H
#define CF3_PREFS_H

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, CF3MaterialStyle) {
    CF3MaterialAuto = 0,
    CF3MaterialThin = 1,
    CF3MaterialDark = 2,
    CF3MaterialLight = 3,
    CF3MaterialGlass = 4,
};

typedef NS_ENUM(NSInteger, CF3LabelColorMode) {
    CF3LabelColorAuto = 0,
    CF3LabelColorWhite = 1,
    CF3LabelColorBlack = 2,
};

@interface CF3Prefs : NSObject
+ (instancetype)shared;
- (void)reload;
@property (nonatomic, readonly) CF3MaterialStyle materialStyle;
@property (nonatomic, readonly) CF3LabelColorMode labelColorMode;
@property (nonatomic, readonly) BOOL blurWallpaper;
@property (nonatomic, readonly) BOOL dimIcons;
@property (nonatomic, readonly) BOOL autoCloseFolders;
@property (nonatomic, readonly) NSUInteger columns;
@property (nonatomic, readonly) CGFloat speedMultiplier;
@end

#endif
