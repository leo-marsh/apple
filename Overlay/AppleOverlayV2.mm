//
//  AppleOverlayV2.mm — apple 覆盖层
//  与 SwiftUI 控制台同款排版：卡片 / 发丝线 / 胶囊分段 / 底部按钮
//  不使用原包的 ImGui 菜单，也不依赖 SCLAlertView
//

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static const CGFloat AP_R_PANEL = 28, AP_R_CARD = 18, AP_ROW_H = 52;

static UIColor *APInk(void)    { return [UIColor colorWithWhite:0.961 alpha:1.0]; }
static UIColor *APInk2(void)   { return [UIColor colorWithWhite:0.961 alpha:0.64]; }
static UIColor *APHair(void)   { return [UIColor colorWithWhite:1.0 alpha:0.10]; }
static UIColor *APCardBg(void) { return [UIColor colorWithWhite:1.0 alpha:0.06]; }
static UIColor *APGreen(void)  { return [UIColor colorWithRed:0.188 green:0.820 blue:0.345 alpha:1]; }
static UIColor *APBlue(void)   { return [UIColor colorWithRed:0.039 green:0.518 blue:1.000 alpha:1]; }
static UIFont  *APF(CGFloat s, UIFontWeight w) { return [UIFont systemFontOfSize:s weight:w]; }

#pragma mark - 卡片容器

@interface APCard : UIView
@property (nonatomic, strong) UIStackView *stack;
@end

@implementation APCard
- (instancetype)init {
    if ((self = [super init])) {
        self.backgroundColor = APCardBg();
        self.layer.cornerRadius = AP_R_CARD;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.06].CGColor;
        self.translatesAutoresizingMaskIntoConstraints = NO;

        _stack = [UIStackView new];
        _stack.axis = UILayoutConstraintAxisVertical;
        _stack.spacing = 0;
        _stack.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:_stack];
        [NSLayoutConstraint activateConstraints:@[
            [_stack.leadingAnchor  constraintEqualToAnchor:self.leadingAnchor],
            [_stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_stack.topAnchor      constraintEqualToAnchor:self.topAnchor],
            [_stack.bottomAnchor   constraintEqualToAnchor:self.bottomAnchor],
        ]];
    }
    return self;
}
@end

#pragma mark - 开关行

@interface APToggleRow : UIView
@property (nonatomic, strong) UISwitch *sw;
@property (nonatomic, strong) UIView *hair;
@end

@implementation APToggleRow
- (instancetype)initWithTitle:(NSString *)t desc:(NSString *)d on:(BOOL)on {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;

        UILabel *name = [UILabel new];
        name.text = t;
        name.font = APF(14, UIFontWeightMedium);
        name.textColor = APInk();

        UILabel *desc = [UILabel new];
        desc.text = d;
        desc.font = APF(11.5, UIFontWeightRegular);
        desc.textColor = APInk2();
        desc.hidden = (d.length == 0);

        UIStackView *left = [[UIStackView alloc] initWithArrangedSubviews:@[name, desc]];
        left.axis = UILayoutConstraintAxisVertical;
        left.spacing = 2;
        left.translatesAutoresizingMaskIntoConstraints = NO;

        _sw = [UISwitch new];
        _sw.on = on;
        _sw.onTintColor = APGreen();
        _sw.translatesAutoresizingMaskIntoConstraints = NO;

        _hair = [UIView new];
        _hair.backgroundColor = APHair();
        _hair.translatesAutoresizingMaskIntoConstraints = NO;

        [self addSubview:left];
        [self addSubview:_sw];
        [self addSubview:_hair];

        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintGreaterThanOrEqualToConstant:AP_ROW_H],
            [left.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14],
            [left.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [left.trailingAnchor constraintLessThanOrEqualToAnchor:_sw.leadingAnchor constant:-10],
            [_sw.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12],
            [_sw.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [_hair.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_hair.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_hair.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_hair.heightAnchor constraintEqualToConstant:0.5],
        ]];
    }
    return self;
}
@end

#pragma mark - 面板

@interface APPanelView : UIView
@end

