import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/bet_visites_controller.dart';
import 'package:my_project/models/bet_visite.dart';
import 'package:my_project/utils/resources/global/app_colors.dart';
import 'package:my_project/widgets/custom_app_bar_2.dart';
import 'package:my_project/widgets/space_title.dart';

class BetVisitsView extends StatelessWidget {
  BetVisitsView({super.key});

  final BetVisitesController _controller = Get.put(BetVisitesController());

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
                final visites = _controller.visites;
                if (_controller.isLoading.value && visites.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }
                return RefreshIndicator(
                  onRefresh: _controller.refreshVisites,
                  child: visites.isEmpty
                      ? ListView(
                          children: const [
                            SizedBox(height: 80),
                            Center(
                              child: Text('Aucune visite pour le moment.'),
                            ),
                          ],
                        )
                      : ListView.builder(
                          itemCount: visites.length,
                          itemBuilder: (context, index) {
                            return _BetVisiteCard(
                              visite: visites[index],
                              onTap: () {
                                Get.to(
                                  () => BetVisiteDetailsView(
                                    visiteId: visites[index].id,
                                    initialVisite: visites[index],
                                  ),
                                );
                              },
                            );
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

class _BetVisiteCard extends StatelessWidget {
  const _BetVisiteCard({required this.visite, this.onTap});

  final BetVisite visite;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color statusColor =
        visite.isConfirmed ? const Color(0xFF1E7F6B) : const Color(0xFF2D7DD2);
    final Color surfaceColor = const Color(0xFFF4F7FA);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFCAD6E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      visite.title.isEmpty ? 'Visite' : visite.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  _StatusChip(
                    label: visite.status.isEmpty ? 'NEW' : visite.status,
                    color: statusColor,
                  ),
                ],
              ),
              if (visite.objective.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  visite.objective,
                  style: const TextStyle(color: Color(0xFF4F5B66)),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Text('Cree: ${visite.createdAtLabel}')),
                  Expanded(child: Text('Confirmee: ${visite.confirmedAtLabel}')),
                ],
              ),
              if (visite.delayExecuteDay > 0) ...[
                const SizedBox(height: 6),
                Text('Delai (j): ${visite.delayExecuteDay}'),
              ],
            ],
          ),
        ),
      ),
    );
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

class BetVisiteDetailsView extends StatelessWidget {
  BetVisiteDetailsView({
    super.key,
    required this.visiteId,
    required this.initialVisite,
  });

  final String visiteId;
  final BetVisite initialVisite;
  final BetVisitesController _controller = Get.find<BetVisitesController>();

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return Scaffold(
      appBar: const CustomAppBar2(title: ''),
      body: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: size.width * .05),
        child: Obx(() {
          final BetVisite visite = _controller.visites.firstWhere(
            (item) => item.id == visiteId,
            orElse: () => initialVisite,
          );
          final Color statusColor = visite.isConfirmed
              ? const Color(0xFF1E7F6B)
              : const Color(0xFF2D7DD2);
          return Column(
            children: [
              SpaceTitle(),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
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
                        Expanded(
                          child: Text(
                            visite.title.isEmpty ? 'Visite' : visite.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        _StatusChip(
                          label: visite.status.isEmpty ? 'NEW' : visite.status,
                          color: statusColor,
                        ),
                      ],
                    ),
                    if (visite.objective.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        visite.objective,
                        style: const TextStyle(color: Color(0xFF4F5B66)),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _DetailRow(
                      label: 'Cree',
                      value: visite.createdAtLabel,
                    ),
                    _DetailRow(
                      label: 'Confirmee',
                      value: visite.confirmedAtLabel,
                    ),
                    if (visite.delayExecuteDay > 0)
                      _DetailRow(
                        label: 'Delai (j)',
                        value: visite.delayExecuteDay.toString(),
                      ),
                    const SizedBox(height: 8),
                    const Divider(),
                    const SizedBox(height: 8),
                    const _DetailRow(
                      label: 'Adresse',
                      value: 'A definir',
                    ),
                    const _DetailRow(
                      label: 'Client',
                      value: 'A definir',
                    ),
                    const _DetailRow(
                      label: 'Notes',
                      value: 'A definir',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (!visite.isConfirmed) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _controller.isConfirming.value
                        ? null
                        : () => _controller.confirmVisite(visite.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _controller.isConfirming.value
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Confirmer la visite'),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Color(0xFF39424E),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(color: Color(0xFF4F5B66)),
            ),
          ),
        ],
      ),
    );
  }
}
