import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/navigation_menu_controller.dart';
import 'package:my_project/views/bet_visits/bet_visits_view.dart';
import 'package:my_project/views/bet_sorties/bet_sorties_view.dart';
import 'package:my_project/views/menu/widgets/navigation_destination_item.dart';
import 'package:my_project/widgets/custom_app_bar_2.dart';
import 'package:my_project/widgets/space_title.dart';
import 'package:my_project/views/profile_bet/profile_view_bet.dart';

class MenuBetView extends StatelessWidget {
  MenuBetView({super.key});

  final NavigationMenuController _menuController =
      Get.put(NavigationMenuController());

  final List<Map<String, dynamic>> navigationDestinationItems = [
    {
      'ic': Icons.home,
      'label': 'Visites',
      'widget': BetVisitsView(),
    },
    {
      'ic': Icons.exit_to_app,
      'label': 'Les Sorties',
      'widget': BetSortiesView(),
    },
    {
      'ic': Icons.receipt,
      'label': 'Bordereau de prix',
      'widget': const _MenuBetPlaceholder(label: 'Bordereau de prix'),
    },
    {
      'ic': Icons.checklist,
      'label': 'Instructions',
      'widget': const _MenuBetPlaceholder(label: 'Instructions'),
    },
    {
      'ic': Icons.collections,
      'label': 'Portfolio',
      'widget': const _MenuBetPlaceholder(label: 'Portfolio'),
    },
    {
      'ic': Icons.account_circle_outlined,
      'label': 'Profile',
      'widget': ProfileBetView(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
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
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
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
        ));
  }
}

class _MenuBetPlaceholder extends StatelessWidget {
  const _MenuBetPlaceholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: const CustomAppBar2(title: ''),
      body: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: size.width * .05),
        child: Column(
          children: [
            SpaceTitle(),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Text(label),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
