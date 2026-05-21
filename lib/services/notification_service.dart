import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initNotification() async {
    // Cấu hình icon mặc định cho Android (sử dụng icon mặc định của app)
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    // ĐÃ SỬA: Thêm 'settings:' ở đây
    await notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse:
          (NotificationResponse response) async {},
    );
  }

  Future<void> showNotification({
    int id = 0,
    required String title,
    required String body,
  }) async {
    // Cấu hình chi tiết cho kênh thông báo (Channel)
    const AndroidNotificationDetails androidNotificationDetails =
        AndroidNotificationDetails(
          'weather_alerts_channel', // ID của kênh
          'Cảnh báo thời tiết', // Tên kênh
          channelDescription:
              'Kênh gửi thông báo nhắc nhở thời tiết thất thường',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher', // Bắt buộc phải có icon ở bản mới
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );

    // ĐÃ SỬA: Gọi rõ tên từng tham số (id, title, body, notificationDetails)
    await notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: notificationDetails,
    );
  }
}
