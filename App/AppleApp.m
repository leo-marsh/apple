//
//  AppleApp.m — apple · 游戏辅助（双主题 / 横竖屏 / 自绘组件）
//

#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

static UIColor *RGBA(CGFloat r, CGFloat g, CGFloat b, CGFloat a) {
    return [UIColor colorWithRed:r/255.0 green:g/255.0 blue:b/255.0 alpha:a];
}
static UIFont *SF(CGFloat s, UIFontWeight w) { return [UIFont systemFontOfSize:s weight:w]; }

#pragma mark - 主题

@interface APTheme : NSObject
@property (nonatomic) BOOL dark;
@property (nonatomic, strong) UIColor *bg,*ink,*ink2,*ink3,*card,*cardBorder,*hair,*seg,*segOn,*segOnText;
@property (nonatomic, strong) UIColor *blue,*green,*orange,*purple,*red,*gray,*glowWarm,*glowCool;
+ (instancetype)shared;
- (void)reload;
@end

@implementation APTheme
+ (instancetype)shared {
    static APTheme *t; static dispatch_once_t once;
    dispatch_once(&once, ^{ t = [APTheme new]; t.dark = YES; [t reload]; });
    return t;
}
- (void)reload {
    if (self.dark) {
        self.bg = RGBA(10,9,8,1);           self.ink = RGBA(245,245,247,1);
        self.ink2 = RGBA(235,235,245,0.60); self.ink3 = RGBA(235,235,245,0.34);
        self.card = RGBA(255,255,255,0.055);self.cardBorder = RGBA(255,255,255,0.08);
        self.hair = RGBA(255,255,255,0.07); self.seg = RGBA(255,255,255,0.10);
        self.segOn = RGBA(255,255,255,0.92);self.segOnText = RGBA(10,9,8,1);
        self.glowWarm = RGBA(120,78,40,0.55);self.glowCool = RGBA(60,40,80,0.40);
    } else {
        self.bg = RGBA(242,242,247,1);      self.ink = RGBA(28,28,30,1);
        self.ink2 = RGBA(60,60,67,0.60);    self.ink3 = RGBA(60,60,67,0.32);
        self.card = RGBA(255,255,255,0.86); self.cardBorder = RGBA(0,0,0,0.06);
        self.hair = RGBA(60,60,67,0.12);    self.seg = RGBA(118,118,128,0.12);
        self.segOn = RGBA(255,255,255,1);   self.segOnText = RGBA(28,28,30,1);
        self.glowWarm = RGBA(255,196,140,0.55);self.glowCool = RGBA(200,180,255,0.42);
    }
    self.blue = RGBA(10,132,255,1); self.green = RGBA(48,209,88,1);
    self.orange = RGBA(255,159,10,1); self.purple = RGBA(191,90,242,1);
    self.red = RGBA(255,69,58,1);   self.gray = RGBA(142,142,147,1);
}
@end

#define TH APTheme.shared

#pragma mark - 背景

@interface APBackdrop : UIView @end
@implementation APBackdrop
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    CGContextSetFillColorWithColor(ctx, TH.bg.CGColor);
    CGContextFillRect(ctx, rect);
    CGFloat w = rect.size.width, h = rect.size.height;
    for (int i = 0; i < 2; i++) {
        UIColor *c = (i == 0 ? TH.glowWarm : TH.glowCool);
        CGFloat r, g, b, a;
        [c getRed:&r green:&g blue:&b alpha:&a];
        CGFloat comps[8] = { r, g, b, a, r, g, b, 0 };
        CGGradientRef grad = CGGradientCreateWithColorComponents(cs, comps, NULL, 2);
        CGPoint p = (i == 0) ? CGPointMake(w * 0.02, -h * 0.06) : CGPointMake(w * 1.02, h * 1.04);
        CGContextDrawRadialGradient(ctx, grad, p, 0, p, w * 0.75, kCGGradientDrawsAfterEndLocation);
        CGGradientRelease(grad);
    }
    CGColorSpaceRelease(cs);
}
@end

#pragma mark - 卡片

