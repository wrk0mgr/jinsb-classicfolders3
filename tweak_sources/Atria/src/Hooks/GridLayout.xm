//
// Created by ren7995 on 2023-01-05 15:47:33
// Copyright (c) 2023 ren7995. All rights reserved.
//

#import "Shared.h"
#import "../Manager/ARITweakManager.h"
#import <substrate.h>

// Small macro to round to nearest short assuming x is positive
#define ROUND_SHORT(x) (short)(x + 0.5)

// YES when `obj` has an ivar `name` whose runtime type encoding starts with `prefix`
static BOOL ARIIvarHasType(id obj, const char *name, const char *prefix) {
	Ivar ivar = class_getInstanceVariable(object_getClass(obj), name);
	const char *type = ivar ? ivar_getTypeEncoding(ivar) : NULL;
	return type && strncmp(type, prefix, strlen(prefix)) == 0;
}

// Function to calculate the widget grid sizes to be appropriate for the amount of columns and rows
// Messy math
static struct SBHIconGridSizeClassSizes generateGridSizeClassSizes(double cols, double rows, BOOL landscape) {
	struct SBHIconGridSizeClassSizes sizes = {};
	if([[ARITweakManager sharedInstance] isDeviceIPad]) {
		// Usually 1x1, 2x1, 2x2, 2x3
		if (landscape) {
			// Use rows to calculate widths and columns to calculate height since it is inverted
			sizes.small = (struct SBHIconGridSize) { .width = ROUND_SHORT(rows / 6), .height = ROUND_SHORT(cols / 4) };
			sizes.medium = (struct SBHIconGridSize) { .width = ROUND_SHORT(rows / 3), .height = ROUND_SHORT(cols / 4) };
			sizes.large = (struct SBHIconGridSize) { .width = ROUND_SHORT(rows / 3), .height = ROUND_SHORT(cols / 2) };
			sizes.extraLarge = (struct SBHIconGridSize) { .width = ROUND_SHORT(rows / 3), .height = ROUND_SHORT(cols / 1.5) };
		} else {
			sizes.small = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols / 4), .height = ROUND_SHORT(rows / 5) };
			sizes.medium = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols / 2), .height = ROUND_SHORT(rows / 5) };
			sizes.large = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols / 2), .height = ROUND_SHORT(rows / 3) };
			sizes.extraLarge = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols / 2), .height = ROUND_SHORT(rows / 1.5) };
		}
	} else {
		// Usually 2x2, 4x2, 4x4, 4x6
		sizes.small = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols / 2), .height = ROUND_SHORT(rows / 3) };
		sizes.medium = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols), .height = ROUND_SHORT(rows / 3) };
		sizes.large = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols), .height = ROUND_SHORT(rows * 2 / 3) };
		sizes.extraLarge = (struct SBHIconGridSize) { .width = ROUND_SHORT(cols), .height = ROUND_SHORT(rows) };
	}
	return sizes;
}

// List model hook
%hook SBIconListModel
%property (nonatomic, strong) NSString *_atriaLocation;

%new 
- (SBIconListView *)_atriaListView {
	return [[ARITweakManager sharedInstance].listViewModelMap objectForKey:self];
}

%new
- (void)_atriaUpdateModelGridSizes {
	ARITweakManager *manager = [ARITweakManager sharedInstance];
	if([manager firmwareVersion] < 14 || !self._atriaLocation || !IsLocationRoot(self._atriaLocation)) return;

	struct SBHIconGridSize gridSize = [self gridSize];
	// Get the number of columns and rows for the associated list view
	// This allows different pages to have differently sized widgets!
	NSUInteger cols = [manager intValueForKey:@"hs_columns" forListView:[self _atriaListView]];
	NSUInteger rows = [manager intValueForKey:@"hs_rows" forListView:[self _atriaListView]];

	// Update grid size
	gridSize.height = rows;
	gridSize.width = cols;
	// setGridSize method only exists on iOS 15+, but the ivar exists on 14 too.
	// Only write the ivar when it really is the struct we think it is (checked against the runtime type encoding).
	if(ARIIvarHasType(self, "_gridSize", "{SBHIconGridSize=")) {
		MSHookIvar<struct SBHIconGridSize>(self, "_gridSize") = gridSize;
	}

	// Update grid size class sizes
	// iOS 14-16: a struct of four SBHIconGridSize. iOS 17+ (27.2): an SBHIconGridSizeClassSizeMap object, so the
	// struct write would smash the object pointer and the next ivars -> dynamic widget sizing is skipped there.
	if([manager boolValueForKey:@"dynamicWidgetSizing"] && ARIIvarHasType(self, "_gridSizeClassSizes", "{SBHIconGridSizeClassSizes=")) {
		MSHookIvar<struct SBHIconGridSizeClassSizes>(self, "_gridSizeClassSizes") = 
			generateGridSizeClassSizes(cols, rows, UIInterfaceOrientationIsLandscape([ARITweakManager currentDeviceOrientation]));
	}
}

