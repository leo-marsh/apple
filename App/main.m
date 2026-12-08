//
//  main.m — apple 独立 App（纯 Objective-C，不依赖任何第三方/原包代码）
//  用 ubuntu + clang + iPhoneOS SDK 交叉编译，打包成 IPA
//

#import <UIKit/UIKit.h>

static const CGFloat R_PANEL = 28, R_CARD = 18, ROW_H = 52;

static UIColor *Ink(void)    { return [UIColor colorWithWhite:0.961 alpha:1.0]; }
static UIColor *Ink2(void)   { return [UIColor colorWithWhite:0.961 alpha:0.62]; }
static UIColor *Ink3(void)   { return [UIColor colorWithWhite:0.961 alpha:0.36]; }
static UIColor *Hair(void)   { return [UIColor colorWithWhite:1.0 alpha:0.10]; }
static UIColor *CardBg(void) { return [UIColor colorWithWhite:1.0 alpha:0.06]; }
static UIColor *Green(void)  { return [UIColor colorWithRed:0.188 green:0.820 blue:0.345 alpha:1]; }
static UIColor *Blue(void)   { return [UIColor colorWithRed:0.039 green:0.518 blue:1.000 alpha:1]; }
static UIFont  *F(CGFloat s, UIFontWeight w) { return [UIFont systemFontOfSize:s weight:w]; }

#pragma mark - 卡片

@interface APCard : UIView
@property (nonatomic, strong) UIStackView *stack;
@end