@interface APCard : UIView
@property (nonatomic, strong) UIStackView *stack;
- (instancetype)initWithRadius:(CGFloat)r;
@end
@implementation APCard
- (instancetype)initWithRadius:(CGFloat)r {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = TH.card;
        self.layer.cornerRadius = r;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = TH.cardBorder.CGColor;
        _stack = [UIStackView new];
        _stack.axis = UILayoutConstraintAxisVertical;
        _stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_stack];
        [NSLayoutConstraint activateConstraints:@[
            [_stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_stack.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]]];
    }
    return self;
}
@end

#pragma mark - 开关

@interface APSwitch : UIControl
@property (nonatomic, strong) UIView *knob;
@property (nonatomic) BOOL on;
@end
@implementation APSwitch
- (instancetype)init {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        [self.widthAnchor constraintEqualToConstant:51].active = YES;
        [self.heightAnchor constraintEqualToConstant:31].active = YES;
        self.layer.cornerRadius = 15.5;
        self.backgroundColor = RGBA(120,120,128,0.32);
        _knob = [UIView new];
        _knob.translatesAutoresizingMaskIntoConstraints = NO;
        _knob.backgroundColor = UIColor.whiteColor;
        _knob.layer.cornerRadius = 13.5;
        _knob.layer.shadowColor = UIColor.blackColor.CGColor;
        _knob.layer.shadowOpacity = 0.35;
        _knob.layer.shadowRadius = 4;
        _knob.layer.shadowOffset = CGSizeMake(0, 2);
        [self addSubview:_knob];
        [NSLayoutConstraint activateConstraints:@[
            [_knob.widthAnchor constraintEqualToConstant:27],
            [_knob.heightAnchor constraintEqualToConstant:27],
            [_knob.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:2],
            [_knob.centerYAnchor constraintEqualToAnchor:self.centerYAnchor]]];
        [self addTarget:self action:@selector(tap) forControlEvents:UIControlEventTouchUpInside];
    }
    return self;
}
- (void)tap {
    self.on = !self.on;
    [self render];
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}
- (void)render {
    BOOL on = _on;
    [UIView animateWithDuration:0.38 delay:0 usingSpringWithDamping:0.78 initialSpringVelocity:0.3
                        options:UIViewAnimationOptionAllowUserInteraction animations:^{
        self.backgroundColor = on ? TH.green : RGBA(120,120,128,0.32);
        self.knob.transform = on ? CGAffineTransformMakeTranslation(20, 0) : CGAffineTransformIdentity;
    } completion:nil];
}
- (void)setOn:(BOOL)on { _on = on; [self render]; }
@end

#pragma mark - 图标块

static UIView *makeTile(NSString *sym, UIColor *ca, UIColor *cb) {
    UIView *v = [UIView new];
    v.translatesAutoresizingMaskIntoConstraints = NO;
    [v.widthAnchor constraintEqualToConstant:32].active = YES;
    [v.heightAnchor constraintEqualToConstant:32].active = YES;
    v.layer.cornerRadius = 9;
    v.layer.cornerCurve = kCACornerCurveContinuous;
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = CGRectMake(0, 0, 32, 32);
    g.colors = @[(id)ca.CGColor, (id)cb.CGColor];
    g.startPoint = CGPointMake(0, 0);
    g.endPoint = CGPointMake(1, 1);
    g.cornerRadius = 9;
    [v.layer addSublayer:g];
    UIImageView *iv = [[UIImageView alloc] initWithImage:
        [UIImage systemImageNamed:sym withConfiguration:
            [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold]]];
    iv.tintColor = UIColor.whiteColor;
    iv.translatesAutoresizingMaskIntoConstraints = NO;
    [v addSubview:iv];
    [NSLayoutConstraint activateConstraints:@[
        [iv.centerXAnchor constraintEqualToAnchor:v.centerXAnchor],
        [iv.centerYAnchor constraintEqualToAnchor:v.centerYAnchor]]];
    return v;
}

#pragma mark - 行

