import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/navigation_menu_controller.dart';
import 'package:my_project/utils/resources/admin/admin_strings.dart';
import 'package:my_project/views/data_marches_admin/data_marches_admin_view.dart';
import 'package:my_project/views/home_admin/home_admin_view.dart';
import 'package:my_project/views/menu/widgets/navigation_destination_item.dart';
import 'package:my_project/views/notifications_admin/notifications_admin_view.dart';
import 'package:my_project/views/profile/profile_view.dart';

class MenuAdminView extends StatelessWidget {
  MenuAdminView({super.key});

  final _menuController = Get.put(NavigationMenuController());

  final List<Map<String, dynamic>> navigationDestinationItems = [
    {
      'ic': Icons.home,
      'label': AdminStrings.home,
      'widget': const HomeAdminView(),
    },
    {
      'ic': Icons.bar_chart,
      'label': AdminStrings.dataMarches,
      'widget': DataMarchesAdminView(),
    },
    {
      'ic': Icons.notifications_none_sharp,
      'label': AdminStrings.notifications,
      'widget': const NotificationsAdminView(),
    },
    {
      'ic': Icons.account_circle_outlined,
      'label': AdminStrings.profile,
      'widget': ProfileView(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.25),
                spreadRadius: 5,
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: NavigationBar(
            height: 70,
            onDestinationSelected: (index) =>
                _menuController.currentPageIndex = index,
            labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
            animationDuration: const Duration(milliseconds: 300),
            destinations: [
              for (Map item in navigationDestinationItems)
                NavigationDestinationItem(
                  iconData: item['ic'],
                  label: item['label'],
                )
            ],
            selectedIndex: _menuController.currentPageIndex,
          ),
        ),
        body: [
          for (Map item in navigationDestinationItems) item['widget']
        ][_menuController.currentPageIndex],
      ),
    );
  }
}
