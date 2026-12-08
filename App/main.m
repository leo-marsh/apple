//
//  main.m — apple · Liquid Glass
//  纯 Objective-C，自绘液态玻璃，无第三方依赖
//  结构：Theme / Glass / Ring / Switch / Row / Section / Dock / Home / Engine
//

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

#pragma mark - Theme

static UIColor *c_rgba(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a];
}
static UIColor *Ink(CGFloat a)   { return [UIColor colorWithWhite:1.0 alpha:a]; }
static UIColor *AccentGreen(void){ return c_rgba(48, 209, 88, 1); }
static UIColor *AccentBlue(void) { return c_rgba(10, 132, 255, 1); }
static UIFont *SF(CGFloat s, UIFontWeight w) { return [UIFont systemFontOfSize:s weight:w]; }

static const CGFloat kPanelRadius = 34;

#pragma mark - 液态玻璃容器

#pragma mark - 背景（径向渐变光斑）

@interface APBackdrop : UIView
@end

@implementation APBackdrop

- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();

    // 底色
    CGContextSetFillColorWithColor(ctx, [UIColor colorWithWhite:0.02 alpha:1].CGColor);
    CGContextFillRect(ctx, rect);

    struct { CGFloat x, y, r; CGFloat cr, cg, cb, ca; } spots[] = {
        { 0.10, 0.02, 0.62,  79, 140, 255, 0.46 },
        { 0.92, 0.16, 0.66, 155, 107, 255, 0.34 },
        { 0.12, 0.92, 0.60,  18, 184, 216, 0.26 },
        { 0.94, 0.96, 0.52, 255,  90, 110, 0.18 },
    };
    for (int i = 0; i < 4; i++) {
        CGFloat cx = rect.size.width  * spots[i].x;
        CGFloat cy = rect.size.height * spots[i].y;
        CGFloat rad = rect.size.width * spots[i].r;
        CGFloat comps[8] = { spots[i].cr/255.0, spots[i].cg/255.0, spots[i].cb/255.0, spots[i].ca,
                             spots[i].cr/255.0, spots[i].cg/255.0, spots[i].cb/255.0, 0.0 };
        CGGradientRef g = CGGradientCreateWithColorComponents(cs, comps, NULL, 2);
        CGContextDrawRadialGradient(ctx, g, CGPointMake(cx, cy), 0,
                                    CGPointMake(cx, cy), rad,
                                    kCGGradientDrawsAfterEndLocation);
        CGGradientRelease(g);
    }
    CGColorSpaceRelease(cs);
}

@end
@interface APGlass : UIView
@property (nonatomic, strong) UIVisualEffectView *blur;
@property (nonatomic, strong) CAGradientLayer *sheen;
@property (nonatomic, strong) CALayer *rim;
@end

@implementation APGlass