@interface APRow : UIView
@property (nonatomic, strong) UIView *hair;
@end
@implementation APRow
- (instancetype)initWithIcon:(UIView *)icon title:(NSString *)t trailing:(UIView *)trailing {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *name = [UILabel new];
        name.text = t;
        name.font = SF(16.5, UIFontWeightRegular);
        name.textColor = TH.ink;
        name.translatesAutoresizingMaskIntoConstraints = NO;
        _hair = [UIView new];
        _hair.backgroundColor = TH.hair;
        _hair.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:icon];
        [self addSubview:name];
        [self addSubview:trailing];
        [self addSubview:_hair];
        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintGreaterThanOrEqualToConstant:56],
            [icon.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [icon.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [name.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:14],
            [name.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [trailing.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [trailing.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [name.trailingAnchor constraintLessThanOrEqualToAnchor:trailing.leadingAnchor constant:-10],
            [_hair.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:62],
            [_hair.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_hair.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_hair.heightAnchor constraintEqualToConstant:0.5]]];
    }
    return self;
}
+ (UILabel *)value:(NSString *)v {
    UILabel *l = [UILabel new];
    l.text = v;
    l.font = SF(16, UIFontWeightRegular);
    l.textColor = TH.ink2;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    return l;
}
@end

#pragma mark - 滑杆

@interface APSlider : UIView
@property (nonatomic) CGFloat v;
@property (nonatomic, strong) UIView *track,*fill,*knob;
@property (nonatomic, strong) UILabel *valueLabel;
@end
@implementation APSlider
- (instancetype)initWithTitle:(NSString *)title value:(CGFloat)v {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *t = [UILabel new];
        t.text = title; t.font = SF(16, UIFontWeightRegular); t.textColor = TH.ink;
        t.translatesAutoresizingMaskIntoConstraints = NO;

        _valueLabel = [UILabel new];
        _valueLabel.font = SF(15, UIFontWeightRegular);
        _valueLabel.textColor = TH.ink2;
        _valueLabel.textAlignment = NSTextAlignmentRight;
        _valueLabel.translatesAutoresizingMaskIntoConstraints = NO;

        _track = [UIView new];
        _track.translatesAutoresizingMaskIntoConstraints = NO;
        _track.backgroundColor = RGBA(120,120,128,0.30);
        _track.layer.cornerRadius = 2;

        _fill = [UIView new];
        _fill.translatesAutoresizingMaskIntoConstraints = NO;
        _fill.backgroundColor = TH.blue;
        _fill.layer.cornerRadius = 2;

        _knob = [UIView new];
        _knob.translatesAutoresizingMaskIntoConstraints = NO;
        _knob.backgroundColor = UIColor.whiteColor;
        _knob.layer.cornerRadius = 12;
        _knob.layer.shadowColor = UIColor.blackColor.CGColor;
        _knob.layer.shadowOpacity = 0.4;
        _knob.layer.shadowRadius = 5;
        _knob.layer.shadowOffset = CGSizeMake(0, 2);

        [self addSubview:t];
        [self addSubview:_valueLabel];
        [self addSubview:_track];
        [self addSubview:_fill];
        [self addSubview:_knob];

        [NSLayoutConstraint activateConstraints:@[
            [t.topAnchor constraintEqualToAnchor:self.topAnchor constant:16],
            [t.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [_valueLabel.centerYAnchor constraintEqualToAnchor:t.centerYAnchor],
            [_valueLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [_valueLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:t.trailingAnchor constant:8],
            [_track.topAnchor constraintEqualToAnchor:t.bottomAnchor constant:16],
            [_track.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [_track.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [_track.heightAnchor constraintEqualToConstant:4],
            [_track.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-20],
            [_fill.leadingAnchor constraintEqualToAnchor:_track.leadingAnchor],
            [_fill.centerYAnchor constraintEqualToAnchor:_track.centerYAnchor],
            [_fill.heightAnchor constraintEqualToConstant:4],
            [_knob.centerYAnchor constraintEqualToAnchor:_track.centerYAnchor],
            [_knob.widthAnchor constraintEqualToConstant:24],
            [_knob.heightAnchor constraintEqualToConstant:24]]];

        UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
        [_track addGestureRecognizer:pan];
        [_knob addGestureRecognizer:[[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)]];

        _v = v;
    }
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    [self applyV];
}
- (void)applyV {
    CGFloat w = self.track.bounds.size.width;
    if (w <= 0) return;
    self.fill.frame = CGRectMake(0, 0, w * self.v, 4);
    self.knob.center = CGPointMake(w * self.v, 2);
}
- (void)onPan:(UIPanGestureRecognizer *)g {
    CGPoint p = [g locationInView:self.track];
    CGFloat w = MAX(self.track.bounds.size.width, 1);
    self.v = MAX(0, MIN(1, p.x / w));
    [self applyV];
}
@end

#pragma mark - 分段

@interface APSegmented : UIView
@property (nonatomic, strong) NSArray<UILabel *> *labels;
@property (nonatomic, strong) UIView *pill;
@property (nonatomic) NSInteger index;
@end
@implementation APSegmented
- (instancetype)initWithItems:(NSArray<NSString *> *)items {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = TH.seg;
        self.layer.cornerRadius = 13;
        self.layer.cornerCurve = kCACornerCurveContinuous;

        _pill = [UIView new];
        _pill.backgroundColor = TH.segOn;
        _pill.layer.cornerRadius = 10;
        _pill.layer.shadowColor = UIColor.blackColor.CGColor;
        _pill.layer.shadowOpacity = 0.22;
        _pill.layer.shadowRadius = 3;
        _pill.layer.shadowOffset = CGSizeMake(0, 1);
        [self addSubview:_pill];

        UIStackView *stack = [UIStackView new];
        stack.axis = UILayoutConstraintAxisHorizontal;
        stack.distribution = UIStackViewDistributionFillEqually;
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        NSMutableArray *ls = [NSMutableArray array];
        for (NSString *s in items) {
            UILabel *l = [UILabel new];
            l.text = s;
            l.font = SF(14, UIFontWeightSemibold);
            l.textColor = TH.ink2;
            l.textAlignment = NSTextAlignmentCenter;
            l.userInteractionEnabled = YES;
            [l addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTap:)]];
            [stack addArrangedSubview:l];
            [ls addObject:l];
        }
        _labels = ls;
        [self addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:3],
            [stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-3],
            [stack.topAnchor constraintEqualToAnchor:self.topAnchor constant:3],
            [stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-3],
            [self.heightAnchor constraintEqualToConstant:44]]];
        self.index = 0;
    }
    return self;
}
- (void)onTap:(UITapGestureRecognizer *)g {
    NSUInteger i = [self.labels indexOfObject:g.view];
    if (i == NSNotFound) return;
    [self select:i animated:YES];
}
- (void)select:(NSInteger)i animated:(BOOL)animated {
    _index = i;
    void (^blk)(void) = ^{
        for (NSUInteger k = 0; k < self.labels.count; k++)
            self.labels[k].textColor = (k == (NSUInteger)i) ? TH.segOnText : TH.ink2;
        UIView *l = self.labels[i];
        CGFloat w = l.superview.bounds.size.width / MAX((CGFloat)self.labels.count, 1);
        self.pill.frame = CGRectMake(3 + w * i, 3, w - 6, 38);
    };
    if (animated)
        [UIView animateWithDuration:0.36 delay:0 usingSpringWithDamping:0.85 initialSpringVelocity:0.3
                            options:UIViewAnimationOptionAllowUserInteraction animations:blk completion:nil];
    else blk();
}
- (void)layoutSubviews { [super layoutSubviews]; [self select:self.index animated:NO]; }
@end

