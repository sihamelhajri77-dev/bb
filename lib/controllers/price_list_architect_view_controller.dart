import 'package:get/get.dart';
import 'package:my_project/models/dtos/get/lot_dto.dart';
import 'package:my_project/services/api_service/commands_service.dart';
import '../models/prestation.dart';
import '../utils/resources/global/app_strings.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/loading_dialog.dart';

class PriceListArchitectViewController extends GetxController {
  late LotDto lot;

  List<Prestation> prestations = [];

  Future<void> validate(String comment) async {
    // Prevent crash if prestations is empty
    if (prestations.isEmpty) {
      Get.snackbar('Erreur', 'Aucune prestation trouvée');
      return;
    }

    final confirmed = await Get.dialog(const ConfirmationDialog(
      title: AppStrings.validateConfirmationTitle,
      content: AppStrings.validateConfirmationMessage,
    ));
    if (confirmed ?? false) {
      Get.dialog(LoadingDialog(), barrierDismissible: false);
      bool success = await _sendValidation('ACCEPTE', comment);
      Get.back(); // Close Loading
      if (success) {
        Get.back(); // Close View only on success
      }
    }
  }

  Future<void> refuse(String comment) async {
    if (prestations.isEmpty) {
      Get.snackbar('Erreur', 'Aucune prestation trouvée');
      return;
    }

    final confirmed = await Get.dialog(const ConfirmationDialog(
      title: AppStrings.validateConfirmationTitle,
      content: AppStrings.validateConfirmationMessage,
    ));
    if (confirmed ?? false) {
      Get.dialog(LoadingDialog(), barrierDismissible: false);
      bool success = await _sendValidation('REFUSEE', comment);
      Get.back(); // Close Loading
      if (success) {
        Get.back(); // Close View only on success
      }
    }
  }

  Future<bool> _sendValidation(String value, String comment) async {
    // For architect visits, we need to use update-visite endpoint, not update-sortie
    // The sortieId here is actually the visiteId
    String visiteId = prestations[0].sortieId;

    return await CommandsService.updateArchitectVisite(
      visiteId,
      value, // decision: ACCEPTE or REFUSEE
      comment, // remarks
    );
  }
}
