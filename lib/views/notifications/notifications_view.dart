

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/notifications_controller.dart';
import 'package:my_project/models/notification_model.dart';
import 'package:my_project/utils/resources/notifications/notifications_strings.dart';
import 'package:my_project/views/notifications/widgets/notification_card.dart';
import 'package:my_project/widgets/copyright_text.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_page_title.dart';

class NotificationsView extends StatelessWidget {
  NotificationsView({super.key});

  final NotificationsController _notificationsController =
      Get.find<NotificationsController>();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: const CustomAppBar(),
      body: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: size.width * .08),
        child: Column(
          children: [
            CustomPageTitle(
              size: size,
              title: NotificationsStrings.pageTitle,
            ),
            const SizedBox(height: 32),

            Expanded(
              child: Obx(() {
                final items = _notificationsController.notifications;

                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      NotificationsStrings.emptyNotificationLabel,
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final NotificationModel n = items[index];

                    return Dismissible(
                      key: ValueKey(n.id), // clé STABLE basée sur l'id
                      direction: DismissDirection.horizontal,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        _notificationsController.removeAt(index);

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Notification supprimée"),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: NotificationCard(
                        title: n.title,
                        dateTime: n.dateTime,
                        body: n.body,
                      ),
                    );
                  },
                );
              }),
            ),

            Container(
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: const CopyrightText(),
            ),
          ],
        ),
      ),
    );
  }
}