#pragma mark - 雷达

@interface APRadar : UIView @end
@implementation APRadar
- (instancetype)init {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = TH.card;
        self.layer.cornerRadius = 20;
        self.layer.borderWidth = 1;
        self.layer.borderColor = TH.cardBorder.CGColor;
        self.clipsToBounds = YES;
    }
    return self;
}
- (void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat cx = rect.size.width / 2, cy = rect.size.height / 2;
    CGFloat r = MIN(rect.size.width, rect.size.height) * 0.40;
    CGContextSetLineWidth(ctx, 1);
    CGContextSetStrokeColorWithColor(ctx, RGBA(255,255,255,0.22).CGColor);
    CGFloat dash[2] = { 4, 5 };
    CGContextSetLineDash(ctx, 0, dash, 2);
    CGContextStrokeEllipseInRect(ctx, CGRectMake(cx - r, cy - r, r * 2, r * 2));
    CGContextSetLineDash(ctx, 0, NULL, 0);
    CGContextSetFillColorWithColor(ctx, TH.red.CGColor);
    CGContextFillEllipseInRect(ctx, CGRectMake(cx - 6, cy - 6, 12, 12));
    CGContextSetStrokeColorWithColor(ctx, TH.red.CGColor);
    CGContextSetLineWidth(ctx, 1.5);
    CGContextStrokeRect(ctx, CGRectMake(cx + r * 0.62, cy - 24, 26, 46));
}
@end

