

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:my_project/models/notification_model.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class NotificationsController extends GetxController {
  RxList<NotificationModel> notifications = <NotificationModel>[].obs;
  final box = GetStorage();

  // Garde statique pour éviter la réinitialisation multiple des listeners
  static bool _listenersInitialized = false;

  @override
  void onInit() {
    super.onInit();
    loadSavedNotifications();

    if (!_listenersInitialized) {
      _initOneSignalListeners();
      _listenersInitialized = true;
    }
  }

  // Charger les notifications sauvegardées (et dédupliquer par id)
  void loadSavedNotifications() {
    List? saved = box.read("notifications");
    if (saved != null) {
      final list = saved.map((e) => NotificationModel.fromJson(e)).toList();
      // déduplication locale par id
      final seen = <String>{};
      notifications.value = list.where((n) => seen.add(n.id)).toList();
    }
  }

  // Sauvegarder les notifications
  void saveNotifications() {
    box.write(
      "notifications",
      notifications.map((n) => n.toJson()).toList(),
    );
  }

  // Vérifier si une notification existe déjà par id
  bool _existsById(String id) {
    return notifications.any((n) => n.id == id);
  }

  // Ajouter une notification depuis OneSignal (avec déduplication)
void addNotificationFromEvent(OSNotification notification) {
  // Utiliser directement l'ID unique de OneSignal
  final notifId = notification.notificationId;

  // Vérifier si déjà présent
  if (_existsById(notifId)) {
    return;
  }

  final newNotification = NotificationModel(
    id: notifId,
    title: notification.title ?? 'Nouvelle notification',
    body: notification.body ?? 'Aucune description.',
    dateTime: DateTime.now().toString(),
  );

  notifications.insert(0, newNotification);
  saveNotifications();
}


  // Supprimer par index (appelée par la vue)
  void removeAt(int index) {
    if (index >= 0 && index < notifications.length) {
      notifications.removeAt(index);
      saveNotifications();
    }
  }

  // Initialiser les listeners OneSignal
  void _initOneSignalListeners() {
    OneSignal.Notifications.addForegroundWillDisplayListener((event) {
      addNotificationFromEvent(event.notification);
      // ne pas appeler event.notification.display() pour éviter doublons
    });

    OneSignal.Notifications.addClickListener((event) {
      addNotificationFromEvent(event.notification);
    });
  }
}