// Notification service for BelajarHub (affordability, trust, coordination)

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:belajarhub/utils/constants.dart';

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> init() async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
  }

  Future<void> saveToken(String uid) async {
    final token = await _fcm.getToken();
    if (token == null) return;
    await _db.collection(colUsers).doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
  }

  void listenForegroundMessages(void Function(RemoteMessage) onMessage) {
    FirebaseMessaging.onMessage.listen(onMessage);
  }
}