#pragma mark - 主界面

@interface APHome : UIViewController
@property (nonatomic, strong) APBackdrop *backdrop;
@property (nonatomic, strong) UIStackView *cols;
@property (nonatomic, strong) UIButton *themeBtn;
@property (nonatomic, strong) UILabel *sessionLabel;
@property (nonatomic, strong) NSTimer *timer;
@property (nonatomic) NSInteger seconds;
@end

@implementation APHome

- (UIStatusBarStyle)preferredStatusBarStyle {
    return TH.dark ? UIStatusBarStyleLightContent : UIStatusBarStyleDarkContent;
}

- (UILabel *)lab:(NSString *)t font:(UIFont *)f color:(UIColor *)c {
    UILabel *l = [UILabel new];
    l.text = t; l.font = f; l.textColor = c;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    return l;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = TH.bg;

    self.backdrop = [[APBackdrop alloc] initWithFrame:self.view.bounds];
    self.backdrop.backgroundColor = UIColor.clearColor;
    self.backdrop.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.backdrop];

    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    [self.view addSubview:scroll];

    self.cols = [UIStackView new];
    self.cols.axis = UILayoutConstraintAxisHorizontal;
    self.cols.spacing = 34;
    self.cols.alignment = UIStackViewAlignmentTop;
    self.cols.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:self.cols];

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:safe.topAnchor constant:18],
        [scroll.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:40],
        [scroll.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-40],
        [scroll.bottomAnchor constraintEqualToAnchor:safe.bottomAnchor constant:-18],
        [self.cols.topAnchor constraintEqualToAnchor:scroll.topAnchor],
        [self.cols.leadingAnchor constraintEqualToAnchor:scroll.leadingAnchor],
        [self.cols.trailingAnchor constraintEqualToAnchor:scroll.trailingAnchor],
        [self.cols.bottomAnchor constraintEqualToAnchor:scroll.bottomAnchor]]];

    [self buildLeft];
    [self buildRight];

    self.timer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(tick)
                                                userInfo:nil repeats:YES];
}