@implementation APPanelView
- (instancetype)init {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;

        UIVisualEffectView *blur =
            [[UIVisualEffectView alloc] initWithEffect:
                [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemChromeMaterialDark]];
        blur.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:blur];

        self.layer.cornerRadius = AP_R_PANEL;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.11].CGColor;
        self.layer.shadowColor = UIColor.blackColor.CGColor;
        self.layer.shadowOpacity = 0.55;
        self.layer.shadowRadius = 32;
        self.layer.shadowOffset = CGSizeMake(0, 16);

        UIStackView *root = [UIStackView new];
        root.axis = UILayoutConstraintAxisVertical;
        root.spacing = 12;
        root.translatesAutoresizingMaskIntoConstraints = NO;
        [self addSubview:root];

        UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"apple.logo"]];
        logo.tintColor = APInk();
        logo.contentMode = UIViewContentModeScaleAspectFit;
        [logo.widthAnchor constraintEqualToConstant:22].active = YES;
        [logo.heightAnchor constraintEqualToConstant:22].active = YES;

        UILabel *title = [UILabel new];
        title.text = @"apple";
        title.font = APF(17, UIFontWeightSemibold);
        title.textColor = APInk();

        UILabel *sub = [UILabel new];
        sub.text = @"待命 · 未注入";
        sub.font = APF(11.5, UIFontWeightRegular);
        sub.textColor = APInk2();

        UIStackView *tl = [[UIStackView alloc] initWithArrangedSubviews:@[title, sub]];
        tl.axis = UILayoutConstraintAxisVertical;
        tl.spacing = 1;

        UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[logo, tl]];
        head.axis = UILayoutConstraintAxisHorizontal;
        head.spacing = 10;
        head.alignment = UIStackViewAlignmentCenter;

        UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"视觉", @"瞄准", @"移动"]];
        seg.selectedSegmentIndex = 0;
        seg.selectedSegmentTintColor = [UIColor colorWithWhite:1 alpha:0.92];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [UIColor colorWithWhite:0.06 alpha:1]}
                           forState:UIControlStateSelected];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: APInk2()}
                           forState:UIControlStateNormal];

        APCard *card = [APCard new];
        NSArray *rows = @[
            @[@"玩家方框", @"2D 描边，随距离缩放", @YES],
            @[@"骨骼",     @"16 点骨架贴合",       @YES],
            @[@"血量条",   @"",                    @YES],
            @[@"距离显示", @"",                    @YES],
            @[@"物资高亮", @"仅显示价值 > 5k",     @NO],
        ];
        for (NSArray *r in rows) {
            [card.stack addArrangedSubview:
                [[APToggleRow alloc] initWithTitle:r[0] desc:r[1] on:[r[2] boolValue]]];
        }
        ((APToggleRow *)card.stack.arrangedSubviews.lastObject).hair.hidden = YES;

        UIButton *b1 = [self capsule:@"启动内核" bg:[UIColor colorWithWhite:1 alpha:0.12] fg:APInk()];
        UIButton *b2 = [self capsule:@"注入游戏" bg:APBlue() fg:UIColor.whiteColor];
        UIStackView *foot = [[UIStackView alloc] initWithArrangedSubviews:@[b1, b2]];
        foot.axis = UILayoutConstraintAxisHorizontal;
        foot.spacing = 10;
        foot.distribution = UIStackViewDistributionFillEqually;

        [root addArrangedSubview:head];
        [root addArrangedSubview:seg];
        [root addArrangedSubview:card];
        [root addArrangedSubview:foot];

        [NSLayoutConstraint activateConstraints:@[
            [blur.leadingAnchor  constraintEqualToAnchor:self.leadingAnchor],
            [blur.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [blur.topAnchor      constraintEqualToAnchor:self.topAnchor],
            [blur.bottomAnchor   constraintEqualToAnchor:self.bottomAnchor],
            [root.leadingAnchor  constraintEqualToAnchor:self.leadingAnchor constant:14],
            [root.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-14],
            [root.topAnchor      constraintEqualToAnchor:self.topAnchor constant:16],
            [root.bottomAnchor   constraintEqualToAnchor:self.bottomAnchor constant:-16],
            [self.widthAnchor    constraintEqualToConstant:320],
        ]];
    }
    return self;
}

- (UIButton *)capsule:(NSString *)t bg:(UIColor *)bg fg:(UIColor *)fg {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:t forState:UIControlStateNormal];
    b.titleLabel.font = APF(12, UIFontWeightSemibold);
    [b setTitleColor:fg forState:UIControlStateNormal];
    b.backgroundColor = bg;
    b.layer.cornerRadius = 15;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    [b.heightAnchor constraintEqualToConstant:32].active = YES;
    return b;
}
@end

#pragma mark - 显示控制

@interface APGestureTarget : NSObject
+ (instancetype)shared;
- (void)handle:(UILongPressGestureRecognizer *)g;
@end

static UIWindow *_panelWindow = nil;
static BOOL _visible = NO;

static void APShow(BOOL show) {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (show && !_panelWindow) {
            UIWindowScene *scene = nil;
            for (UIScene *s in UIApplication.sharedApplication.connectedScenes) {
                if ([s isKindOfClass:UIWindowScene.class]) { scene = (UIWindowScene *)s; break; }
            }
            _panelWindow = [[UIWindow alloc] initWithWindowScene:scene];
            _panelWindow.windowLevel = UIWindowLevelAlert + 1;
            _panelWindow.backgroundColor = UIColor.clearColor;
            _panelWindow.rootViewController = [UIViewController new];
            _panelWindow.rootViewController.view.backgroundColor = UIColor.clearColor;

            APPanelView *p = [APPanelView new];
            [_panelWindow.rootViewController.view addSubview:p];
            [NSLayoutConstraint activateConstraints:@[
                [p.trailingAnchor constraintEqualToAnchor:_panelWindow.rootViewController.view.trailingAnchor constant:-16],
                [p.centerYAnchor constraintEqualToAnchor:_panelWindow.rootViewController.view.centerYAnchor],
            ]];
        }
        _panelWindow.hidden = !show;
        _visible = show;
    });
}

@implementation APGestureTarget
+ (instancetype)shared {
    static APGestureTarget *t; static dispatch_once_t once;
    dispatch_once(&once, ^{ t = [APGestureTarget new]; });
    return t;
}
- (void)handle:(UILongPressGestureRecognizer *)g {
    if (g.state == UIGestureRecognizerStateBegan) APShow(!_visible);
}
@end

__attribute__((constructor))
static void APInstall(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        UIWindow *w = UIApplication.sharedApplication.windows.firstObject;
        if (!w) return;
        UILongPressGestureRecognizer *lp =
            [[UILongPressGestureRecognizer alloc] initWithTarget:[APGestureTarget shared]
                                                          action:@selector(handle:)];
        lp.numberOfTouchesRequired = 3;
        lp.minimumPressDuration = 0.6;
        [w addGestureRecognizer:lp];
    });
}