@implementation APCard
- (instancetype)init {
    if ((self = [super init])) {
        self.backgroundColor = CardBg();
        self.layer.cornerRadius = R_CARD;
        self.layer.cornerCurve = kCACornerCurveContinuous;
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.06].CGColor;
        self.translatesAutoresizingMaskIntoConstraints = NO;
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

#pragma mark - 开关行

@interface APRow : UIView
@property (nonatomic, strong) UISwitch *sw;
@property (nonatomic, strong) UIView *hair;
@end

@implementation APRow
- (instancetype)initWithTitle:(NSString *)t desc:(NSString *)d on:(BOOL)on {
    if ((self = [super init])) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        UILabel *name = [UILabel new];
        name.text = t; name.font = F(14, UIFontWeightMedium); name.textColor = Ink();
        UILabel *desc = [UILabel new];
        desc.text = d; desc.font = F(11.5, UIFontWeightRegular); desc.textColor = Ink2();
        desc.hidden = (d.length == 0);
        UIStackView *left = [[UIStackView alloc] initWithArrangedSubviews:@[name, desc]];
        left.axis = UILayoutConstraintAxisVertical; left.spacing = 2;
        left.translatesAutoresizingMaskIntoConstraints = NO;

        _sw = [UISwitch new]; _sw.on = on; _sw.onTintColor = Green();
        _sw.translatesAutoresizingMaskIntoConstraints = NO;

        _hair = [UIView new]; _hair.backgroundColor = Hair();
        _hair.translatesAutoresizingMaskIntoConstraints = NO;

        [self addSubview:left]; [self addSubview:_sw]; [self addSubview:_hair];
        [NSLayoutConstraint activateConstraints:@[
            [self.heightAnchor constraintGreaterThanOrEqualToConstant:ROW_H],
            [left.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:14],
            [left.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [left.trailingAnchor constraintLessThanOrEqualToAnchor:_sw.leadingAnchor constant:-10],
            [_sw.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-12],
            [_sw.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
            [_hair.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_hair.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_hair.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_hair.heightAnchor constraintEqualToConstant:0.5]]];
    }
    return self;
}
@end

#pragma mark - 主界面

@interface APRoot : UIViewController
@property (nonatomic, strong) UILabel *status;
@property (nonatomic, strong) UIView *cards;
@end

@implementation APRoot

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:0.04 green:0.05 blue:0.07 alpha:1];

    // 背景光
    CAGradientLayer *g = [CAGradientLayer layer];
    g.frame = self.view.bounds;
    g.colors = @[(id)[UIColor colorWithRed:0.10 green:0.13 blue:0.18 alpha:1].CGColor,
                 (id)[UIColor colorWithRed:0.02 green:0.03 blue:0.04 alpha:1].CGColor];
    [self.view.layer insertSublayer:g atIndex:0];

    UILabel *title = [UILabel new];
    title.text = @"apple";
    title.font = F(28, UIFontWeightBold);
    title.textColor = Ink();
    title.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *sub = [UILabel new];
    sub.text = @"覆盖层控制台 · 独立版";
    sub.font = F(12, UIFontWeightMedium);
    sub.textColor = Ink3();
    sub.translatesAutoresizingMaskIntoConstraints = NO;

    self.status = [UILabel new];
    self.status.text = @"●  待命";
    self.status.font = F(11, UIFontWeightSemibold);
    self.status.textColor = Green();
    self.status.translatesAutoresizingMaskIntoConstraints = NO;

    UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"apple.logo"]];
    logo.tintColor = Ink();
    logo.contentMode = UIViewContentModeScaleAspectFit;
    logo.translatesAutoresizingMaskIntoConstraints = NO;

    // 分段
    UISegmentedControl *seg = [[UISegmentedControl alloc] initWithItems:@[@"视觉", @"瞄准", @"移动"]];
    seg.selectedSegmentIndex = 0;
    seg.selectedSegmentTintColor = [UIColor colorWithWhite:1 alpha:0.92];
    [seg setTitleTextAttributes:@{NSForegroundColorAttributeName:[UIColor colorWithWhite:0.06 alpha:1]}
                       forState:UIControlStateSelected];
    [seg setTitleTextAttributes:@{NSForegroundColorAttributeName:Ink2()} forState:UIControlStateNormal];
    seg.translatesAutoresizingMaskIntoConstraints = NO;

    // 卡片
    APCard *card = [APCard new];
    NSArray *rows = @[
        @[@"玩家方框", @"2D 描边，随距离缩放", @YES],
        @[@"骨骼",     @"16 点骨架贴合",       @YES],
        @[@"血量条",   @"",                    @YES],
        @[@"距离显示", @"",                    @YES],
        @[@"物资高亮", @"仅显示价值 > 5k",     @NO],
    ];
    for (NSArray *r in rows) {
        [card.stack addArrangedSubview:[[APRow alloc] initWithTitle:r[0] desc:r[1] on:[r[2] boolValue]]];
    }
    ((APRow *)card.stack.arrangedSubviews.lastObject).hair.hidden = YES;

    // 按钮
    UIButton *b1 = [self capsule:@"启动内核" bg:[UIColor colorWithWhite:1 alpha:0.12] fg:Ink()];
    UIButton *b2 = [self capsule:@"注入游戏" bg:Blue() fg:UIColor.whiteColor];
    [b1 addTarget:self action:@selector(onBoot) forControlEvents:UIControlEventTouchUpInside];
    [b2 addTarget:self action:@selector(onInject) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *foot = [[UIStackView alloc] initWithArrangedSubviews:@[b1, b2]];
    foot.axis = UILayoutConstraintAxisHorizontal;
    foot.spacing = 10;
    foot.distribution = UIStackViewDistributionFillEqually;
    foot.translatesAutoresizingMaskIntoConstraints = NO;

    for (UIView *v in @[logo, title, sub, self.status, seg, card, foot]) {
        [self.view addSubview:v];
    }

    UILayoutGuide *safe = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [logo.topAnchor constraintEqualToAnchor:safe.topAnchor constant:24],
        [logo.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],
        [logo.widthAnchor constraintEqualToConstant:30],
        [logo.heightAnchor constraintEqualToConstant:30],

        [title.topAnchor constraintEqualToAnchor:logo.bottomAnchor constant:14],
        [title.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:24],

        [sub.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:4],
        [sub.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],

        [self.status.centerYAnchor constraintEqualToAnchor:sub.centerYAnchor],
        [self.status.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-24],

        [seg.topAnchor constraintEqualToAnchor:sub.bottomAnchor constant:18],
        [seg.leadingAnchor constraintEqualToAnchor:safe.leadingAnchor constant:20],
        [seg.trailingAnchor constraintEqualToAnchor:safe.trailingAnchor constant:-20],
        [seg.heightAnchor constraintEqualToConstant:34],

        [card.topAnchor constraintEqualToAnchor:seg.bottomAnchor constant:14],
        [card.leadingAnchor constraintEqualToAnchor:seg.leadingAnchor],
        [card.trailingAnchor constraintEqualToAnchor:seg.trailingAnchor],

        [foot.topAnchor constraintEqualToAnchor:card.bottomAnchor constant:16],
        [foot.leadingAnchor constraintEqualToAnchor:seg.leadingAnchor],
        [foot.trailingAnchor constraintEqualToAnchor:seg.trailingAnchor],
        [foot.heightAnchor constraintEqualToConstant:44],
    ]];
}

- (UIButton *)capsule:(NSString *)t bg:(UIColor *)bg fg:(UIColor *)fg {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:t forState:UIControlStateNormal];
    b.titleLabel.font = F(13, UIFontWeightSemibold);
    [b setTitleColor:fg forState:UIControlStateNormal];
    b.backgroundColor = bg;
    b.layer.cornerRadius = 14;
    b.layer.cornerCurve = kCACornerCurveContinuous;
    return b;
}

- (void)onBoot {
    self.status.text = @"●  内核已就绪";
    self.status.textColor = Green();
    UIImpactFeedbackGenerator *h = [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [h impactOccurred];
}

- (void)onInject {
    self.status.text = @"●  等待游戏进程";
    self.status.textColor = Blue();
}

@end

#pragma mark - 入口

@interface APAppDelegate : UIResponder <UIApplicationDelegate>
@property (nonatomic, strong) UIWindow *window;
@end

@implementation APAppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)opts {
    self.window = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.window.rootViewController = [APRoot new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, @"APAppDelegate");
    }
}