- (void)buildLeft {
    UIStackView *left = [UIStackView new];
    left.axis = UILayoutConstraintAxisVertical;
    left.spacing = 16;
    left.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *nav = [UIStackView new];
    nav.axis = UILayoutConstraintAxisHorizontal;
    nav.translatesAutoresizingMaskIntoConstraints = NO;
    [nav addArrangedSubview:[self lab:@"‹ 辅助功能" font:SF(17, UIFontWeightRegular) color:TH.blue]];
    UIView *sp = [UIView new];
    [nav addArrangedSubview:sp];
    [nav addArrangedSubview:[self lab:@"完成" font:SF(17, UIFontWeightSemibold) color:TH.blue]];
    [left addArrangedSubview:nav];

    [left addArrangedSubview:[self lab:@"游戏辅助" font:SF(38, UIFontWeightBold) color:TH.ink]];
    [left addArrangedSubview:[self lab:@"Game Assist · 由本机引擎实时计算"
                                 font:SF(13.5, UIFontWeightRegular) color:TH.ink2]];

    // 设备卡
    APCard *dev = [[APCard alloc] initWithRadius:20];
    UIView *row = [UIView new];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    UIView *icon = [UIView new];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.layer.cornerRadius = 12;
    icon.layer.cornerCurve = kCACornerCurveContinuous;
    icon.backgroundColor = RGBA(220,60,52,1);
    UILabel *glyph = [self lab:@"A" font:SF(20, UIFontWeightHeavy) color:UIColor.whiteColor];
    glyph.textAlignment = NSTextAlignmentCenter;
    [icon addSubview:glyph];
    [row addSubview:icon];

    UIStackView *txt = [UIStackView new];
    txt.axis = UILayoutConstraintAxisVertical;
    txt.spacing = 3;
    txt.translatesAutoresizingMaskIntoConstraints = NO;
    [txt addArrangedSubview:[self lab:@"三角洲行动  PRO" font:SF(16.5, UIFontWeightSemibold) color:TH.ink]];
    self.sessionLabel = [self lab:@"● 已连接 · 会话 00:00:00" font:SF(12.5, UIFontWeightRegular) color:TH.ink2];
    [txt addArrangedSubview:self.sessionLabel];
    [row addSubview:txt];

    APSwitch *devSw = [APSwitch new];
    [devSw setOn:YES];
    [row addSubview:devSw];

    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintGreaterThanOrEqualToConstant:64],
        [icon.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:16],
        [icon.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:46],
        [icon.heightAnchor constraintEqualToConstant:46],
        [glyph.centerXAnchor constraintEqualToAnchor:icon.centerXAnchor],
        [glyph.centerYAnchor constraintEqualToAnchor:icon.centerYAnchor],
        [txt.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:14],
        [txt.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [txt.trailingAnchor constraintLessThanOrEqualToAnchor:devSw.leadingAnchor constant:-10],
        [devSw.trailingAnchor constraintEqualToAnchor:row.trailingAnchor constant:-16],
        [devSw.centerYAnchor constraintEqualToAnchor:row.centerYAnchor]]];
    [dev.stack addArrangedSubview:row];
    [left addArrangedSubview:dev];

    APSegmented *seg = [[APSegmented alloc] initWithItems:@[@"瞄准", @"视觉", @"操控", @"性能"]];
    [left addArrangedSubview:seg];

    [left addArrangedSubview:[self lab:@"瞄准" font:SF(12.5, UIFontWeightSemibold) color:TH.ink3]];
    APCard *g1 = [[APCard alloc] initWithRadius:18];
    [g1.stack addArrangedSubview:[[APRow alloc] initWithIcon:makeTile(@"scope", RGBA(63,160,255,1), RGBA(10,99,216,1))
                                                       title:@"瞄准辅助"
                                                    trailing:[APRow value:@"标准  ›"]]];
    APRow *r2 = [[APRow alloc] initWithIcon:makeTile(@"arrow.up.right", RGBA(255,179,64,1), RGBA(224,122,0,1))
                                      title:@"后坐力补偿" trailing:[APSwitch new]];
    [g1.stack addArrangedSubview:r2];
    APSwitch *sw2 = (APSwitch *)r2.subviews[2];
    [sw2 setOn:YES];
    [g1.stack addArrangedSubview:[[APRow alloc] initWithIcon:makeTile(@"waveform.path", RGBA(200,107,255,1), RGBA(142,43,216,1))
                                                       title:@"瞄准平滑"
                                                    trailing:[APRow value:@"42%"]]];
    ((APRow *)g1.stack.arrangedSubviews.lastObject).hair.hidden = YES;
    [left addArrangedSubview:g1];

    [left addArrangedSubview:[self lab:@"视觉增强" font:SF(12.5, UIFontWeightSemibold) color:TH.ink3]];
    APCard *g2 = [[APCard alloc] initWithRadius:18];
    APRow *r4 = [[APRow alloc] initWithIcon:makeTile(@"square.dashed", RGBA(74,222,122,1), RGBA(31,158,69,1))
                                      title:@"轮廓描边" trailing:[APSwitch new]];
    [g2.stack addArrangedSubview:r4];
    [(APSwitch *)r4.subviews[2] setOn:YES];
    [g2.stack addArrangedSubview:[[APRow alloc] initWithIcon:makeTile(@"arrow.up.left", RGBA(142,142,147,1), RGBA(90,90,95,1))
                                                       title:@"距离标记" trailing:[APSwitch new]]];
    ((APRow *)g2.stack.arrangedSubviews.lastObject).hair.hidden = YES;
    [left addArrangedSubview:g2];

    UIStackView *metrics = [UIStackView new];
    metrics.axis = UILayoutConstraintAxisHorizontal;
    metrics.spacing = 12;
    metrics.distribution = UIStackViewDistributionFillEqually;
    metrics.translatesAutoresizingMaskIntoConstraints = NO;
    NSArray *specs = @[@[@"FPS", @"118 fps"], @[@"延迟", @"21 ms"]];
    for (NSArray *m in specs) {
        APCard *c = [[APCard alloc] initWithRadius:18];
        UIStackView *v = [UIStackView new];
        v.axis = UILayoutConstraintAxisVertical;
        v.spacing = 2;
        v.translatesAutoresizingMaskIntoConstraints = NO;
        [v addArrangedSubview:[self lab:m[0] font:SF(11.5, UIFontWeightSemibold) color:TH.ink3]];
        [v addArrangedSubview:[self lab:m[1] font:SF(24, UIFontWeightSemibold) color:TH.ink]];
        [c addSubview:v];
        [NSLayoutConstraint activateConstraints:@[
            [v.leadingAnchor constraintEqualToAnchor:c.leadingAnchor constant:16],
            [v.trailingAnchor constraintEqualToAnchor:c.trailingAnchor constant:-16],
            [v.topAnchor constraintEqualToAnchor:c.topAnchor constant:14],
            [v.bottomAnchor constraintEqualToAnchor:c.bottomAnchor constant:-14]]];
        [metrics addArrangedSubview:c];
    }
    [left addArrangedSubview:metrics];

    [left addArrangedSubview:[self lab:@"仅在开发者声明支持的游戏会话中可用。所有计算在本机完成。"
                                 font:SF(11.5, UIFontWeightRegular) color:TH.ink3]];

    [left.widthAnchor constraintEqualToConstant:460].active = YES;
    [self.cols addArrangedSubview:left];
}

