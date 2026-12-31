// Self test of the tweak runtime, written the way a tweak is written. Compiled into the app like any tweak
// (tools/add_tweak.sh tools/selftest selftest). st_run() is called by SelfTest.m: in loopback mode ("local") the app
// plays SpringBoard and RLTestTarget (SelfTest.m) plays a SpringBoard class; in SpringBoard only the parts that
// need no class of ours run.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
extern int g_inj_local;

@interface RLTestTarget : NSObject
@property (nonatomic, copy) NSString *name;
@property (nonatomic) int total;
+ (NSInteger)twice:(NSInteger)x;
- (instancetype)initWithName:(NSString *)name;
- (void)run:(void (^)(NSString *word, BOOL *stop))block count:(int)n;
- (BOOL)fill:(NSError **)error rect:(CGRect *)rect;
- (void (^)(int))adder;
- (NSString *)st_added:(NSString *)x;
@end

// a view class of the tweak: it must live in the target
@interface STView : UIView
@property (nonatomic, strong) UILabel *label;
@property (nonatomic) CGRect saved;
@property (nonatomic) int layouts, taps;
@end
@implementation STView
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) { _label = [[UILabel alloc] initWithFrame:CGRectMake(1, 2, 30, 40)]; _label.text = @"st"; _label.userInteractionEnabled = YES; [self addSubview:_label]; self.backgroundColor = [UIColor redColor]; _saved = frame; }
    return self;
}
- (void)layoutSubviews { [super layoutSubviews]; self.layouts++; self.label.frame = CGRectMake(0, 0, self.bounds.size.width / 2, 10); }
- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event { UIView *v = [super hitTest:point withEvent:event]; return v == self ? nil : v; }
- (void)tapped:(id)sender { self.taps++; }
+ (NSString *)kind { return @"st-view"; }
@end

// a plain object of the tweak that the target calls back (notification observer)
@interface STObserver : NSObject
@property (nonatomic, strong) id got;
@end
@implementation STObserver
- (void)note:(NSNotification *)n { self.got = n.userInfo[@"k"]; }
@end

%hook RLTestTarget
+ (NSInteger)twice:(NSInteger)x { return %orig(x) + 1; }
- (instancetype)initWithName:(NSString *)name { return %orig([name stringByAppendingString:@"!"]); }
- (void)run:(void (^)(NSString *word, BOOL *stop))block count:(int)n { %orig(^(NSString *word, BOOL *stop) { block([word uppercaseString], stop); }, n + 1); }
- (BOOL)fill:(NSError **)error rect:(CGRect *)rect { BOOL ok = %orig; if (rect) rect->origin.x += 100; return ok; }
%new
- (NSString *)st_added:(NSString *)x { return [NSString stringWithFormat:@"%@+%@", [self name], x]; }
%end

static int g_fail;
#define CHECK(cond, fmt, ...) do { BOOL ok_ = (cond); if (!ok_) g_fail++; NSLog(@"[TEST] %s " fmt, ok_ ? "ok  " : "FAIL", ##__VA_ARGS__); } while (0)

