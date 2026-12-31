@interface STUIStatusBarStringView : UILabel
@property(nonatomic) NSTextAlignment textAlignment;
@property(nonatomic) CGRect frame;
- (id)initWithFrame:(CGRect)arg1;
@property(nonatomic) NSInteger numberOfLines;
@end

@interface STUIStatusBarIndicatorAirplaneModeItem : NSObject
- (NSString *)systemImageNameForUpdate:(id)update;
- (NSString *)imageNameForUpdate:(id)update;
- (UIImage *)imageForUpdate:(id)update;
- (BOOL)isTemplateImage;
@end