- (void)buildRight {
    UIStackView *right = [UIStackView new];
    right.axis = UILayoutConstraintAxisVertical;
    right.spacing = 14;
    right.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *head = [UIStackView new];
    head.axis = UILayoutConstraintAxisHorizontal;
    head.translatesAutoresizingMaskIntoConstraints = NO;
    UIStackView *tt = [UIStackView new];
    tt.axis = UILayoutConstraintAxisVertical;
    tt.spacing = 2;
    [tt addArrangedSubview:[self lab:@"瞄准辅助" font:SF(26, UIFontWeightBold) color:TH.ink]];
    [tt addArrangedSubview:[self lab:@"实时预览 · 当前档位 标准" font:SF(13, UIFontWeightRegular) color:TH.ink2]];
    [head addArrangedSubview:tt];
    UIView *sp = [UIView new];
    [head addArrangedSubview:sp];

    self.themeBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.themeBtn setTitle:@"☾" forState:UIControlStateNormal];
    self.themeBtn.titleLabel.font = SF(19, UIFontWeightRegular);
    [self.themeBtn setTitleColor:TH.ink forState:UIControlStateNormal];
    self.themeBtn.backgroundColor = TH.card;
    self.themeBtn.layer.cornerRadius = 22;
    self.themeBtn.layer.borderWidth = 1;
    self.themeBtn.layer.borderColor = TH.cardBorder.CGColor;
    self.themeBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [self.themeBtn.widthAnchor constraintEqualToConstant:44].active = YES;
    [self.themeBtn.heightAnchor constraintEqualToConstant:44].active = YES;
    [self.themeBtn addTarget:self action:@selector(toggleTheme) forControlEvents:UIControlEventTouchUpInside];
    [head addArrangedSubview:self.themeBtn];
    [right addArrangedSubview:head];

    APRadar *radar = [APRadar new];
    [radar.heightAnchor constraintEqualToConstant:230].active = YES;
    [right addArrangedSubview:radar];

    [right addArrangedSubview:[self lab:@"强度" font:SF(12.5, UIFontWeightSemibold) color:TH.ink3]];
    UIStackView *strength = [UIStackView new];
    strength.axis = UILayoutConstraintAxisHorizontal;
    strength.spacing = 10;
    strength.distribution = UIStackViewDistributionFillEqually;
    strength.translatesAutoresizingMaskIntoConstraints = NO;
    NSArray *names = @[@"轻度", @"标准", @"激进"];
    NSArray *subs = @[@"接近原生手感", @"推荐", @"面向高段位"];
    for (int i = 0; i < 3; i++) {
        UIView *box = [UIView new];
        box.translatesAutoresizingMaskIntoConstraints = NO;
        box.layer.cornerRadius = 14;
        box.layer.cornerCurve = kCACornerCurveContinuous;
        box.backgroundColor = TH.card;
        box.layer.borderWidth = 1;
        box.layer.borderColor = (i == 1 ? TH.blue.CGColor : TH.cardBorder.CGColor);
        UIStackView *v = [UIStackView new];
        v.axis = UILayoutConstraintAxisVertical;
        v.spacing = 3;
        v.alignment = UIStackViewAlignmentCenter;
        v.translatesAutoresizingMaskIntoConstraints = NO;
        [v addArrangedSubview:[self lab:names[i] font:SF(15.5, UIFontWeightSemibold)
                                   color:(i == 1 ? TH.blue : TH.ink)]];
        [v addArrangedSubview:[self lab:subs[i] font:SF(11.5, UIFontWeightRegular)
                                   color:(i == 1 ? [TH.blue colorWithAlphaComponent:0.75] : TH.ink3)]];
        [box addSubview:v];
        [NSLayoutConstraint activateConstraints:@[
            [v.centerXAnchor constraintEqualToAnchor:box.centerXAnchor],
            [v.centerYAnchor constraintEqualToAnchor:box.centerYAnchor],
            [box.heightAnchor constraintEqualToConstant:60]]];
        [strength addArrangedSubview:box];
    }
    [right addArrangedSubview:strength];

    [right addArrangedSubview:[self lab:@"手感" font:SF(12.5, UIFontWeightSemibold) color:TH.ink3]];
    APCard *sliders = [[APCard alloc] initWithRadius:18];
    APSlider *s1 = [[APSlider alloc] initWithTitle:@"吸附范围" value:0.52];
    s1.valueLabel.text = @"中";
    APSlider *s2 = [[APSlider alloc] initWithTitle:@"追踪速度" value:0.34];
    s2.valueLabel.text = @"慢";
    APSlider *s3 = [[APSlider alloc] initWithTitle:@"触发延迟" value:0.22];
    s3.valueLabel.text = @"0.08 秒";
    UIView *h1 = [UIView new];
    h1.translatesAutoresizingMaskIntoConstraints = NO;
    h1.backgroundColor = TH.hair;
    [h1.heightAnchor constraintEqualToConstant:0.5].active = YES;
    UIView *h2 = [UIView new];
    h2.translatesAutoresizingMaskIntoConstraints = NO;
    h2.backgroundColor = TH.hair;
    [h2.heightAnchor constraintEqualToConstant:0.5].active = YES;
    [sliders.stack addArrangedSubview:s1];
    [sliders.stack addArrangedSubview:h1];
    [sliders.stack addArrangedSubview:s2];
    [sliders.stack addArrangedSubview:h2];
    [sliders.stack addArrangedSubview:s3];
    [right addArrangedSubview:sliders];

    [right addArrangedSubview:[self lab:@"档位由引擎根据画面内容动态调节，不对外提供裸参数。改动即时生效。"
                                   font:SF(11.5, UIFontWeightRegular) color:TH.ink3]];

    [right.widthAnchor constraintEqualToConstant:620].active = YES;
    [self.cols addArrangedSubview:right];
}

