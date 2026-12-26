#import "SGAppBackground.h"
#import "SGAppBackgroundView.h"
#import "SGAppBackgroundSettings.h"
#import "SGAppBackgroundPhoto.h"
#import "SGAppBackgroundStore.h"
#import "SGParticles.h"
#import "Core/SGPowerMode.h"
#import "Shared/Player/SGPlayingArtwork.h"
#import "../harness-wait.h"

@implementation SGPage @end
@implementation SGModRow @end
@implementation SGModSection @end
@implementation SGModPage
- (instancetype)initWithTitle:(NSString *)title intro:(NSString *)intro sections:(NSArray *)sections footer:(NSString *)footer {
    return [super initWithStyle:UITableViewStyleInsetGrouped];
}
- (void)updateIntro:(NSString *)intro sections:(NSArray *)sections { _sections = sections; }
- (void)refreshVisibility {}
@end
NSString *SGL(NSString *key, NSString *english) { return english; }
SGModRow *SGPageRow(NSString *name, UIViewController *(^makePage)(void)) {
    SGModRow *row = [SGModRow new]; row.page = makePage; return row;
}
SGModRow *SGActionRow(NSString *name, NSString *subtitle, dispatch_block_t action) {
    SGModRow *row = [SGModRow new]; row.action = action; return row;
}
SGModRow *SGStatActionRow(NSString *name, NSString *subtitle, NSString *(^value)(void), dispatch_block_t action) {
    return SGActionRow(name, subtitle, action);
}
SGModRow *SGOptionRow(NSString *name, NSString *subtitle, NSString *key) {
    SGModRow *row = [SGModRow new]; row.key = key; return row;
}
SGModRow *SGChoiceRow(NSString *title, NSString *subtitle, NSString *key, NSArray *choices, NSInteger fallback) {
    SGModRow *row = [SGModRow new]; row.value = ^{ return (NSString *)choices[SGInt(key, fallback)]; }; return row;
}
SGModRow *SGSliderRow(NSString *name, NSString *subtitle, double min, double max, double step,
                      double (^get)(void), void (^set)(double), NSString *(^format)(double)) {
    SGModRow *row = [SGModRow new]; row.number = get; row.setNumber = set; return row;
}
SGModSection *SGSection(NSString *name, NSArray *rows) {
    SGModSection *section = [SGModSection new]; section.rows = rows; return section;
}
SGModSection *SGNotedSection(NSString *name, NSArray *rows, NSString *footer) { return SGSection(name, rows); }
SGModRow *SGAppliesAtOnce(SGModRow *row) { row.appliesAtOnce = YES; return row; }
SGModRow *SGSearchIdentified(SGModRow *row, NSString *identifier) { row.searchIdentifier = identifier; return row; }
SGModRow *SGSearchKeywords(SGModRow *row, NSString *keywords) { row.searchKeywords = keywords; return row; }
SGModRow *SGWithSymbol(SGModRow *row, NSString *symbol) { return row; }
void SGPresentDark(UIViewController *controller) { HARNESS_FAIL(@"Unexpected presentation"); }
void SGPickColor(NSString *name, NSInteger initial, void (^picked)(NSInteger)) { picked(0x123456); }
id<SGPageTheme> SGPageColors;
BOOL SGNativeUI(void) { return YES; }
BOOL SGRedesignedUI(void) { return NO; }
NSBundle *SGResourceBundle(void) { return NSBundle.mainBundle; }
UIColor *SGColorRGB(NSInteger rgb) {
    return [UIColor colorWithRed:((rgb >> 16) & 255) / 255.0 green:((rgb >> 8) & 255) / 255.0 blue:(rgb & 255) / 255.0 alpha:1];
}
UIImage *SGBackgroundPhotoImage(void) { return nil; }
void SGBackgroundLoadPhoto(void) {}
NSUInteger SGBackgroundCancelImport(void) { return 0; }
void SGBackgroundImportPhoto(NSUInteger ticket, NSItemProvider *provider, void (^finished)(BOOL)) { HARNESS_FAIL(@"Unexpected photo"); }
BOOL SGBackgroundRemovePhoto(void) { return NO; }
NSNotificationName const SGCurrentArtworkDidChange = @"artwork";
UIImage *SGCurrentArtwork(void) { return nil; }
void SGEnablePlayingArtwork(BOOL enabled) {}
@interface SGHomeGradientView : UIView @end
@implementation SGHomeGradientView @end

