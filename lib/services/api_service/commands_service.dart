import 'dart:developer';
import 'package:flutter/cupertino.dart';
import 'package:my_project/controllers/app_snackbar_controller.dart';
import 'package:my_project/models/dtos/get/lot_dto.dart';
import 'package:my_project/models/lot_instructions.dart';
import 'package:my_project/models/prestation.dart';
import 'package:my_project/models/sortie.dart';
import 'package:my_project/models/validated_sortie.dart';
import 'package:my_project/services/api_service/api_endpoints.dart';
import 'package:my_project/services/check_connection.dart';
import 'package:my_project/utils/checkbox_utils.dart';
import 'package:my_project/utils/constants.dart';
import 'package:my_project/utils/constants/sortie_type.dart';
import 'package:my_project/utils/instructions_status_utils.dart';
import 'package:my_project/utils/resources/global/app_strings.dart';
import 'package:my_project/utils/resources/instructions_utils.dart';
import 'package:my_project/utils/resources/login/login_strings.dart';
import 'package:dio/dio.dart';
import '../../enums/visit_type_enum.dart';

import '../user_info_service.dart';

import 'package:my_project/models/dto/meeting_dto.dart';

class CommandsService {
  static final Dio _dio = Dio()
    ..interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers.addAll(headers); // AJOUTER L'INTERCEPTEUR
        return handler.next(options);
      },
    ));

  static final _userInfo = UserInfoService();

  static Map<String, String> get headers => {
        'Authorization': 'Bearer ${Constants.token}', // GETTER DYNAMIQUE
        'Content-Type': 'application/json',
      };

  static Future<bool> _checkConnection() async {
    if (await checkConnection()) {
      return true;
    }
    snackbarError(AppStrings.checkConnection);
    return false;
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

  static Future<bool> login(String username, String password) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.loginEndpoint,
        data: {
          'username': username,
          'password': password,
        },
        // options: Options(headers: headers),
      );

      //If login was successful and parse the response
      if (response.statusCode == 200) {
        _userInfo.fromJson(response.data);
        return true;
      }
    } on DioException catch (e) {
      // Handle specific Dio errors
      if (e.response?.statusCode == 401) {
        snackbarError('${LoginStrings.passwordIcorrect}!');
      } else {
        snackbarError('Unexpected ERROR!');
      }
    }
    return false;
  }

  // getLotById
  static Future<Map<String, String?>> getLotById(String lotId) async {
    if (!await _checkConnection()) return {};
    try {
      final response = await _dio.get('${ApiEndpoints.getLotById}$lotId');
      if (!await _isStatusCodeSuccess(response.statusCode)) return {};
      final data = response.data as Map<String, dynamic>?;
      return {
        'delayExecuteDay': data?['delayExecuteDay']?.toString(),
        'prevStartDate': data?['prevStartDate']?.toString(),
      };
    } on DioException catch (_) {
      // Silently fail - don't show error for this supplementary call
      return {};
    }
  }

  // getLotDtoById
  static Future<LotDto?> getLotDtoById(String lotId) async {
    if (!await _checkConnection()) return null;
    try {
      final response = await _dio.get('${ApiEndpoints.getLotById}$lotId');
      if (!await _isStatusCodeSuccess(response.statusCode)) return null;
      return LotDto.fromJson(response.data);
    } on DioException catch (e) {
      log('Error in getLotDtoById: $e');
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getArchitectVisitesByUserId(
      String userId) async {
    if (!await _checkConnection()) return [];
    try {
      log('Fetching architect visits for userId: $userId',
          name: 'DEBUG_VISITS');
      log('URL: ${ApiEndpoints.getArchitectVisitesByUserId(userId)}',
          name: 'DEBUG_VISITS');

      final response =
          await _dio.get(ApiEndpoints.getArchitectVisitesByUserId(userId));

      log('Response status: ${response.statusCode}', name: 'DEBUG_VISITS');
      log('Response data type: ${response.data.runtimeType}',
          name: 'DEBUG_VISITS');
      log('Response data length: ${response.data is List ? response.data.length : "N/A"}',
          name: 'DEBUG_VISITS');

      if (!await _isStatusCodeSuccess(response.statusCode)) return [];

      final visits = List<Map<String, dynamic>>.from(response.data);
      log('Found ${visits.length} visits', name: 'DEBUG_VISITS');
      for (var visit in visits) {
        log('Visit: id=${visit['id']}, lotId=${visit['lotId']}, decision=${visit['decision']}',
            name: 'DEBUG_VISITS');
      }
      return visits;
    } on DioException catch (e) {
      log('DioException in getArchitectVisitesByUserId: $e',
          name: 'DEBUG_VISITS');
      log('Status: ${e.response?.statusCode}, Data: ${e.response?.data}',
          name: 'DEBUG_VISITS');
      return [];
    }
  }

  // getDateEffectByLotId
  static Future<String?> getDateEffectByLotId(String lotId) async {
    if (!await _checkConnection()) return null;
    try {
      final response =
          await _dio.get('${ApiEndpoints.getFollowingUpPhasesByLotId}$lotId');
      if (!await _isStatusCodeSuccess(response.statusCode)) return null;

      final data = response.data as Map<String, dynamic>?;
      if (data == null) return null;

      // Parse followUpDetails to find "Démarrage" status
      final followUpDetails = data['followUpDetails'] as List?;
      if (followUpDetails == null) return null;

      for (final detail in followUpDetails) {
        final statusOrderService =
            detail['statusOrderService'] as Map<String, dynamic>?;
        final status = statusOrderService?['status']?.toString().toLowerCase();
        if (status == 'démarrage') {
          return detail['dateEffect']?.toString();
        }
      }
      return null;
    } on DioException catch (_) {
      // Silently fail - don't show error for this supplementary call
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> getObjectsList(String lotId) async {
    log('ID user : ${_userInfo.id} / ID lot : $lotId');
    if (!await _checkConnection()) return [];
    try {
      final response = await _dio
          .get(ApiEndpoints.getObjectsList + '/${_userInfo.id}/$lotId');
      // .get(ApiEndpoints.getObjectsList);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      List<Map<String, dynamic>> objectsList = [];
      for (Map<String, dynamic> item in response.data) {
        objectsList
            .add({"id": item["id"], "label": item["object"], "state": false});
      }
      log(objectsList.length.toString());
      return objectsList;
    } on DioException catch (e) {
      snackbarError("APP ERROR (getObjectsList) : ${e.response?.statusCode}");
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getConstatsList(
      String lotId) async {
    if (!await _checkConnection()) return [];
    try {
      final response = await _dio
          .get(ApiEndpoints.getConstatsList + '/${_userInfo.id}/$lotId');
      // .get(ApiEndpoints.getConstatsList);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      List<Map<String, dynamic>> constatsList = [];
      for (Map<String, dynamic> item in response.data) {
        constatsList.add(
            {"id": item["id"], "label": item["observation"], "state": false});
      }
      log('message: ${constatsList.length}');
      return constatsList;
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getRecommendationsList(
      String lotId) async {
    if (!await _checkConnection()) return [];
    log(ApiEndpoints.getRecommendationsList + '/${_userInfo.id}/$lotId',
        name: 'URL');
    try {
      final response = await _dio
          .get(ApiEndpoints.getRecommendationsList + '/${_userInfo.id}/$lotId');
      // .get(ApiEndpoints.getRecommendationsList );
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      List<Map<String, dynamic>> recommendationsList = [];
      for (Map<String, dynamic> item in response.data) {
        recommendationsList.add({
          "id": item["id"],
          "label": item["recommendationName"],
          "state": false
        });
      }
      return recommendationsList;
    } on DioException catch (e) {
      snackbarError(
          "APP ERROR (getRecommendationsList): ${e.response?.statusCode}");
      return [];
    }
  }

  // static Future<List<Sortie>> getAllPlanifiedSorties() async {
  //   if (!await _checkConnection()) return [];
  //   final List<Sortie> sorties = <Sortie>[];

  //   try {
  //     log(ApiEndpoints.getSortiesList, name: 'URL');
  //     final response = await _dio.get(ApiEndpoints.getSortiesList);
  //     if (!await _isStatusCodeSuccess(response.statusCode)) return [];

  //     for (final Map<String, dynamic> s in response.data) {
  //       final sortie = Sortie(
  //         id: s['id'],
  //         marketId: s['lotDto']['id'],
  //         marketName: s['lotDto']['titled'],
  //         marketNumber: s['lotDto']['numbMarch'].toString(),
  //         // Tu peux ajouter aussi l'heure si besoin
  //         programedDate: (s['planningDate'] as String).split('T').first,
  //         progressRate: 0,
  //         workStateValue: '',
  //         workRateValue: '',
  //         cardItemsPrestations: [
  //           for (final Map<String, dynamic> prestation
  //           in s['priceSchedulePhaseS'])
  //             Prestation(
  //               id: prestation['id'],
  //               label: prestation['serviceDescription'],
  //               initialQuantity: prestation['quantity'],
  //               quantityConsumed: prestation['quantityConsumedlast'] == null
  //                   ? 0
  //                   : (prestation['quantityConsumedlast']['quantityConsumed'] ??
  //                   0),
  //               unit: prestation['unit'],
  //             ),
  //         ],
  //       );

  //       // Objets / constats / recommandations
  //       sortie.objects.addAll(await getObjectsList(s['lotDto']['id']));
  //       sortie.constats.addAll(await getConstatsList(s['lotDto']['id']));
  //       sortie.recommendations
  //           .addAll(await getRecommendationsList(s['lotDto']['id']));

  //       // Photos liées à la sortie (même champ que pour ValidatedSortie)
  //       if (s['attachedDocument'] != null) {
  //         for (final String photo in (s['attachedDocument'] as List)) {
  //           sortie.photos.add(photo);
  //         }
  //       }

  //       sorties.add(sortie);
  //     }
  //   } on DioException catch (e) {
  //     snackbarError(
  //       'APP ERROR (getAllPlanifiedSorties): ${e.response?.statusCode}',
  //     );
  //   }

  //   return sorties;
  // }

  // ... existing code ...
  static Future<List<Sortie>> getAllPlanifiedSorties() async {
    if (!await _checkConnection()) return [];
    final List<Sortie> sorties = <Sortie>[];

    try {
      log(ApiEndpoints.getSortiesList, name: 'URL');
      final response = await _dio.get(ApiEndpoints.getSortiesList);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];

      for (final Map<String, dynamic> s in response.data) {
        // UPDATED: Use fromJson for robust parsing
        // We assume Sortie.fromJson handles the basic fields (including progressRate!)
        final sortie = Sortie.fromJson(s);

        // Keep the existing logic that fetches supplementary data
        sortie.objects.addAll(await getObjectsList(s['lotDto']['id']));
        sortie.constats.addAll(await getConstatsList(s['lotDto']['id']));
        sortie.recommendations
            .addAll(await getRecommendationsList(s['lotDto']['id']));

        // Keep the photo logic if it's not already in your fromJson (or keeps it safe)
        if (s['attachedDocument'] != null) {
          for (final String photo in (s['attachedDocument'] as List)) {
            sortie.photos.add(photo);
          }
        }

        sorties.add(sortie);
      }
    } on DioException catch (e) {
      snackbarError(
        'APP ERROR (getAllPlanifiedSorties): ${e.response?.statusCode}',
      );
    }

    return sorties;
  }
  // ... existing code ...

  static Future<List<MeetingDto>> getMeetingInstructionsByLotId(
      String lotId) async {
    if (!await _checkConnection()) return [];
    try {
      final response =
          await _dio.get('${ApiEndpoints.getMeetingInstructionsByLotId}$lotId');

      if (response.statusCode == 200 && response.data != null) {
        List<dynamic> data = response.data;
        return data.map((json) => MeetingDto.fromJson(json)).toList();
      }
    } on DioException catch (e) {
      log("Error fetching instructions: ${e.message}");
      rethrow;
    }
    return [];
  }

  static Future<List<LotInstructions>> getAllInstructions() async {
    if (!await _checkConnection()) return [];
    try {
      final response = await _dio.get(ApiEndpoints.getInstructions);
      // final response = await _dio.get(ApiEndpoints.getInstructions+"${lotId}");
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      return parseLotInstructions(response.data);
    } on DioException catch (e) {
      snackbarError(
          "APP ERROR (getAllInstructions) : ${e.response?.statusCode}");
      rethrow;
    }
  }

  static Future<Map> getAllArchitectInstructions(int pageNumber) async {
    if (!await _checkConnection()) return {};
    try {
      log(ApiEndpoints.getGovernerInstruction + 'page=$pageNumber&size=6');
      final response = await _dio
          .get(ApiEndpoints.getGovernerInstruction + 'page=$pageNumber&size=6');
      if (!await _isStatusCodeSuccess(response.statusCode)) return {};
      return response.data;
    } on DioException catch (e) {
      snackbarError(
          "APP ERROR (getAllInstructions) : ${e.response?.statusCode}");
    }
    return {};
  }

  static Future<List> getSuiteReserved() async {
    if (!await _checkConnection()) return [];
    try {
      log(ApiEndpoints.getSuiteReserved);
      final response = await _dio.get(ApiEndpoints.getSuiteReserved);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      return response.data;
    } on DioException catch (e) {
      snackbarError(
          "APP ERROR (getAllInstructions) : ${e.response?.statusCode}");
    }
    return [];
  }

  static Future<List<LotDto>> getAllLotByUserId() async {
    if (!await _checkConnection()) return [];
    try {
      log('Fetching lots: ${ApiEndpoints.getAllLotsByUserId}');
      final response = await _dio.get(ApiEndpoints.getAllLotsByUserId);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];

      final data = response.data;
      final List<dynamic> items;

      if (data is List) {
        items = data;
      } else if (data is Map && data['content'] is List) {
        items = data['content'] as List;
      } else {
        log('No valid content in response: ${data.runtimeType}', name: 'DEBUG');
        return [];
      }

      List<LotDto> lotsList = [];
      for (var lotData in items) {
        try {
          if (lotData is Map<String, dynamic>) {
            lotsList.add(LotDto.fromJson(lotData));
          }
        } catch (e) {
          log('Error parsing lot: $e', name: 'DEBUG');
        }
      }
      log('Loaded ${lotsList.length} lots', name: 'DEBUG');
      return lotsList;
    } on DioException catch (e) {
      log('DioError in getAllLotByUserId: ${e.response?.statusCode}');
      snackbarError("Erreur API (Lots): ${e.response?.statusCode}");
    } catch (e) {
      log('Unexpected error in getAllLotByUserId: $e');
      snackbarError("Erreur inattendue: $e");
    }
    return [];
  }

  static Future<List<ValidatedSortie>> getAllValidatedSorties() async {
    if (!await _checkConnection()) return [];
    try {
      final response = await _dio.get(ApiEndpoints.getValidatedSorties);
      if (!await _isStatusCodeSuccess(response.statusCode)) return [];
      List<ValidatedSortie> validatedSorties = [];
      for (Map sortie in response.data) {
        validatedSorties.add(ValidatedSortie(
            lotId: sortie['lotDto']['id'] ?? 'null',
            lotName: sortie['lotDto']['titled'] ?? 'null',
            lotNumber: sortie['lotDto']['numbMarch'] ?? 'null',
            // todo: you can add also the time
            planningDate: sortie['planningDate'] == null
                ? 'null'
                : sortie['planningDate'].split('T').first,
            reelDate: sortie['reelDate'] ?? 'null',
            progressRate: sortie['progressRate'] ?? 0,
            visitType: sortie['visitType'][0] == 'ORDINAIRE'
                ? VisitTypeEnum.ordinary
                : VisitTypeEnum.take_attachment,
            siteState:
                CheckboxUtils.getWorkStateValueByAPIValue(sortie['siteState']),
            workRate:
                CheckboxUtils.getWorkRateValueByAPIValue(sortie['workRate']),
            cardItemsPrestations: [
              // Remplir bordereaux des prix
              for (Map prestation in sortie['priceSchedulePhaseS'])
                Prestation(
                  id: prestation['id'],
                  label: prestation['serviceDescription'],
                  initialQuantity: prestation['quantity'],
                  quantityConsumed: prestation['quantityConsumedlast'] == null
                      ? 0
                      : prestation['quantityConsumedlast']
                              ['quantityConsumed'] ??
                          0,
                  unit: prestation['unit'],
                )
            ],
            photos: [
              if (sortie['attachedDocument'] != null)
                for (String photo in sortie['attachedDocument']) photo
            ]));
      }
      return validatedSorties;
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
    }
    return [];
  }
  // static Future<List<ValidatedSortie>> getAllValidatedSorties() async {
  //   if (!await _checkConnection()) return [];
  //   try {
  //     final response = await _dio.get(ApiEndpoints.getValidatedSorties);
  //     if (!await _isStatusCodeSuccess(response.statusCode)) return [];
  //
  //     List<ValidatedSortie> validatedSorties = [];
  //
  //     for (Map sortie in response.data) {
  //       // 1) نجمع الأسامي المختارة من JSON
  //       final objects = <String>[];
  //       if (sortie['followingUpObjects'] != null) {
  //         for (final o in sortie['followingUpObjects']) {
  //           if (o['object'] != null) objects.add(o['object']);
  //         }
  //       }
  //
  //       final constats = <String>[];
  //       if (sortie['observations'] != null) {
  //         for (final c in sortie['observations']) {
  //           if (c['observation'] != null) constats.add(c['observation']);
  //         }
  //       }
  //
  //       final recos = <String>[];
  //       if (sortie['recommendations'] != null) {
  //         for (final r in sortie['recommendations']) {
  //           if (r['recommendationName'] != null) {
  //             recos.add(r['recommendationName']);
  //           }
  //         }
  //       }
  //
  //       final photos = <String>[];
  //       if (sortie['attachedDocument'] != null) {
  //         for (final p in sortie['attachedDocument']) {
  //           photos.add(p.toString());
  //         }
  //       }
  //
  //       // 2) نبني ValidatedSortie كاملة
  //       validatedSorties.add(
  //         ValidatedSortie(
  //           lotId: (sortie['lotDto']['id'] ?? '').toString(),
  //           lotName: (sortie['lotDto']['titled'] ?? '').toString(),
  //           lotNumber: (sortie['lotDto']['numbMarch'] ?? '').toString(),
  //           planningDate: sortie['planningDate'] == null
  //               ? ''
  //               : sortie['planningDate'].toString().split('T').first,
  //           reelDate: (sortie['reelDate'] ?? '').toString(),
  //           progressRate: sortie['progressRate'] ?? 0,
  //           visitType: sortie['visitType'][0] == 'ORDINAIRE'
  //               ? VisitTypeEnum.ordinary
  //               : VisitTypeEnum.take_attachment,
  //           siteState:
  //           CheckboxUtils.getWorkStateValueByAPIValue(sortie['siteState']),
  //           workRate:
  //           CheckboxUtils.getWorkRateValueByAPIValue(sortie['workRate']),
  //           cardItemsPrestations: [
  //             for (Map prestation in sortie['priceSchedulePhaseS'])
  //               Prestation(
  //                 id: prestation['id'],
  //                 label: prestation['serviceDescription'],
  //                 initialQuantity: prestation['quantity'],
  //                 quantityConsumed: prestation['quantityConsumedlast'] == null
  //                     ? 0
  //                     : (prestation['quantityConsumedlast']['quantityConsumed'] ??
  //                     0),
  //                 unit: prestation['unit'],
  //               ),
  //           ],
  //           photos: photos,
  //           selectedObjectsLabels: objects,
  //           selectedConstatsLabels: constats,
  //           selectedRecommendationsLabels: recos,
  //         ),
  //       );
  //     }
  //
  //     return validatedSorties;
  //   } on DioException catch (e) {
  //     snackbarError("APP ERROR : ${e.response?.statusCode}");
  //     return [];
  //   }
  // }

  static Future<int> getSortiesCount(String lotId) async {
    if (!await _checkConnection()) return 0;
    try {
      log(ApiEndpoints.getSortiesCount + lotId, name: 'URL Sorties Count');
      final response = await _dio.get(ApiEndpoints.getSortiesCount + lotId);
      if (!await _isStatusCodeSuccess(response.statusCode)) return 0;
      return response.data;
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
    }
    return 0;
    // await Future.delayed(const Duration(seconds: 2));
    // return 6;
  }

  static Future<Map> _getUserById() async {
    if (!await _checkConnection()) return {};
    try {
      final response = await _dio.get(ApiEndpoints.getUserById);
      if (!await _isStatusCodeSuccess(response.statusCode)) return {};
      log(ApiEndpoints.getUserById);
      if (response.data == null || response.data.isEmpty) {
        snackbarError("APP ERROR : failed to get user by id");
        return {};
      }
      return response.data;
    } on DioException {
      snackbarError("APP ERROR : failed to get user by id");
    }
    return {};
  }

  static Future<List<Prestation>> getLatestPricesList(String lotId, String type,
      {String? sortieId}) async {
    if (!await _checkConnection()) return [];
    List<Prestation> prestations = [];

    // Normalize type for backend (Architect -> ARCHITECTE, BET -> BET)
    final normalizedType =
        type.toUpperCase() == 'ARCHITECT' ? 'ARCHITECTE' : type.toUpperCase();

    log('Fetching prices for lot: $lotId, type: $normalizedType, sortieId: $sortieId',
        name: 'DEBUG_PRICES');

    // Helper method to safely extract a list of items from various response formats
    List<dynamic> extractList(dynamic data) {
      if (data == null) return [];
      if (data is List) return data;
      if (data is Map) {
        return data['priceSchedule'] ??
            data['priceScheduleList'] ??
            data['items'] ??
            [];
      }
      log('Unexpected data format: ${data.runtimeType}', name: 'DEBUG_PRICES');
      return [];
    }

    // 0. Source 0: Fetch Sortie/Visite specifically (The most accurate for CURRENT visit)
    if (sortieId != null &&
        sortieId.isNotEmpty &&
        sortieId != 'null' &&
        sortieId != 'undefined') {
      try {
        final sortieUrl = ApiEndpoints.getSortieById(sortieId);
        log('Source 0 URL: $sortieUrl', name: 'DEBUG_PRICES');
        final response = await _dio.get(sortieUrl);

        if (response.statusCode == 200 && response.data != null) {
          final list = extractList(response.data);
          log('Source 0: Found ${list.length} items', name: 'DEBUG_PRICES');
          for (var item in list) {
            if (item is Map<String, dynamic>) {
              prestations.add(Prestation.fromJson(item));
            }
          }
          if (prestations.isNotEmpty) return prestations;
        }
      } catch (e) {
        log('Error Source 0 (Sortie): $e', name: 'DEBUG_PRICES');
      }
    }

    // 0.5 Source 0.5: Dedicated Architect/BET validated list
    try {
      final architectUrl =
          ApiEndpoints.getLatestPricesList(lotId, normalizedType);
      log('Source 0.5 URL: $architectUrl', name: 'DEBUG_PRICES');
      final response = await _dio.get(architectUrl);

      if (response.statusCode == 200 && response.data != null) {
        final list = extractList(response.data);
        log('Source 0.5: Found ${list.length} items', name: 'DEBUG_PRICES');
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            prestations.add(Prestation.fromJson(item));
          }
        }
        if (prestations.isNotEmpty) return prestations;
      }
    } catch (e) {
      log('Error Source 0.5 (Architect/BET): $e', name: 'DEBUG_PRICES');
    }

    // 1. Source 1: Try Lot ID via by-lot-id (Following Up Object)
    try {
      final source1Url = '${ApiEndpoints.getFollowingUpPhasesByLotId}$lotId';
      log('Source 1 URL: $source1Url', name: 'DEBUG_PRICES');
      final response = await _dio.get(source1Url);
      if (response.statusCode == 200 && response.data != null) {
        final list = extractList(response.data);
        log('Source 1: Found ${list.length} items', name: 'DEBUG_PRICES');
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            prestations.add(Prestation.fromJson(item));
          }
        }
        if (prestations.isNotEmpty) return prestations;
      }
    } catch (e) {
      log('Error Source 1 (By Lot ID): $e', name: 'DEBUG_PRICES');
    }

    // 2. Fallback: Source 2: Initial Study Budget (Bordereau d'Étude) - From Launching Lot
    try {
      final source2Url = '${ApiEndpoints.getLotById}$lotId';
      log('Source 2 URL: $source2Url', name: 'DEBUG_PRICES');
      final response = await _dio.get(source2Url);
      if (response.statusCode == 200 && response.data != null) {
        final list = extractList(response.data);
        log('Source 2: Found ${list.length} items', name: 'DEBUG_PRICES');
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            prestations.add(Prestation.fromPriceSchedule(item));
          }
        }
        if (prestations.isNotEmpty) return prestations;
      }
    } catch (e) {
      log('Error Source 2 (Initial Study Lot): $e', name: 'DEBUG_PRICES');
    }

    // 3. Fallback: Source 3: Full Initial Border (Aggregate from Study Phase)
    try {
      final source3Url = ApiEndpoints.getPriceScheduleByLotId(lotId);
      log('Source 3 URL: $source3Url', name: 'DEBUG_PRICES');
      final response = await _dio.get(source3Url);
      if (response.statusCode == 200 && response.data != null) {
        final list = extractList(response.data);
        log('Source 3: Found ${list.length} items', name: 'DEBUG_PRICES');
        for (var item in list) {
          if (item is Map<String, dynamic>) {
            // PriceSchedulePhaseS has the same structure as Prestation expects
            prestations.add(Prestation.fromJson(item));
          }
        }
      }
    } catch (e) {
      log('Error Source 3 (Full Initial Border): $e', name: 'DEBUG_PRICES');
    }

    log('Returning ${prestations.length} prestations after checking all sources.',
        name: 'DEBUG_PRICES');
    return prestations;
  }

  // Posts
  static Future<void> saveSuiteReserved(String suiteReserved) async {
    if (!await _checkConnection()) return;
    try {
      log(ApiEndpoints.saveSuiteReserved, name: 'saveSuiteReserved URL');
      final response = await _dio.post(
        ApiEndpoints.saveSuiteReserved,
        data: {
          "status": suiteReserved,
        },
      );
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
    }
  }

  // upload file
  static Future<String?> uploadPlanFile(String filePath) async {
    debugPrint('uploadPlanFile => filePath: $filePath');
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        '${ApiEndpoints.uploadFile}?appname=my_project',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );

      debugPrint('UPLOAD status: ${response.statusCode}');
      debugPrint('UPLOAD data: ${response.data}');

      if (response.statusCode != 200) return null;

      return response.data['fileName'] as String?;
    } on DioException catch (e) {
      debugPrint('UPLOAD DioException status: ${e.response?.statusCode}');
      debugPrint('UPLOAD DioException data: ${e.response?.data}');
      return null;
    }
  }

  static Future<bool> postValidationPriceList(
      String sortieId, String value) async {
    if (!await _checkConnection()) return false;
    try {
      final url = ApiEndpoints.postValidationPriceList + sortieId + '?$value';
      log('Validation URL: $url', name: 'DEBUG_VALIDATION');
      log('Validation params: $value', name: 'DEBUG_VALIDATION');

      final response = await _dio.put(url, data: {});

      log('Validation response status: ${response.statusCode}',
          name: 'DEBUG_VALIDATION');
      log('Validation response data: ${response.data}',
          name: 'DEBUG_VALIDATION');

      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError("Error while posting: ${response.statusCode}");
        return false;
      }
      return true;
    } on DioException catch (e) {
      log('DioException in postValidationPriceList:', name: 'DEBUG_VALIDATION');
      log('Status code: ${e.response?.statusCode}', name: 'DEBUG_VALIDATION');
      log('Response data: ${e.response?.data}', name: 'DEBUG_VALIDATION');
      log('Error message: ${e.message}', name: 'DEBUG_VALIDATION');
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      rethrow;
    } catch (e) {
      log('Generic error in postValidationPriceList: $e',
          name: 'DEBUG_VALIDATION');
      rethrow;
    }
  }

  static Future<bool> saveNotification(String pushSubscriptionId) async {
    if (!await _checkConnection()) return false;
    try {
      Map user = await _getUserById();
      log('message: $user');
      if (user.isEmpty) return false;

      user['notificationId'] = pushSubscriptionId;
      final response =
          await _dio.post(ApiEndpoints.saveNotificationId, data: user);
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
      }
    } on DioException {
      //TODO:Move to AppStrings
      snackbarError("APP ERROR : failed to save notification id");
      return false;
    }
    return true;
  }

  static Future<bool> postInstructionStatus(
      int status, String motif, String meetingId) async {
    if (!await _checkConnection()) return false;
    var data = {
      "dateStatus": DateTime.now().toString().split(' ').first,
      "etat": InstructionsStatusUtils.getAPIValueByInstructionStatus(status),
      "technicianId": _userInfo.tecId,
      "motif": motif
    };
    try {
      final response = await _dio
          .put(ApiEndpoints.postInstructionStatus + meetingId, data: data);
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    }
    return true;
  }

  static Future<bool> updateInstruction(
      String meetingId, String instructionDescription) async {
    if (!await _checkConnection()) return false;
    try {
      final response = await _dio.put(
          ApiEndpoints.updateInstruction + meetingId,
          data: instructionDescription);
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    }
    return true;
  }

  static Future<bool> saveGovernorInstruction(
      Map<String, dynamic> instruction) async {
    if (!await _checkConnection()) return false;
    try {
      final response = await _dio.post(ApiEndpoints.saveGovernorInstruction,
          data: instruction);
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    }
    return true;
  }

  static Future<bool> postOrdinaryVisite(
      Sortie sortie,
      List<String> selectedObjectsIds,
      List<String> selectedConstatsIds,
      List<String> selectedRecomedationsIds,
      List<String> files) async {
    if (!await _checkConnection()) return false;
    var body = {
      "id": sortie.id,
      "lotId": sortie.marketId,
      "userId": _userInfo.id,
      "technicianId": _userInfo.tecId,
      "planningDate": sortie.programedDate,
      "reelDate": DateTime.now().toString().split(' ').first,
      "visitType": [SortieType.ordinary],
      "followingUpObjects": [
        for (String id in selectedObjectsIds) {"id": id}
      ],
      "progressRate": sortie.progressRate.toInt(),
      "siteState":
          CheckboxUtils.getWorkStateAPIValueByValue(sortie.workStateValue),
      "workRate":
          CheckboxUtils.getWorkRateAPIValueByValue(sortie.workRateValue),
      "recommendations": [
        for (String id in selectedRecomedationsIds) {"id": id}
      ],
      "observations": [
        for (String id in selectedConstatsIds) {"id": id}
      ],
      "validate": true,
      "attachedDocument": files,
    };

    // DEBUG: Log the full request
    log('postOrdinaryVisite URL: ${ApiEndpoints.postVisite}');
    log('postOrdinaryVisite body: $body');

    try {
      final response = await _dio.post(ApiEndpoints.postVisite, data: body);
      log('postOrdinaryVisite SUCCESS: ${response.statusCode}');
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
    } on DioException catch (e) {
      log('postOrdinaryVisite FAILED: ${e.response?.statusCode}');
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    }
    return true;
  }

  static Future<bool> postOrdinaryVisiteArchitect(
      Sortie sortie,
      List<String> selectedObjectsIds,
      List<String> selectedConstatsIds,
      List<String> selectedRecomedationsIds,
      List<String> files) async {
    if (!await _checkConnection()) return false;

    // NEW LOGIC: Update existing visit
    if (sortie.id.isNotEmpty && sortie.id != 'null') {
      try {
        // Force decision=ACCEPTE
        String url =
            '${ApiEndpoints.updateVisite}${sortie.id}?decision=ACCEPTE';

        log('postOrdinaryVisiteArchitect UPDATE URL: $url',
            name: 'DEBUG_ARCHITECT_VISIT');
        log('postOrdinaryVisiteArchitect sortie.id: ${sortie.id}',
            name: 'DEBUG_ARCHITECT_VISIT');

        final response = await _dio.put(url);

        log('postOrdinaryVisiteArchitect response status: ${response.statusCode}',
            name: 'DEBUG_ARCHITECT_VISIT');
        log('postOrdinaryVisiteArchitect response data: ${response.data}',
            name: 'DEBUG_ARCHITECT_VISIT');

        if (![200, 201, 204].contains(response.statusCode)) {
          snackbarError(AppStrings.errorWhilePosting);
          return false;
        }
        return true;
      } on DioException catch (e) {
        log('DioException in postOrdinaryVisiteArchitect:',
            name: 'DEBUG_ARCHITECT_VISIT');
        log('Status code: ${e.response?.statusCode}',
            name: 'DEBUG_ARCHITECT_VISIT');
        log('Response data: ${e.response?.data}',
            name: 'DEBUG_ARCHITECT_VISIT');
        log('Error message: ${e.message}', name: 'DEBUG_ARCHITECT_VISIT');
        snackbarError(
            "APP ERROR UPDATE (Architect): ${e.response?.statusCode}");
        return false;
      }
    }

    // Fallback: create new visit (should not happen for architects)
    snackbarError("No visit ID found for architect validation");
    return false;
  }

  static Future<bool> updateArchitectVisite(
      String visiteId, String decision, String remarks) async {
    if (!await _checkConnection()) return false;
    try {
      // Build URL with query parameters
      String url = '${ApiEndpoints.updateVisite}$visiteId?decision=$decision';
      if (remarks.isNotEmpty) {
        url += '&remarks=${Uri.encodeComponent(remarks)}';
      }

      log('updateArchitectVisite URL: $url', name: 'DEBUG_ARCHITECT_VISIT');

      final response = await _dio.put(url);

      log('updateArchitectVisite response status: ${response.statusCode}',
          name: 'DEBUG_ARCHITECT_VISIT');
      log('updateArchitectVisite response data: ${response.data}',
          name: 'DEBUG_ARCHITECT_VISIT');

      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError("Error while updating visit: ${response.statusCode}");
        return false;
      }
      return true;
    } on DioException catch (e) {
      log('DioException in updateArchitectVisite:',
          name: 'DEBUG_ARCHITECT_VISIT');
      log('Status code: ${e.response?.statusCode}',
          name: 'DEBUG_ARCHITECT_VISIT');
      log('Response data: ${e.response?.data}', name: 'DEBUG_ARCHITECT_VISIT');
      log('Error message: ${e.message}', name: 'DEBUG_ARCHITECT_VISIT');
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    } catch (e) {
      log('Generic error in updateArchitectVisite: $e',
          name: 'DEBUG_ARCHITECT_VISIT');
      return false;
    }
  }

  static Future<bool> postTakeAttachmentVisite(
      Sortie sortie, List<String> files) async {
    if (!await _checkConnection()) return false;
    var body = {
      "id": sortie.id,
      "lotId": sortie.marketId,
      "technicianId": _userInfo.tecId,
      "userId": _userInfo.id,
      "planningDate": sortie.programedDate,
      "reelDate": DateTime.now().toString().split(' ').first,
      "visitType": [SortieType.takeAttachment],
      "siteState":
          CheckboxUtils.getWorkStateAPIValueByValue(sortie.workStateValue),
      "workRate":
          CheckboxUtils.getWorkRateAPIValueByValue(sortie.workRateValue),
      "priceSchedule": [
        for (Prestation prestation in sortie.cardItemsPrestations)
          {
            "priceScheduleId": prestation.id,
            "quantityConsumed": prestation.quantityConsumed
          }
      ],
      "validatedByArchitect": "EN_COURS",
      "validatedByBet": "EN_COURS",
      "validate": true,
      "attachedDocument": files,
    };

    try {
      final response = await _dio.post(ApiEndpoints.postVisite, data: body);
      log(response.statusCode.toString());
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
        return false;
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
      return false;
    }
    return true;
  }

  static Future<void> postSuiteReserved(Map<String, dynamic> data) async {
    if (!await _checkConnection()) return;
    try {
      log(ApiEndpoints.saveGovernorInstruction);
      final response = await _dio.post(
        ApiEndpoints.saveGovernorInstruction,
        data: data,
      );
      if (![200, 201, 204].contains(response.statusCode)) {
        snackbarError(AppStrings.errorWhilePosting);
      }
    } on DioException catch (e) {
      snackbarError("APP ERROR : ${e.response?.statusCode}");
    }
  }
}
