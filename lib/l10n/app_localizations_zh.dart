// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => '13月日历';

  @override
  String get appSubtitleShort => '13 × 28 周期';

  @override
  String get homeHeading => '科茨沃斯 13 月日历';

  @override
  String get homeSubheading => '12 个月 + 索尔月 · 同步 28 天自然月相周期';

  @override
  String get monthJan => '一月';

  @override
  String get monthFeb => '二月';

  @override
  String get monthMar => '三月';

  @override
  String get monthApr => '四月';

  @override
  String get monthMay => '五月';

  @override
  String get monthJun => '六月';

  @override
  String get monthSol => '索尔月';

  @override
  String get monthJul => '七月';

  @override
  String get monthAug => '八月';

  @override
  String get monthSep => '九月';

  @override
  String get monthOct => '十月';

  @override
  String get monthNov => '十一月';

  @override
  String get monthDec => '十二月';

  @override
  String get monthJanShort => '1月';

  @override
  String get monthFebShort => '2月';

  @override
  String get monthMarShort => '3月';

  @override
  String get monthAprShort => '4月';

  @override
  String get monthMayShort => '5月';

  @override
  String get monthJunShort => '6月';

  @override
  String get monthSolShort => '索尔';

  @override
  String get monthJulShort => '7月';

  @override
  String get monthAugShort => '8月';

  @override
  String get monthSepShort => '9月';

  @override
  String get monthOctShort => '10月';

  @override
  String get monthNovShort => '11月';

  @override
  String get monthDecShort => '12月';

  @override
  String get yearDay => '年日';

  @override
  String get leapDay => '闰日';

  @override
  String get intercalaryNoWeekday => '置闰日 • 不计入星期';

  @override
  String get blankDay => '置闰日';

  @override
  String get weekdaySunShort => '日';

  @override
  String get weekdayMonShort => '一';

  @override
  String get weekdayTueShort => '二';

  @override
  String get weekdayWedShort => '三';

  @override
  String get weekdayThuShort => '四';

  @override
  String get weekdayFriShort => '五';

  @override
  String get weekdaySatShort => '六';

  @override
  String get weekdaySunFull => '星期日';

  @override
  String get weekdayMonFull => '星期一';

  @override
  String get weekdayTueFull => '星期二';

  @override
  String get weekdayWedFull => '星期三';

  @override
  String get weekdayThuFull => '星期四';

  @override
  String get weekdayFriFull => '星期五';

  @override
  String get weekdaySatFull => '星期六';

  @override
  String get weekdaySunInitial => '日';

  @override
  String get weekdayMonInitial => '一';

  @override
  String get weekdayTueInitial => '二';

  @override
  String get weekdayWedInitial => '三';

  @override
  String get weekdayThuInitial => '四';

  @override
  String get weekdayFriInitial => '五';

  @override
  String get weekdaySatInitial => '六';

  @override
  String get navCalendar => '日历';

  @override
  String get navConverter => '转换器';

  @override
  String get navYearOverview => '全年概览';

  @override
  String get navSettings => '设置';

  @override
  String get actionToday => '今天';

  @override
  String get actionClose => '关闭';

  @override
  String get actionCancel => '取消';

  @override
  String get actionDismiss => '关闭提示';

  @override
  String get themeSwitchToLight => '切换到浅色模式';

  @override
  String get themeSwitchToDark => '切换到深色模式';

  @override
  String get themeLightLabel => '浅色模式';

  @override
  String get themeDarkLabel => '深色模式';

  @override
  String get motionOnLabel => '动画开启';

  @override
  String get motionOffLabel => '减弱动态';

  @override
  String get motionReduceLabel => '减弱动态效果';

  @override
  String get motionEnableTooltip => '启用动画';

  @override
  String get navMenuTooltip => '导航菜单';

  @override
  String get profileAndAccount => '个人资料与账户';

  @override
  String monthNumberOf13(String number) {
    return '第 $number / 13 月';
  }

  @override
  String get gregorianLabel => '公历';

  @override
  String get pickCotsworthMonth => '选择科茨沃斯月份';

  @override
  String get prevMonthTooltip => '上个月';

  @override
  String get nextMonthTooltip => '下个月';

  @override
  String get prevYearTooltip => '上一年';

  @override
  String get nextYearTooltip => '下一年';

  @override
  String get leapYearBadge => '闰年';

  @override
  String get dayDetailsTitle => '日期与 28 天周期详情';

  @override
  String get cotsworthDateLabel => '科茨沃斯日期';

  @override
  String get gregorianEquivalentLabel => '对应公历日期';

  @override
  String get yearProgressLabel => '年度进度';

  @override
  String dayOfYearLabel(String day, String total) {
    return '第 $day / $total 天';
  }

  @override
  String get copyBothButton => '同时复制';

  @override
  String get copiedBothDatesSnack => '已复制双日历日期';

  @override
  String get copiedToClipboardSnack => '已复制到剪贴板';

  @override
  String get openInConverter => '在转换器中打开';

  @override
  String get actualCalendarDateHeader => '实际日历日期';

  @override
  String get fixedCalendarDateHeader => '13月日历日期';

  @override
  String get fullMoonBadge => '满月 · 望日';

  @override
  String fullMoonHighlightSubtitle(String percent) {
    return '照明度 $percent% · 月相峰值';
  }

  @override
  String get cycleWeek1Title => '新月 · 焕新';

  @override
  String get cycleWeek2Title => '上弦 · 渐盈';

  @override
  String get cycleWeek3Title => '满月 · 巅峰';

  @override
  String get cycleWeek4Title => '下弦 · 沉淀';

  @override
  String get cycleIntercalaryLabel => '28 天周期之外 · 全球假日';

  @override
  String get liveLocalSkyNight => '本地实时夜空';

  @override
  String get selectedDayLunarTitle => '所选日期的月相周期';

  @override
  String illuminationPct(String percent) {
    return '照明度 $percent%';
  }

  @override
  String pctLit(String percent) {
    return '$percent% 照明';
  }

  @override
  String sunsetAt(String time) {
    return '日落 $time';
  }

  @override
  String sunriseAt(String time) {
    return '日出 $time';
  }

  @override
  String moonAltDeg(String deg) {
    return '仰角 $deg°';
  }

  @override
  String get defaultSkyHint => '默认星空 · 点击启用定位';

  @override
  String get syncingLabel => '同步中...';

  @override
  String get enableLocationLabel => '启用定位';

  @override
  String get refreshSkyLabel => '刷新天象';

  @override
  String get autoSolarOn => '自动昼夜: 开';

  @override
  String get autoSolarOff => '自动昼夜: 关';

  @override
  String get converterTitle => '公历 ↔ 科茨沃斯转换器';

  @override
  String get converterSubtitle => '支持闰年校验的即时双向日期转换';

  @override
  String get dirGregToCots => '公历 → 科茨沃斯';

  @override
  String get dirCotsToGreg => '科茨沃斯 → 公历';

  @override
  String get swapDirectionTooltip => '交换方向';

  @override
  String get gregorianDateFieldLabel => '公历日期 (YYYY-MM-DD)';

  @override
  String get chooseDateTooltip => '从日历选择';

  @override
  String get cotsworthInputHeading => '输入科茨沃斯日期';

  @override
  String get yearLabel => '年份';

  @override
  String get dayTypeRegular => '常规日';

  @override
  String get dayTypeLeapDayNote => '闰日仅存在于公历闰年。';

  @override
  String get monthLabel => '月份';

  @override
  String get day1To28Label => '日期 (1–28)';

  @override
  String get convertedResultHeader => '转换结果';

  @override
  String get copyResultButton => '复制结果';

  @override
  String get viewOnCalendarButton => '在日历中查看';

  @override
  String get recentConversions => '最近转换';

  @override
  String get clearHistory => '清空';

  @override
  String get errEnterGregDate => '请按 YYYY-MM-DD 格式输入公历日期。';

  @override
  String get errInvalidCalendarDate => '无效的日历日期（例如非闰年的 2 月 29 日）。';

  @override
  String get errDateYearRange => '年份必须在 1900 至 2100 之间。';

  @override
  String errNotLeapYear(String year) {
    return '$year 年不是闰年（无闰日）。';
  }

  @override
  String get errInvalidCotsworthDate => '无效的科茨沃斯日期。';

  @override
  String get splashPromo => '13 个月 · 28 天 · 永恒精准';

  @override
  String get splashTagline => '自然月相与周期同步';

  @override
  String get splashLoading => '正在准备天文与 13 月日历引擎...';

  @override
  String get authSignInTitle => '科茨沃斯日历';

  @override
  String get authSignInSubtitle => '13 个月 · 28 天 · 自然周期对齐';

  @override
  String get authEmailLabel => '邮箱';

  @override
  String get authEmailHint => 'you@example.com 或 Guest';

  @override
  String get authPasswordLabel => '密码';

  @override
  String get authPasswordHint => '密码或 guest';

  @override
  String get authForgotPassword => '忘记密码？';

  @override
  String get authSignInButton => '登录';

  @override
  String get authSigningInButton => '正在登录...';

  @override
  String get authCreateAccountButton => '创建账户';

  @override
  String get authOrDivider => '或';

  @override
  String get authAutoFill => '自动填充';

  @override
  String get authContinueGuest => '以临时访客继续';

  @override
  String get authResetPasswordTitle => '重置密码';

  @override
  String get authResetPasswordDesc => '输入注册邮箱，Firebase 将发送重置链接。';

  @override
  String get authSendLinkButton => '发送链接';

  @override
  String get authRequired => '必填';

  @override
  String get authInvalidEmail => '请输入有效的邮箱地址';

  @override
  String get authRegisterSubtitle => '跨设备同步您的 13 月科茨沃斯日程';

  @override
  String get authFullNameLabel => '全名';

  @override
  String get authEmailAddressLabel => '邮箱地址';

  @override
  String get authConfirmPasswordLabel => '确认密码';

  @override
  String get authPasswordsDoNotMatch => '两次密码不一致';

  @override
  String get authAlreadyHaveAccount => '已有账户？';

  @override
  String get authCreatingAccount => '正在创建账户...';

  @override
  String get authSignOutButton => '退出登录';

  @override
  String get dialogLocalGuestStatus => '本地临时访客会话';

  @override
  String get dialogVerifiedAccount => '已验证的 Firebase 邮箱账户';

  @override
  String get dialogWaitingVerification => '正在等待邮箱验证确认...';

  @override
  String get dialogEmailNotVerified => '邮箱尚未验证';

  @override
  String get dialogProfileSettingsButton => '个人资料与账户设置';

  @override
  String get dialogSendVerificationEmail => '发送验证邮件';

  @override
  String get dialogResendVerificationEmail => '重新发送验证邮件';

  @override
  String get profileTitle => '个人资料与账户';

  @override
  String get profileVerifiedBadge => 'Firebase 已验证账户';

  @override
  String get profileVerificationPending => '等待验证';

  @override
  String get profileWaitingConfirmation => '等待确认...';

  @override
  String get profileGuestSession => '访客会话';

  @override
  String get profileResendShort => '重新发送';

  @override
  String get profileEditSection => '编辑资料';

  @override
  String get profileDisplayNameLabel => '显示名称';

  @override
  String get profileAccountEmailLabel => '账户邮箱';

  @override
  String get profileEmailLockedHelper => '账户邮箱不可在此编辑。';

  @override
  String get profileGuestEditNotice => '退出登录并注册邮箱账户即可自定义云端资料。';

  @override
  String get profileUpdateButton => '更新资料';

  @override
  String get profileSavingButton => '保存中...';

  @override
  String get profileActionsSection => '账户操作';

  @override
  String get profileClearGuestButton => '清除访客会话';

  @override
  String get profileDeleteAccountButton => '永久删除账户';

  @override
  String get profileDeleteDialogTitle => '永久删除账户？';

  @override
  String get profileClearGuestDialogTitle => '清除访客会话？';

  @override
  String get profileDeleteGuestBody => '这将结束当前的临时访客会话并返回登录页。';

  @override
  String get profileDeleteFirebaseBody =>
      '此操作将永久删除您的 Firebase 账户及云端资料。如需要请先输入当前密码。';

  @override
  String get profileDeleteCurrentPasswordLabel => '当前密码（除非系统要求，否则可选）';

  @override
  String get profileClearSessionConfirm => '清除会话';

  @override
  String get profileDeleteForeverConfirm => '永久删除';

  @override
  String get settingsPageTitle => '设置';

  @override
  String get settingsPageSubtitle => '自定义日历显示、月相同步、语言和平台偏好。';

  @override
  String get settingsAccountSection => '账户与云端同步';

  @override
  String get settingsAccountSynced => '已同步至云端偏好设置';

  @override
  String get settingsAccountLocal => '仅本地保存（访客 / 离线）';

  @override
  String get settingsGuestBanner => '当前为临时访客模式。创建 Firebase 账户即可跨设备同步。';

  @override
  String settingsClearCacheCount(String count) {
    return '清除本地缓存 ($count)';
  }

  @override
  String get settingsExportData => '导出数据';

  @override
  String get settingsManageAccount => '资料与删除账户';

  @override
  String get settingsDisplaySection => '日历与日期显示';

  @override
  String get settingsDisplaySubtitle => '13×28 网格信息、索尔月名称与节日标记';

  @override
  String get settingsGregorianSubtitles => '双日历公历副标题';

  @override
  String get settingsGregorianSubtitlesDesc => '在 7×4 日期格中显示对应公历月日';

  @override
  String get settings24Hour => '24 小时制';

  @override
  String get settings24HourDesc => '日出日落及提醒使用 24 小时制';

  @override
  String get settingsFestivalsPurnima => '印度节日与满月 (Purnima) 标记';

  @override
  String get settingsFestivalsPurnimaDesc => '在日历和详情中动画高亮满月日';

  @override
  String get settingsIntercalaryCelebrate => '年日与闰日庆祝横幅';

  @override
  String get settingsIntercalaryCelebrateDesc => '启用特殊置闰日提示与徽章';

  @override
  String get settingsCopyShareFormat => '复制 / 分享日期格式';

  @override
  String get settingsCustomSolInput => '自定义第 7 月（索尔月）显示名称';

  @override
  String get settingsSkySection => '星空、月相与天气头部';

  @override
  String get settingsSkySubtitle => '自动昼夜主题、温度单位与半球方向';

  @override
  String get settingsAutoDaylight => '自动昼夜主题';

  @override
  String get settingsAutoDaylightDesc => '白天自动浅色，夜间自动深色';

  @override
  String get settingsLocationSource => '位置来源';

  @override
  String get settingsManualCityLabel => '手动城市名称';

  @override
  String get settingsManualCityHint => '例如：上海、北京、伦敦';

  @override
  String get settingsTemperatureUnit => '温度单位';

  @override
  String get settingsLunarHemisphere => '月球观测半球';

  @override
  String get settingsAppearanceSection => '外观与性能';

  @override
  String get settingsAppearanceSubtitle => '主题模式、配色方案、网格密度与 60 FPS';

  @override
  String get settingsThemeMode => '主题模式';

  @override
  String get settingsColorPalette => '主题配色预设';

  @override
  String get settingsGridDensity => '日历网格密度';

  @override
  String get settingsReducedMotion => '减弱动态 / 60 FPS 性能模式';

  @override
  String get settingsReducedMotionDesc => '减少复杂动画以提升流畅度与续航';

  @override
  String get settingsLanguageSection => '语言与本地化';

  @override
  String get settingsLanguageSubtitle => '支持从左到右及阿拉伯语/乌尔都语 RTL 镜像';

  @override
  String get settingsLanguage => '应用语言';

  @override
  String get settingsRtlActive => 'RTL 布局已启用';

  @override
  String get settingsLtrActive => 'LTR 布局已启用';

  @override
  String get settingsNumeralScript => '数字格式';

  @override
  String get settingsTrackersAiSection => '习惯追踪与 Firebase AI Logic';

  @override
  String get settingsTrackersAiSubtitle => '四周周期分组与端侧混合 AI';

  @override
  String get settingsCycleGrouping => '四周周期分组';

  @override
  String get settingsCycleGroupingDesc => '将 28 天习惯追踪按四个 7 天周期分组';

  @override
  String get settingsPreserveStreak => '置闰日保留连续记录';

  @override
  String get settingsPreserveStreakDesc => '年日与闰日不中断连续打卡';

  @override
  String get settingsAiMaster => 'AI 快速添加与 28 天周期简报';

  @override
  String get settingsAiMasterDesc => '启用 Firebase AI 智能日程助手';

  @override
  String get settingsHybridAi => '优先使用端侧混合推理';

  @override
  String get settingsHybridAiDesc => '在调用云端前优先在本地运行';

  @override
  String get settingsNotificationsSection => '通知与提醒';

  @override
  String get settingsNotificationsSubtitle => '默认提醒提前量、晨间摘要与特殊日提醒';

  @override
  String get settingsDefaultReminder => '默认事件提醒';

  @override
  String get settingsDailyDigest => '每日科茨沃斯晨间摘要';

  @override
  String get settingsDailyDigestDesc => '每日早晨推送科茨沃斯日期与月相';

  @override
  String get settingsSpecialAlerts => '特殊日期倒计时提醒';

  @override
  String get settingsSpecialAlertsDesc => '满月、节日、年日与闰日提醒';

  @override
  String get settingsHelpLegalSection => '帮助、关于与法律信息';

  @override
  String get settingsHelpLegalSubtitle => '版本 1.0.0+1 · Apache 2.0 许可证';

  @override
  String get settingsHelpReportBug => '帮助与反馈问题';

  @override
  String get settingsAboutDeveloper => '关于开发者';

  @override
  String get platformAndroidTitle => 'Android 设备与桌面微件';

  @override
  String get platformAndroidSubtitle => 'Material You、桌面微件同步与触感反馈';

  @override
  String get platformMaterialYou => 'Material You 动态取色';

  @override
  String get platformMaterialYouDesc => '跟随 Android 12+ 壁纸自动调整主题色';

  @override
  String get platformWidgetGreg => '微件显示公历副标题';

  @override
  String get platformWidgetGregDesc => '在桌面微件中显示双日历日期';

  @override
  String get platformWidgetStyle => '桌面微件样式';

  @override
  String get platformHaptics => '触感反馈';

  @override
  String get platformHapticsDesc => '切换日期与月份时的轻微震动';

  @override
  String platformSwipeSensitivity(String value) {
    return '滑动灵敏度 (${value}x)';
  }

  @override
  String get platformForceSyncWidget => '强制同步微件';

  @override
  String get platformSystemPermissions => '系统权限';

  @override
  String get platformIosTitle => 'iOS 设备与 WidgetKit';

  @override
  String get platformIosSubtitle => '主屏/锁屏小组件、触感与 iOS 权限';

  @override
  String get platformIosWidgetDesc => '在 WidgetKit 中显示对应公历日期';

  @override
  String get platformIosHapticsDesc => '7×4 网格点击触感反馈';

  @override
  String get platformIosBadge => '应用图标角标计数';

  @override
  String get platformIosBadgeDesc => '在 iOS 图标上显示当前日期数字';

  @override
  String get platformIosRefreshWidget => '刷新 iOS 小组件';

  @override
  String get platformIosPermissions => 'iOS 权限';

  @override
  String get platformWebTitle => 'Web 应用 (PWA) 与工作区';

  @override
  String get platformWebSubtitle => 'PWA 安装、浏览器权限、快捷键与缓存';

  @override
  String get platformDesktopTitle => '桌面工作区与缓存';

  @override
  String get platformDesktopSubtitle => '悬停预览、侧边详情与本地缓存';

  @override
  String get platformHoverPreviews => '悬停预览';

  @override
  String get platformHoverPreviewsDesc => '鼠标悬停日期格时轻微抬升预览';

  @override
  String get platformSideInspector => '侧边详情面板';

  @override
  String get platformSideInspectorDesc => '在宽屏上固定显示日期详情';

  @override
  String get platformInstallPwa => '安装 Web 应用 (PWA)';

  @override
  String get platformRerequestLocation => '重新请求定位';

  @override
  String get platformCheckWebUpdate => '检查 Web 更新';

  @override
  String get platformKeyboardShortcuts => '键盘快捷键';

  @override
  String platformClearOfflineCache(String count) {
    return '清除离线缓存 ($count 项)';
  }

  @override
  String platformClearLocalCacheItems(String count) {
    return '清除本地缓存 ($count 项)';
  }

  @override
  String get legalTermsTitle => '服务条款';

  @override
  String get legalTermsShort => '条款';

  @override
  String get legalPrivacyTitle => '隐私政策';

  @override
  String get legalPrivacyShort => '隐私';

  @override
  String get legalLicenseTitle => '许可证信息';

  @override
  String get legalLicenseShort => '许可';

  @override
  String legalLastUpdated(String date) {
    return '最后更新：$date';
  }

  @override
  String get legalOpenSourcePackages => '查看开源组件';

  @override
  String get legalTermsS1Heading => '1. 条款接受';

  @override
  String get legalTermsS1Body =>
      '使用科茨沃斯日历应用（13月日历）即表示您同意本服务条款。本应用用于跨平台 13×28 规划、转换与月相可视化。';

  @override
  String get legalTermsS2Heading => '2. 天文与天气免责声明';

  @override
  String get legalTermsS2Body =>
      '月相、日出日落时间及 Open-Meteo 天气预报仅供参考，不可用于航空、航海或安全关键决策。';

  @override
  String get legalTermsS3Heading => '3. 账户与访客模式';

  @override
  String get legalTermsS3Body =>
      '您可以本地使用临时访客模式，或注册 Firebase 账户跨设备同步偏好，请妥善保管个人凭据。';

  @override
  String get legalTermsS4Heading => '4. 免责声明';

  @override
  String get legalTermsS4Body =>
      '本软件按“现状”提供，不附带任何明示或暗示保证。作者 Aatif (ThePunisher569) 不承担间接损失责任。';

  @override
  String get legalPrivacyS1Heading => '1. 身份与 Firebase 认证';

  @override
  String get legalPrivacyS1Body =>
      '通过 Firebase 邮箱密码登录时，我们仅保存您的邮箱、显示名和 UID 用于认证。临时访客模式完全在本地运行。';

  @override
  String get legalPrivacyS2Heading => '2. 单用户 Firestore 存储范围';

  @override
  String legalPrivacyS2Body(Object uid) {
    return '云端设置严格隔离在 users/$uid/settings/preferences 下，硬件与界面本地偏好不会上传离开您的设备。';
  }

  @override
  String get legalPrivacyS3Heading => '3. 位置、天气与用户权利';

  @override
  String get legalPrivacyS3Body =>
      '仅在启动或手动刷新时获取位置以计算月相倾角和天气，绝不出售。您可随时导出数据或永久删除账户。';

  @override
  String get legalLicenseS1Heading => '开源许可证 (Apache 2.0 / MIT 声明)';

  @override
  String get legalLicenseS1Body =>
      '版权所有 © 2026 Aatif (ThePunisher569)\nGitHub: https://www.github.com/thepunisher569\n\n采用 Apache License 2.0 授权，保留版权与许可声明即可自由使用和分发。';

  @override
  String get legalLicenseS2Heading => 'MIT 许可证条款与第三方开源致谢';

  @override
  String get legalLicenseS2Body =>
      'Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files, to deal in the Software without restriction, subject to the above copyright notice and this permission notice.\n\nTHE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED.';

  @override
  String get footerBuiltBy => '科茨沃斯日历 • Aatif 开发';

  @override
  String get footerTermsShort => '条款';

  @override
  String get footerPrivacyShort => '隐私';

  @override
  String get footerLicenseShort => '许可';

  @override
  String get footerGitHubTooltip => 'GitHub • @ThePunisher569';

  @override
  String get settingsIntroGuide => '应用简介与使用指南';

  @override
  String get introTitle => '欢迎使用 13 个月历法';

  @override
  String get introSubtitle => '了解科茨沃斯 13×28 永恒固定历如何让日程规划、月相节奏与数据对比更清晰。';

  @override
  String get introSkip => '跳过';

  @override
  String get introBack => '上一步';

  @override
  String get introNext => '下一步';

  @override
  String get introGetStarted => '立即开始';

  @override
  String get introOverviewTab => '概览';

  @override
  String get introOverviewHeading => '您所看到的界面说明';

  @override
  String get introOverviewBody =>
      '科茨沃斯国际固定历将一年划分为 13 个完全相同的 28 天月份（每月固定 4 周，周日至周六）。第 7 月为 Sol 月，而闰日和年日不计入星期循环。';

  @override
  String get introOverviewStat1 => '13 个月';

  @override
  String get introOverviewStat2 => '每月 28 天';

  @override
  String get introOverviewStat3 => '每月 1 日 = 周日';

  @override
  String get introUseCasesTab => '应用场景';

  @override
  String get introUseCasesHeading => '实用场景介绍';

  @override
  String get introUseCase1Title => '4 周冲刺与习惯追踪';

  @override
  String get introUseCase1Desc => '在完全相等的 28 天网格中规划项目与日常习惯，告别 30/31 天带来的错位。';

  @override
  String get introUseCase2Title => '月相与满月同步';

  @override
  String get introUseCase2Desc => '实时查看对应本地天穹倾角的月相照明度，并带有动画满月（Purnima）高亮标记。';

  @override
  String get introUseCase3Title => '财务、薪资与运营周期';

  @override
  String get introUseCase3Desc => '每个月包含完全相同的工作日与周末数量，让预算与月度报表对比更加公平。';

  @override
  String get introUseCase4Title => '双向历法即时转换';

  @override
  String get introUseCase4Desc => '支持 1900–2100 年间公历与科茨沃斯历快速互转，一键复制双历日期格式。';

  @override
  String get introAudienceTab => '适用人群';

  @override
  String get introAudienceHeading => '本应用适合谁';

  @override
  String get introAudience1Title => '研发团队与项目负责人';

  @override
  String get introAudience1Desc => '按标准 28 天或 14 天冲刺周期进行敏捷排期与交付的团队。';

  @override
  String get introAudience2Title => '月相观察与健康自律者';

  @override
  String get introAudience2Desc => '希望让作息、冥想或生活节律与 28 天自然月相周期保持一致的用户。';

  @override
  String get introAudience3Title => '财务分析师与教育者';

  @override
  String get introAudience3Desc => '从事周期核算、运营报表或历法研究的学习者与专业人士。';

  @override
  String get introAudience4Title => '全球多语言用户';

  @override
  String get introAudience4Desc => '原生支持 7 种语言及多数字系统，并支持乌尔都语和阿拉伯语的自动 RTL 镜像。';

  @override
  String get introBenefitsTab => '核心优势';

  @override
  String get introBenefitsHeading => '核心优势一览';

  @override
  String get introBenefit1Title => '永久固定星期对齐';

  @override
  String get introBenefit1Desc => '一年中的任意日期，每年都会落在完全相同的星期几。';

  @override
  String get introBenefit2Title => '动态天象与自动昼夜主题';

  @override
  String get introBenefit2Desc => '随所选日期实时演绎月相变化，并在白天自动切换本地实时天气主题。';

  @override
  String get introBenefit3Title => '离线访客与云端同步';

  @override
  String get introBenefit3Desc => '支持本地访客即时免登使用，也可登录 Firebase 跨设备安全同步偏好设置。';

  @override
  String get introBenefit4Title => '60 FPS 流畅体验与无障碍';

  @override
  String get introBenefit4Desc => '全面适配手机、平板与桌面宽屏，支持键盘快捷键与减弱动画模式。';

  @override
  String get settingsImportData => '导入数据';

  @override
  String get settingsImportDialogTitle => '导入设置与历史记录 (.json)';

  @override
  String get settingsImportJsonLabel => '粘贴导出的 JSON 备份';

  @override
  String get settingsImportPasteClipboard => '从剪贴板粘贴';

  @override
  String get settingsImportApply => '导入并应用';

  @override
  String get settingsImportInvalidError => 'JSON 备份无效。请先从设置导出并粘贴完整内容。';

  @override
  String get settingsImportSuccess => '设置与转换历史已成功导入。';

  @override
  String get settingsLocationSuggestionsTitle => '匹配城市列表';

  @override
  String settingsLocationApplied(String city) {
    return '天象位置已更新为 $city';
  }

  @override
  String get specialFullMoonEyebrow => '天文满月 · PURNIMA';

  @override
  String get specialFullMoonHeadline => '满月光照峰值';

  @override
  String specialFullMoonDescription(String percent) {
    return '满月时月球正面迎来太阳光反射峰值（照度 $percent%），标志着 28 天自然周期中最明亮的时刻。';
  }

  @override
  String get specialMoonAgeLabel => '满月峰值';

  @override
  String get specialIntercalaryEyebrow => '全球闰余假日';

  @override
  String get specialYearDayDescription =>
      '年日紧随每年 12 月 28 日之后。它独立于七天星期之外，从而保证每年 1 月 1 日永远是星期日。';

  @override
  String get specialLeapDayDescription =>
      '闰日每逢公历闰年出现在 6 月 28 日之后，不计入星期循环，使 Sol 月及后续月份永久保持周日至周六对齐。';

  @override
  String get specialOutOfWeekLabel => '独立于七日星期之外';

  @override
  String get footerDownloadsShort => '下载';

  @override
  String get settingsPlatformDownloads => '多平台下载';

  @override
  String get platformDownloadsTitle => '获取 13 月历应用';

  @override
  String get platformDownloadsSubtitle =>
      '全平台运行 — 通过 Firebase Hosting 访问 Web Wasm 版，或下载各系统原生安装包。';

  @override
  String get platformCopyWebLink => '复制网页版链接';

  @override
  String get platformWebLinkCopied => '网页版链接已复制到剪贴板';

  @override
  String get platformOpenIntroWeb => '打开网页介绍页';

  @override
  String get platformOpenWeb => '网页版 (Firebase Hosting)';

  @override
  String get platformDownloadAndroid => 'Android (APK)';

  @override
  String get platformDownloadIos => 'iOS (IPA 安装包)';

  @override
  String get platformDownloadWindows => 'Windows (x64 桌面版)';

  @override
  String get platformDownloadMacos => 'macOS (通用应用)';

  @override
  String get platformDownloadLinux => 'Linux (x64 GTK 包)';

  @override
  String locationManualToast(String location) {
    return '您当前的位置是 $location。请开启精确定位以查看所在地区的实时天文更新。';
  }

  @override
  String get locationUseGpsAction => '使用 GPS';

  @override
  String get locationDeniedToast => '定位权限被拒绝。点击重试以授权或继续使用手动城市。';

  @override
  String get locationRetryAction => '重试';

  @override
  String get locationDeniedForeverToast => '定位权限已被永久拒绝。请打开应用设置开启定位权限。';

  @override
  String get locationOpenSettingsAction => '打开设置';

  @override
  String get locationServiceDisabledToast =>
      '定位服务 (GPS) 已关闭。请开启 GPS 以获取实时天象更新。';

  @override
  String get locationEnableGpsAction => '开启 GPS';

  @override
  String get locationClearedToast => '已清除保存的位置。';

  @override
  String get locationWebPermissionTitle => '开启浏览器定位权限';

  @override
  String get locationWebPermissionBody =>
      '您的浏览器已阻止定位访问。请点击地址栏的锁形或设置图标，将位置权限设为“允许”，然后再次点击同步 GPS。';

  @override
  String get locationSavedCardTitle => '已保存的位置';

  @override
  String get locationNotSavedHint => '尚无保存的位置。请在设置中同步 GPS 或选择城市。';

  @override
  String get locationSourceGpsBadge => 'GPS';

  @override
  String get locationSourceManualBadge => '手动';

  @override
  String get locationSyncGpsButton => '同步 GPS';

  @override
  String get locationClearButton => '清除';

  @override
  String get settingsSyncLocationButton => '同步 / 开启定位';

  @override
  String get newMoonBadge => '新月 · 朔日';

  @override
  String newMoonHighlightSubtitle(String percent) {
    return '极暗月相 ($percent% 照度) — 开启新一轮月相周期。';
  }

  @override
  String get specialNewMoonEyebrow => '天文新月 · 朔日';

  @override
  String get specialNewMoonHeadline => '月相周期起点';

  @override
  String specialNewMoonDescription(String percent) {
    return '新月时月球运行至地球与太阳之间（照度 $percent%），标志着 29.5 天朔望周期的全新开始。';
  }

  @override
  String moonriseAt(String time) {
    return '月出 $time';
  }

  @override
  String moonsetAt(String time) {
    return '月落 $time';
  }

  @override
  String get lunarRiseSetLabel => '月出与月落';

  @override
  String get converterModeDate => '日期转换';

  @override
  String get converterModePeriod => '时间跨度';

  @override
  String get periodStartDateLabel => '开始日期 (YYYY-MM-DD)';

  @override
  String get periodEndDateLabel => '结束日期 (YYYY-MM-DD)';

  @override
  String get periodPickStart => '选择开始';

  @override
  String get periodPickEnd => '选择结束';

  @override
  String get periodResultTitle => '时长明细';

  @override
  String periodTotalDays(String count) {
    return '共 $count 天';
  }

  @override
  String get periodCotsworthSection => '科茨沃斯固定历周期';

  @override
  String get periodGregorianSection => '公历等效时长';

  @override
  String get periodMonths28Label => '月 (28天)';

  @override
  String get periodWeeks7Label => '周 (7天)';

  @override
  String get periodDaysLabel => '天';

  @override
  String get periodIntercalaryLabel => '置闰/年日';

  @override
  String get periodYearsLabel => '年';

  @override
  String get periodCalendarMonthsLabel => '月';

  @override
  String get periodSwapDatesTooltip => '交换起止日期';

  @override
  String get periodCopySummary => '复制时长摘要';

  @override
  String get periodReversedNote => '结束日期早于开始日期 — 显示绝对时长';

  @override
  String get navTrackers => '追踪器';

  @override
  String get actionShare => '分享';

  @override
  String get trackerScreenTitle => '目标、习惯与追踪器';

  @override
  String get trackerScreenSubtitle => '在每个科茨沃斯月规划 28 天冲刺、里程碑、耗时记录与自定义事件。';

  @override
  String get trackerNewButton => '新建追踪';

  @override
  String get trackerEditTitle => '编辑追踪';

  @override
  String get trackerCreateTitle => '创建追踪';

  @override
  String get trackerViewWeek => '按周';

  @override
  String get trackerViewList => '列表';

  @override
  String get trackerViewTimeline => '时间线';

  @override
  String get trackerSearchHint => '搜索标题或备注...';

  @override
  String get trackerAllFilter => '全部';

  @override
  String get trackerSelectedDayHeader => '所选日期日程';

  @override
  String get trackerNoItemsTitle => '暂无匹配的追踪项目';

  @override
  String get trackerNoItemsSubtitle => '创建与 28 天周期同步的目标、习惯、时间块或事件。';

  @override
  String get trackerSelectPrompt => '选择一个项目查看详情、记录时长或分享';

  @override
  String get trackerCatGoal => '目标';

  @override
  String get trackerCatHabit => '习惯';

  @override
  String get trackerCatTimeEstimate => '耗时估算';

  @override
  String get trackerCatMilestone => '里程碑';

  @override
  String get trackerCatSchedule => '日程';

  @override
  String get trackerCatEvent => '事件';

  @override
  String get trackerCatCustom => '自定义';

  @override
  String get trackerCatCycle => '周期';

  @override
  String get trackerStatusPending => '待处理';

  @override
  String get trackerStatusInProgress => '进行中';

  @override
  String get trackerStatusCompleted => '已完成';

  @override
  String get trackerStatusOverdue => '已逾期';

  @override
  String get trackerTitleFieldLabel => '标题';

  @override
  String get trackerNotesFieldLabel => '备注与详情';

  @override
  String get trackerCategoryLabel => '分类';

  @override
  String get trackerCustomTagLabel => '自定义标签（如：学习、健身）';

  @override
  String get trackerStatusLabel => '状态';

  @override
  String get trackerStartDateLabel => '开始日期';

  @override
  String get trackerDeadlineLabel => '目标截止日期';

  @override
  String get trackerEstMinutesLabel => '预计时长（分钟）';

  @override
  String trackerLoggedProgress(String logged, String est) {
    return '已记录 $logged 分钟 / 预计 $est 分钟';
  }

  @override
  String trackerWeekBanner(String week, String range) {
    return '第 $week 周 · 第 $range 天';
  }

  @override
  String get trackerMarkComplete => '标记完成';

  @override
  String get trackerReopenAction => '重新打开';

  @override
  String get trackerLog15m => '+15m';

  @override
  String get trackerLog30m => '+30m';

  @override
  String get trackerLog1h => '+1h';

  @override
  String get trackerAnalyticsButton => '统计分析';

  @override
  String get trackerDeleteConfirm => '确定删除该追踪项目？';

  @override
  String get trackerShareHeader => '科茨沃斯追踪记录';

  @override
  String get settingsNotificationsEnableBtn => '开启通知提醒';

  @override
  String get settingsNotificationsEnabledSnack => '已开启月出、追踪截止与年日提醒。';

  @override
  String get settingsNotificationsDeniedSnack => '通知权限被拒绝。请在系统或浏览器设置中开启。';

  @override
  String get moonriseAlertTitle => '即将月出';

  @override
  String get trackerDeadlineAlertTitle => '追踪提醒';

  @override
  String get analyticsTitle => '效率与数据分析';

  @override
  String get analyticsSubtitle => '完成率 KPI、分类分布、4 周节奏及预估与实际耗时对比。';

  @override
  String get analyticsExportPdf => '导出 PDF';

  @override
  String get analyticsPdfReady => '已生成数据分析 PDF 报告';

  @override
  String get analyticsKpiTotal => '总计';

  @override
  String get analyticsKpiCompletion => '完成率';

  @override
  String get analyticsKpiOverdue => '已逾期';

  @override
  String get analyticsKpiAccuracy => '预估准确率';

  @override
  String get analyticsCategoryChart => '按分类占比';

  @override
  String get analyticsWeeklyChart => '每 7 天周期项目数';

  @override
  String get analyticsEffortChart => '预计与实际分钟对比';

  @override
  String get analyticsNoChartData => '添加追踪项目即可查看可视化图表与投入分析。';

  @override
  String get analyticsSortDeadline => '排序：截止时间';

  @override
  String get analyticsSortPriority => '排序：优先级';

  @override
  String get analyticsSortUpdated => '排序：最近更新';

  @override
  String analyticsWeekShort(String week) {
    return '第$week周';
  }
}