static void policy(void) {
    HARNESS_CHECK(SGParticleMotionPolicy(NO, NO, NSProcessInfoThermalStateNominal, NO) == 1);
    HARNESS_CHECK(SGParticleMotionPolicy(YES, NO, NSProcessInfoThermalStateNominal, NO) == 0);
    HARNESS_CHECK(SGParticleMotionPolicy(NO, YES, NSProcessInfoThermalStateNominal, NO) == 0);
    HARNESS_CHECK(SGParticleMotionPolicy(NO, NO, NSProcessInfoThermalStateNominal, YES) == 0);
    HARNESS_CHECK(SGParticleMotionPolicy(NO, NO, NSProcessInfoThermalStateFair, NO) == .5);
    HARNESS_CHECK(SGParticleMotionPolicy(NO, NO, NSProcessInfoThermalStateSerious, NO) == 0);
    HARNESS_CHECK(SGParticleMotionPolicy(NO, NO, NSProcessInfoThermalStateCritical, NO) == 0);
}

static void presets(void) {
    CGSize size = CGSizeMake(390, 844);
    NSMutableSet *images = [NSMutableSet set], *colors = [NSMutableSet set], *velocities = [NSMutableSet set];
    for (NSInteger i = 0; i < 8; i++) {
        SGSetInt(SGKeyParticlePreset, i);
        CAEmitterLayer *layer = SGParticleEmitter(size, 1);
        CAEmitterCell *cell = layer.emitterCells.firstObject;
        HARNESS_CHECK(layer.speed == 1 && layer.opacity == .7f);
        HARNESS_CHECK(cell.birthRate > 0 && cell.lifetime > 0 && cell.scale > 0 && cell.velocity > 0);
        HARNESS_CHECK(cell.contents && cell.color);
        CGImageRef image = (__bridge CGImageRef)cell.contents;
        NSData *data = CFBridgingRelease(CGDataProviderCopyData(CGImageGetDataProvider(image)));
        HARNESS_CHECK(data.length && ![data isEqual:[NSMutableData dataWithLength:data.length]]);
        [images addObject:data];
        [colors addObject:[UIColor colorWithCGColor:cell.color]];
        [velocities addObject:@(cell.velocity)];
    }
    HARNESS_CHECK(images.count == 8 && colors.count == 8 && velocities.count == 8);
    SGSetInt(SGKeyParticlePreset, SGParticleRain);
    CGFloat base = SGParticleEmitter(size, 1).emitterCells.firstObject.scale;
    for (NSString *key in @[SGKeyParticleSpeed, SGKeyParticleDensity, SGKeyParticleSize, SGKeyParticleOpacity, SGKeyParticleRGB])
        SGSetInt(key, NSIntegerMax);
    SGSetEnabled(SGKeyParticleCustom, YES);
    CAEmitterLayer *high = SGParticleEmitter(size, 1);
    HARNESS_CHECK(high.speed == 2 && high.opacity == 1 && high.emitterCells.firstObject.birthRate == 60);
    HARNESS_CHECK(fabs(high.emitterCells.firstObject.scale / base - 1.8) < .001 && SGParticleColor() == 0xFFFFFF);
    HARNESS_CHECK(SGParticleEmitter(size, .5).emitterCells.firstObject.birthRate == 30);
    for (NSString *key in @[SGKeyParticleSpeed, SGKeyParticleDensity, SGKeyParticleSize, SGKeyParticleOpacity, SGKeyParticleRGB])
        SGSetInt(key, -1);
    CAEmitterLayer *low = SGParticleEmitter(size, 1);
    HARNESS_CHECK(low.speed == .25 && low.opacity == .15f && low.emitterCells.firstObject.birthRate == 7.2f);
    HARNESS_CHECK(low.emitterCells.firstObject.scale == base / 2 && SGParticleColor() == 0);
}

static void reset(void) {
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    for (NSString *key in defaults.dictionaryRepresentation)
        if ([key hasPrefix:@"spotifyglass."]) [defaults removeObjectForKey:key];
}

static SGParticleOverlayView *overlay(UIView *root) {
    for (UIView *child in root.subviews) if ([child isKindOfClass:SGParticleOverlayView.class]) return (id)child;
    return nil;
}

static CAEmitterLayer *emitter(UIView *view) {
    for (CALayer *layer in view.layer.sublayers) if ([layer isKindOfClass:CAEmitterLayer.class]) return (id)layer;
    return nil;
}

