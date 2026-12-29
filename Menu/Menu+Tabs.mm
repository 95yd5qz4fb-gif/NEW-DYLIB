#import "Menu+Internals.h"
#import "Menu+Header.h"
#import "Menu+Checkbox.h"
#import "Menu+Combo.h"
#import "Menu+SliderRow.h"
#import "Menu+ActionButton.h"
#import "Menu+Theme.h"
#import "Menu+Utils.h"
#import "Fonts.h"
#import "MoniteLocalization.h"
#import "obfuscate.h"
#import <string>

extern int64_t g_expirationTimestamp;
extern int64_t g_versionCreatedTimestamp;
extern std::string g_savedVersionName;
extern std::string g_plan;

@implementation Menu (Tabs)

- (void)_actionFlyAltitudeUp {
    MoniteFlyAdjustAltitude(1.0f);
}

- (void)_actionFlyAltitudeDown {
    MoniteFlyAdjustAltitude(-1.0f);
}

- (void)_actionResetGuest {
    MonitePresentGuestReset();
}

- (void)_buildTab:(MenuTab)tab into:(UIView *)container {
    const CGFloat kGapRow = 10.0;
    const CGFloat kGapRowTight = 12.0;
    const CGFloat kGapAfterDivider = 14.0;
    const CGFloat kGapBeforeDivider = 14.0;
    const CGFloat kGapBetweenCombos = 20.0;
    const CGFloat kGapAfterComboGrp = 24.0;
    const CGFloat kGapSectionEnd = 16.0;
    const CGFloat kInsetXDiv = kCheckboxInsetX;
    CGFloat topY = self.sidebarEdgePad;
    UIView *header = [self _makeHeaderForTab:tab inBounds:container.bounds];
    header.frame = CGRectMake(0,
                              PixelAlign(topY),
                              PixelAlign(container.bounds.size.width),
                              PixelAlign(kHeaderHeight));
    [container addSubview:header];
    [container bringSubviewToFront:header];
    CGFloat y = CGRectGetMaxY(header.frame) + kHeaderBottomGap;
if (tab == MenuTabAimbot) {
    UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
    CGFloat curY = 0.0;
    // Computar estilo atual: 0=Off, 1=Vectored, 2=Silent
    int computedStyle = 0;
if (aimsilentnew) {
    computedStyle = 2; // Silent
} else if (Aimbot) {
    computedStyle = 1; // Vectored
} else {
    computedStyle = 0; // Off
}
    AimbotStyleBinding = computedStyle;
    NSArray<NSString *> *allStyleOptions = @[
        ML("Off"),
        ML("Vectored"),
        ML("Silent")
    ];
    [self _registerComboKey:AimbotComboKeyAimbotStyle
                    options:allStyleOptions
                    binding:&AimbotStyleBinding];
    NSArray<NSString *> *styleOptions = [self _optionsForKey:AimbotComboKeyAimbotStyle];
    NSInteger styleCount = (NSInteger)styleOptions.count;
    NSInteger idxStyle = ClampIndex(AimbotStyleBinding, styleCount);
    UIView *comboAimbot = [self makeComboRowWithTitle:ML("Aimbot")
                                              options:styleOptions
                                        initialIndex:idxStyle
                                            comboKey:AimbotComboKeyAimbotStyle];
    CGRect rA = comboAimbot.frame;
    rA.origin.y = PixelAlign(curY);
    comboAimbot.frame = rA;
    [scroll addSubview:comboAimbot];
    curY = CGRectGetMaxY(comboAimbot.frame) + kGapSectionEnd;
    // Toggles comuns (valem para vectored/silent)
    [self _registerToggleKey:AimbotToggleKeyIgnoreBots binding:&IgnoreBots];
    [self _registerToggleKey:AimbotToggleKeyIgnoreKnocked binding:&IgnoreKnocked];
    [self _registerToggleKey:AimbotToggleKeyOnlyVisible binding:&OnlyVisibleEnemies];
    UIView *rowIgnoreBots = [self makeCheckboxRowWithTitle:ML("Ignore Bots")
                                                 toggleKey:AimbotToggleKeyIgnoreBots
                                                 initialOn:(IgnoreBots ? YES : NO)];
    CGRect r2 = rowIgnoreBots.frame;
    r2.origin.y = PixelAlign(curY);
    rowIgnoreBots.frame = r2;
    [scroll addSubview:rowIgnoreBots];
    curY = CGRectGetMaxY(rowIgnoreBots.frame) + kGapRow;
    UIView *rowIgnoreKnocked = [self makeCheckboxRowWithTitle:ML("Ignore Knocked")
                                                    toggleKey:AimbotToggleKeyIgnoreKnocked
                                                    initialOn:(IgnoreKnocked ? YES : NO)];
    CGRect r3 = rowIgnoreKnocked.frame;
    r3.origin.y = PixelAlign(curY);
    rowIgnoreKnocked.frame = r3;
    [scroll addSubview:rowIgnoreKnocked];
    curY = CGRectGetMaxY(rowIgnoreKnocked.frame) + kGapRow;
    UIView *rowOnlyVisible = [self makeCheckboxRowWithTitle:ML("Only Visible")
                                                  toggleKey:AimbotToggleKeyOnlyVisible
                                                  initialOn:(OnlyVisibleEnemies ? YES : NO)];
    CGRect r4 = rowOnlyVisible.frame;
    r4.origin.y = PixelAlign(curY);
    rowOnlyVisible.frame = r4;
    [scroll addSubview:rowOnlyVisible];
    curY = CGRectGetMaxY(rowOnlyVisible.frame) + kGapRowTight;
    // === Estilo atual: 0=Off, 1=Vectored, 2=Silent ===
    BOOL isSilentStyle = (AimbotStyleBinding == 2);
    if (!isSilentStyle) {
        // Add Ignore In Vehicle only for vectored
        [self _registerToggleKey:AimbotToggleKeyIgnoreEnemiesInVehicle binding:&_ignoreenemiesinvehicle];
        UIView *rowIgnoreEnemiesInVehicle = [self makeCheckboxRowWithTitle:ML("Ignore In Vehicle")
                                                                 toggleKey:AimbotToggleKeyIgnoreEnemiesInVehicle
                                                                 initialOn:(_ignoreenemiesinvehicle ? YES : NO)];
        CGRect r6 = rowIgnoreEnemiesInVehicle.frame;
        r6.origin.y = PixelAlign(curY);
        rowIgnoreEnemiesInVehicle.frame = r6;
        [scroll addSubview:rowIgnoreEnemiesInVehicle];
        curY = CGRectGetMaxY(rowIgnoreEnemiesInVehicle.frame) + kGapBeforeDivider;
        // Divider apenas quando não é Silent
        CGFloat dividerWidth = self.contentView.bounds.size.width - 2.0 * kInsetXDiv;
        UIView *hdiv = [self _makeHorizontalDividerInWidth:dividerWidth];
        CGRect dvf = hdiv.frame;
        dvf.origin.x = PixelAlign(kInsetXDiv);
        dvf.origin.y = PixelAlign(curY);
        hdiv.frame = dvf;
        [scroll addSubview:hdiv];
        curY = CGRectGetMaxY(hdiv.frame) + kGapAfterDivider;
    }
    if (!isSilentStyle) {
        [self _registerComboKey:AimbotComboKeyMode
                        options:@[ ML("Closest to Player"), ML("Closest to Crosshair") ]
                        binding:&AimMode];
        [self _registerComboKey:AimbotComboKeyBone
                        options:@[ ML("Head"), ML("Neck"), ML("Chest") ]
                        binding:&AimTarget];
        [self _registerComboKey:AimbotComboKeyWhen
                        options:@[
                            ML("Always"),
                            ML("Only When Shooting"),
                            ML("Only When Aiming"),
                            ML("Only When Walking"),
                            ML("Only When Crouching")
                        ]
                        binding:&AimWhen];
        NSInteger idxMode = ClampIndex(AimMode, (NSInteger)[self _optionsForKey:AimbotComboKeyMode].count);
        UIView *comboMode = [self makeComboRowWithTitle:ML("Aim Mode")
                                                options:[self _optionsForKey:AimbotComboKeyMode]
                                          initialIndex:idxMode
                                              comboKey:AimbotComboKeyMode];
        CGRect f1 = comboMode.frame;
        f1.origin.y = PixelAlign(curY);
        comboMode.frame = f1;
        [scroll addSubview:comboMode];
        curY = CGRectGetMaxY(comboMode.frame) + kGapBetweenCombos;
        NSInteger idxBone = ClampIndex(AimTarget, (NSInteger)[self _optionsForKey:AimbotComboKeyBone].count);
        UIView *comboBone = [self makeComboRowWithTitle:ML("Target Bone")
                                                options:[self _optionsForKey:AimbotComboKeyBone]
                                          initialIndex:idxBone
                                              comboKey:AimbotComboKeyBone];
        CGRect f2 = comboBone.frame;
        f2.origin.y = PixelAlign(curY);
        comboBone.frame = f2;
        [scroll addSubview:comboBone];
        curY = CGRectGetMaxY(comboBone.frame) + kGapBetweenCombos;
        NSInteger idxWhen = ClampIndex(AimWhen, (NSInteger)[self _optionsForKey:AimbotComboKeyWhen].count);
        UIView *comboWhen = [self makeComboRowWithTitle:ML("Aim Trigger")
                                                options:[self _optionsForKey:AimbotComboKeyWhen]
                                          initialIndex:idxWhen
                                              comboKey:AimbotComboKeyWhen];
        CGRect f3 = comboWhen.frame;
        f3.origin.y = PixelAlign(curY);
        comboWhen.frame = f3;
        [scroll addSubview:comboWhen];
        curY = CGRectGetMaxY(comboWhen.frame) + kGapAfterComboGrp;
        [self _registerSliderKey:AimbotSliderKeyFOV binding:&AimbotFOV];
        [self _registerSliderKey:AimbotSliderKeySpeed binding:&AimSpeed];
        UIView *hdiv2 = [self _makeHorizontalDividerInWidth:(self.contentView.bounds.size.width - 2.0 * kInsetXDiv)];
        CGRect dvf2 = hdiv2.frame;
        dvf2.origin.x = PixelAlign(kInsetXDiv);
        dvf2.origin.y = PixelAlign(curY);
        hdiv2.frame = dvf2;
        [scroll addSubview:hdiv2];
        curY = CGRectGetMaxY(hdiv2.frame) + kGapAfterDivider;
        UIView *rowFOVSlider = [self makeFOVRowWithTitle:ML("FOV")
                                                minValue:1.0
                                                maxValue:360.0
                                                   step:1.0
                                                 initial:AimbotFOV
                                               sliderKey:AimbotSliderKeyFOV
                                                  action:nil];
        CGRect rf = rowFOVSlider.frame;
        rf.origin.y = PixelAlign(curY);
        rowFOVSlider.frame = rf;
        [scroll addSubview:rowFOVSlider];
        curY = CGRectGetMaxY(rowFOVSlider.frame) + kGapRow;
        UIView *rowSpd = [self makeSliderRowWithTitle:ML("Aim Speed")
                                             minValue:0.05
                                             maxValue:1.0
                                                step:0.01
                                              initial:AimSpeed
                                            sliderKey:AimbotSliderKeySpeed
                                               action:nil
                                               format:^NSString* (CGFloat v) {
            return [NSString stringWithFormat:OBFNS("(%.2f)"), v];
        }];
        CGRect rs = rowSpd.frame;
        rs.origin.y = PixelAlign(curY);
        rowSpd.frame = rs;
        [scroll addSubview:rowSpd];
        curY = CGRectGetMaxY(rowSpd.frame) + kGapSectionEnd;
    } else {
        g_AimSilentTargetMode = 0; // Closest to Player
        curY += kGapSectionEnd;
    }
    CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
    scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));

    } else if (tab == MenuTabVisuals) {
        UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
        CGFloat curY = 0.0;

        [self _registerToggleKey:VisualsToggleKeyESPEnable   binding:&ESPEnable];
        [self _registerToggleKey:VisualsToggleKeyCircleFOV   binding:&Fov];
        [self _registerToggleKey:VisualsToggleKeyESPLine     binding:&ESPLine];
        [self _registerToggleKey:VisualsToggleKeyESPBox      binding:&ESPBox];
        [self _registerToggleKey:VisualsToggleKeyESPHealth   binding:&ESPHealth];
        [self _registerToggleKey:VisualsToggleKeyESPName     binding:&ESPName];
        [self _registerToggleKey:VisualsToggleKeyESPDistance binding:&ESPDistance];
        [self _registerToggleKey:VisualsToggleKeyESPEnemies  binding:&ESPEnemies];
        bool isPro = (g_plan == "pro");

        [self _registerToggleKey:VisualsToggleKeyESPSkeleton binding:&ESPSkeleton];

        UIView *rowCircleFOV = [self makeCheckboxRowWithTitle:ML("Circle FOV")
                                                     toggleKey:VisualsToggleKeyCircleFOV
                                                     initialOn:(Fov ? YES : NO)];
        CGRect fFOV = rowCircleFOV.frame;
        fFOV.origin.y = PixelAlign(curY);
        rowCircleFOV.frame = fFOV;
        [scroll addSubview:rowCircleFOV];
        curY = CGRectGetMaxY(rowCircleFOV.frame) + kGapRow;

        UIView *rowESPLine = [self makeCheckboxRowWithTitle:ML("Lines")
                                                   toggleKey:VisualsToggleKeyESPLine
                                                   initialOn:(ESPLine ? YES : NO)];
        CGRect f1 = rowESPLine.frame;
        f1.origin.y = PixelAlign(curY);
        rowESPLine.frame = f1;
        [scroll addSubview:rowESPLine];
        curY = CGRectGetMaxY(rowESPLine.frame) + kGapRow;

        UIView *rowESPBox = [self makeCheckboxRowWithTitle:ML("Boxes")
                                                  toggleKey:VisualsToggleKeyESPBox
                                                  initialOn:(ESPBox ? YES : NO)];
        CGRect f2 = rowESPBox.frame;
        f2.origin.y = PixelAlign(curY);
        rowESPBox.frame = f2;
        [scroll addSubview:rowESPBox];
        curY = CGRectGetMaxY(rowESPBox.frame) + kGapRow;

        if (isPro) {
            UIView *rowESPSkeleton = [self makeCheckboxRowWithTitle:ML("Skeleton")
                                                           toggleKey:VisualsToggleKeyESPSkeleton
                                                           initialOn:(ESPSkeleton ? YES : NO)];
            CGRect fSk = rowESPSkeleton.frame;
            fSk.origin.y = PixelAlign(curY);
            rowESPSkeleton.frame = fSk;
            [scroll addSubview:rowESPSkeleton];
            curY = CGRectGetMaxY(rowESPSkeleton.frame) + kGapRow;
        }

        UIView *rowESPHealth = [self makeCheckboxRowWithTitle:ML("Health")
                                                     toggleKey:VisualsToggleKeyESPHealth
                                                     initialOn:(ESPHealth ? YES : NO)];
        CGRect f3 = rowESPHealth.frame;
        f3.origin.y = PixelAlign(curY);
        rowESPHealth.frame = f3;
        [scroll addSubview:rowESPHealth];
        curY = CGRectGetMaxY(rowESPHealth.frame) + kGapRow;

        UIView *rowESPName = [self makeCheckboxRowWithTitle:ML("Names")
                                                   toggleKey:VisualsToggleKeyESPName
                                                   initialOn:(ESPName ? YES : NO)];
        CGRect f4 = rowESPName.frame;
        f4.origin.y = PixelAlign(curY);
        rowESPName.frame = f4;
        [scroll addSubview:rowESPName];
        curY = CGRectGetMaxY(rowESPName.frame) + kGapRow;

        UIView *rowESPDistance = [self makeCheckboxRowWithTitle:ML("Distance")
                                                       toggleKey:VisualsToggleKeyESPDistance
                                                       initialOn:(ESPDistance ? YES : NO)];
        CGRect fDist = rowESPDistance.frame;
        fDist.origin.y = PixelAlign(curY);
        rowESPDistance.frame = fDist;
        [scroll addSubview:rowESPDistance];
        curY = CGRectGetMaxY(rowESPDistance.frame) + kGapRow;

        UIView *rowESPEnemies = [self makeCheckboxRowWithTitle:ML("Enemies Counter")
                                                      toggleKey:VisualsToggleKeyESPEnemies
                                                      initialOn:(ESPEnemies ? YES : NO)];
        CGRect f5 = rowESPEnemies.frame;
        f5.origin.y = PixelAlign(curY);
        rowESPEnemies.frame = f5;
        [scroll addSubview:rowESPEnemies];
        curY = CGRectGetMaxY(rowESPEnemies.frame) + kGapSectionEnd;

        CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
        scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));

    } else if (tab == MenuTabWeapon) {
        UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
        CGFloat curY = 0.0;

        [self _registerToggleKey:MiscToggleKeySwapWeapon binding:&swapweapon];
        UIView *rowSwap = [self makeCheckboxRowWithTitle:ML("Fast Weapon Swap")
                                               toggleKey:MiscToggleKeySwapWeapon
                                               initialOn:(swapweapon ? YES : NO)];
        CGRect fSwap = rowSwap.frame;
        fSwap.origin.y = PixelAlign(curY);
        rowSwap.frame = fSwap;
        [scroll addSubview:rowSwap];
        curY = CGRectGetMaxY(rowSwap.frame) + kGapSectionEnd;

        CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
        scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));

    } else if (tab == MenuTabMisc) {
        UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
        CGFloat curY = 0.0;

        [self _registerToggleKey:MiscToggleKeyFly binding:&flyEnabled];
        UIView *rowFly = [self makeCheckboxRowWithTitle:ML("Fly")
                                              toggleKey:MiscToggleKeyFly
                                              initialOn:(flyEnabled ? YES : NO)];
        CGRect fFly = rowFly.frame;
        fFly.origin.y = PixelAlign(curY);
        rowFly.frame = fFly;
        [scroll addSubview:rowFly];
        curY = CGRectGetMaxY(rowFly.frame) + kGapRow;

        [self _registerSliderKey:MiscSliderKeyFlySpeed binding:&flySpeed];
        UIView *rowFlySpeed = [self makeSliderRowWithTitle:ML("Fly Speed")
                                                 minValue:1.0
                                                 maxValue:30.0
                                                    step:1.0
                                                 initial:flySpeed
                                               sliderKey:MiscSliderKeyFlySpeed
                                                  action:nil
                                                  format:^NSString* (CGFloat v) {
            return [NSString stringWithFormat:OBFNS("(%.0f m/s)"), v];
        }];
        CGRect fSpeed = rowFlySpeed.frame;
        fSpeed.origin.y = PixelAlign(curY);
        rowFlySpeed.frame = fSpeed;
        [scroll addSubview:rowFlySpeed];
        curY = CGRectGetMaxY(rowFlySpeed.frame) + kGapRow;

        UIView *rowAltUp = [self makeActionButtonRowWithTitle:ML("Altitude +1 m")
                                                       action:@selector(_actionFlyAltitudeUp)];
        CGRect fAltUp = rowAltUp.frame;
        fAltUp.origin.y = PixelAlign(curY);
        rowAltUp.frame = fAltUp;
        [scroll addSubview:rowAltUp];
        curY = CGRectGetMaxY(rowAltUp.frame) + kGapRow;

        UIView *rowAltDown = [self makeActionButtonRowWithTitle:ML("Altitude -1 m")
                                                         action:@selector(_actionFlyAltitudeDown)];
        CGRect fAltDown = rowAltDown.frame;
        fAltDown.origin.y = PixelAlign(curY);
        rowAltDown.frame = fAltDown;
        [scroll addSubview:rowAltDown];
        curY = CGRectGetMaxY(rowAltDown.frame) + kGapRow;

        UIView *rowGuest = [self makeActionButtonRowWithTitle:ML("Reset Guest")
                                                      action:@selector(_actionResetGuest)];
        CGRect fGuest = rowGuest.frame;
        fGuest.origin.y = PixelAlign(curY);
        rowGuest.frame = fGuest;
        [scroll addSubview:rowGuest];
        curY = CGRectGetMaxY(rowGuest.frame) + kGapSectionEnd;

        CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
        scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));

    } else if (tab == MenuTabSettings) {
        UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
        CGFloat curY = 0.0;

        [self _registerToggleKey:SettingsToggleKeyStreamMode binding:&StreamMode];

        UIView *rowStreamMode = [self makeCheckboxRowWithTitle:ML("Stream Mode")
                                                      toggleKey:SettingsToggleKeyStreamMode
                                                      initialOn:(StreamMode ? YES : NO)];
        CGRect fStream = rowStreamMode.frame; fStream.origin.y = PixelAlign(curY); rowStreamMode.frame = fStream;
        [scroll addSubview:rowStreamMode];
        curY = CGRectGetMaxY(rowStreamMode.frame) + kGapBeforeDivider;

        CGFloat dividerWidth = self.contentView.bounds.size.width - 2.0 * kInsetXDiv;
        UIView *hdiv = [self _makeHorizontalDividerInWidth:dividerWidth];
        CGRect dvf = hdiv.frame; dvf.origin.x = PixelAlign(kInsetXDiv); dvf.origin.y = PixelAlign(curY);
        hdiv.frame = dvf;
        [scroll addSubview:hdiv];
        curY = CGRectGetMaxY(hdiv.frame) + kGapAfterDivider;

        NSArray<NSString *> *langOptions = MoniteAvailableLanguageTitles();
        NSInteger langIdx = MoniteLanguageIndex();
        _languageIndexBinding = (int)langIdx;

        [self _registerComboKey:SettingsComboKeyLanguage
                        options:langOptions
                        binding:&_languageIndexBinding];

        UIView *comboLang = [self makeComboRowWithTitle:ML("Language")
                                                options:langOptions
                                          initialIndex:langIdx
                                              comboKey:SettingsComboKeyLanguage];
        CGRect fLang = comboLang.frame; fLang.origin.y = PixelAlign(curY); comboLang.frame = fLang;
        [scroll addSubview:comboLang];
        curY = CGRectGetMaxY(comboLang.frame) + kGapBetweenCombos;

        [self _registerComboKey:SettingsComboKeyPerformanceMode
                        options:@[ ML("Normal"), ML("High") ]
                        binding:&_performanceMode];
        NSInteger perfIdx = ClampIndex(_performanceMode,
                                       (NSInteger)[self _optionsForKey:SettingsComboKeyPerformanceMode].count);
        UIView *comboPerf = [self makeComboRowWithTitle:ML("Performance Mode")
                                                options:[self _optionsForKey:SettingsComboKeyPerformanceMode]
                                          initialIndex:perfIdx
                                              comboKey:SettingsComboKeyPerformanceMode];
        CGRect fPerf = comboPerf.frame; fPerf.origin.y = PixelAlign(curY); comboPerf.frame = fPerf;
        [scroll addSubview:comboPerf];
        curY = CGRectGetMaxY(comboPerf.frame) + kGapBetweenCombos;

NSArray<NSString *> *accentOptions = [self localizedAccentColorNames];

[self _registerComboKey:SettingsComboKeyAccentColor
                options:accentOptions
                binding:&_accentIndexBinding];

NSInteger accentIdx = ClampIndex(self.accentColorIndex,
                                 (NSInteger)accentOptions.count);

UIView *comboAccent = [self makeComboRowWithTitle:ML("Accent Color")
                                          options:accentOptions
                                    initialIndex:accentIdx
                                        comboKey:SettingsComboKeyAccentColor];
        CGRect fAccent = comboAccent.frame; fAccent.origin.y = PixelAlign(curY); comboAccent.frame = fAccent;
        [scroll addSubview:comboAccent];
        curY = CGRectGetMaxY(comboAccent.frame) + kGapAfterComboGrp;

        UIView *hdiv2 = [self _makeHorizontalDividerInWidth:dividerWidth];
        CGRect dvf2 = hdiv2.frame; dvf2.origin.x = PixelAlign(kInsetXDiv); dvf2.origin.y = PixelAlign(curY);
        hdiv2.frame = dvf2;
        [scroll addSubview:hdiv2];
        curY = CGRectGetMaxY(hdiv2.frame) + kGapAfterDivider;

        UIView *rowSave = [self makeActionButtonRowWithTitle:ML("Save Settings")
                                                      action:@selector(_actionSaveSettings)];
        CGRect fs = rowSave.frame; fs.origin.y = PixelAlign(curY); rowSave.frame = fs;
        [scroll addSubview:rowSave];
        curY = CGRectGetMaxY(rowSave.frame) + kGapRow;

        UIView *rowRestore = [self makeActionButtonRowWithTitle:ML("Restore Settings")
                                                         action:@selector(_actionRestoreDefaults)];
        CGRect fr = rowRestore.frame; fr.origin.y = PixelAlign(curY); rowRestore.frame = fr;
        [scroll addSubview:rowRestore];
        curY = CGRectGetMaxY(rowRestore.frame) + kGapSectionEnd;

        CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
        scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));

        self.noAnimations = (_performanceMode == 1);
        [self _applyPerformanceModeToToggles];

    } else if (tab == MenuTabAccount) {
        UIScrollView *scroll = [self _makeContentScrollBelowY:y inContainer:container];
        CGFloat curY = 0.0;

        NSUserDefaults *ud = NSUserDefaults.standardUserDefaults;

        NSString *timeLabel =
            [ud stringForKey:[NSString stringWithUTF8String:AY_OBFUSCATE("SubTimeLeftLabel")]];

        if (timeLabel.length == 0 && g_expirationTimestamp > 0) {
            NSTimeInterval nowServerish = [NSDate date].timeIntervalSince1970;
            NSTimeInterval raw = (NSTimeInterval)g_expirationTimestamp - nowServerish;
            if (raw < 0) raw = 0;

            int days    = (int)(raw / 86400.0);
            int hours   = (int)((fmod(raw, 86400.0)) / 3600.0);
            int minutes = (int)((fmod(raw, 3600.0)) / 60.0);
            int seconds = (int)fmod(raw, 60.0);

            NSMutableArray<NSString *> *parts = [NSMutableArray array];

            if (days > 0) {
                [parts addObject:[NSString stringWithFormat:ML("%d %@"),
                                  days,
                                  (days == 1 ? ML("day") : ML("days"))]];
            }
            if (hours > 0) {
                [parts addObject:[NSString stringWithFormat:ML("%d %@"),
                                  hours,
                                  (hours == 1 ? ML("hour") : ML("hours"))]];
            }
            if (minutes > 0) {
                [parts addObject:[NSString stringWithFormat:ML("%d %@"),
                                  minutes,
                                  (minutes == 1 ? ML("minute") : ML("minutes"))]];
            }
            if (seconds > 0 || parts.count == 0) {
                [parts addObject:[NSString stringWithFormat:ML("%d %@"),
                                  seconds,
                                  (seconds == 1 ? ML("second") : ML("seconds"))]];
            }

            timeLabel = [parts componentsJoinedByString:OBFNS(", ")];
        }

        std::string planStd = g_plan;
        if (planStd.empty()) {
            NSString *storedPlan =
                [ud stringForKey:[NSString stringWithUTF8String:AY_OBFUSCATE("PlanTier")]];
            if (storedPlan.length > 0) {
                planStd = [storedPlan UTF8String];
                g_plan = planStd;
            }
        }
        NSString *planTier = (planStd == "pro") ? ML("PRO") : ML("BASIC");

        BOOL hasTime = (timeLabel.length > 0);

        NSString *prefixPlan       = ML("This subscription uses the ");
        NSString *middleWithTime   = ML(" plan and expires in: ");
        NSString *middleNoTime     = ML(" plan.");
        NSString *suffixUnknownExp = ML(" Expiration time: unknown");

        NSString *fullText = nil;

        if (hasTime) {
            fullText = [NSString stringWithFormat:OBFNS("%@%@%@%@"),
                        prefixPlan, planTier, middleWithTime, timeLabel];
        } else {
            fullText = [NSString stringWithFormat:OBFNS("%@%@%@%@"),
                        prefixPlan, planTier, middleNoTime, suffixUnknownExp];
        }

        UIFont *font = InterRegularFont(14.0);
        NSMutableAttributedString *attrText =
            [[NSMutableAttributedString alloc] initWithString:fullText];

        [attrText addAttribute:NSFontAttributeName
                         value:font
                         range:NSMakeRange(0, fullText.length)];

        UIColor *primary = [self primaryTextColor];
        UIColor *accent  = self.accentColor;

        [attrText addAttribute:NSForegroundColorAttributeName
                         value:primary
                         range:NSMakeRange(0, fullText.length)];

        NSRange planRange;

        if (hasTime) {
            NSRange prefixRange    = NSMakeRange(0, prefixPlan.length);
            planRange              = NSMakeRange(prefixRange.length, planTier.length);
            NSRange middleRange    = NSMakeRange(planRange.location + planRange.length,
                                                 middleWithTime.length);
            NSRange timeRange      = NSMakeRange(middleRange.location + middleRange.length,
                                                 timeLabel.length);

            [attrText addAttribute:NSForegroundColorAttributeName
                             value:accent
                             range:planRange];

            [attrText addAttribute:NSForegroundColorAttributeName
                             value:accent
                             range:timeRange];
        } else {
            NSRange prefixRange    = NSMakeRange(0, prefixPlan.length);
            planRange              = NSMakeRange(prefixRange.length, planTier.length);

            [attrText addAttribute:NSForegroundColorAttributeName
                             value:accent
                             range:planRange];
        }

        UILabel *subs = [[UILabel alloc] initWithFrame:CGRectMake(PixelAlign(14.0),
                                                                  PixelAlign(curY),
                                                                  PixelAlign(scroll.bounds.size.width - 28.0),
                                                                  0)];
        subs.attributedText = attrText;
        subs.numberOfLines = 0;
        [subs sizeToFit];
        [scroll addSubview:subs];

        curY = CGRectGetMaxY(subs.frame) + kGapSectionEnd;

        NSString *version = (g_savedVersionName.length() > 0)
            ? [NSString stringWithUTF8String:g_savedVersionName.c_str()]
            : ML("UNKNOWN");

        if (!version || version.length == 0) {
            version = ML("UNKNOWN");
        } else {
            NSRegularExpression *regex =
                [NSRegularExpression regularExpressionWithPattern:OBFNS("\\d+(\\.\\d+)*")
                                                          options:0
                                                            error:nil];
            NSTextCheckingResult *m =
                [regex firstMatchInString:version
                                  options:0
                                    range:NSMakeRange(0, version.length)];
            version = m ? [version substringWithRange:m.range] : ML("UNKNOWN");
        }

        NSString *savedBuildName   = [ud stringForKey:OBFNS("BuildName")];
        NSString *savedBuildNumber = [ud stringForKey:OBFNS("BuildNumber")];

        NSString *buildVersionDisplay = OBFNS("1.118.X");

        NSString *buildCreatedLabel =
            [ud stringForKey:[NSString stringWithUTF8String:AY_OBFUSCATE("BuildCreatedLabel")]];

        if (buildCreatedLabel.length == 0) {
            NSString *savedCreatedAtISO = [ud stringForKey:OBFNS("BuildCreatedAtISO")];
            NSTimeInterval ts = g_versionCreatedTimestamp;
            NSTimeInterval now = [[NSDate date] timeIntervalSince1970];

            if (savedCreatedAtISO.length > 0) {
                if (@available(iOS 10.0, *)) {
                    NSISO8601DateFormatter *iso = [NSISO8601DateFormatter new];
                    iso.formatOptions = NSISO8601DateFormatWithInternetDateTime |
                                        NSISO8601DateFormatWithFractionalSeconds;
                    NSDate *d = [iso dateFromString:savedCreatedAtISO];
                    if (!d) {
                        iso.formatOptions = NSISO8601DateFormatWithInternetDateTime;
                        d = [iso dateFromString:savedCreatedAtISO];
                    }
                    if (d) ts = d.timeIntervalSince1970;
                }
            }

            if (ts < 946684800 || ts > 4102444800) {
                ts = now;
            }

            NSDate *buildDate = [NSDate dateWithTimeIntervalSince1970:ts];
            NSDateFormatter *fmt = [NSDateFormatter new];
            fmt.locale = [[NSLocale alloc] initWithLocaleIdentifier:OBFNS("en_US_POSIX")];
            fmt.dateFormat = OBFNS("MMMM dd yyyy HH:mm:ss");
            NSString *formattedDate = [fmt stringFromDate:buildDate];

            buildCreatedLabel =
                [NSString stringWithFormat:ML("Build created on %@ (local time)"), formattedDate];
        }

        NSString *versionDecorated = savedBuildName.length
            ? [NSString stringWithFormat:OBFNS("%@"), version]
            : version;

        NSString *buildNumberDisplay = savedBuildNumber.length
            ? [NSString stringWithFormat:OBFNS("%@"), savedBuildNumber]
            : OBFNS("—");

        NSString *finalLine =
            [NSString stringWithFormat:
                ML("This build is version %@ (build %@), %@ for game version %@."),
                versionDecorated,
                buildNumberDisplay,
                buildCreatedLabel,
                buildVersionDisplay];

        NSMutableAttributedString *attrBuild =
            [[NSMutableAttributedString alloc] initWithString:finalLine];

        UIFont *fontBuild = InterRegularFont(14.0);
        [attrBuild addAttribute:NSFontAttributeName
                          value:fontBuild
                          range:NSMakeRange(0, attrBuild.length)];
        [attrBuild addAttribute:NSForegroundColorAttributeName
                          value:[self primaryTextColor]
                          range:NSMakeRange(0, attrBuild.length)];

        UIColor *hl = self.accentColor;

        NSRange rVer = [finalLine rangeOfString:versionDecorated];
        if (rVer.location != NSNotFound) {
            [attrBuild addAttribute:NSForegroundColorAttributeName value:hl range:rVer];
        }

        NSRange rBn = [finalLine rangeOfString:buildNumberDisplay];
        if (rBn.location != NSNotFound) {
            [attrBuild addAttribute:NSForegroundColorAttributeName value:hl range:rBn];
        }

        NSRange rBC = [finalLine rangeOfString:buildCreatedLabel];
        if (rBC.location != NSNotFound) {
            [attrBuild addAttribute:NSForegroundColorAttributeName value:hl range:rBC];
        }

        NSRange rGame = [finalLine rangeOfString:buildVersionDisplay];
        if (rGame.location != NSNotFound) {
            [attrBuild addAttribute:NSForegroundColorAttributeName value:hl range:rGame];
        }

        UILabel *build = [[UILabel alloc] initWithFrame:CGRectMake(PixelAlign(14.0),
                                                                   PixelAlign(curY),
                                                                   PixelAlign(scroll.bounds.size.width - 28.0),
                                                                   PixelAlign(20.0))];
        build.attributedText = attrBuild;
        build.numberOfLines = 0;
        [build sizeToFit];
        [scroll addSubview:build];

        curY = CGRectGetMaxY(build.frame) + kGapSectionEnd;

        CGFloat contentH = MAX(scroll.bounds.size.height + 1.0, curY + 8.0);
    scroll.contentSize = CGSizeMake(scroll.bounds.size.width, PixelAlign(contentH));
    }
}

@end

