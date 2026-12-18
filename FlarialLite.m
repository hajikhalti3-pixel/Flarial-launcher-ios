// FlarialLite - minimales FPS-Overlay fuer Minecraft iOS (Dylib)
// Hookt -[CAMetalLayer nextDrawable] per ObjC-Runtime: ein Aufruf = ein Frame.
// Keine festen Offsets noetig, daher update-sicher.

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Metal/Metal.h>
#import <objc/runtime.h>
#import <stdatomic.h>

static _Atomic uint32_t gFrames = 0;
static IMP gOrigNextDrawable = NULL;
static UILabel *gLabel = nil;

// ---------------------------------------------------------------- Hook

static id<CAMetalDrawable> hooked_nextDrawable(id self, SEL _cmd) {
    id<CAMetalDrawable> d =
        ((id<CAMetalDrawable> (*)(id, SEL))gOrigNextDrawable)(self, _cmd);
    if (d) {
        atomic_fetch_add_explicit(&gFrames, 1, memory_order_relaxed);
    }
    return d;
}

static void InstallHook(void) {
    Method m = class_getInstanceMethod([CAMetalLayer class], @selector(nextDrawable));
    if (!m) return;
    gOrigNextDrawable = method_getImplementation(m);
    method_setImplementation(m, (IMP)hooked_nextDrawable);
}

// ---------------------------------------------------------------- UI

static UIWindow *FindWindow(void) {
    UIWindow *fallback = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
        if (![s isKindOfClass:[UIWindowScene class]]) continue;
        UIWindowScene *ws = (UIWindowScene *)s;
        for (UIWindow *w in ws.windows) {
            if (!fallback) fallback = w;
            if (w.isKeyWindow) return w;
        }
    }
    return fallback;
}

static void SetupOverlay(void) {
    UIWindow *win = FindWindow();
    if (!win) {
        // Spiel ist noch nicht fertig gestartet, spaeter nochmal versuchen
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{ SetupOverlay(); });
        return;
    }

    CGFloat top = win.safeAreaInsets.top + 6;
    CGFloat left = win.safeAreaInsets.left + 10;

    gLabel = [[UILabel alloc] initWithFrame:CGRectMake(left, top, 90, 24)];
    gLabel.userInteractionEnabled = NO; // Touches gehen durch ans Spiel
    gLabel.backgroundColor = [UIColor colorWithWhite:0 alpha:0.45];
    gLabel.textColor = UIColor.whiteColor;
    gLabel.textAlignment = NSTextAlignmentCenter;
    gLabel.font = [UIFont monospacedSystemFontOfSize:13 weight:UIFontWeightSemibold];
    gLabel.layer.cornerRadius = 6;
    gLabel.layer.masksToBounds = YES;
    gLabel.text = @"-- FPS";
    [win addSubview:gLabel];

    // Einmal pro Sekunde: Frames zaehlen, anzeigen, zuruecksetzen
    [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *t) {
        uint32_t f = atomic_exchange_explicit(&gFrames, 0, memory_order_relaxed);
        gLabel.text = [NSString stringWithFormat:@"%u FPS", f];
        // Label immer ganz oben halten
        if (gLabel.superview) [gLabel.superview bringSubviewToFront:gLabel];
    }];
}

// ---------------------------------------------------------------- Einstieg

__attribute__((constructor))
static void FlarialLiteInit(void) {
    InstallHook();
    dispatch_async(dispatch_get_main_queue(), ^{ SetupOverlay(); });
}
