//
// Created by ren7995 on 2021-07-06 14:59:57
// Copyright (c) 2021 ren7995. All rights reserved.
//

#import "Shared.h"
#include <objc/runtime.h>
#import "../Manager/ARITweakManager.h"

// Instead of hooking the page dots directly, we hijack the layout method
// on the root folder view for optimal performance. Works on iOS 13-15
// The metrics struct grew over the years (iOS 14: 11 fields / 328 bytes, iOS 27.2: 15 fields / 456 bytes).
// Atria re-runs this method with NULL (cached metrics) while editing, so cache the caller's struct as raw bytes
// using the size taken from the runtime type encoding instead of a compile-time struct definition.
static size_t ariMetricsSize = 0;
static void *ariCachedMetrics = NULL;
static BOOL ariHaveCachedMetrics = NO;

static size_t ARIMetricsSizeFromMethod(Class cls) {
	Method m = class_getInstanceMethod(cls, @selector(layoutPageControlWithMetrics:));
	if(!m) return 0;
	char *arg = method_copyArgumentType(m, 2);   // "r^{SBRootFolderViewMetrics=...}"
	if(!arg) return 0;
	const char *t = arg;
	while(*t == 'r' || *t == 'n' || *t == 'N' || *t == 'o' || *t == 'O' || *t == 'R' || *t == 'V') t++;
	NSUInteger size = 0;
	if(*t == '^') {
		@try { NSGetSizeAndAlignment(t + 1, &size, NULL); } @catch(NSException *e) { size = 0; }
	}
	free(arg);
	return size;
}

%hook SBRootFolderView

- (void)layoutPageControlWithMetrics:(const struct SBRootFolderViewMetrics *)metrics {
	if(metrics && ariCachedMetrics) {
		memcpy(ariCachedMetrics, metrics, ariMetricsSize);
		ariHaveCachedMetrics = YES;
	} else if(!metrics) {
		// Atria's own relayout request; without a cached struct there is nothing safe to pass
		if(!ariHaveCachedMetrics) return;
		metrics = (const struct SBRootFolderViewMetrics *)ariCachedMetrics;
	}
	%orig(metrics);

	ARITweakManager *manager = [ARITweakManager sharedInstance];
	UIView *pageControl = [manager firmwareVersion] >= 16 ? self.scrollAccessoryView : self.pageControl;
	CGRect newFrame = pageControl.frame;
	newFrame.origin.x += [manager floatValueForKey:@"pagedot_offsetX"];
	newFrame.origin.y += [manager floatValueForKey:@"pagedot_offsetY"];
	pageControl.frame = newFrame;
}

%end

%ctor {
	if([[ARITweakManager sharedInstance] isEnabled]) {
		NSLog(@"[Atria]: Loading hooks from %s", __FILE__);
        ariMetricsSize = ARIMetricsSizeFromMethod(objc_getClass("SBRootFolderView"));
        if(ariMetricsSize > 0 && ariMetricsSize < 64 * 1024) ariCachedMetrics = calloc(1, ariMetricsSize);
        NSLog(@"[Atria]: SBRootFolderViewMetrics is %zu bytes", ariMetricsSize);
        %init();
	}
}