int st_run(void) {
    g_fail = 0;
    @autoreleasepool {
        // classes named in the source are the target's
        CGRect sb = [UIScreen mainScreen].bounds; UIColor *red = [UIColor redColor]; CGFloat r = 0, g = 0, b = 0, a = 0; BOOL rgb = [red getRed:&r green:&g blue:&b alpha:&a];
        CHECK(sb.size.width > 100 && rgb && r == 1 && g == 0 && a == 1, @"classes: screen %.0fx%.0f, red = %.0f %.0f %.0f %.0f (through pointer arguments)", sb.size.width, sb.size.height, r, g, b, a);
        NSString *bid = [[NSBundle mainBundle] bundleIdentifier]; CHECK(bid.length > 0, @"main bundle of the target: %@", bid);
        Class missing = NSClassFromString(@"RLNoSuchClassAnywhere"), view = NSClassFromString(@"UIView");
        CHECK(!missing && view && [NSStringFromClass(view) isEqualToString:@"UIView"] && view == [UIView class], @"NSClassFromString: missing class nil, UIView is one object (%@)", NSStringFromClass(view));

        // a tweak-defined view class
        STView *v = [[STView alloc] initWithFrame:CGRectMake(5, 6, 70, 80)];
        CHECK([v isKindOfClass:[UIView class]] && [v isKindOfClass:[STView class]] && v.subviews.count == 1 && v.subviews[0] == v.label, @"tweak view: made in the target, subviews %lu, label \"%@\"", (unsigned long)v.subviews.count, v.label.text);
        CHECK(CGRectEqualToRect(v.frame, CGRectMake(5, 6, 70, 80)) && CGRectEqualToRect(v.saved, v.frame) && [v.backgroundColor isEqual:red], @"tweak view: frame through super, ivars here, colour equal");
        [v setNeedsLayout]; [v layoutIfNeeded];
        CHECK(v.layouts >= 1 && v.label.frame.size.width == 35, @"tweak view: the target called layoutSubviews %d time(s), label width %.0f", v.layouts, v.label.frame.size.width);
        UIView *hit = [v hitTest:CGPointMake(3, 3) withEvent:nil], *miss = [v hitTest:CGPointMake(60, 60) withEvent:nil];
        CHECK(hit == v.label && miss == nil, @"tweak view: hitTest override (label hit, own area passes through)");
        UIButton *btn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 10, 10)]; [btn addTarget:v action:@selector(tapped:) forControlEvents:UIControlEventTouchUpInside]; [btn sendActionsForControlEvents:UIControlEventTouchUpInside];
        CHECK(v.taps == 1 && [[STView kind] isEqualToString:@"st-view"] && [STView instancesRespondToSelector:@selector(setAlpha:)], @"tweak view: target-action reached the tweak's method, class methods work");
        Ivar iv = class_getInstanceVariable(object_getClass(v.label), "_layer"); id raw = iv ? (__bridge id)(*(void **)((char *)(__bridge void *)v.label + ivar_getOffset(iv))) : nil;
        CHECK(raw && raw == v.label.layer && !strcmp(object_getClassName(v.label), "UILabel"), @"ivar read by offset: _layer of the label is its layer (%s)", object_getClassName(raw));
        // what a larger tweak needs on top: ivars read and written as plain values (MSHookIvar), a subclass of a target
        // class made at run time (%subclass), method types of a target class, UIKit's C functions on a target image
        { extern int rl_ivar_bytes(id object, const char *name, void *buffer, size_t size, int write);
          void *lay = NULL; int e1 = rl_ivar_bytes(v.label, "_layer", &lay, sizeof lay, 0); CALayer *l1 = v.label.layer;
          void *same = lay; int e2 = rl_ivar_bytes(v.label, "_layer", &same, sizeof same, 1), e3 = rl_ivar_bytes(v.label, "_noSuchIvar", &same, sizeof same, 0); void *again = NULL; rl_ivar_bytes(v.label, "_layer", &again, sizeof again, 0);
          CHECK(!e1 && !e2 && e3 && lay && again == lay && v.label.layer == l1, @"ivar bytes: read, written back and read again (the label still has its layer); a missing ivar is refused");
          Class sub = objc_allocateClassPair(objc_getClass("UIView"), "RLSelfTestSubview", 0); if (sub) objc_registerClassPair(sub);
          Class sub2 = objc_allocateClassPair(objc_getClass("UIView"), "RLSelfTestSubview", 0); UIView *sv = [[sub alloc] initWithFrame:CGRectMake(1, 2, 3, 4)];
          CHECK(sub && sub2 == sub && [sv isKindOfClass:objc_getClass("UIView")] && !strcmp(object_getClassName(sv), "RLSelfTestSubview") && sv.frame.size.width == 3, @"class made at run time in the target: %s, an object of it is a UIView; asked again, the same class", sv ? object_getClassName(sv) : "nil");
          Method m = class_getInstanceMethod(objc_getClass("UIView"), @selector(setFrame:)); char *at = m ? method_copyArgumentType(m, 2) : NULL;
          CHECK(m && at && !strncmp(at, "{CGRect=", 8) && method_getNumberOfArguments(m) == 3 && !class_getInstanceMethod(objc_getClass("UIView"), @selector(rl_noSuchMethod)), @"method of a target class: setFrame: takes %s", at ?: "?"); free(at);
          // a non-object %property: Logos keeps it as an NSValue in an associated object and reads it with -getValue:
          BOOL yes = YES, got = NO; double m16[16], back[16] = {0}; for (int i = 0; i < 16; i++) m16[i] = i + 0.5;
          objc_setAssociatedObject(v.label, "st_bool", [NSValue valueWithBytes:&yes objCType:@encode(BOOL)], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
          objc_setAssociatedObject(v.label, "st_m16", [NSValue valueWithBytes:m16 objCType:@encode(double[16])], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
          NSValue *vb = objc_getAssociatedObject(v.label, "st_bool"), *vm = objc_getAssociatedObject(v.label, "st_m16"); [vb getValue:&got]; [vm getValue:back];
          CHECK(got == YES && !memcmp(m16, back, sizeof m16) && [vb isKindOfClass:[NSValue class]] && !strcmp(vb.objCType, @encode(BOOL)), @"value objects through the target and back: BOOL %d, 16 doubles %s", got, memcmp(m16, back, sizeof m16) ? "differ" : "equal");
          NSData *png = UIImagePNGRepresentation([UIImage systemImageNamed:@"gear"]); const uint8_t *pb = png.bytes;
          CHECK(png.length > 100 && pb[1] == 'P' && pb[2] == 'N' && pb[3] == 'G', @"PNG data of a target image: %lu bytes", (unsigned long)png.length); }
        objc_setAssociatedObject(v.label, "st_key", @"assoc", OBJC_ASSOCIATION_RETAIN); CHECK([objc_getAssociatedObject(v.label, "st_key") isEqual:@"assoc"], @"associated object on a target object");

        // blocks
        __block int ran = 0, done = -1; __block BOOL onMain = NO;
        [UIView performWithoutAnimation:^{ v.alpha = 0.5; ran++; }];
        [UIView animateWithDuration:0 delay:0 options:0 animations:^{ v.alpha = 0.25; ran++; } completion:^(BOOL finished) { done = finished; }];
        for (int i = 0; i < 40 && done < 0; i++) usleep(50000);
        CHECK(ran == 2 && done >= 0 && v.alpha == 0.25, @"blocks: both animation blocks ran in the target (alpha %.2f), completion called with %d", v.alpha, done);

        // collections and an object of the tweak as observer
        NSArray *cons = @[ [NSLayoutConstraint constraintWithItem:v.label attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:12] ];
        [NSLayoutConstraint activateConstraints:cons]; CHECK([v.label.constraints count] == 1 && [(NSLayoutConstraint *)v.label.constraints[0] constant] == 12, @"array of target objects passed and read back");
        STObserver *obs = [STObserver new]; NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
        [nc addObserver:obs selector:@selector(note:) name:@"st.note" object:nil]; [nc postNotificationName:@"st.note" object:nil userInfo:@{ @"k": @[@5, @"five", @2.5] }]; [nc removeObserver:obs];
        CHECK([obs.got isEqual:(@[@5, @"five", @2.5])], @"tweak object as observer: the target called it with %@", [obs.got componentsJoinedByString:@","]);
        NSError *err = nil; NSArray *list = [[NSFileManager defaultManager] contentsOfDirectoryAtPath:@"/rl/no/such/dir" error:&err];
        CHECK(!list && err && err.code == 260, @"NSError out-parameter: code %ld", (long)err.code);
        [v removeFromSuperview];

        if (g_inj_local) {      // hooks on a class of the "target"
            CHECK([RLTestTarget twice:20] == 41, @"class method hook: twice:20 = %ld", (long)[RLTestTarget twice:20]);
            RLTestTarget *t = [[RLTestTarget alloc] initWithName:@"abc"]; CHECK([t.name isEqualToString:@"abc!"], @"init hook with %%orig: name \"%@\"", t.name);
            NSMutableArray *words = [NSMutableArray array]; [t run:^(NSString *word, BOOL *stop) { [words addObject:word]; if (words.count == 3) *stop = YES; } count:5];
            CHECK([[words componentsJoinedByString:@" "] isEqualToString:@"W0 W1 W2"], @"blocks through a hook, both ways, with BOOL *stop: %@", [words componentsJoinedByString:@" "]);
            NSError *e2 = nil; CGRect rc = CGRectZero; BOOL ok = [t fill:&e2 rect:&rc];
            CHECK(ok && e2.code == 7 && rc.origin.x == 101 && rc.size.height == 4, @"pointer arguments through a hook: error %ld, rect x %.0f", (long)e2.code, rc.origin.x);
            void (^add)(int) = [t adder]; add(5); add(6); CHECK(t.total == 11, @"a block returned by the target, called here: total %d", t.total);
            CHECK([[t st_added:@"x"] isEqualToString:@"abc!+x"] && [t respondsToSelector:@selector(st_added:)], @"%%new method: %@", [t st_added:@"x"]);
        }
    }
    NSLog(@"[TEST] tweak runtime: %s", g_fail ? "FAILED" : "all checks passed");
    return g_fail;
}

%ctor { if (g_inj_local) { %init; } }
