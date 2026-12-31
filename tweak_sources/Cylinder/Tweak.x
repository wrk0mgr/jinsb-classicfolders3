// Cylinder - page effects for the home screen (Cylinder / Cylinder Reborn's scripts, as run by ios-cylinder).
// The work is in jinsb/Cylinder/ (see CylinderDriver.m); this file only makes it a tweak that the app's
// "Tweaks" tab can switch on and off.
#import <UIKit/UIKit.h>

extern void jinsb_cylinder_start(void);

%ctor {
    jinsb_cylinder_start();
}