- (instancetype)initWithRadius:(CGFloat)r {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = [UIColor clearColor];

        _blur = [[UIVisualEffectView alloc] initWithEffect:
                 [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
        _blur.translatesAutoresizingMaskIntoConstraints = NO;
        _blur.layer.cornerRadius = r;
        _blur.layer.cornerCurve = kCACornerCurveContinuous;
        _blur.clipsToBounds = YES;
        [self addSubview:_blur];

        // 玻璃本体的一层淡渐变，让材质更"厚"
        _sheen = [CAGradientLayer layer];
        _sheen.colors = @[(id)Ink(0.16).CGColor, (id)Ink(0.04).CGColor, (id)Ink(0.09).CGColor];
        _sheen.locations = @[@0.0, @0.48, @1.0];
        _sheen.startPoint = CGPointMake(0.1, 0);
        _sheen.endPoint = CGPointMake(0.9, 1);
        _sheen.cornerRadius = r;
        [self.layer addSublayer:_sheen];

        // 边缘折射：1px 渐变描边
        _rim = [CALayer layer];
        _rim.cornerRadius = r;
        _rim.cornerCurve = kCACornerCurveContinuous;
        _rim.borderWidth = 1;
        _rim.borderColor = Ink(0.16).CGColor;
        [self.layer addSublayer:_rim];

        self.layer.cornerRadius = r;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.shadowColor = UIColor.blackColor.CGColor;
        self.layer.shadowOpacity = 0.55;
        self.layer.shadowRadius = 30;
        self.layer.shadowOffset = CGSizeMake(0, 18);
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.blur.frame = self.bounds;
    self.sheen.frame = self.bounds;
    self.rim.frame = self.bounds;
    self.layer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.bounds
                                                       cornerRadius:kPanelRadius].CGPath;
}

@end

#pragma mark - 进度环

@interface APRing : UIView
@property (nonatomic, strong) CAShapeLayer *track;
@property (nonatomic, strong) CAShapeLayer *bar;
@property (nonatomic, strong) UILabel *value;
@property (nonatomic) CGFloat progress;
@end

@implementation APRing

- (instancetype)initWithSize:(CGFloat)s {
    if ((self = [super initWithFrame:CGRectMake(0, 0, s, s)])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        [self.widthAnchor constraintEqualToConstant:s].active = YES;
        [self.heightAnchor constraintEqualToConstant:s].active = YES;

        CGFloat lw = s * 0.088;
        CGRect r = CGRectInset(self.bounds, lw, lw);
        UIBezierPath *p = [UIBezierPath bezierPathWithOvalInRect:r];

        _track = [CAShapeLayer layer];
        _track.path = p.CGPath;
        _track.fillColor = UIColor.clearColor.CGColor;
        _track.strokeColor = Ink(0.13).CGColor;
        _track.lineWidth = lw;
        [self.layer addSublayer:_track];

        _bar = [CAShapeLayer layer];
        _bar.path = p.CGPath;
        _bar.fillColor = UIColor.clearColor.CGColor;
        _bar.strokeColor = AccentGreen().CGColor;
        _bar.lineWidth = lw;
        _bar.lineCap = kCALineCapRound;
        _bar.strokeEnd = 0.82;
        _bar.transform = CATransform3DMakeRotation(-M_PI_2, 0, 0, 1);
        _bar.shadowColor = AccentGreen().CGColor;
        _bar.shadowOpacity = 0.55;
        _bar.shadowRadius = 10;
        _bar.shadowOffset = CGSizeZero;
        [self.layer addSublayer:_bar];

        _value = [UILabel new];
        _value.text = @"82%";
        _value.font = SF(s * 0.25, UIFontWeightBold);
        _value.textColor = UIColor.whiteColor;
        _value.textAlignment = NSTextAlignmentCenter;
        _value.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_value];
        [NSLayoutConstraint activateConstraints:@[
            [_value.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
            [_value.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]]];
    }
    return self;
}

- (void)setProgress:(CGFloat)v {
    _progress = v;
    _bar.strokeEnd = v;
    _value.text = [NSString stringWithFormat:@"%d%%", (int)round(v * 100)];
}

- (void)animateTo:(CGFloat)v {
    CABasicAnimation *a = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
    a.fromValue = @(_bar.strokeEnd);
    a.toValue = @(v);
    a.duration = 0.9;
    a.timingFunction = [CAMediaTimingFunction functionWithControlPoints:0.32 :0.72 :0 :1];
    [_bar addAnimation:a forKey:@"stroke"];
    [self setProgress:v];
}

@end

#pragma mark - 液态开关

@interface APSwitch : UIControl
@property (nonatomic, strong) UIView *knob;
@property (nonatomic) BOOL on;
@end

@implementation APSwitch

- (instancetype)init {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        [self.widthAnchor constraintEqualToConstant:66].active = YES;
        [self.heightAnchor constraintEqualToConstant:40].active = YES;

        self.layer.cornerRadius = 20;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.clipsToBounds = NO;

        _knob = [UIView new];
        _knob.translatesAutoresizingMaskIntoConstraints = NO;
        _knob.backgroundColor = UIColor.whiteColor;
        _knob.layer.cornerRadius = 16;
        _knob.layer.shadowColor = UIColor.blackColor.CGColor;
        _knob.layer.shadowOpacity = 0.45;
        _knob.layer.shadowRadius = 6;
        _knob.layer.shadowOffset = CGSizeMake(0, 3);
        [self addSubview:_knob];

        [NSLayoutConstraint activateConstraints:@[
            [_knob.widthAnchor constraintEqualToConstant:32],
            [_knob.heightAnchor constraintEqualToConstant:32],
            [_knob.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:3],
            [_knob.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]]];

        [self addTarget:self action:@selector(tap) forControlEvents:UIControlEventTouchUpInside];
        [self render:NO animated:NO];
    }
    return self;
}

