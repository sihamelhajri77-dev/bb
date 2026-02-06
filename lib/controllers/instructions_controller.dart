// import 'package:get/get.dart';
// import 'package:my_project/models/lot_instructions.dart';
// import 'package:my_project/utils/resources/instructions/instructions_strings.dart';
// import '../models/instruction.dart';
// import '../services/api_service/commands_service.dart';
// import '../utils/resources/global/app_strings.dart';
// import '../widgets/confirmation_dialog.dart';
// import '../widgets/loading_dialog.dart';

// class InstructionsController extends GetxController {
//   RxList<LotInstructions> lotInstructions = <LotInstructions>[].obs;

//   @override
//   void onInit() {
//     super.onInit();
//     fillInstructions();
//   }

//   Future<void> fillInstructions() async {
//     Get.dialog(
//         LoadingDialog(
//           text: InstructionsStrings.loadingText + '...',
//         ),
//         barrierDismissible: false);
//     lotInstructions.addAll(await CommandsService.getAllInstructions());
//     Get.back();
//   }

//   Future<void> refresh() async {
//     lotInstructions.clear();
//     lotInstructions.addAll(await CommandsService.getAllInstructions());
//     lotInstructions.refresh();
//   }

//   Future<void> onValidate(int status, String motif, String meetingId) async {
//     final confirmed = await Get.dialog(const ConfirmationDialog(
//       title: AppStrings.validateConfirmationTitle,
//       content: AppStrings.validateConfirmationMessage,
//     ));
//     if (confirmed ?? false) {
//       Get.dialog(LoadingDialog(), barrierDismissible: false);
//       await CommandsService.postInstructionStatus(status, motif, meetingId);
//       Get.back();
//     }
//   }

//   Future<void> onEdit(Instruction instruction, String newValue) async {
//     Get.dialog(LoadingDialog(), barrierDismissible: false);
//     if (await CommandsService.updateInstruction(
//         instruction.meetingId, newValue)) {
//       instruction.instructionDescription = newValue;
//       lotInstructions.refresh();
//     }
//     Get.back();
//   }
// }

import 'package:get/get.dart';
import 'package:my_project/models/lot_instructions.dart';
import 'package:my_project/utils/resources/instructions/instructions_strings.dart';
import '../models/instruction.dart';
import '../services/api_service/commands_service.dart';
import '../utils/resources/global/app_strings.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/loading_dialog.dart';

class InstructionsController extends GetxController {
  RxList<LotInstructions> lotInstructions = <LotInstructions>[].obs;
  bool _isInitialized = false;

  @override
  void onInit() {
    super.onInit();
    print('=== [CONTROLLER] Initialisation du controller');
  }

  Future<void> initializeInstructions() async {
    if (!_isInitialized) {
      await fillInstructions();
      _isInitialized = true;
    }
  }

  Future<void> fillInstructions() async {
    print('=== [CONTROLLER] fillInstructions appelé');

    Get.dialog(
      LoadingDialog(
        text: InstructionsStrings.loadingText + '...',
      ),
      barrierDismissible: false
    );

    try {
      List<LotInstructions> instructions = await CommandsService.getAllInstructions();

      print('=== [CONTROLLER] ${instructions.length} lots reçus');

      lotInstructions.clear();
      lotInstructions.addAll(instructions);
      lotInstructions.refresh();

      print('=== [CONTROLLER] Instructions chargées avec succès');
    } catch (e) {
      print('=== [ERROR CONTROLLER] Erreur lors du chargement: $e');
    } finally {
      Get.back();
    }
  }

  Future<void> refresh() async {
    print('=== [CONTROLLER] Refresh manuel');
    lotInstructions.clear();
    lotInstructions.refresh();
    await fillInstructions();
  }

  Future<void> onValidate(int status, String motif, String meetingId) async {
    final confirmed = await Get.dialog(const ConfirmationDialog(
      title: AppStrings.validateConfirmationTitle,
      content: AppStrings.validateConfirmationMessage,
    ));

    if (confirmed ?? false) {
      Get.dialog(LoadingDialog(), barrierDismissible: false);
      await CommandsService.postInstructionStatus(status, motif, meetingId);
      Get.back();
    }
  }

  Future<void> onEdit(Instruction instruction, String newValue) async {
    Get.dialog(LoadingDialog(), barrierDismissible: false);

    if (await CommandsService.updateInstruction(
        instruction.meetingId, newValue)) {
      instruction.instructionDescription = newValue;
      lotInstructions.refresh();
    }

    Get.back();
  }
}