// CF3Headers.h - iOS 27 SpringBoardHome declarations verified via live iOS 27.0.1 probe.
#ifndef CF3_HEADERS_H
#define CF3_HEADERS_H

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@class SBIcon, SBFolderIcon, SBIconView, SBIconListView, SBIconListModel;
@class SBFolder, SBRootFolder, SBFolderView, SBFloatyFolderView, SBFolderContainerView;
@class SBFolderController, SBFloatyFolderController, SBRootFolderController, SBFolderControllerConfiguration;
@class SBRootFolderView, SBHIconManager, SBIconController, SBIconListPageControl, SBFolderTitleTextField;

@interface SBIcon : NSObject
- (BOOL)isApplicationIcon;
- (BOOL)isFolderIcon;
@end

@interface SBFolderIcon : SBIcon
- (SBFolder *)folder;
@end

@interface SBFolder : NSObject
- (SBFolderIcon *)icon;
- (NSString *)displayName;
@end

@interface SBRootFolder : SBFolder
@end

@interface SBIconListGridLayoutConfiguration : NSObject
@property (nonatomic, assign) NSUInteger numberOfPortraitColumns;
@property (nonatomic, assign) NSUInteger numberOfPortraitRows;
@property (nonatomic, assign) NSUInteger numberOfLandscapeColumns;
@property (nonatomic, assign) NSUInteger numberOfLandscapeRows;
@property (nonatomic, assign) UIEdgeInsets portraitLayoutInsets;
@property (nonatomic, assign) UIEdgeInsets landscapeLayoutInsets;
@end

@interface SBIconListFlowLayout : NSObject
- (SBIconListGridLayoutConfiguration *)layoutConfiguration;
@end

@interface SBHDefaultIconListLayoutProvider : NSObject
- (SBIconListFlowLayout *)layoutForIconLocation:(NSString *)location;
@end

@interface SBIconListModel : NSObject
- (NSUInteger)numberOfIcons;
@end

@interface SBIconView : UIView
@property (nonatomic, copy) NSString *location;
- (SBIcon *)icon;
- (BOOL)isFolderIcon;
- (void)setIconLabelAlpha:(CGFloat)alpha;
- (void)_applyIconLabelAlpha:(CGFloat)alpha;
- (void)setAllIconElementsButLabelHidden:(BOOL)hidden;
@end

@interface SBIconListView : UIView
@property (nonatomic, readonly) NSUInteger iconRowsForCurrentOrientation;
@property (nonatomic, readonly) NSUInteger iconColumnsForCurrentOrientation;
@property (nonatomic, copy) NSString *iconLocation;
- (NSArray *)icons;
- (NSArray *)visibleIcons;
- (SBIconListFlowLayout *)layout;
- (SBIconListModel *)model;
- (void)setIconsNeedLayout;
- (void)layoutIconsNow;
@end

@interface SBIconListPageControl : UIPageControl
@end

@interface SBFolderTitleTextField : UITextField
@end

