#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

@interface MuaKinh : NSObject
@end

@implementation MuaKinh {
    UIView *glass;
    UIImage *drop;
    NSTimer *timer;
}

// Vẽ sẵn một giọt nước: viền tối nhẹ, đốm sáng ở trên
- (UIImage *)makeDrop {
    UIGraphicsImageRenderer *r = [[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(32, 40)];
    return [r imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        UIBezierPath *p = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(2, 2, 28, 36)];
        [[UIColor colorWithWhite:0.85 alpha:0.18] setFill];
        [p fill];
        [[UIColor colorWithWhite:0.0 alpha:0.30] setStroke];
        p.lineWidth = 1.5;
        [p stroke];
        [[UIColor colorWithWhite:1.0 alpha:0.75] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(9, 7, 8, 7)] fill];
        [[UIColor colorWithWhite:1.0 alpha:0.35] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(10, 29, 13, 5)] fill];
    }];
}

- (void)spawn {
    if (glass.layer.sublayers.count > 140) return;
    CGSize s = glass.bounds.size;
    CGFloat w = 4 + arc4random_uniform(13);
    BOOL slide = w > 11 && arc4random_uniform(3) == 0;

    CALayer *l = [CALayer layer];
    l.contents = (__bridge id)drop.CGImage;
    l.bounds = CGRectMake(0, 0, w, w * 1.25);
    l.position = CGPointMake(arc4random_uniform((uint32_t)s.width), arc4random_uniform((uint32_t)s.height));
    l.opacity = 0;

    CFTimeInterval life = 2.0 + arc4random_uniform(30) / 10.0;
    CAKeyframeAnimation *fade = [CAKeyframeAnimation animationWithKeyPath:@"opacity"];
    fade.values = @[@0, @1, @0.9, @0];
    fade.keyTimes = @[@0, @0.04, @0.75, @1];
    CAAnimationGroup *g = [CAAnimationGroup animation];
    g.animations = @[fade];
    if (slide) {
        CABasicAnimation *fall = [CABasicAnimation animationWithKeyPath:@"position.y"];
        fall.byValue = @(60 + arc4random_uniform(160));
        fall.duration = life;
        fall.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseIn];
        g.animations = @[fade, fall];
    }
    g.duration = life;

    [CATransaction begin];
    [CATransaction setCompletionBlock:^{ [l removeFromSuperlayer]; }];
    [glass.layer addSublayer:l];
    [l addAnimation:g forKey:@"rain"];
    [CATransaction commit];
}

- (void)toggle {
    if (timer) {
        [timer invalidate];
        timer = nil;
        glass.layer.sublayers = nil;
    } else {
        timer = [NSTimer scheduledTimerWithTimeInterval:0.06 target:self
                                               selector:@selector(spawn) userInfo:nil repeats:YES];
    }
}

- (void)install {
    UIWindow *win = nil;
    for (UIScene *s in UIApplication.sharedApplication.connectedScenes)
        if ([s isKindOfClass:UIWindowScene.class])
            for (UIWindow *w in ((UIWindowScene *)s).windows)
                if (w.isKeyWindow) win = w;
    if (!win) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [self install]; });
        return;
    }
    drop = [self makeDrop];
    glass = [[UIView alloc] initWithFrame:win.bounds];
    glass.userInteractionEnabled = NO;   // không chặn nút điều khiển của game
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glass.clipsToBounds = YES;
    [win addSubview:glass];

    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    b.frame = CGRectMake(win.bounds.size.width - 180, 8, 60, 32);
    b.backgroundColor = [UIColor colorWithWhite:0 alpha:0.6];
    b.layer.cornerRadius = 8;
    [b setTitle:@"Mưa" forState:UIControlStateNormal];
    [b addTarget:self action:@selector(toggle) forControlEvents:UIControlEventTouchUpInside];
    [win addSubview:b];
}
@end

__attribute__((constructor)) static void muaInit(void) {
    static MuaKinh *mua;
    dispatch_async(dispatch_get_main_queue(), ^{
        mua = [MuaKinh new];
        [mua install];
    });
}