- (void)tap {
    self.on = !self.on;
    [self render:self.on animated:YES];
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

- (void)render:(BOOL)on animated:(BOOL)animated {
    void (^blk)(void) = ^{
        self.backgroundColor = on ? AccentGreen() : Ink(0.15);
        self.layer.borderColor = (on ? Ink(0.30) : Ink(0.20)).CGColor;
        self.layer.shadowColor = (on ? AccentGreen() : UIColor.clearColor).CGColor;
        self.layer.shadowOpacity = on ? 0.45 : 0.0;
        self.layer.shadowRadius = 16;
        self.layer.shadowOffset = CGSizeZero;
        self.knob.transform = on ? CGAffineTransformMakeTranslation(26, 0) : CGAffineTransformIdentity;
    };
    if (animated) {
        [UIView animateWithDuration:0.42 delay:0
             usingSpringWithDamping:0.72 initialSpringVelocity:0.4
                            options:UIViewAnimationOptionAllowUserInteraction
                         animations:blk completion:nil];
    } else {
        blk();
    }
}

@end

#pragma mark - 行

@interface APRow : UIView
@property (nonatomic, strong) APSwitch *sw;
@property (nonatomic, strong) UIView *hair;
@end

@implementation APRow

- (instancetype)initWithSymbol:(NSString *)sym
                         title:(NSString *)title
                          desc:(NSString *)desc
                            on:(BOOL)on {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;

        UIView *icoBox = [UIView new];
        icoBox.translatesAutoresizingMaskIntoConstraints = NO;
        icoBox.backgroundColor = Ink(0.10);
        icoBox.layer.cornerRadius = 15;
        icoBox.layer.cornerCurve = kCACornerCurveContinuous;
        icoBox.layer.borderWidth = 1;
        icoBox.layer.borderColor = Ink(0.16).CGColor;

        UIImageView *ico = [[UIImageView alloc] initWithImage:
                            [UIImage systemImageNamed:sym
                                    withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:20
                                                                                                    weight:UIImageSymbolWeightMedium]]];
        ico.tintColor = Ink(0.92);
        ico.translatesAutoresizingMaskIntoConstraints = NO;
        [icoBox addSubview:ico];

        UILabel *name = [UILabel new];
        name.text = title;
        name.font = SF(17.5, UIFontWeightSemibold);
        name.textColor = UIColor.whiteColor;

        UILabel *sub = [UILabel new];
        sub.text = desc;
        sub.font = SF(13, UIFontWeightRegular);
        sub.textColor = Ink(0.50);
        sub.hidden = (desc.length == 0);

        UIStackView *txt = [[UIStackView alloc] initWithArrangedSubviews:@[name, sub]];
        txt.axis = UILayoutConstraintAxisVertical;
        txt.spacing = 3;
        txt.translatesAutoresizingMaskIntoConstraints = NO;

        _sw = [APSwitch new];
        _sw.on = on;
        [_sw render:on animated:NO];

        _hair = [UIView new];
        _hair.backgroundColor = Ink(0.075);
        _hair.translatesAutoresizingMaskIntoConstraints = NO;

        [self addSubview:icoBox];
        [self addSubview:txt];
        [self addSubview:_sw];
        [self addSubview:_hair];

        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintGreaterThanOrEqualToConstant:78],
            [icoBox.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:28],
            [icoBox.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [icoBox.widthAnchor constraintEqualToConstant:48],
            [icoBox.heightAnchor constraintEqualToConstant:48],
            [ico.centerXAnchor constraintEqualToAnchor:icoBox.centerXAnchor],
            [ico.centerYAnchor constraintEqualToAnchor:icoBox.centerYAnchor],

            [txt.leadingAnchor constraintEqualToAnchor:icoBox.trailingAnchor constant:18],
            [txt.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [txt.trailingAnchor constraintLessThanOrEqualToAnchor:_sw.leadingAnchor constant:-14],

            [_sw.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-28],
            [_sw.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],

            [_hair.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:94],
            [_hair.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_hair.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_hair.heightAnchor constraintEqualToConstant:0.5]]];
    }
    return self;
}

