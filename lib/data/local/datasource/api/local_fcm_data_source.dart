abstract class LocalFcmDataSource {
  Future<String?> getFcmToken();

  Future<void> setFcmToken(String fcmToken);

  Future<void> clearFcmToken();
}