static void check(UIView *root) {
    policy();
    presets();
    reset();
    UIView *home = [[UIView alloc] initWithFrame:root.bounds];
    home.accessibilityIdentifier = @"HomePageView";
    UIView *gradient = [[SGHomeGradientView alloc] initWithFrame:home.bounds];
    [home addSubview:gradient];
    [root addSubview:home];
    SGModRow *link = SGParticleSettingsRow();
    HARNESS_CHECK([link.searchIdentifier isEqual:@"appearance.particles"] && [link.searchKeywords containsString:@"Aurora"]);
    SGModPage *page = (id)link.page();
    page.traitOverrides.displayScale = 1;
    page.view.frame = root.bounds;
    [root addSubview:page.view];
    [page.view layoutIfNeeded];
    SGParticleOverlayView *preview = overlay(page.tableView.tableHeaderView.subviews.firstObject);
    SGModRow *toggle = page.sections[0].rows[0], *preset = page.sections[0].rows[1];
    SGModRow *speed = page.sections[1].rows[0], *custom = page.sections[2].rows[0], *color = page.sections[2].rows[1];
    HARNESS_CHECK(!SGHidden(toggle.key) && !overlay(home) && !preset.visible() && !speed.visible() && !emitter(preview));
    SGSetEnabled(toggle.key, YES);
    HARNESS_AWAIT(overlay(home) && emitter(preview));
    SGParticleOverlayView *live = overlay(home);
    HARNESS_CHECK(!SGBackgroundForRoot(home) && !SGBackgroundPaint && !gradient.hidden);
    HARNESS_CHECK(!live.userInteractionEnabled && live.accessibilityElementsHidden && live.clipsToBounds);
    HARNESS_CHECK(speed.visible() && preset.visible() && !color.visible() && [preset.value() isEqual:@"Sakura"]);
    speed.setNumber(150);
    HARNESS_AWAIT(emitter(live).speed == 1.5 && emitter(preview).speed == 1.5);
    SGSetEnabled(custom.key, YES);
    HARNESS_CHECK(color.visible());
    color.action();
    HARNESS_AWAIT(CGColorEqualToColor(emitter(live).emitterCells.firstObject.color, SGColorRGB(0x123456).CGColor));
    HARNESS_CHECK([color.swatch() isEqual:SGColorRGB(0x123456)]);
    page.sections[2].rows[2].action();
    HARNESS_CHECK(!color.visible() && SGParticleColor() == 0xFFACC9);
    [home removeFromSuperview];
    HARNESS_CHECK(!emitter(live));
    [root addSubview:home];
    HARNESS_CHECK(emitter(overlay(home)));
    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center postNotificationName:UISceneWillDeactivateNotification object:root.window.windowScene];
    HARNESS_CHECK(!emitter(overlay(home)));
    [center postNotificationName:UISceneDidActivateNotification object:root.window.windowScene];
    HARNESS_CHECK(emitter(overlay(home)));
    [center postNotificationName:UIApplicationWillResignActiveNotification object:UIApplication.sharedApplication];
    HARNESS_CHECK(!emitter(overlay(home)));
    [center postNotificationName:UIApplicationDidBecomeActiveNotification object:UIApplication.sharedApplication];
    HARNESS_CHECK(emitter(overlay(home)));
    UIView *sheet = [[UIView alloc] initWithFrame:root.bounds];
    sheet.accessibilityIdentifier = @"sheet-view";
    UIView *excluded = [[UIView alloc] initWithFrame:root.bounds];
    excluded.accessibilityIdentifier = @"HomePageView";
    [root addSubview:sheet];
    [sheet addSubview:excluded];
    HARNESS_CHECK(!overlay(excluded));
    [excluded removeFromSuperview];
    [root addSubview:excluded];
    HARNESS_CHECK(emitter(overlay(excluded)));
    [excluded removeFromSuperview];
    [sheet addSubview:excluded];
    HARNESS_CHECK(!overlay(excluded));
    SGBackgroundSelect(SGBackgroundSolid);
    HARNESS_CHECK(!overlay(home) && emitter(overlay(SGBackgroundForRoot(home))) && gradient.hidden);
    SGBackgroundSelect(SGBackgroundDefault);
    HARNESS_CHECK(!SGBackgroundForRoot(home) && emitter(overlay(home)) && !gradient.hidden);
    reset();
    SGSetEnabled(SGKeyStock, YES);
    HARNESS_AWAIT(!overlay(home) && !emitter(preview));
    HARNESS_CHECK(!SGHidden(toggle.key) && !speed.visible());
    puts("particles: policy, presets, controls, live composition and lifecycle passed");
    exit(0);
}

@interface ParticleScene : UIResponder <UIWindowSceneDelegate>
@property (nonatomic, strong) UIWindow *window;
@end
@implementation ParticleScene
- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)options {
    self.window = [[UIWindow alloc] initWithWindowScene:(UIWindowScene *)scene];
    self.window.rootViewController = [UIViewController new];
    self.window.rootViewController.traitOverrides.displayScale = 1;
    [self.window makeKeyAndVisible];
    HarnessWhen(@"active app", ^BOOL{
        return UIApplication.sharedApplication.applicationState == UIApplicationStateActive &&
            scene.activationState == UISceneActivationStateForegroundActive;
    }, ^{ check(self.window.rootViewController.view); });
}
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        reset();
        return UIApplicationMain(argc, argv, nil, nil);
    }
}