@interface SBFolderView : UIView
@property (nonatomic, retain) SBIconListPageControl *pageControl;
@property (nonatomic, readonly) UIView *scalingView;
@property (nonatomic, readonly) UIScrollView *scrollView;
@property (nonatomic, readonly) SBIconListView *currentIconListView;
@property (nonatomic, readonly, copy) NSArray<SBIconListView *> *iconListViews;
@property (nonatomic, retain) id listLayoutProvider;
@property (nonatomic, readonly, getter=isEditing) BOOL editing;
@property (nonatomic, readonly) long long currentPageIndex;
- (instancetype)initWithConfiguration:(id)configuration;
- (SBFolder *)folder;
- (SBFolderTitleTextField *)_titleTextField;
- (void)_setFolderName:(NSString *)name;
- (void)resetIconListViews;
- (void)setEditing:(BOOL)editing animated:(BOOL)animated;
- (void)_layoutSubviews;
- (double)_pageWidth;
- (double)_pageSpacing;
- (CGRect)_iconListFrameForPageRect:(CGRect)pageRect atIndex:(NSUInteger)index;
- (BOOL)locationCountsAsInsideFolder:(CGPoint)location;
- (void)fadeContentForMagnificationFraction:(CGFloat)fraction;
- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView;
- (void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate;
@end

@interface SBFloatyFolderView : SBFolderView
- (void)setBackgroundAlpha:(CGFloat)alpha;
- (void)setBackgroundEffect:(NSUInteger)effect;
@end

@interface SBFolderContainerView : UIView
@property (nonatomic, readonly) SBFolderView *folderView;
@property (nonatomic, retain) UIView *backgroundView;
@end

@interface SBRootFolderView : SBFolderView
@property (nonatomic, readonly) UIView *dockView;
@property (nonatomic, readonly) SBIconListView *dockListView;
@property (nonatomic, readonly) UIView *scrollAccessoryView;
@end

@interface SBFolderControllerConfiguration : NSObject
@property (nonatomic, retain) SBFolder *folder;
@property (nonatomic, assign) NSInteger orientation;
@property (nonatomic, copy) NSString *originatingIconLocation;
@end

@interface SBFolderController : UIViewController
+ (Class)_contentViewClass;
+ (Class)configurationClass;
@property (nonatomic, copy) SBFolderControllerConfiguration *configuration;
@property (nonatomic, readonly) SBFolderView *folderView;
@property (nonatomic, readonly) UIView *contentView;
@property (nonatomic, readonly) SBFolderContainerView *folderContainerView;
@property (nonatomic, readonly, weak) SBFolderController *outerFolderController;
@property (nonatomic, readonly) SBFolderController *innerFolderController;
@property (nonatomic, retain) SBIconView *folderIconView;
@property (nonatomic, readonly, getter=isOpen) BOOL open;
- (instancetype)initWithConfiguration:(SBFolderControllerConfiguration *)configuration;
- (BOOL)shouldOpenFolderIcon:(SBFolderIcon *)folderIcon;
- (Class)controllerClassForFolder:(SBFolder *)folder;
- (void)configureInnerFolderControllerConfiguration:(SBFolderControllerConfiguration *)configuration;
- (void)pushFolderIcon:(SBFolderIcon *)folderIcon location:(NSString *)location animated:(BOOL)animated completion:(void (^)(BOOL finished))completion;
- (void)popFolderAnimated:(BOOL)animated completion:(void (^)(BOOL finished))completion;
- (void)pushNestedViewController:(UIViewController *)vc animated:(BOOL)animated withCompletion:(void (^)(BOOL finished))completion;
- (void)popNestedViewControllerAnimated:(BOOL)animated withCompletion:(void (^)(BOOL finished))completion;
- (SBIconView *)firstIconViewForIcon:(SBIcon *)icon;
- (void)folderControllerShouldEndEditing:(id)controller;
- (void)prepareToLaunchTappedIcon:(SBIcon *)icon completionHandler:(id)completion;
- (BOOL)_homescreenAndDockShouldFade;
- (void)viewWillTransitionToSize:(CGSize)size forOperation:(NSInteger)operation withTransitionCoordinator:(id)coordinator;
@end

@interface SBFloatyFolderController : SBFolderController
- (SBFloatyFolderView *)floatyFolderView;
@end

@interface SBRootFolderController : SBFolderController
- (SBRootFolderView *)rootFolderView;
@end

@interface SBHIconManager : NSObject
- (SBRootFolderController *)rootFolderController;
- (SBFolderController *)openedFolderController;
- (BOOL)isEditing;
- (void)closeFolderAnimated:(BOOL)animated withCompletion:(void (^)(BOOL finished))completion;
@end

@interface SBIconController : NSObject
+ (id)sharedInstance;
- (SBHIconManager *)iconManager;
@end

@interface CSClassicFolderView : SBFloatyFolderView
- (void)cf3_setupViews;
- (void)cf3_openFolderAnimated:(BOOL)animated controller:(SBFolderController *)controller iconView:(SBIconView *)iconView completion:(void (^)(BOOL finished))completion;
- (void)cf3_closeFolderAnimated:(BOOL)animated completion:(void (^)(BOOL finished))completion;
- (BOOL)cf3_isOpen;
- (void)cf3_layoutFolder;
- (void)cf3_handleDismissTap:(UITapGestureRecognizer *)gesture;
@end

#endif
