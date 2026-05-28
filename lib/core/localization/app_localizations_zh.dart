// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => '语言';

  @override
  String get languageSettings => '语言设置';

  @override
  String get loginTitle => '登录';

  @override
  String get loginButton => '登录';

  @override
  String get loginEmail => '电子邮件地址';

  @override
  String get loginPassword => '密码';

  @override
  String get loginForgotPassword => '忘记密码？';

  @override
  String get loginNoAccount => '没有账户？注册';

  @override
  String get registerTitle => '创建账户';

  @override
  String get registerButton => '注册';

  @override
  String get registerName => '全名';

  @override
  String get registerEmail => '电子邮件地址';

  @override
  String get registerPassword => '密码';

  @override
  String get registerConfirmPassword => '确认密码';

  @override
  String get registerHaveAccount => '已有账户？登录';

  @override
  String get welcomeTitle => '欢迎使用 Voltway';

  @override
  String get welcomeSubtitle => '您的智能充电网络';

  @override
  String get welcomeLogin => '登录';

  @override
  String get welcomeRegister => '创建账户';

  @override
  String get dashboardTitle => '主面板';

  @override
  String get dashboardMap => '地图';

  @override
  String get dashboardVehicle => '车辆';

  @override
  String get dashboardProfile => '个人资料';

  @override
  String get mapTitle => '充电站';

  @override
  String get mapSearch => '搜索充电站...';

  @override
  String get mapFilter => '筛选';

  @override
  String get mapAvailable => '可用';

  @override
  String get mapPartial => '部分可用';

  @override
  String get mapFull => '已满';

  @override
  String get mapMaintenance => '维护中';

  @override
  String get mapStationStatus => '充电站状态';

  @override
  String get mapBookStation => '预约';

  @override
  String get mapDirections => '导航';

  @override
  String get mapConnectors => '充电接口';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$available/$total 可用';
  }

  @override
  String get reservationTitle => '预约充电点';

  @override
  String get reservationDate => '预约日期';

  @override
  String get reservationTime => '开始时间';

  @override
  String get reservationDuration => '时长';

  @override
  String get reservationNotes => '附加备注（可选）';

  @override
  String get reservationConfirm => '确认预约';

  @override
  String get reservationCancel => '取消';

  @override
  String get reservationSuccess => '预约创建成功';

  @override
  String get reservationStationInfo => '充电站信息';

  @override
  String get chargingActive => '正在充电';

  @override
  String get chargingStop => '停止充电';

  @override
  String get chargingEnergy => '已充电量';

  @override
  String get chargingDuration => '时长';

  @override
  String get chargingCost => '预计费用';

  @override
  String get chargingStatus => '充电状态';

  @override
  String get historyTitle => '充电历史';

  @override
  String get historyEmpty => '暂无充电记录';

  @override
  String get historySession => '充电会话';

  @override
  String get historyEnergy => '电量';

  @override
  String get historyCost => '费用';

  @override
  String get historyDuration => '时长';

  @override
  String get historyDate => '日期';

  @override
  String get paymentTitle => '支付';

  @override
  String get paymentMethods => '支付方式';

  @override
  String get paymentAddCard => '添加银行卡';

  @override
  String get paymentNoMethods => '暂无保存的支付方式';

  @override
  String get paymentStripe => '信用卡/借记卡';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Voltway 钱包';

  @override
  String get paymentTotal => '总计';

  @override
  String get paymentPay => '支付';

  @override
  String get vehicleTitle => '我的车辆';

  @override
  String get vehicleAdd => '添加车辆';

  @override
  String get vehicleBattery => '电池电量';

  @override
  String get vehicleRange => '剩余续航';

  @override
  String get vehicleBrand => '品牌';

  @override
  String get vehicleModel => '型号';

  @override
  String get vehicleYear => '年份';

  @override
  String get vehiclePlate => '车牌号';

  @override
  String get vehicleCapacity => '电池容量（kWh）';

  @override
  String get vehicleSave => '保存';

  @override
  String get vehicleNoVehicle => '暂无注册车辆';

  @override
  String get profileTitle => '我的资料';

  @override
  String get profileEdit => '编辑资料';

  @override
  String get profileName => '姓名';

  @override
  String get profileEmail => '电子邮件';

  @override
  String get profilePhone => '电话';

  @override
  String get profileSave => '保存更改';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeDark => '深色模式';

  @override
  String get settingsThemeLight => '浅色模式';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsChargingNotifications => '充电提醒';

  @override
  String get settingsSignOut => '退出登录';

  @override
  String get settingsSignOutConfirm => '确定要退出登录吗？';

  @override
  String get settingsSignOutCancel => '取消';

  @override
  String get settingsSignOutConfirmButton => '退出登录';

  @override
  String get settingsAccount => '账户';

  @override
  String get settingsSupport => '支持';

  @override
  String get settingsHelp => '帮助与支持';

  @override
  String get settingsFaq => '常见问题';

  @override
  String get settingsPrivacy => '隐私政策';

  @override
  String get settingsTerms => '服务条款';

  @override
  String get settingsVersion => '版本';

  @override
  String get forgotPasswordTitle => '找回密码';

  @override
  String get forgotPasswordSubtitle => '输入您的电子邮件，我们将向您发送重置密码的说明。';

  @override
  String get forgotPasswordButton => '发送链接';

  @override
  String get forgotPasswordEmail => '电子邮件地址';

  @override
  String get forgotPasswordForgot => '忘记密码？';

  @override
  String get forgotPasswordSuccess => '邮件发送成功';

  @override
  String get forgotPasswordVerification => '验证码';

  @override
  String get errorGeneral => '发生错误，请重试。';

  @override
  String get errorNetwork => '连接错误，请检查您的网络。';

  @override
  String get errorInvalidEmail => '电子邮件地址无效';

  @override
  String get errorRequiredField => '此字段为必填项';

  @override
  String get errorPasswordMismatch => '密码不匹配';

  @override
  String get errorPasswordTooShort => '密码至少需要8个字符';

  @override
  String get errorInvalidCredentials => '邮箱或密码不正确';

  @override
  String get loading => '加载中...';

  @override
  String get retry => '重试';

  @override
  String get save => '保存';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get close => '关闭';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get ok => '好';

  @override
  String get next => '下一步';

  @override
  String get back => '返回';

  @override
  String get search => '搜索';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get add => '添加';
}
