import 'dart:developer';
import 'package:get/get.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/controllers/architect_visit_from_controller.dart';
import 'package:my_project/controllers/price_list_architect_view_controller.dart';
import 'package:my_project/models/dtos/get/lot_dto.dart';
import 'package:my_project/utils/resources/price_list/price_list_strings.dart';
import '../routes/routes.dart';
import '../services/api_service/commands_service.dart';
import '../utils/resources/home/home_strings.dart';
import '../views/price_list/price_list_architect_view.dart';
import '../widgets/loading_dialog.dart';

class HomeArchitectController extends GetxController {
  RxBool isLoading = false.obs;

  RxList<LotDto> lots = <LotDto>[].obs;

  final ArchitectVisitFromController _architectVisitFormController =
      Get.put(ArchitectVisitFromController());

  // fill Lots
  Future<void> fillLots({bool showDialog = true}) async {
    if (showDialog) {
      Get.dialog(
          LoadingDialog(
            text: HomeStrings.loadingText + '...',
          ),
          barrierDismissible: false);
    }
    try {
      final fetchedLots = await CommandsService.getAllLotByUserId();
      lots.clear();
      log('Fetched ${fetchedLots.length} lots from API', name: 'DEBUG_LOTS');
      for (var l in fetchedLots) {
        log('Lot ${l.id}: decision=${l.decision}, visiteId=${l.visiteId}',
            name: 'DEBUG_LOTS');
      }
      lots.addAll(fetchedLots);
    } catch (e) {
      log('Error in fillLots: $e');
      snackbarError("Erreur lors du chargement des lots: $e");
    } finally {
      if (showDialog && (Get.isDialogOpen ?? false)) {
        Get.back();
      }
    }
  }

  // refresh lots
  Future<void> refreshLots() async {
    lots.clear();
    lots.addAll(await CommandsService.getAllLotByUserId());
    lots.refresh();
  }

  moveToOrdinaryPage(int index) async {
    _architectVisitFormController.sortie.value.clear();
    _architectVisitFormController.sortie.value.setLot(lots[index]);
    _architectVisitFormController.sortie.value.id = lots[index].visiteId ?? '';
    _architectVisitFormController.sortie.value.decision = lots[index].decision;

    Get.dialog(LoadingDialog(), barrierDismissible: false);

    _architectVisitFormController.sortie.value.objects
        .addAll(await CommandsService.getObjectsList(lots[index].id));
    _architectVisitFormController.sortie.value.constats
        .addAll(await CommandsService.getConstatsList(lots[index].id));
    _architectVisitFormController.sortie.value.recommendations
        .addAll(await CommandsService.getRecommendationsList(lots[index].id));
    Get.back();
    await Get.toNamed(Routes.architectVisitForm);
  }

  moveToPricesListPage(int index) async {
    // 1. Supprimer l'ancien controller pour forcer refresh
    if (Get.isRegistered<PriceListArchitectViewController>()) {
      Get.delete<PriceListArchitectViewController>();
    }

    // 2. Créer un nouveau controller
    final priceListController = Get.put(PriceListArchitectViewController());

    priceListController.lot = lots[index];

    // DEBUG: Vérifier visiteId
    log('Lot ID: ${lots[index].id}', name: 'DEBUG_PRICES');
    log('Visite ID: ${lots[index].visiteId}', name: 'DEBUG_PRICES');
    log('Decision: ${lots[index].decision}', name: 'DEBUG_PRICES');

    Get.dialog(LoadingDialog(), barrierDismissible: false);

    // 3. Passer visiteId pour permettre Source 1 (Visite-specific data)
    priceListController.prestations = await CommandsService.getLatestPricesList(
        lots[index].id, 'Architect',
        sortieId: lots[index].visiteId); // AJOUT DU VISITE ID

    // 4. Setter sortieId pour toutes les prestations (nécessaire pour validation)
    final visiteId = lots[index].visiteId;
    if (visiteId != null && visiteId.isNotEmpty) {
      for (var prestation in priceListController.prestations) {
        prestation.setSortieId(visiteId);
      }
      log('Set sortieId=$visiteId for ${priceListController.prestations.length} prestations',
          name: 'DEBUG_PRICES');
    }

    Get.back();
    if (priceListController.prestations.isEmpty) {
      snackbarWarrning(PriceListStrings.noPriceList);
    } else {
      Get.to(() => PriceListArchitectView());
    }
  }
}