// Models whose location Atria does not know yet (not laid out by a list view) report an oversized grid so
// icons are never pushed onto another page while the icon state loads. iOS 14-16 used 0x7FFF x 0x7FFF.
// iOS 17+ walks every grid cell when it inserts icons into a model - and the icon drag manager builds a temporary
// `copy` of the page model for every proposed drop - so that grid froze SpringBoard in jiggle mode. There the
// stand-in is bounded by Atria's own column/row limit instead.
#define ARI_MAX_GRID 20     // upper limit of hs_columns / hs_rows / dock_columns

static BOOL ARIBoundedGrid(void) {
	return [[ARITweakManager sharedInstance] firmwareVersion] >= 17;
}

// A page of a normal folder (not the root folder's home screen pages / dock). Those keep their own grid: the folder
// icon's miniature grid is laid out from the first page's gridSize (iOS 17+), so the oversized stand-in drew the
// mini icons as one long row outside the folder icon until the folder had been opened once.
static BOOL ARIModelIsInFolder(SBIconListModel *model) {
	Class rootFolder = objc_getClass("SBRootFolder");
	id folder = [model respondsToSelector:@selector(folder)] ? model.folder : nil;
	return folder && rootFolder && ![folder isKindOfClass:rootFolder];
}

%end

// What keeps icons on their pages while SpringBoard loads its icon state with a grid that is not the stock one. In
// the jinsb build the tweak arrives after that, each page's model gets its grid written directly
// (_atriaUpdateModelGridSizes), and these would only be four more hooks on what SpringBoard calls while icons are dragged.
%group ModelLimits
%hook SBIconListModel

- (id)copyWithZone:(NSZone *)zone {
	// %property values live in associated objects and are not copied with the model
	SBIconListModel *copy = %orig;
	if([copy isKindOfClass:objc_getClass("SBIconListModel")] && self._atriaLocation)
		copy._atriaLocation = self._atriaLocation;
	return copy;
}

- (struct SBHIconGridSize)gridSize {
	if(!self._atriaLocation && !ARIModelIsInFolder(self)) {
		if(ARIBoundedGrid()) {
			struct SBHIconGridSize orig = %orig;
			struct SBHIconGridSize size = { .width = (short)MAX(orig.width, ARI_MAX_GRID), .height = (short)MAX(orig.height, ARI_MAX_GRID) };
			return size;
		}
		struct SBHIconGridSize size = { .width = 0x7FFF, .height = 0x7FFF };
		return size;
	}
	// If location is already set, size should have been modified as needed
	return %orig;
}

- (NSUInteger)maxNumberOfIcons {
	// Fix icon limit: icons must not be pushed off the page
	if(!self._atriaLocation && !ARIModelIsInFolder(self)) {
		return ARIBoundedGrid() ? MAX(%orig, (NSUInteger)(ARI_MAX_GRID * ARI_MAX_GRID)) : NSUIntegerMax;
	}
	return %orig;
}

- (NSUInteger)numberOfFreeSlots {
	if((!self._atriaLocation && !ARIModelIsInFolder(self)) || IsLocationRoot(self._atriaLocation)) {
		// icons must not be pushed off the page
		return ARIBoundedGrid() ? MAX(%orig, (NSUInteger)(ARI_MAX_GRID * ARI_MAX_GRID)) : NSUIntegerMax;
	}
	return %orig;
}

%end
%end

// Version specific hooks for widget support
%group Widgets14

%hook SBIconListView