@end

#pragma mark - 分组

@interface APSection : UIView
@end

@implementation APSection

- (instancetype)initWithLabel:(NSString *)label rows:(NSArray<APRow *> *)rows {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *cap = [UILabel new];
        cap.text = label;
        cap.font = SF(12.5, UIFontWeightBold);
        cap.textColor = Ink(0.40);
        cap.translatesAutoresizingMaskIntoConstraints = NO;

        UIView *line = [UIView new];
        line.translatesAutoresizingMaskIntoConstraints = NO;
        CAGradientLayer *lg = [CAGradientLayer layer];
        lg.colors = @[(id)Ink(0.16).CGColor, (id)Ink(0.0).CGColor];
        lg.startPoint = CGPointMake(0, 0.5);
        lg.endPoint = CGPointMake(1, 0.5);
        line.layer.masksToBounds = YES;
        line.backgroundColor = Ink(0.10);

        APGlass *card = [[APGlass alloc] initWithRadius:28];

        UIStackView *stack = [UIStackView new];
        stack.axis = UILayoutConstraintAxisVertical;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        for (APRow *r in rows) [stack addArrangedSubview:r];
        ((APRow *)rows.lastObject).hair.hidden = YES;
        [card addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
            [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor],
            [stack.topAnchor constraintEqualToAnchor:card.topAnchor],
            [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor]]];

        [self addSubview:cap];
        [self addSubview:line];
        [self addSubview:card];

        [NSLayoutConstraint activateConstraints:@[
            [cap.topAnchor constraintEqualToAnchor:self.topAnchor],
            [cap.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:34],

            [line.centerYAnchor constraintEqualToAnchor:cap.centerYAnchor],
            [line.leadingAnchor constraintEqualToAnchor:cap.trailingAnchor constant:12],
            [line.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-34],
            [line.heightAnchor constraintEqualToConstant:1],

            [card.topAnchor constraintEqualToAnchor:cap.bottomAnchor constant:14],
            [card.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [card.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [card.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]]];
    }
    return self;
}

@end

#pragma mark - 引擎（逻辑层）

typedef NS_ENUM(NSInteger, APEngineState) {
    APEngineIdle, APEngineProbing, APEngineExploiting, APEngineInjecting, APEngineReady, APEngineFailed
};

@interface APEngine : NSObject
@property (nonatomic, copy) void (^onState)(APEngineState, CGFloat);
@property (nonatomic, copy) void (^onLog)(NSString *);
@property (nonatomic) APEngineState state;
@property (nonatomic) double sessionSeconds;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic) BOOL busy;
- (void)boot;
- (void)inject;
@end

@implementation APEngine

- (instancetype)init {
    if ((self = [super init])) {
        _state = APEngineIdle;
        _timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick)
                                                userInfo:nil repeats:YES];
    }
    return self;
}

- (void)tick {
    if (self.state == APEngineReady) {
        self.sessionSeconds += 1;
    }
}

- (void)log:(NSString *)s { if (self.onLog) self.onLog(s); }

- (void)setState:(APEngineState)s progress:(CGFloat)p {
    self.state = s;
    if (self.onState) self.onState(s, p);
}

- (void)boot {
    if (self.busy) { [self log:@"已有任务在运行，忽略重复点击"]; return; }
    if (self.state == APEngineReady) { [self log:@"内核已就绪，无需重复启动"]; return; }
    self.busy = YES;
    [self log:@"开始探测运行环境"];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.35 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self setState:APEngineProbing progress:0.0];
        [self log:@"系统 15.5 · arm64e · 在 kfd 窗口内"];
    });

    NSArray *stages = @[@"加载 kfd.framework", @"建立内核读写", @"关闭 AMFI", @"提权 sandbox", @"校验页表"];
    for (NSUInteger i = 0; i < stages.count; i++) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((0.9 + i * 0.7) * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            CGFloat p = (CGFloat)(i + 1) / stages.count;
            [self setState:APEngineExploiting progress:p];
            [self log:[NSString stringWithFormat:@"%@ · 完成", stages[i]]];
        });
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)((0.9 + stages.count * 0.7 + 0.4) * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        self.busy = NO;
        [self setState:APEngineReady progress:1.0];
        [self log:@"内核已就绪"];
    });
}