- (void)toggleTheme {
    TH.dark = !TH.dark;
    [TH reload];
    [self.themeBtn setTitle:(TH.dark ? @"☾" : @"☀︎") forState:UIControlStateNormal];
    [UIView transitionWithView:self.view duration:0.5
                       options:UIViewAnimationOptionTransitionCrossDissolve animations:^{
        self.view.backgroundColor = TH.bg;
        [self.backdrop setNeedsDisplay];
        [self restyle:self.view];
        [self setNeedsStatusBarAppearanceUpdate];
    } completion:nil];
}

- (void)restyle:(UIView *)v {
    if ([v isKindOfClass:APCard.class]) {
        APCard *c = (APCard *)v;
        c.backgroundColor = TH.card;
        c.layer.borderColor = TH.cardBorder.CGColor;
    } else if ([v isKindOfClass:APSegmented.class]) {
        APSegmented *s = (APSegmented *)v;
        s.backgroundColor = TH.seg;
        s.pill.backgroundColor = TH.segOn;
        [s select:s.index animated:NO];
    } else if ([v isKindOfClass:APSlider.class]) {
        [(APSlider *)v applyV];
    }
    for (UIView *s in v.subviews) [self restyle:s];
}

- (void)tick {
    self.seconds += 1;
    NSInteger s = self.seconds;
    self.sessionLabel.text = [NSString stringWithFormat:@"● 已连接 · 会话 %02ld:%02ld:%02ld",
                              (long)(s / 3600), (long)((s % 3600) / 60), (long)(s % 60)];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    BOOL land = self.view.bounds.size.width > self.view.bounds.size.height;
    self.cols.axis = land ? UILayoutConstraintAxisHorizontal : UILayoutConstraintAxisVertical;
    [self.backdrop setNeedsDisplay];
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
