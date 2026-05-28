import 'package:dartz/dartz.dart';
import 'package:voltway/domain/entities/user.dart';

abstract class UserRepository {
  Future<Either<String, User>> getCurrentUser();
  Future<Either<String, User>> getUserById(String userId);
  Future<Either<String, User>> updateUser(User user);
  Future<Either<String, void>> deleteUser(String userId);

  Future<Either<String, void>> updateUserEmail(String userId, String newEmail, String currentPassword);
  Future<Either<String, void>> updateUserPassword(String userId, String currentPassword, String newPassword);

  // Otros métodos opcionales (ejemplo)
  Future<Either<String, void>> updateUserPreferences(String userId, Map<String, dynamic> preferences);
  Future<Either<String, void>> updateUserPaymentMethods(String userId, List<Map<String, dynamic>> paymentMethods);
  Future<Either<String, void>> updateUserNotifications(String userId, Map<String, bool> notifications);
  Future<Either<String, void>> updateUserLocation(String userId, Map<String, double> location);
  Future<Either<String, void>> updateUserLanguage(String userId, String language);
  Future<Either<String, void>> updateUserTheme(String userId, String theme);
  Future<Either<String, void>> updateUserProfilePicture(String userId, String photoUrl);
  Future<Either<String, void>> updateUserPhone(String userId, String phone);
  Future<Either<String, void>> updateUserRole(String userId, String role);
  Future<Either<String, void>> updateUserStatus(String userId, String status);
  Future<Either<String, void>> updateUserLastLogin(String userId);
  Future<Either<String, void>> updateUserLastActive(String userId);
  Future<Either<String, void>> updateUserDeviceToken(String userId, String deviceToken);
  Future<Either<String, void>> updateUserFCMToken(String userId, String fcmToken);
  Future<Either<String, void>> updateUserGDPRConsent(String userId, bool hasConsented);
  Future<Either<String, void>> updateUserMarketingConsent(String userId, bool hasConsented);
  Future<Either<String, void>> updateUserTermsAccepted(String userId, bool accepted);
  Future<Either<String, void>> updateUserPrivacyAccepted(String userId, bool accepted);
  Future<Either<String, void>> updateUserDataRetention(String userId, int days);
  Future<Either<String, void>> updateUserDataExport(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataDeletion(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataPortability(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataRestriction(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataObjection(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataRectification(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataErasure(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataAccess(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataProfiling(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataAutomation(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataTransfer(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataSecurity(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataBreach(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataComplaint(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataAudit(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataReport(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataLog(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataBackup(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataRestore(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataArchive(String userId, bool enabled);
  Future<Either<String, void>> updateUserDataPurge(String userId, bool enabled);

  Stream<User?> watchUser(String userId);

// Puedes agregar más métodos según necesites...
}
