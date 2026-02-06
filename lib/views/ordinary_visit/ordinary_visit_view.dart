import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/utils/resources/oridnary_visit/oridnary_visit_strings.dart';
import 'package:my_project/utils/resources/global/app_colors.dart';
import 'package:my_project/utils/resources/global/app_strings.dart';
import 'package:my_project/views/ordinary_visit/widgets/custom_expansion_tile.dart';
import 'package:my_project/views/ordinary_visit/widgets/delay_card.dart';
import 'package:my_project/views/ordinary_visit/widgets/chrono_card.dart';
import 'package:my_project/widgets/custom_app_bar.dart';
import '../../controllers/ordinary_visit_controller.dart';
import '../../widgets/photo_picker.dart';

class OrdinaryVisitView extends StatelessWidget {
  OrdinaryVisitView({super.key});

  final OridnaryVisitController controller = Get.put(OridnaryVisitController());

  static const double fontSizeTitleLabel = 14;
  static const double fontSizeSubTitleLabel = 13;

  final List<String> workStatusItems = [
    AppStrings.workOnState,
    AppStrings.workOffState,
  ];

  final List<String> workRateItems = [
    AppStrings.workGoodState,
    AppStrings.workMediumState,
    AppStrings.workMediocreState,
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (value, _) =>
          controller.photoController.removeAll(),
      child: Scaffold(
        appBar: const CustomAppBar(),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isTablet = constraints.maxWidth > 600;
            return Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isTablet ? 40.0 : 20.0,
                    vertical: 18.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title Section
                      Center(
                        child: Column(
                          children: [
                            Text(
                              controller.sortie.value.marketName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${AppStrings.dateLabel}: ${controller.sortie.value.programedDate}',
                              style: const TextStyle(fontSize: 14.0),
                            ),
                            Text(
                              '${AppStrings.numberLabel}: ${controller.sortie.value.marketNumber}',
                              style: const TextStyle(
                                fontSize: 14.0,
                                color: AppColors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Visit Details
                      Text(
                        '${AppStrings.visiteDateLabel}: ${controller.sortie.value.currentDate.toIso8601String().split('T').first}',
                        style: const TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      Text(
                        '${AppStrings.visiteNumberLabel}: ${controller.sortiesCount + 1}',
                        style: const TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      const Divider(),

                      // Cards Section
                      Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Obx(() => ChronoCard(
                                  hmsText: controller.chronoHMS,
                                  daysRemainingText:
                                      controller.chronoDaysRemaining,
                                )),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: Obx(() => DelayCard(
                                  realStartText: controller.realStartText,
                                  realEndText: controller.realEndText,
                                  plannedStartText: controller.plannedStartText,
                                  plannedEndText: controller.plannedEndText,
                                )),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Work State
                      const Text(
                        '${AppStrings.workStateLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      ...List.generate(
                          workStatusItems.length,
                          (i) => Obx(
                                () => RadioListTile<String>(
                                  dense: true,
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity,
                                  ),
                                  title: Text(
                                    workStatusItems[i],
                                    style: const TextStyle(
                                        fontSize: fontSizeSubTitleLabel),
                                  ),
                                  value: workStatusItems[i],
                                  groupValue:
                                      controller.sortie.value.workStateValue,
                                  onChanged: (val) {
                                    controller.sortie.value.workStateValue =
                                        val!;
                                    controller.sortie.refresh();
                                  },
                                ),
                              )),
                      const SizedBox(height: 24),

                      // Work Rate
                      const Text(
                        '${AppStrings.workRateLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      ...List.generate(
                          workRateItems.length,
                          (i) => Obx(
                                () => RadioListTile<String>(
                                  dense: true,
                                  visualDensity: const VisualDensity(
                                    horizontal: VisualDensity.minimumDensity,
                                    vertical: VisualDensity.minimumDensity,
                                  ),
                                  title: Text(
                                    workRateItems[i],
                                    style: const TextStyle(
                                        fontSize: fontSizeSubTitleLabel),
                                  ),
                                  value: workRateItems[i],
                                  groupValue:
                                      controller.sortie.value.workRateValue,
                                  onChanged: (val) {
                                    controller.sortie.value.workRateValue =
                                        val!;
                                    controller.sortie.refresh();
                                  },
                                ),
                              )),
                      const SizedBox(height: 24),

                      // Progress Rate
                      const Text(
                        '${OridnaryVisitStrings.progressRateLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      Row(
                        children: [
                          Obx(() => Expanded(
                                flex: 1,
                                child: Slider(
                                  value: controller.sortie.value.progressRate,
                                  max: 100,
                                  divisions: 100,
                                  label: controller.sortie.value.progressRate
                                      .round()
                                      .toString(),
                                  onChanged: (value) {
// --- LOGIC LOCK START ---

                                    if (value < controller.minAllowedProgress) {
// If user drags below history, force it back up

                                      value = controller.minAllowedProgress;
                                    }

// --- LOGIC LOCK END ---

                                    controller.sortie.value.progressRate =
                                        value;

                                    controller.sortie.refresh();
                                  },
                                ),
                              )),
                          Obx(() => SizedBox(
                                width: 50,
                                child: Text(
                                  '${controller.sortie.value.progressRate.toInt()}%',
                                  textAlign: TextAlign.end,
                                ),
                              )),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Photos
                      const Text(
                        '${AppStrings.takePhotos}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      PhotoPicker(photoController: controller.photoController),
                      const SizedBox(height: 24),

                      // Objet
                      const Text(
                        '${OridnaryVisitStrings.objectLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      Obx(() => CustomExpansionTile(
                            objects: controller.sortie.value.objects,
                            onChanged: () => controller.sortie.refresh(),
                          )),
                      const SizedBox(height: 24),

                      // Constats
                      const Text(
                        '${AppStrings.constatsLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      Obx(() => CustomExpansionTile(
                            objects: controller.sortie.value.constats,
                            onChanged: () => controller.sortie.refresh(),
                          )),
                      const SizedBox(height: 24),

                      // Recommendations
                      const Text(
                        '${AppStrings.recommendationsLabel}:',
                        style: TextStyle(fontSize: fontSizeTitleLabel),
                      ),
                      Obx(() => CustomExpansionTile(
                            objects: controller.sortie.value.recommendations,
                            onChanged: () => controller.sortie.refresh(),
                          )),
                      const SizedBox(height: 24),

                      // Validate Button
                      Center(
                        child: ElevatedButton(
                          onPressed: controller.confirmValidation,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40.0,
                              vertical: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.0),
                            ),
                          ),
                          child: const Text(
                            AppStrings.validate,
                            style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Footer
                      const Center(
                        child: Text(
                          AppStrings.copyright,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
