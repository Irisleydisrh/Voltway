// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Voltway';

  @override
  String get language => '언어';

  @override
  String get languageSettings => '언어 설정';

  @override
  String get loginTitle => '로그인';

  @override
  String get loginButton => '로그인';

  @override
  String get loginEmail => '이메일 주소';

  @override
  String get loginPassword => '비밀번호';

  @override
  String get loginForgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get loginNoAccount => '계정이 없으신가요? 회원가입';

  @override
  String get registerTitle => '계정 만들기';

  @override
  String get registerButton => '회원가입';

  @override
  String get registerName => '전체 이름';

  @override
  String get registerEmail => '이메일 주소';

  @override
  String get registerPassword => '비밀번호';

  @override
  String get registerConfirmPassword => '비밀번호 확인';

  @override
  String get registerHaveAccount => '이미 계정이 있으신가요? 로그인';

  @override
  String get welcomeTitle => 'Voltway에 오신 것을 환영합니다';

  @override
  String get welcomeSubtitle => '스마트 충전 네트워크';

  @override
  String get welcomeLogin => '로그인';

  @override
  String get welcomeRegister => '계정 만들기';

  @override
  String get dashboardTitle => '메인 대시보드';

  @override
  String get dashboardMap => '지도';

  @override
  String get dashboardVehicle => '차량';

  @override
  String get dashboardProfile => '프로필';

  @override
  String get mapTitle => '충전소';

  @override
  String get mapSearch => '충전소 검색...';

  @override
  String get mapFilter => '필터';

  @override
  String get mapAvailable => '이용 가능';

  @override
  String get mapPartial => '부분 이용 가능';

  @override
  String get mapFull => '만원';

  @override
  String get mapMaintenance => '점검 중';

  @override
  String get mapStationStatus => '충전소 상태';

  @override
  String get mapBookStation => '예약';

  @override
  String get mapDirections => '길 안내';

  @override
  String get mapConnectors => '커넥터';

  @override
  String mapAvailableSpots(int available, int total) {
    return '$total개 중 $available개 이용 가능';
  }

  @override
  String get reservationTitle => '충전 포인트 예약';

  @override
  String get reservationDate => '예약 날짜';

  @override
  String get reservationTime => '시작 시간';

  @override
  String get reservationDuration => '사용 시간';

  @override
  String get reservationNotes => '추가 메모 (선택사항)';

  @override
  String get reservationConfirm => '예약 확인';

  @override
  String get reservationCancel => '취소';

  @override
  String get reservationSuccess => '예약이 성공적으로 생성되었습니다';

  @override
  String get reservationStationInfo => '충전소 정보';

  @override
  String get chargingActive => '충전 중';

  @override
  String get chargingStop => '충전 중지';

  @override
  String get chargingEnergy => '공급된 에너지';

  @override
  String get chargingDuration => '사용 시간';

  @override
  String get chargingCost => '예상 비용';

  @override
  String get chargingStatus => '충전 상태';

  @override
  String get historyTitle => '충전 내역';

  @override
  String get historyEmpty => '이전 충전 세션이 없습니다';

  @override
  String get historySession => '충전 세션';

  @override
  String get historyEnergy => '에너지';

  @override
  String get historyCost => '비용';

  @override
  String get historyDuration => '시간';

  @override
  String get historyDate => '날짜';

  @override
  String get paymentTitle => '결제';

  @override
  String get paymentMethods => '결제 수단';

  @override
  String get paymentAddCard => '카드 추가';

  @override
  String get paymentNoMethods => '저장된 결제 수단이 없습니다';

  @override
  String get paymentStripe => '신용카드/직불카드';

  @override
  String get paymentPaypal => 'PayPal';

  @override
  String get paymentBraintree => 'Braintree';

  @override
  String get paymentWallet => 'Voltway 지갑';

  @override
  String get paymentTotal => '합계';

  @override
  String get paymentPay => '결제';

  @override
  String get vehicleTitle => '내 차량';

  @override
  String get vehicleAdd => '차량 추가';

  @override
  String get vehicleBattery => '배터리 잔량';

  @override
  String get vehicleRange => '잔여 주행거리';

  @override
  String get vehicleBrand => '브랜드';

  @override
  String get vehicleModel => '모델';

  @override
  String get vehicleYear => '연도';

  @override
  String get vehiclePlate => '번호판';

  @override
  String get vehicleCapacity => '배터리 용량 (kWh)';

  @override
  String get vehicleSave => '저장';

  @override
  String get vehicleNoVehicle => '등록된 차량이 없습니다';

  @override
  String get profileTitle => '내 프로필';

  @override
  String get profileEdit => '프로필 편집';

  @override
  String get profileName => '이름';

  @override
  String get profileEmail => '이메일';

  @override
  String get profilePhone => '전화번호';

  @override
  String get profileSave => '변경사항 저장';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsTheme => '테마';

  @override
  String get settingsThemeDark => '다크 모드';

  @override
  String get settingsThemeLight => '라이트 모드';

  @override
  String get settingsNotifications => '알림';

  @override
  String get settingsChargingNotifications => '충전 알림';

  @override
  String get settingsSignOut => '로그아웃';

  @override
  String get settingsSignOutConfirm => '로그아웃하시겠습니까?';

  @override
  String get settingsSignOutCancel => '취소';

  @override
  String get settingsSignOutConfirmButton => '로그아웃';

  @override
  String get settingsAccount => '계정';

  @override
  String get settingsSupport => '지원';

  @override
  String get settingsHelp => '도움말 및 지원';

  @override
  String get settingsFaq => '자주 묻는 질문';

  @override
  String get settingsPrivacy => '개인정보 처리방침';

  @override
  String get settingsTerms => '서비스 약관';

  @override
  String get settingsVersion => '버전';

  @override
  String get forgotPasswordTitle => '비밀번호 찾기';

  @override
  String get forgotPasswordSubtitle => '이메일을 입력하시면 비밀번호 재설정 안내를 보내드립니다.';

  @override
  String get forgotPasswordButton => '링크 보내기';

  @override
  String get forgotPasswordEmail => '이메일 주소';

  @override
  String get forgotPasswordForgot => '비밀번호를 잊으셨나요?';

  @override
  String get forgotPasswordSuccess => '이메일이 성공적으로 전송되었습니다';

  @override
  String get forgotPasswordVerification => '인증 코드';

  @override
  String get errorGeneral => '오류가 발생했습니다. 다시 시도하세요.';

  @override
  String get errorNetwork => '연결 오류. 인터넷을 확인하세요.';

  @override
  String get errorInvalidEmail => '유효하지 않은 이메일 주소입니다';

  @override
  String get errorRequiredField => '이 필드는 필수입니다';

  @override
  String get errorPasswordMismatch => '비밀번호가 일치하지 않습니다';

  @override
  String get errorPasswordTooShort => '비밀번호는 최소 8자 이상이어야 합니다';

  @override
  String get errorInvalidCredentials => '이메일 또는 비밀번호가 올바르지 않습니다';

  @override
  String get loading => '로딩 중...';

  @override
  String get retry => '다시 시도';

  @override
  String get save => '저장';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get close => '닫기';

  @override
  String get yes => '예';

  @override
  String get no => '아니오';

  @override
  String get ok => '확인';

  @override
  String get next => '다음';

  @override
  String get back => '뒤로';

  @override
  String get search => '검색';

  @override
  String get delete => '삭제';

  @override
  String get edit => '편집';

  @override
  String get add => '추가';
}
