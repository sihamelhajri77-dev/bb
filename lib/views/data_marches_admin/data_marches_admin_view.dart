import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/data_marches_admin_controller.dart';
import 'package:my_project/utils/resources/admin/admin_strings.dart';
import 'package:my_project/utils/resources/global/app_colors.dart';
import 'package:my_project/widgets/custom_app_bar.dart';
import 'package:my_project/widgets/custom_page_title.dart';
import 'package:my_project/widgets/copyright_text.dart';

class DataMarchesAdminView extends StatelessWidget {
  DataMarchesAdminView({super.key});

  final DataMarchesAdminController _controller =
      Get.put(DataMarchesAdminController());
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: const CustomAppBar(),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: size.width * .08),
        child: Column(
          children: [
            CustomPageTitle(
              size: size,
              title: AdminStrings.dataMarchesPageTitle,
            ),
            const SizedBox(height: 24),
            _buildExpansionMenu(),
            _buildSearchBar(),
            const SizedBox(height: 15),
            Expanded(child: _buildProjectListSection()),
            const CopyrightText(),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  // Expansion Menu (Category Selector)
  Widget _buildExpansionMenu() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFD9D9D9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ExpansionTile(
        title: const Center(
          child: Text(
            "Select Marché",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        shape: const Border(),
        children: [
          _buildSelectionItem(
              "Tous les marchés", Icons.list_alt, 0, "Tous les marchés"),
          _buildSelectionItem(
              "Les Marchés en cours", Icons.play_arrow, 1, "En cours"),
          _buildSelectionItem(
              "Les Marchés Achevés", Icons.task_alt, 2, "Achevé"),
          _buildSelectionItem("Les Marchés en Risque de retard",
              Icons.warning_amber_rounded, 3, "Risque de retard"),
          _buildSelectionItem(
              "Les Marchés en retard", Icons.dangerous, 4, "En retard"),
        ],
      ),
    );
  }

  Widget _buildSelectionItem(
      String title, IconData icon, int index, String statusKey) {
    return ListTile(
      title: Text(title),
      trailing: Icon(
        icon,
        color: _getStatusColor(statusKey),
      ),
      onTap: () {
        _controller.onFilterChanged(index);
      },
    );
  }

  // Search Bar
  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: searchController,
        onChanged: (v) => _controller.search(v),
        decoration: const InputDecoration(
          hintText: "Rechercher un Marché...",
          prefixIcon: Icon(Icons.manage_search, color: Colors.green),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // Project List Section
  Widget _buildProjectListSection() {
    return Obx(() {
      if (_controller.isLoading.value && _controller.marches.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      final filteredList = _controller.filteredMarches;

      return Column(
        children: [
          // Results Header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Obx(() => Text(
                  "Résultats: ${_getFilterShortLabel(_controller.selectedFilter.value)} (${_controller.displayCount})",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _getStatusColor(
                        _getFilterShortLabel(_controller.selectedFilter.value)),
                  ),
                )),
          ),
          Expanded(
            child: filteredList.isEmpty
                ? Center(
                    child: Text(
                      "Aucun Marché trouvé",
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  )
                : Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: ListView.builder(
                          itemCount: filteredList.length,
                          itemBuilder: (context, index) {
                            return ProjectCardAnimated(
                              index: index,
                              child: _buildMarketCard(
                                  filteredList[index],
                                  _getFilterShortLabel(
                                      _controller.selectedFilter.value)),
                            );
                          },
                        ),
                      ),
                      if (_controller.isLoading.value)
                        const Center(child: CircularProgressIndicator()),
                    ],
                  ),
          ),
          // Pagination
          _buildPagination(),
        ],
      );
    });
  }

  // Market Card Builder based on Status
  Widget _buildMarketCard(Map<String, dynamic> marche, String currentFilter) {
    Color statusColor = _getStatusColor(currentFilter);
    IconData icon = _getStatusIcon(currentFilter);
    String name = marche['name'] ?? marche['titled'] ?? 'Marché';
    String numbMarch = marche['numbMarch'] ?? 'N/A';
    double progress = marche['progress'] != null
        ? (marche['progress'] is int
            ? (marche['progress'] as int).toDouble()
            : marche['progress'])
        : 0.0;

    // Determine card variant based on filter or status
    // Logic: Use current filter, or fallback to specific status check if needed
    // For simplicity, we use the styling logic described in the log based on filter/status category

    // If "Tous les marchés" or "En cours", we show progress bar
    bool showProgress =
        currentFilter == "Tous les marchés" || currentFilter == "En cours";
    // For others, we show specific badges
    Widget trailingWidget;
    if (showProgress) {
      trailingWidget = Text(
        "${progress.toStringAsFixed(1)}%",
        style: const TextStyle(
            color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12),
      );
    } else {
      trailingWidget = _buildStatusBadge(currentFilter, statusColor);
    }

    Widget subtitleWidget;
    if (showProgress) {
      subtitleWidget = LinearProgressIndicator(
        value: progress / 100,
        backgroundColor: Colors.grey.shade200,
        color: statusColor,
        minHeight: 4,
      );
    } else {
      subtitleWidget = Text(
        "Marché N°: $numbMarch",
        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
      );
    }

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withOpacity(0.5)),
      ),
      child: ListTile(
        leading: Icon(icon, color: statusColor),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: subtitleWidget,
        ),
        trailing: trailingWidget,
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }

  // Pagination Widget
  Widget _buildPagination() {
    return Obx(() => _controller.totalPages.value > 1
        ? Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _controller.currentPage.value > 0
                      ? () => _controller.previousPage()
                      : null,
                  icon: Icon(Icons.chevron_left,
                      color: _controller.currentPage.value > 0
                          ? AppColors.green
                          : Colors.grey),
                ),
                Text(
                  "Page ${_controller.currentPage.value + 1} / ${_controller.totalPages.value}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: _controller.currentPage.value <
                          _controller.totalPages.value - 1
                      ? () => _controller.nextPage()
                      : null,
                  icon: Icon(Icons.chevron_right,
                      color: _controller.currentPage.value <
                              _controller.totalPages.value - 1
                          ? AppColors.green
                          : Colors.grey),
                ),
              ],
            ),
          )
        : const SizedBox());
  }

  // Helpers
  Color _getStatusColor(String state) {
    if (state.contains("Achevé") || state.contains("Achevés")) {
      return Colors.blue;
    }
    if (state.contains("cours") || state.contains("En cours")) {
      return Colors.green;
    }
    if (state.contains("Retard") || state.contains("En retard"))
      return Colors.red;
    if (state.contains("Risque") || state.contains("Risque de retard")) {
      return Colors.orange;
    }
    if (state.contains("Tous")) {
      return const Color(0xFF006633);
    }
    return const Color(0xFF006633); // Default
  }

  IconData _getStatusIcon(String state) {
    if (state.contains("Achevé")) return Icons.task_alt;
    if (state.contains("cours")) return Icons.play_circle_filled;
    if (state.contains("Retard")) return Icons.error_outline;
    if (state.contains("Risque")) return Icons.warning_amber_rounded;
    return Icons.assignment; // Tous
  }

  String _getFilterShortLabel(int index) {
    switch (index) {
      case 0:
        return "Tous les marchés";
      case 1:
        return "En cours";
      case 2:
        return "Achevé";
      case 3:
        return "Risque de retard";
      case 4:
        return "En retard";
      default:
        return "Marchés";
    }
  }
}

// Animation Widget
class ProjectCardAnimated extends StatefulWidget {
  final int index;
  final Widget child;

  const ProjectCardAnimated({
    super.key,
    required this.index,
    required this.child,
  });

  @override
  State<ProjectCardAnimated> createState() => _ProjectCardAnimatedState();
}

class _ProjectCardAnimatedState extends State<ProjectCardAnimated>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 150 + widget.index * 15),
    );
    _offset = Tween<Offset>(
      begin: const Offset(0.4, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(position: _offset, child: widget.child);
  }
}
