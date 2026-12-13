#import <UIKit/UIKit.h>

@interface MCHud : NSObject
@property (nonatomic, strong) UIButton *button;
@property (nonatomic) BOOL expanded;
@end

@implementation MCHud

- (UIWindow *)window {
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if (![scene isKindOfClass:UIWindowScene.class]) continue;
        for (UIWindow *w in ((UIWindowScene *)scene).windows)
            if (w.isKeyWindow) return w;
    }
    return UIApplication.sharedApplication.windows.firstObject;
}

- (void)tick {
    UIWindow *w = [self window];
    if (!w) return;
    if (!self.button) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.55];
        b.titleLabel.font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightBold];
        b.layer.cornerRadius = 6;
        [b addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
        self.button = b;
    }
    if (self.button.superview != w) [w addSubview:self.button];
    [w bringSubviewToFront:self.button];
    [self render];
}

- (void)toggle {
    self.expanded = !self.expanded;
    [self render];
}

- (void)render {
    NSString *text = @"MC";
    if (self.expanded) {
        UIDevice.currentDevice.batteryMonitoringEnabled = YES;
        NSDateFormatter *f = [NSDateFormatter new];
        f.timeStyle = NSDateFormatterShortStyle;
        float level = UIDevice.currentDevice.batteryLevel;
        NSString *battery = level < 0 ? @"?" : [NSString stringWithFormat:@"%.0f%%", level * 100];
        text = [NSString stringWithFormat:@"%@  |  %@", [f stringFromDate:NSDate.date], battery];
    }
    [self.button setTitle:text forState:UIControlStateNormal];
    CGFloat top = self.button.superview.safeAreaInsets.top;
    self.button.frame = CGRectMake(60, top + 6, self.expanded ? 150 : 36, 26);
}
@end

static MCHud *hud;

__attribute__((constructor)) static void start(void) {
    dispatch_async(dispatch_get_main_queue(), ^{
        hud = [MCHud new];
        [NSTimer scheduledTimerWithTimeInterval:1.0 target:hud selector:@selector(tick) userInfo:nil repeats:YES];
    });
}
