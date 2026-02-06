import 'package:get/get.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/models/bet_visite.dart';
import 'package:my_project/services/api_service/bet_visites_service.dart';

class BetVisitesController extends GetxController {
  final RxList<BetVisite> visites = <BetVisite>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isConfirming = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchVisites();
  }

  Future<void> fetchVisites() async {
    isLoading.value = true;
    final data = await BetVisitesService.getVisitesByBetUserId();
    visites.assignAll(data);
    isLoading.value = false;
  }

  Future<void> refreshVisites() async {
    await fetchVisites();
  }

  Future<void> confirmVisite(String visiteId) async {
    if (isConfirming.value) return;
    isConfirming.value = true;
    try {
      final message = await BetVisitesService.confirmBetVisite(visiteId);
      if (message != null) {
        await fetchVisites();
        snackbarSuccess(message);
      }
    } finally {
      isConfirming.value = false;
    }
  }
}
