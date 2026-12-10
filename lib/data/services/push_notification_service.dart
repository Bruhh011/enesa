import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import 'firestore_service.dart';

class PushNotificationPayload {
  const PushNotificationPayload({this.type, this.eventId});

  final String? type;
  final String? eventId;

  bool get isEmpty => type == null && eventId == null;

  factory PushNotificationPayload.fromMap(Map<String, dynamic> data) {
    final type = data['type'];
    final eventId = data['eventId'];
    return PushNotificationPayload(
      type: type is String && type.isNotEmpty ? type : null,
      eventId: eventId is String && eventId.isNotEmpty ? eventId : null,
    );
  }

  factory PushNotificationPayload.decode(String? raw) {
    if (raw == null || raw.isEmpty) return const PushNotificationPayload();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PushNotificationPayload.fromMap(decoded);
      }
    } catch (_) {}
    return const PushNotificationPayload();
  }

  String encode() => jsonEncode({
    if (type != null) 'type': type,
    if (eventId != null) 'eventId': eventId,
  });
}

class PushNotificationService {
  PushNotificationService({required FirestoreService firestoreService})
    : _fs = firestoreService;

  final FirestoreService _fs;
  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();
  final StreamController<PushNotificationPayload> _taps =
      StreamController<PushNotificationPayload>.broadcast();

  static const _channelId = 'enesa_notifications';
  static const _channelName = 'Notifikasi E-NESA';
  static const _channelDescription =
      'Pembaruan status pengajuan dan acara Anda.';

  bool _initialized = false;
  String? _uid;
  String? _token;
  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  Stream<PushNotificationPayload> get onNotificationTap => _taps.stream;

  bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initialize() async {
    if (_initialized || !_isSupported) return;
    _initialized = true;
    try {
      await _setupLocalNotifications();
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: false,
            badge: false,
            sound: false,
          );
      _foregroundSub = FirebaseMessaging.onMessage.listen(
        _showForegroundNotification,
      );
      _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        _handleOpenedMessage,
      );
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) _handleOpenedMessage(initial);
      final launchDetails = await _local.getNotificationAppLaunchDetails();
      final response = launchDetails?.notificationResponse;
      if ((launchDetails?.didNotificationLaunchApp ?? false) &&
          response != null) {
        final payload = PushNotificationPayload.decode(response.payload);
        if (!payload.isEmpty) _taps.add(payload);
      }
    } catch (e) {
      debugPrint('Push notifications init failed: $e');
    }
  }

  Future<void> registerForUser(String uid) async {
    if (!_isSupported) return;
    await initialize();
    if (_uid == uid && _token != null) return;
    _uid = uid;
    try {
      await _requestPermission();
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || _uid != uid) return;
      final previous = _token;
      _token = token;
      await _fs.addFcmToken(uid, token);
      if (_uid != uid) return;
      if (previous != null && previous != token) {
        try {
          await _fs.removeFcmToken(uid, previous);
        } catch (_) {}
      }
      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = FirebaseMessaging.instance.onTokenRefresh.listen(
        (next) => _saveRefreshedToken(uid, next),
      );
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }

  Future<void> unregisterForUser(String uid) async {
    if (!_isSupported) return;
    final token = _token;
    _uid = null;
    _token = null;
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    if (token != null) {
      try {
        await _fs.removeFcmToken(uid, token);
      } catch (_) {}
    }
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
  }

  Future<void> _saveRefreshedToken(String uid, String token) async {
    if (_uid != uid) return;
    final previous = _token;
    _token = token;
    try {
      await _fs.addFcmToken(uid, token);
      if (previous != null && previous != token) {
        await _fs.removeFcmToken(uid, previous);
      }
    } catch (e) {
      debugPrint('FCM token refresh failed: $e');
    }
  }

  Future<void> _setupLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _local.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = PushNotificationPayload.decode(response.payload);
        if (!payload.isEmpty) _taps.add(payload);
      },
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDescription,
            importance: Importance.high,
          ),
        );
  }

  Future<void> _requestPermission() async {
    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('Notification permission denied by user');
    }
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    final payload = PushNotificationPayload.fromMap(message.data);
    await _local.show(
      id: _notificationId(message),
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: 'ic_notification',
          color: Color(0xFF0A2A6B),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload.encode(),
    );
  }

  int _notificationId(RemoteMessage message) {
    final id = message.messageId;
    if (id != null) return id.hashCode & 0x7fffffff;
    return DateTime.now().millisecondsSinceEpoch.remainder(0x7fffffff);
  }

  void _handleOpenedMessage(RemoteMessage message) {
    final payload = PushNotificationPayload.fromMap(message.data);
    if (!payload.isEmpty) _taps.add(payload);
  }

  Future<void> dispose() async {
    await _foregroundSub?.cancel();
    await _openedSub?.cancel();
    await _tokenRefreshSub?.cancel();
    await _taps.close();
  }
}
