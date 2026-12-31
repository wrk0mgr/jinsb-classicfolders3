#import "MWHeaders.h"

@interface MWPassthroughView : UIView
@end

@interface MWPassthroughWindow : UIWindow

@property (nonatomic) NSInteger initOrientation;

+ (instancetype)sharedInstance;
+ (void)setSharedInstance:(MWPassthroughWindow *)instance;
+ (BOOL)isWindowed:(NSString *)bundleID;
+ (void)addWindowedId:(NSString *)bundleID;
+ (void)removeWindowedId:(NSString *)bundleID;
+ (void)notifyUpdateLayers;

- (instancetype)initWithNoRotation;

// The SpringBoard window scene of the display that is in use. A device with two displays (iPhone Duo) has one
// SBWindowScene per display plus several auxiliary scenes: "the first UIWindowScene" is not good enough there.
+ (UIWindowScene *)activeWindowScene;
// YES when SpringBoard rotates its own interface on the display in use: iPad, and phones with a second, larger
// display (iPhone Duo unfolded). The host window then gets a root view controller and rotates with the scene;
// otherwise it is turned by hand with the device orientation, as on a classic iPhone.
+ (BOOL)followsSceneRotation;
// The orientation SpringBoard shows its interface in (1-4). NOT the host window's own orientation: UIKit turns a
// window with a root view controller by the device's sensor, SpringBoard decides for itself (orientation lock,
// device lying flat, folded / unfolded) - on the unfolded Duo lying on a table the two differ by 90 degrees.
+ (NSInteger)systemInterfaceOrientation;
// The view the app windows live in. Where SpringBoard rotates its interface it is laid out the way SpringBoard
// lays out oriented content (SBTraitsOrientedContentViewControllerView): bounds = the screen in the system's
// orientation, centered in the host window, turned by the angle between the two orientations.
+ (UIView *)contentHolder;
+ (void)layoutContentHolder;
// bounds of the screen a view is on (the main screen when it is not in a window yet)
+ (CGRect)screenBoundsForView:(UIView *)view;

@end