// Will crash on iOS 13 due to method signature changes and ARC trying to retain a non-object
// This hook is to center widgets in their available grid space. By default, they align with the left
// side of the space, which isn't desirable when the layout gets changed. This hook injects our own
// icon origin calculation method that is designed to work outside of the default layout.
- (CGPoint)originForIconAtCoordinate:(struct SBIconCoordinate)co metrics:(SBIconListViewLayoutMetrics *)metrics {
	CGPoint orig = %orig;

	SBIcon *icon = [self iconAtCoordinate:co metrics:metrics];
	if([icon isKindOfClass:objc_getClass("SBWidgetIcon")] && IconListIsRoot(self)) {
		ARITweakManager *manager = [ARITweakManager sharedInstance];
		ARIGridSizeClass iconGridSizeClass = [icon gridSizeClass]; // NSUInteger on 14-16, NSString on 17+
		// This is the actual widget icon display size
		CGSize iconImageSize = [self iconImageSizeForGridSizeClass:iconGridSizeClass];
		// Spacing between icons on the page
		CGSize iconSpacing = [self effectiveIconSpacing];
		// The width that a single icon will take up (plus spacing)
		CGFloat columnWidth = metrics.alignmentIconSize.width + iconSpacing.width;

		// This is the space that we have available to center the widget in
		CGFloat spaceForWidget = columnWidth * [self iconGridSizeForClass:iconGridSizeClass].width;
		// Apple reordered the fields of the struct for iOS 16
		NSUInteger column = [manager firmwareVersion] >= 16 ? co.row : co.col;
		// Calculate horizontal space before the widget on the page (hence the column - 1)
		CGFloat spaceBeforeWidget = columnWidth * (column - 1) - iconSpacing.width / 2.0F;
		// Calculate icon origin using metrics and calculated spacing
		// Ensures the widget has equal horizontal spacing on both sides
		CGFloat originX = metrics.iconInsets.left + spaceBeforeWidget + (spaceForWidget - iconImageSize.width) / 2.0F;

		return CGPointMake(
		 	originX + [manager floatValueForKey:@"hs_widgetXOffset" forListView:self],
			orig.y + [manager floatValueForKey:@"hs_widgetYOffset" forListView:self]
		);
	}
	return orig;
}

%end

%end

// iOS 14-16 only (see below); not installed on iOS 17+, where it would be called for every icon and change nothing
%group WidgetSizes14

%hook SBIconListView

// This hook forces the list view to respect the adjusted grid size of the widgets
- (struct SBHIconGridSize)iconGridSizeForClass:(ARIGridSizeClass)arg1 {
	if(!IconListIsRoot(self)) return %orig;

	// Determine if we need to override the grid sizes
	// Size 0 is a 1x1 icon (not a widget)
	// iOS 17+: grid size classes are strings and the model's class sizes are an object we do not rewrite,
	// so dynamic widget sizing is not applied there (see _atriaUpdateModelGridSizes)
	if([[ARITweakManager sharedInstance] firmwareVersion] >= 17) return %orig;
	if(![[ARITweakManager sharedInstance] boolValueForKey:@"dynamicWidgetSizing"] || arg1 == 0) return %orig;
	return [[self model] gridSizeForGridSizeClass:arg1];
}

%end

%end

%group IconListModelFix14

%hook SBIconListModel

// Unfortunately, the gridSizeForGridSizeClass method on SBIconListModel only exists on iOS 15+
// On iOS 14, we add this method to make it work across versions

%new
- (struct SBHIconGridSize)gridSizeForGridSizeClass:(ARIGridSizeClass)arg1 {
	struct SBHIconGridSizeClassSizes gridSizes = [self iconGridSizeClassSizes];
	switch (arg1) {
		case 1:
		return gridSizes.small;
		case 2:
		return gridSizes.medium;
		case 3:
		return gridSizes.large;
		case 4:
		return gridSizes.extraLarge;
		default:
		struct SBHIconGridSize defaultSize;
		return defaultSize;
	}
}

%end

%end

%ctor {
	ARITweakManager *manager = [ARITweakManager sharedInstance];
	if([manager isEnabled] && [manager boolValueForKey:@"layoutEnabled"]) {
		NSLog(@"[Atria]: Loading hooks from %s", __FILE__);

        %init();
		BOOL native = [ARITweakManager usesNativeLayout];
		if(!native) {
			%init(ModelLimits);
		}

		if([manager firmwareVersion] >= 14) {
			if([manager firmwareVersion] < 15) {
				%init(IconListModelFix14);
			}
			// (centres widgets when the grid is not the stock one; in the native mode only installed when it is needed)
			if(!native || [manager intValueForKey:@"hs_columns"] != 4 || [manager intValueForKey:@"hs_rows"] != 6
				|| [manager floatValueForKey:@"hs_widgetXOffset"] != 0 || [manager floatValueForKey:@"hs_widgetYOffset"] != 0) {
				%init(Widgets14);
			}
			if([manager firmwareVersion] < 17) {
				%init(WidgetSizes14);
			}
        }
	}
}
