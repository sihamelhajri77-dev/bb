
import 'dart:async';
import 'dart:io';
import 'package:get/get.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/controllers/portfolio_history_controller.dart';
import 'package:my_project/models/sortie.dart';
import 'package:my_project/services/api_service/commands_service.dart';
import 'package:my_project/services/api_service/file_upload_service.dart';
import 'package:my_project/utils/chrono_helper.dart';
import 'package:my_project/utils/resources/global/app_strings.dart';
import 'package:my_project/utils/visit_utils.dart';
import 'package:my_project/views/portfolio/portfolio_validated_details_view.dart';
import 'package:my_project/widgets/confirmation_dialog.dart';
import 'package:my_project/widgets/loading_dialog.dart';
import 'photo_controller.dart';

class OridnaryVisitController extends GetxController {
  // ====== State ======
  final Rx<Sortie> sortie = Sortie().obs;
  final PhotoController photoController = Get.put(PhotoController());
  final FileUploadService _fileUploadService = FileUploadService();
  final List<String> files = <String>[];
  int sortiesCount = 0;

  // NEW: Add this variable to lock the slider
  double minAllowedProgress = 0.0;

  // ====== Chrono countdown state ======
  final Rxn<Duration> chronoRemaining = Rxn<Duration>();
  Timer? _chronoTimer;

  void startCountdown() {
    _chronoTimer?.cancel();

    if (!ChronoHelper.isChronoDataValid(
      delayExecuteDay: sortie.value.delayExecuteDay,
      dateEffectStart: sortie.value.dateEffectStart,
    )) {
      chronoRemaining.value = null;
      return;
    }

    _updateChronoRemaining();

    _chronoTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateChronoRemaining();
    });
  }

  void _updateChronoRemaining() {
    final remaining = ChronoHelper.calculateRemaining(
      delayExecuteDay: sortie.value.delayExecuteDay,
      dateEffectStart: sortie.value.dateEffectStart,
    );
    chronoRemaining.value = remaining;

    if (remaining == Duration.zero) {
      _chronoTimer?.cancel();
    }
  }

  String get chronoHMS => ChronoHelper.formatHMS(chronoRemaining.value);
  String get chronoDaysRemaining =>
      ChronoHelper.formatDaysRemaining(chronoRemaining.value);

  // ====== DÉLAI Card Getters ======
  String get realStartText =>
      ChronoHelper.formatDateString(sortie.value.dateEffectStart);

  String get realEndText => ChronoHelper.formatEndDate(
    startDateStr: sortie.value.dateEffectStart,
    delayExecuteDay: sortie.value.delayExecuteDay,
  );

  String get plannedStartText =>
      ChronoHelper.formatDateString(sortie.value.prevStartDate);

  String get plannedEndText => ChronoHelper.formatEndDate(
    startDateStr: sortie.value.prevStartDate,
    delayExecuteDay: sortie.value.delayExecuteDay,
  );

  // ----- Helpers للـ IDs المختارة -----
  List<String> getSelectedObjectsIds() {
    return sortie.value.objects
        .where((checkbox) => checkbox['state'] == true)
        .map<String>((checkbox) => checkbox['id'] as String)
        .toList();
  }

  List<String> getSelectedConstatsIds() {
    return sortie.value.constats
        .where((checkbox) => checkbox['state'] == true)
        .map<String>((checkbox) => checkbox['id'] as String)
        .toList();
  }

  List<String> getSelectedRecomedationsIds() {
    return sortie.value.recommendations
        .where((checkbox) => checkbox['state'] == true)
        .map<String>((checkbox) => checkbox['id'] as String)
        .toList();
  }

  void clearData() {
    for (final Map<String, dynamic> cbx in sortie.value.objects) {
      cbx['state'] = false;
    }
    for (final Map<String, dynamic> cbx in sortie.value.constats) {
      cbx['state'] = false;
    }
    for (final Map<String, dynamic> cbx in sortie.value.recommendations) {
      cbx['state'] = false;
    }
  }

  // ====== Validation de la visite ordinaire ======
  void confirmValidation() async {
    final confirmed = await Get.dialog(const ConfirmationDialog(
      title: AppStrings.validateConfirmationTitle,
      content: AppStrings.validateConfirmationMessage,
    ));

    if (!(confirmed ?? false)) return;

    // Vérification formulaire
    if (!VisitUtils.verificationForm(
      sortie.value.workStateValue,
      sortie.value.workRateValue,
    )) {
      return;
    }

    // Photos obligatoires
    if (photoController.photos.isEmpty) {
      snackbarError(AppStrings.noPhotosError);
      return;
    }

    // Upload des photos
    final uploaded = await uploadPhotos();
    if (!uploaded) return;

    // Loading global pendant l'appel API
    Get.dialog(
       LoadingDialog(),
      barrierDismissible: false,
    );

    final ok = await CommandsService.postOrdinaryVisite(
      sortie.value,
      getSelectedObjectsIds(),
      getSelectedConstatsIds(),
      getSelectedRecomedationsIds(),
      files,
    );

    if (ok) {
      // 1) تحديث sortie المحلية
      sortie.value.isValidated = true;
      sortie.refresh();

      // 2) تفريغ الصور من الكاش
      photoController.photos.clear();
      await photoController.removeAll();

      // 3) تحديث historique/portfolio
      final historyController = Get.put(PortfolioHistoryController());
      await historyController.loadValidatedSorties();

      // 4) نغلق الـ LoadingDialog إذا مازال مفتوح
      if (Get.isDialogOpen == true) {
        Get.back();
      }

      snackbarSuccess('Sortie validée avec succès');

      // 5) نفس السلوك القديم: الذهاب إلى PortfolioValidatedDetailsView
      final lotNumber = sortie.value.marketNumber ?? '';
      final lotName = sortie.value.marketName ?? '';

      Get.off(() => PortfolioValidatedDetailsView(
        lotNumber: lotNumber,
        lotName: lotName,
      ));
    } else {
      snackbarError(AppStrings.errorWhilePosting);
      if (Get.isDialogOpen == true) {
        Get.back();
      }
    }
  }

  // ====== Upload des photos ======
  Future<bool> uploadPhotos() async {
    Get.dialog(
      LoadingDialog(
        text: AppStrings.uploadingPhotos,
      ),
      barrierDismissible: false,
    );

    files.clear();
    sortie.value.photos.clear();

    for (final File file in photoController.photos) {
      final String? photoName = await _fileUploadService.uploadFile(file);
      if (photoName == null) {
        if (Get.isDialogOpen == true) {
          Get.back();
        }
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
      files.add(photoName);
      sortie.value.photos.add(photoName);
    }

    sortie.refresh();

    if (Get.isDialogOpen == true) {
      Get.back();
    }
    return true;
  }

  @override
  void onClose() {
    _chronoTimer?.cancel();
    super.onClose();
  }
}
