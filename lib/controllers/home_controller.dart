
import 'package:get/get.dart';
import 'package:my_project/models/sortie.dart';
import 'package:my_project/services/api_service/commands_service.dart';
import 'package:my_project/utils/resources/home/home_strings.dart';
import '../routes/routes.dart';
import '../widgets/loading_dialog.dart';
import 'ordinary_visit_controller.dart';
import 'take_attachment_controller.dart';

class HomeController extends GetxController {
  RxList<Sortie> sorties = <Sortie>[].obs;
  RxBool isLoading = false.obs;

  final TakeAttachmentController _attachmentController =
  Get.put(TakeAttachmentController());
  final OridnaryVisitController _oridnaryVisitController =
  Get.put(OridnaryVisitController());

  Future<void> fillSorties() async {
    Get.dialog(
        LoadingDialog(
          text: HomeStrings.loadingText + '...',
        ),
        barrierDismissible: false);
    sorties.addAll(await CommandsService.getAllPlanifiedSorties());
    Get.back();
  }

  Future<void> refresh() async {
    sorties.clear();
    sorties.addAll(await CommandsService.getAllPlanifiedSorties());
    sorties.refresh();
  }

  moveToOrdinaryPage(int index) async {
    _oridnaryVisitController.sortie.value = sorties[index];

// NEW: Pass the historical progress as the minimum limit
    _oridnaryVisitController.minAllowedProgress = sorties[index].progressRate;

    Get.dialog(LoadingDialog(), barrierDismissible: false);

    // Fetch lot details (delayExecuteDay, prevStartDate)
    final lotData = await CommandsService.getLotById(sorties[index].marketId);
    if (lotData.isNotEmpty) {
      _oridnaryVisitController.sortie.value.delayExecuteDay =
      lotData['delayExecuteDay'];
      _oridnaryVisitController.sortie.value.prevStartDate =
      lotData['prevStartDate'];
    }

    // Fetch dateEffect (effective start date)
    final dateEffect =
    await CommandsService.getDateEffectByLotId(sorties[index].marketId);
    if (dateEffect != null) {
      _oridnaryVisitController.sortie.value.dateEffectStart = dateEffect;
    }
    _oridnaryVisitController.sortie.refresh();

    // Start the countdown timer
    _oridnaryVisitController.startCountdown();

    // Get the count of sorties
    _oridnaryVisitController.sortiesCount =
    await CommandsService.getSortiesCount(sorties[index].marketId);

    Get.back();
    await Get.toNamed(Routes.ordinaryVisitPage);
    sorties.refresh();
  }

  moveToTakeAttachmentPage(int index) async {
    _attachmentController.sortie.value = sorties[index];
    _attachmentController.filteredItems.clear();
    _attachmentController.searchQuery.value = '';
    _attachmentController.filterItems();
    Get.dialog(LoadingDialog(), barrierDismissible: false);

    // Fetch lot details (delayExecuteDay, prevStartDate)
    final lotData = await CommandsService.getLotById(sorties[index].marketId);
    if (lotData.isNotEmpty) {
      _attachmentController.sortie.value.delayExecuteDay =
      lotData['delayExecuteDay'];
      _attachmentController.sortie.value.prevStartDate =
      lotData['prevStartDate'];
    }

    // Fetch dateEffect (effective start date)
    final dateEffect =
    await CommandsService.getDateEffectByLotId(sorties[index].marketId);
    if (dateEffect != null) {
      _attachmentController.sortie.value.dateEffectStart = dateEffect;
    }
    _attachmentController.sortie.refresh();

    // Start the countdown timer
    _attachmentController.startCountdown();

    // Get the count of sorties
    _attachmentController.sortiesCount =
    await CommandsService.getSortiesCount(sorties[index].marketId);

    Get.back();
    await Get.toNamed(Routes.takeAttachmentVisitPage);
    sorties.refresh();
  }
}
