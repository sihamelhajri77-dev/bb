import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/models/governor_instruction.dart';
import 'package:my_project/utils/resources/instructions/instructions_strings.dart';
import 'package:my_project/views/instruction_architect_details/instruction_architect_details_view.dart';
import 'package:my_project/widgets/loading_dialog.dart';
import '../services/api_service/commands_service.dart';

class InstructionsArchitectController extends GetxController {
  RxList<GovernorInstruction> governorInstruction = <GovernorInstruction>[].obs;
  RxInt pageNumber = 0.obs;
  RxInt totalPages = 0.obs;
  RxInt totalElements = 0.obs;
  RxBool isFirst = true.obs;
  RxBool isLast = false.obs;
  RxBool isLoading = false.obs;

  RxList<Map<String, dynamic>> reservedSuit = <Map<String, dynamic>>[].obs;

  Future<void> fillInstructions(int page) async {
    Get.dialog(
        LoadingDialog(
          text: '${InstructionsStrings.loadingText}...',
        ),
        barrierDismissible: false);
    try {
      Map data = await CommandsService.getAllArchitectInstructions(page);
      governorInstruction.clear();

      if (data.containsKey('content') &&
          data['content'] != null &&
          data['content'] is List) {
        governorInstruction.addAll((data['content'] as List)
            .map<GovernorInstruction>((e) => GovernorInstruction.fromJson(e))
            .toList());
      } else {
        log('Warning: No content found in architect instructions response',
            name: 'InstructionsArchitectController');
        // Initialize with default/empty values if data is missing to avoid other crashes
        data['number'] = 0;
        data['totalPages'] = 0;
        data['totalElements'] = 0;
        data['first'] = true;
        data['last'] = true;
      }

      log('Instructions length: ${governorInstruction.length}',
          name: 'InstructionsArchitectController');
      pageNumber.value = data['number'];
      totalPages.value = data['totalPages'];
      totalElements.value = data['totalElements'];
      isFirst.value = data['first'];
      isLast.value = data['last'];
    } catch (e) {
      log('Error in fillInstructions: $e',
          name: 'InstructionsArchitectController');
      snackbarError("Erreur lors du chargement des instructions");
    } finally {
      Get.back(); // Always close loading dialog
    }
  }

  setFalseToAllReservedSuit() {
    reservedSuit.forEach((element) {
      element['isChecked'] = false;
    });
  }

  setFalseToAllReservedSuitExceptIndex(int index) {
    setFalseToAllReservedSuit();
    reservedSuit[index]['isChecked'] = true;
  }

  Future<void> fillSuitReserved() async {
    reservedSuit.clear();
    Get.dialog(
        LoadingDialog(
          text: '${InstructionsStrings.loadingText}...',
        ),
        barrierDismissible: false);
    try {
      List data = await CommandsService.getSuiteReserved();
      reservedSuit.clear();
      reservedSuit.addAll(data
          .map<Map<String, dynamic>>((e) => {
                'id': e['id'],
                'label': e['status'],
                'isChecked': false,
              })
          .toList());
    } catch (e) {
      log('Error in fillSuitReserved: $e',
          name: 'InstructionsArchitectController');
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back(); // Close loading only if it's open (it should be)
      }
    }
    reservedSuit.refresh();
  }

  Future<void> fillNextInstructions() async {
    if (!isLast.value) {
      pageNumber.value++;
      await fillInstructions(pageNumber.value);
    }
  }

  Future<void> fillPreviousInstructions() async {
    if (!isFirst.value) {
      pageNumber.value--;
      await fillInstructions(pageNumber.value);
    }
  }

  void init() async {
    await fillInstructions(0);
    await fillSuitReserved();
  }

  @override
  void onInit() {
    super.onInit();
  }

  @override
  void onReady() {
    super.onReady();
    init();
  }

  void goToDetailsPage(int index) {
    if (governorInstruction[index].isValidated) {
      snackbarWarrning(InstructionsStrings.suiteReservedIsValidatedWarning);
      return;
    }
    Get.to(() => InstructionArchitectDetailsView(index: index));
  }

  saveNewSuitReservedAndRefresh(String reservedSuit) async {
    await CommandsService.saveSuiteReserved(reservedSuit);
    await fillSuitReserved();
  }

  Map<String, dynamic>? getSelectedSuitReserved() {
    Map<String, dynamic>? selectedSuit = null;
    for (var element in reservedSuit) {
      if (element['isChecked']) {
        selectedSuit = element;
        break;
      }
    }
    return selectedSuit;
  }

  Future<void> saveAction(int index, String details) async {
    Map<String, dynamic>? selectedSuitReserved = getSelectedSuitReserved();
    log('selectedSuitReserved: $selectedSuitReserved',
        name: 'InstructionsArchitectController');
    if (selectedSuitReserved != null) {
      isLoading.value = true;
      await CommandsService.postSuiteReserved(
          governorInstruction[index].toJson(selectedSuitReserved, details));

      setFalseToAllReservedSuit();
      isLoading.value = false;
      governorInstruction[index].isValidated = true;
      Get.back();
    } else {
      snackbarWarrning(InstructionsStrings.suiteReservedSelectedError);
    }
    reservedSuit.refresh();
  }

  void showAddNewSuitDialog() {
    final TextEditingController _suitController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title:
            const Text("Nouvelle suite: Ajouter une nouvelle suite réservée"),
        content: TextField(
          controller: _suitController,
          decoration: const InputDecoration(
            hintText: "Veuillez entrer le nom de la nouvelle suite réservée",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back(); // Closes the dialog
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              final newSuit = _suitController.text.trim();
              if (newSuit.isNotEmpty) {
                _suitController.clear(); // Clear the text field
                saveNewSuitReservedAndRefresh(newSuit);
              } else {
                Get.snackbar("Error", "Suit name cannot be empty");
              }
              Get.back(); // Close dialog
            },
            child: const Text("Add"),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
}