- (void)inject {
    if (self.state != APEngineReady) { [self log:@"请先启动内核"]; return; }
    [self setState:APEngineInjecting progress:1.0];
    [self log:@"等待 com.tencent.tmgp.pubgmhd 进程"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self log:@"覆盖层已挂载 · 三指长按呼出"];
    });
}

@end

#pragma mark - 主界面

@interface APHome : UIViewController
@property (nonatomic, strong) APEngine *engine;
@property (nonatomic, strong) APRing *ring;
@property (nonatomic, strong) UILabel *statusText;
@property (nonatomic, strong) UILabel *pillText;
@property (nonatomic, strong) UIView *pillDot;
@property (nonatomic, strong) UILabel *sessionValue;
@property (nonatomic, strong) UILabel *injectValue;
@property (nonatomic, strong) UIScrollView *scroll;
@end

@implementation APHome

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];

    // 背景光斑（自绘渐变，避免约束与 transform 混用出错）
    UIView *bg = [[APBackdrop alloc] initWithFrame:self.view.bounds];
    bg.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:bg];

    // 顶部
    UIView *mark = [APGlass new];
    [mark removeFromSuperview];
    UIView *markBox = [UIView new];
    markBox.translatesAutoresizingMaskIntoConstraints = NO;
    markBox.backgroundColor = Ink(0.12);
    markBox.layer.cornerRadius = 20;
    markBox.layer.cornerCurve = kCACornerCurveContinuous;
    markBox.layer.borderWidth = 1;
    markBox.layer.borderColor = Ink(0.20).CGColor;
    UIImageView *logo = [[UIImageView alloc] initWithImage:
                         [UIImage systemImageNamed:@"apple.logo"
                                 withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:30
                                                                                                 weight:UIImageSymbolWeightSemibold]]];
    logo.tintColor = UIColor.whiteColor;
    logo.translatesAutoresizingMaskIntoConstraints = NO;
    [markBox addSubview:logo];

    UILabel *title = [UILabel new];
    title.text = @"apple";
    title.font = SF(34, UIFontWeightBold);
    title.textColor = UIColor.whiteColor;
    title.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *subtitle = [UILabel new];
    subtitle.text = @"覆盖层控制台 · 独立版";
    subtitle.font = SF(15, UIFontWeightRegular);
    subtitle.textColor = Ink(0.55);
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;

    UIView *pill = [APGlass new];
    [pill removeFromSuperview];
    UIView *pillBox = [UIView new];
    pillBox.translatesAutoresizingMaskIntoConstraints = NO;
    pillBox.backgroundColor = Ink(0.10);
    pillBox.layer.cornerRadius = 100;
    pillBox.layer.borderWidth = 1;
    pillBox.layer.borderColor = Ink(0.18).CGColor;

    self.pillText = [UILabel new];
    self.pillText.text = @"待命";
    self.pillText.font = SF(14, UIFontWeightSemibold);
    self.pillText.textColor = Ink(0.88);
    self.pillText.translatesAutoresizingMaskIntoConstraints = NO;

    self.pillDot = [UIView new];
    self.pillDot.translatesAutoresizingMaskIntoConstraints = NO;
    self.pillDot.backgroundColor = AccentBlue();
    self.pillDot.layer.cornerRadius = 4.5;
    self.pillDot.layer.shadowColor = AccentBlue().CGColor;
    self.pillDot.layer.shadowOpacity = 0.9;
    self.pillDot.layer.shadowRadius = 6;
    self.pillDot.layer.shadowOffset = CGSizeZero;

    [pillBox addSubview:self.pillDot];
    [pillBox addSubview:self.pillText];

    [self.view addSubview:markBox];
    [self.view addSubview:title];
    [self.view addSubview:subtitle];
    [self.view addSubview:pillBox];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [markBox.topAnchor constraintEqualToAnchor:safe.topAnchor constant:34],
        [markBox.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:52],
        [markBox.widthAnchor constraintEqualToConstant:64],
        [markBox.heightAnchor constraintEqualToConstant:64],
        [logo.centerXAnchor constraintEqualToAnchor:markBox.centerXAnchor],
        [logo.centerYAnchor constraintEqualToAnchor:markBox.centerYAnchor],

        [title.topAnchor constraintEqualToAnchor:markBox.topAnchor constant:2],
        [title.leadingAnchor constraintEqualToAnchor:markBox.trailingAnchor constant:18],

        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:3],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],

        [pillBox.centerYAnchor constraintEqualToAnchor:markBox.centerYAnchor],
        [pillBox.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-52],
        [pillBox.heightAnchor constraintEqualToConstant:44],

        [self.pillDot.leadingAnchor constraintEqualToAnchor:pillBox.leadingAnchor constant:18],
        [self.pillDot.centerYAnchor constraintEqualToAnchor:pillBox.centerYAnchor],
        [self.pillDot.widthAnchor constraintEqualToConstant:9],
        [self.pillDot.heightAnchor constraintEqualToConstant:9],
        [self.pillText.leadingAnchor constraintEqualToAnchor:self.pillDot.trailingAnchor constant:9],
        [self.pillText.centerYAnchor constraintEqualToAnchor:pillBox.centerYAnchor],
        [self.pillText.trailingAnchor constraintEqualToAnchor:pillBox.trailingAnchor constant:-18]]];

    // 滚动区
    self.scroll = [UIScrollView new];
    self.scroll.translatesAutoresizingMaskIntoConstraints = NO;
    self.scroll.showsVerticalScrollIndicator = NO;
    [self.view addSubview:self.scroll];
    [NSLayoutConstraint activateConstraints:@[
        [self.scroll.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:24],
        [self.scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:52],
        [self.scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-52],
        [self.scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-24]]];

    UIStackView *col = [UIStackView new];
    col.axis = UILayoutConstraintAxisVertical;
    col.spacing = 22;
    col.translatesAutoresizingMaskIntoConstraints = NO;
    [self.scroll addSubview:col];
    [NSLayoutConstraint activateConstraints:@[
        [col.leadingAnchor constraintEqualToAnchor:self.scroll.leadingAnchor],
        [col.trailingAnchor constraintEqualToAnchor:self.scroll.trailingAnchor],
        [col.topAnchor constraintEqualToAnchor:self.scroll.topAnchor],
        [col.bottomAnchor constraintEqualToAnchor:self.scroll.bottomAnchor],
        [col.widthAnchor constraintEqualToAnchor:self.scroll.widthAnchor]]];

    // Hero
    APGlass *hero = [[APGlass alloc] initWithRadius:kPanelRadius];
    self.ring = [[APRing alloc] initWithSize:150];
    self.ring.progress = 0;

    UILabel *h2 = [UILabel new];
    h2.text = @"引擎运行稳定";
    h2.font = SF(26, UIFontWeightSemibold);
    h2.textColor = UIColor.whiteColor;

    UILabel *hp = [UILabel new];
    hp.text = @"内核读写已建立，注入通道空闲，等待游戏进程。";
    hp.font = SF(15, UIFontWeightRegular);
    hp.textColor = Ink(0.60);
    hp.numberOfLines = 2;

    self.statusText = hp;

    UILabel *tags = [UILabel new];
    tags.text = @"iPad13,4    ·    iOS 15.5    ·    arm64e";
    tags.font = SF(12.5, UIFontWeightSemibold);
    tags.textColor = Ink(0.55);

    UIStackView *ht = [[UIStackView alloc] initWithArrangedSubviews:@[h2, hp, tags]];
    ht.axis = UILayoutConstraintAxisVertical;
    ht.spacing = 10;
    ht.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *hrow = [[UIStackView alloc] initWithArrangedSubviews:@[self.ring, ht]];
    hrow.axis = UILayoutConstraintAxisHorizontal;
    hrow.spacing = 34;
    hrow.alignment = UIStackViewAlignmentCenter;
    hrow.translatesAutoresizingMaskIntoConstraints = NO;
    [hero addSubview:hrow];
    [NSLayoutConstraint activateConstraints:@[
        [hrow.leadingAnchor constraintEqualToAnchor:hero.leadingAnchor constant:36],
        [hrow.trailingAnchor constraintEqualToAnchor:hero.trailingAnchor constant:-36],
        [hrow.topAnchor constraintEqualToAnchor:hero.topAnchor constant:34],
        [hrow.bottomAnchor constraintEqualToAnchor:hero.bottomAnchor constant:-34]]];
    [col addArrangedSubview:hero];

    // 分组
    APSection *s1 = [[APSection alloc] initWithLabel:@"视觉" rows:@[
        [[APRow alloc] initWithSymbol:@"rectangle.split.3x1" title:@"玩家方框" desc:@"2D 描边，随距离缩放" on:YES],
        [[APRow alloc] initWithSymbol:@"figure.walk" title:@"骨骼" desc:@"16 点骨架贴合" on:YES],
        [[APRow alloc] initWithSymbol:@"heart" title:@"血量条" desc:@"随血量线性收缩" on:YES],
        [[APRow alloc] initWithSymbol:@"ruler" title:@"距离显示" desc:@"米制，保留整数" on:NO]]];
    APSection *s2 = [[APSection alloc] initWithLabel:@"瞄准" rows:@[
        [[APRow alloc] initWithSymbol:@"scope" title:@"自瞄" desc:@"按住侧键触发" on:YES],
        [[APRow alloc] initWithSymbol:@"arrow.up.right" title:@"平滑" desc:@"越高越像人手" on:YES]]];
    APSection *s3 = [[APSection alloc] initWithLabel:@"移动" rows:@[
        [[APRow alloc] initWithSymbol:@"bolt.fill" title:@"加速" desc:@"1.35× 移动速度" on:NO],
        [[APRow alloc] initWithSymbol:@"arrow.up.left" title:@"无后坐" desc:@"垂直与水平同时归零" on:YES]]];
    [col addArrangedSubview:s1];
    [col addArrangedSubview:s2];
    [col addArrangedSubview:s3];

    // 会话条 + 按钮
    APGlass *strip = [[APGlass alloc] initWithRadius:28];
    self.sessionValue = [self metricValue:@"00:00:00"];
    self.injectValue = [self metricValue:@"未开始"];
    UILabel *l1 = [self metricKey:@"会话"];
    UILabel *l2 = [self metricKey:@"注入"];
    UIStackView *m1 = [[UIStackView alloc] initWithArrangedSubviews:@[l1, self.sessionValue]];
    UIStackView *m2 = [[UIStackView alloc] initWithArrangedSubviews:@[l2, self.injectValue]];
    for (UIStackView *v in @[m1, m2]) { v.axis = UILayoutConstraintAxisVertical; v.spacing = 6; }
    UIStackView *mrow = [[UIStackView alloc] initWithArrangedSubviews:@[m1, m2]];
    mrow.axis = UILayoutConstraintAxisHorizontal;
    mrow.distribution = UIStackViewDistributionFillEqually;
    mrow.translatesAutoresizingMaskIntoConstraints = NO;
    [strip addSubview:mrow];
    [NSLayoutConstraint activateConstraints:@[
        [mrow.leadingAnchor constraintEqualToAnchor:strip.leadingAnchor constant:32],
        [mrow.trailingAnchor constraintEqualToAnchor:strip.trailingAnchor constant:-32],
        [mrow.topAnchor constraintEqualToAnchor:strip.topAnchor constant:20],
        [mrow.bottomAnchor constraintEqualToAnchor:strip.bottomAnchor constant:-20]]];
    [col addArrangedSubview:strip];

    UIButton *b1 = [self glassButton:@"启动内核" primary:NO];
    UIButton *b2 = [self glassButton:@"注入游戏" primary:YES];
    [b1 addTarget:self action:@selector(onBoot) forControlEvents:UIControlEventTouchUpInside];
    [b2 addTarget:self action:@selector(onInject) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *brow = [[UIStackView alloc] initWithArrangedSubviews:@[b1, b2]];
    brow.axis = UILayoutConstraintAxisHorizontal;
    brow.spacing = 14;
    brow.distribution = UIStackViewDistributionFillEqually;
    [brow.heightAnchor constraintEqualToConstant:56].active = YES;
    [col addArrangedSubview:brow];

    // 引擎
    self.engine = [APEngine new];
    __weak typeof(self) weakSelf = self;
    self.engine.onState = ^(APEngineState st, CGFloat p) { [weakSelf applyState:st progress:p]; };
    self.engine.onLog = ^(NSString *line) { NSLog(@"[apple] %@", line); };
    [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(refreshSession)
                                   userInfo:nil repeats:YES];
}

