import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:my_project/services/user_info_service.dart';

final class ApiEndpoints {
  static String get _apiBaseUrl => dotenv.env['API_BASE_URL_TEST'] ?? '';
  static String get _authUrl => dotenv.env['AUTH_URL'] ?? '';
  static String get _fileURL => dotenv.env['FILE_URL'] ?? '';

  static UserInfoService _userInfoService = UserInfoService();

  //AUTH
  static String get loginEndpoint =>
      '${_authUrl}realms/province_settat/protocol/openid-connect/token';
  static String get getUserRole =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/Info-compte/${_userInfoService.id}';

  //GET
  static String get getUserInfoByToken =>
      '${_authUrl}realms/province_settat/account';
  static String get getTechnician =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/person/${_userInfoService.id}';
  static String get getObjectsList =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/following-up-object';
  static String get getConstatsList =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/observation';
  static String get getRecommendationsList =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/recommendation'; // no fonctionne

  // static String get getSortiesList =>
  //     '${_apiBaseUrl}cp-my-project/following-up-phases/sortie/find-sorties-by-technician-id/${_userInfoService.id}';
// UPDATED: Point to the new "-false" endpoint and use keycloakId
  static String get getSortiesList =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/sortie/find-sorties-by-technician-id-false/${_userInfoService.keycloakId}';

  // static String get getInstructions =>
  //     '${_apiBaseUrl}cp-my-project/get-lot-instriction/${_userInfoService.tecId}';
  static String get getInstructions =>
      '${_apiBaseUrl}cp-my-project/get-governor-instriction-for-technician/${_userInfoService.tecId}';
  // static String get getInstructions =>
  //     '${_apiBaseUrl}cp-my-project/get-lot-instriction/6900c91f18cdb89ad4e731f9';
  // static String get getInstructions =>
  //     '${_apiBaseUrl}cp-my-project/get-lot-instriction/';
  static String get getGovernerInstruction =>
      '${_apiBaseUrl}cp-my-project/get-governor-instruction-by-Entreprise-id/${_userInfoService.enterpriseId}?';

  static String get getValidatedSorties =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/sortie/find-sorties-by-technician-id-true/${_userInfoService.id}';
  static String get getSortiesCount =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/count-sortie-validate/';
  static String get getUserById =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/person/${_userInfoService.id}';
  static String get saveNotificationId =>
      '${_apiBaseUrl}cp-my-project/programing-phases/persons';
  static String get getAllLotsByUserId =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/get-lot/${_userInfoService.id}/${_userInfoService.spaceType.name}';
  static String getLatestPricesList(String lotId, String type) =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/get-lot-validated-bet-or-architect?lotId=$lotId&architectedOrBet=$type';
  static String get getEntreprise =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/enterprise/';
  static String get getSuiteReserved =>
      '${_apiBaseUrl}cp-my-project/get-reserved-suite-status';
  static String get getMeetingInstructionsByLotId =>
      '${_apiBaseUrl}cp-my-project/get-meeting-instruction-by-lot-id/';

  // ---------- BET VISITES ----------

  static String getBetVisitesByUserId(String betUserId) =>
      '${_apiBaseUrl}s-launching-phase/bet-visites/by-bet-user-id/$betUserId';

  static String getArchitectVisitesByUserId(String userId) =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/visite/by-visitor-id/$userId';

  static String confirmBetVisite(String visiteId) =>
      '${_apiBaseUrl}s-launching-phase/bet-visites/confirm/$visiteId';

  static String getBetSortiesByUserId(String betUserId) =>
      '${_apiBaseUrl}s-launching-phase/bet-visites/sorties/by-bet-user-id/$betUserId';

  // chrono

  static String get getLotById =>
      '${_apiBaseUrl}cp-my-project/enterprise/get-lot-by-id/';
  static String get getFollowingUpPhasesByLotId =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/by-lot-id/';
  static String getPriceScheduleByLotId(String lotId) =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/prices-schedule/$lotId';

  //POST
  static String get saveSuiteReserved =>
      '${_apiBaseUrl}cp-my-project/save-reserved-suite-status';
  static String get postVisite =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/sortie';
  static String getSortieById(String id) =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/sortie/$id';
  static String get postVisiteArchitectAndBET =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/sortie-entreprise';
  static String get postInstructionStatus =>
      '${_apiBaseUrl}cp-my-project/update-meeting-status/';
  static String get updateInstruction =>
      '${_apiBaseUrl}cp-my-project/update-meeting-description/';
  static String get postValidationPriceList =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/update-sortie/';
  static String get saveGovernorInstruction =>
      '${_apiBaseUrl}cp-my-project/save-governor-instruction';
  static String get updateVisite =>
      '${_apiBaseUrl}cp-my-project/following-up-phases/update-visite/';

  // FILE (removed trailing slash - backend expects /api/file/uploadFile without slash)
  static String get uploadFile => '${_fileURL}uploadFile';

  static String get downloadFile =>
      '${_fileURL}downloadFileSpecific/my_project/';

  // ---------- NOUVEAUX POUR DocumentsService ----------
  // Base du service launching (utilisée pour CPS + lots)
  static String get launchingServiceBaseUrl =>
      dotenv.env['LAUNCHING_SERVICE_URL'] ?? '';

  // Base du service programming
  static String get programmingServiceBaseUrl =>
      dotenv.env['PROGRAMMING_SERVICE_URL'] ?? '';

  // Base du service following-up
  static String get followingUpServiceBaseUrl =>
      dotenv.env['FOLLOWING_UP_SERVICE_URL'] ?? '';

  // Base pour buildDownloadUrl dans DocumentsService
  static String get fileBaseUrl => dotenv.env['FILE_BASE_URL'] ?? '';

  // Admin - Get all lots/marchés with pagination
  static String getAllLotsByName(
          {int page = 0, int size = 10, String name = ''}) =>
      '${_apiBaseUrl}cp-my-project/launch-phases/lot/by-name?page=$page&size=$size&name=$name';

  // Admin - Get lots by Ordre de Service status (ARRET, EN_COURS, etc.)
  static String getLotsByOsStatus(String status) =>
      '${_apiBaseUrl}cp-my-project/launch-phases/lots/by-os-status/$status';

  // Admin - Get lots by Delay status
  static String get getLotsByDelayStatus =>
      '${_apiBaseUrl}cp-my-project/launch-phases/lots/delay-status';

  // NEW: Dashboard APIs
  static String getMarchesByDashboardStatus(String status) =>
      '${_apiBaseUrl}cp-my-project/dashboard/marches-by-status?status=$status';
}
