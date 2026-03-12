// import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'session_manager.dart';

// void initNotification() async {
//   //Notification
//   // var kPrimaryColor;
//   AwesomeNotifications().initialize(
//     // set the icon to null if you want to use the default app icon
//     "resource://drawable/ic_launcher",
//     // null,
//     [
//       NotificationChannel(
//         channelGroupKey: 'basic_channel_group',
//         channelKey: 'basic_message',
//         channelName: 'Message',
//         channelDescription: 'Notification for Messages',
//         defaultColor: kPrimaryColor,
//         playSound: true,
//         ledColor: Colors.white,
//         importance: NotificationImportance.Default,
//         channelShowBadge: false,
//       )
//     ],
//     // Channel groups are only visual and are not required
//     channelGroups: [
//       NotificationChannelGroup(
//         channelGroupKey: 'basic_channel_group',
//         channelGroupName: 'Basic group',
//       )
//     ],
//     debug: true,
//   );

//   await AwesomeNotifications().isNotificationAllowed().then((isAllowed) async {
//     print("==============> $isAllowed");
//     if (!isAllowed) {
//       await AwesomeNotifications().requestPermissionToSendNotifications();
//     }
//   });
// }

// void createMessageNotification(RemoteMessage message) async {
//   AwesomeNotifications().setGlobalBadgeCounter(
//       (await AwesomeNotifications().getGlobalBadgeCounter()) + 1);
//   AwesomeNotifications().createNotification(
//     content: NotificationContent(
//       id: Random().nextInt(42949672),
//       channelKey: 'basic_message',
//       title: message.data["title"] ?? "",
//       body: message.data["message"] ?? "",
//       autoDismissible: true,
//       payload: {"type": (message.data["type"] ?? "").toString()},
//       notificationLayout: NotificationLayout.Default,
//     ),
//   );
// }

Future<void> setupFirebaseMessanging() async {
  final messanging = FirebaseMessaging.instance;
  final fcmToken = await messanging.getToken();

  await SessionManager().setNotificationToken(fcmToken ?? "");
  debugPrint(fcmToken);
  print("Device Token : $fcmToken");
  // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  // FirebaseMessaging.onMessage.listen((message) async {
  //   debugPrint("Handling a fore message ${message.data.toString()}");

  //   createMessageNotification(message);
  // }, onError: (a, st) {
  //   debugPrint("Handling a foreground error");
  // });
  // await messanging.subscribeToTopic("all");
  // initNotification();
}

// Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   createMessageNotification(message);
// }

// Future<List<String>> getAdminTokens() async {
//   return ((((await FirebaseFirestore.instance
//                       .collection('app_config')
//                       .doc("tokens")
//                       .get())
//                   .data())?["admin"] as List<dynamic>?)
//               ?.map((e) => e.toString())
//               .toList() ??
//           [])
//       .toSet()
//       .toList();
// }