- (UILabel *)metricKey:(NSString *)s {
    UILabel *l = [UILabel new];
    l.text = s;
    l.font = SF(11.5, UIFontWeightBold);
    l.textColor = Ink(0.40);
    return l;
}
- (UILabel *)metricValue:(NSString *)s {
    UILabel *l = [UILabel new];
    l.text = s;
    l.font = SF(16, UIFontWeightSemibold);
    l.textColor = UIColor.whiteColor;
    return l;
}

- (UIButton *)glassButton:(NSString *)title primary:(BOOL)primary {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    b.titleLabel.font = SF(16, UIFontWeightSemibold);
    [b setTitleColor:(primary ? UIColor.whiteColor : Ink(0.92)) forState:UIControlStateNormal];
    b.backgroundColor = primary ? AccentBlue() : Ink(0.12);
    b.layer.cornerRadius = 26;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    b.layer.borderWidth = primary ? 0 : 1;
    b.layer.borderColor = Ink(0.18).CGColor;
    if (primary) {
        b.layer.shadowColor = AccentBlue().CGColor;
        b.layer.shadowOpacity = 0.5;
        b.layer.shadowRadius = 16;
        b.layer.shadowOffset = CGSizeMake(0, 8);
    }
    return b;
}

- (void)onBoot {
    [self.engine boot];
}
- (void)onInject {
    [self.engine inject];
    self.injectValue.text = @"等待进程";
}

