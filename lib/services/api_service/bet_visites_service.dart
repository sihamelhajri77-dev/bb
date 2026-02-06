import 'package:dio/dio.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/models/bet_sortie.dart';
import 'package:my_project/models/bet_visite.dart';
import 'package:my_project/services/api_service/api_endpoints.dart';
import 'package:my_project/services/check_connection.dart';
import 'package:my_project/services/user_info_service.dart';
import 'package:my_project/utils/constants.dart';
import 'package:my_project/utils/resources/global/app_strings.dart';

class BetVisitesService {
  static final Dio _dio = Dio();
  static final UserInfoService _userInfoService = UserInfoService();

  static final headers = {
    'Authorization': 'Bearer ${Constants.token}',
    'Content-Type': 'application/json',
  };

  static Future<List<BetVisite>> getVisitesByBetUserId() async {
    if (!await _checkConnection()) return [];
    final betUserId = await _resolveBetUserId();
    if (betUserId.isEmpty) {
      snackbarError('Bet user id is empty');
      return [];
    }
    try {
      final response = await _dio.get(
        ApiEndpoints.getBetVisitesByUserId(betUserId),
        options: Options(headers: headers),
      );
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];

      final data = response.data;
      final List<dynamic> items;
      if (data is List) {
        items = data;
      } else if (data is Map && data['content'] is List) {
        items = data['content'] as List;
      } else {
        items = const [];
      }

      return items
          .whereType<Map>()
          .map((item) =>
              BetVisite.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      snackbarError(
          'APP ERROR (getBetVisitesByUserId): ${e.response?.statusCode}');
      return [];
    }
  }

  static Future<List<BetSortie>> getSortiesByBetUserId() async {
    if (!await _checkConnection()) return [];
    final betUserId = await _resolveBetUserId();
    if (betUserId.isEmpty) {
      snackbarError('Bet user id is empty');
      return [];
    }
    try {
      final response = await _dio.get(
        ApiEndpoints.getBetSortiesByUserId(betUserId),
        options: Options(headers: headers),
      );
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];

      final data = response.data;
      final List<dynamic> items;
      if (data is List) {
        items = data;
      } else if (data is Map && data['content'] is List) {
        items = data['content'] as List;
      } else {
        items = const [];
      }

      return items
          .whereType<Map>()
          .map((item) =>
              BetSortie.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      snackbarError(
          'APP ERROR (getSortiesByBetUserId): ${e.response?.statusCode}');
      return [];
    }
  }

  static Future<String?> confirmBetVisite(String visiteId) async {
    if (!await _checkConnection()) return null;
    if (visiteId.isEmpty) {
      snackbarError('Visite id is empty');
      return null;
    }
    try {
      final response = await _dio.put(
        ApiEndpoints.confirmBetVisite(visiteId),
        options: Options(headers: headers),
      );
      if (!await _isStatusCodeSuccess(response.statusCode)) return null;
      final data = response.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return 'Visite confirmed';
    } on DioException catch (e) {
      snackbarError('APP ERROR (confirmBetVisite): ${e.response?.statusCode}');
      return null;
    }
  }

  static Future<bool> _checkConnection() async {
    if (await checkConnection()) {
      return true;
    }
    snackbarError(AppStrings.checkConnection);
    return false;
  }

  static Future<String> _resolveBetUserId() async {
    if (_userInfoService.tecId.isNotEmpty) {
      return _userInfoService.tecId;
    }
    try {
      final response = await _dio.get(
        ApiEndpoints.getTechnician,
        options: Options(headers: headers),
      );
      if (!await _isStatusCodeSuccess(response.statusCode)) return '';
      final data = response.data as Map<String, dynamic>?;
      final id = data?['id']?.toString() ?? '';
      if (id.isNotEmpty) {
        _userInfoService.tecId = id;
      }
      return id;
    } on DioException catch (e) {
      snackbarError('APP ERROR (getBetPersonId): ${e.response?.statusCode}');
      return '';
    }
  }

  static Future<bool> _isStatusCodeSuccess(int? statusCode) async {
    if (statusCode != null) {
      if (200 <= statusCode && statusCode <= 299) {
        return true;
      }
    }
    snackbarError('${AppStrings.error}: $statusCode');
    return false;
  }
}
