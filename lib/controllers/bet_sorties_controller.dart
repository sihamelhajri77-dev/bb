import 'package:get/get.dart';
import 'package:my_project/models/bet_sortie.dart';
import 'package:my_project/services/api_service/bet_visites_service.dart';

class BetSortiesController extends GetxController {
  final RxList<BetSortie> sorties = <BetSortie>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSorties();
  }

  Future<void> fetchSorties() async {
    isLoading.value = true;
    final data = await BetVisitesService.getSortiesByBetUserId();
    sorties.assignAll(data);
    isLoading.value = false;
  }

  Future<void> refreshSorties() async {
    await fetchSorties();
  }
}