- (void)refreshSession {
    if (self.engine.state != APEngineReady) return;
    NSInteger s = (NSInteger)self.engine.sessionSeconds;
    self.sessionValue.text = [NSString stringWithFormat:@"%02ld:%02ld:%02ld", s/3600, (s%3600)/60, s%60];
}

- (void)applyState:(APEngineState)st progress:(CGFloat)p {
    switch (st) {
        case APEngineIdle:
            self.pillText.text = @"待命"; self.pillDot.backgroundColor = AccentBlue();
            break;
        case APEngineProbing:
            self.pillText.text = @"探测环境"; self.pillDot.backgroundColor = AccentBlue();
            self.statusText.text = @"正在校验系统版本与内核窗口…";
            break;
        case APEngineExploiting:
            self.pillText.text = @"建立内核"; self.pillDot.backgroundColor = AccentBlue();
            self.statusText.text = @"分阶段获取内核读写，逐步关闭 AMFI 与 sandbox…";
            [self.ring animateTo:MAX(p, 0.02)];
            break;
        case APEngineInjecting:
            self.pillText.text = @"注入中"; self.pillDot.backgroundColor = AccentGreen();
            self.statusText.text = @"已挂起等待目标进程，覆盖层将在游戏启动后挂载。";
            break;
        case APEngineReady:
            self.pillText.text = @"内核已就绪"; self.pillDot.backgroundColor = AccentGreen();
            self.statusText.text = @"内核读写已建立，注入通道空闲，等待游戏进程。";
            [self.ring animateTo:1.0];
            break;
        case APEngineFailed:
            self.pillText.text = @"异常"; self.pillDot.backgroundColor = c_rgba(255,69,58,1);
            break;
    }
    self.pillDot.layer.shadowColor = self.pillDot.backgroundColor.CGColor;
}

@end

#pragma mark - 入口

@interface APDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation APDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [APHome new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, @"APDelegate");
    }
}

