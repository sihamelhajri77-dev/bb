import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/bet_sorties_controller.dart';
import 'package:my_project/models/bet_sortie.dart';
import 'package:my_project/widgets/custom_app_bar_2.dart';
import 'package:my_project/widgets/space_title.dart';

class BetSortiesView extends StatelessWidget {
  BetSortiesView({super.key});

  final BetSortiesController _controller = Get.put(BetSortiesController());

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
              child: Obx(() {
                final sorties = _controller.sorties;
                if (_controller.isLoading.value && sorties.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _controller.refreshSorties,
                  child: sorties.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text('Aucune sortie pour le moment.'),
                            ),
                          ],
                        )
                      : ListView.builder(
                          itemCount: sorties.length,
                          itemBuilder: (context, index) {
                            return _BetSortieCard(sortie: sorties[index]);
                          },
                        ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _BetSortieCard extends StatelessWidget {
  const _BetSortieCard({required this.sortie});

  final BetSortie sortie;

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        sortie.isValidated ? const Color(0xFF1E7F6B) : const Color(0xFF2D7DD2);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCAD6E2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Sortie',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
              _StatusChip(
                label: sortie.isValidated ? 'VALIDEE' : 'EN COURS',
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('Planifiee: ${sortie.planningDateLabel}')),
              Expanded(child: Text('Reelle: ${sortie.reelDateLabel}')),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: Text('Type: ${sortie.visitTypeLabel}')),
              Expanded(child: Text('Avancement: ${sortie.progressRate}%')),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text('Etat chantier: ${_label(sortie.siteState)}'),
              ),
              Expanded(
                child: Text('Cadence: ${_label(sortie.workRate)}'),
              ),
            ],
          ),
          if (sortie.attachedDocument.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text('Documents: ${sortie.attachedDocument.length}'),
          ],
        ],
      ),
    );
  }

  String _label(String? value) {
    if (value == null || value.isEmpty) return '-';
    return value;
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
