import 'dart:convert';
import 'dart:developer';
import 'package:my_project/utils/constants.dart';
import 'package:http/http.dart' as http;
import 'package:my_project/enums/auth_enum.dart';
import 'package:my_project/enums/space_type.dart';
import 'package:my_project/services/api_service/api_endpoints.dart';
import 'package:my_project/services/check_connection.dart';
import 'package:my_project/services/user_info_service.dart';

class AuthService {
  UserInfoService _userInfoService = UserInfoService();

  // --- LOGIN ---
  Future<AuthEnum> login(String username, String password) async {
    if (!await checkConnection()) return AuthEnum.connectionError;
    try {
      final url = Uri.parse(ApiEndpoints.loginEndpoint);

      final body = {
        'grant_type': 'password',
        'client_id': 'my-project-client',
        'username': username,
        'password': password,
      };

      final headers = {'Content-Type': 'application/x-www-form-urlencoded'};

      final response = await http.post(
        url,
        headers: headers,
        body: body,
      );

      if (response.statusCode == 401) {
        return AuthEnum.loginIncorrect;
      }

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final token = responseData['access_token'];
        _userInfoService.token = token; // Ensure token is saved in service
        Constants.token = token; // AJOUTER CETTE LIGNE
        await _getUserInfoByToken(token);
        return AuthEnum.loginCorrect;
      }

      return AuthEnum.unknownError;
    } catch (e) {
      log('Error: $e');
      return AuthEnum.unknownError;
    }
  }

  // --- REFRESH USER INFO (Restored to fix your error) ---
  Future<bool> refreshUserInfo() async {
    if (_userInfoService.token == null) {
      log('Token is null, cannot refresh user info');
      return false;
    }
    log('Refreshing user info...');
    return await _getUserInfoByToken(_userInfoService.token!);
  }

  // --- UPDATE PROFILE (Restored Keycloak Logic) ---
  Future<bool> updateUserProfile(
      String responsableName, String responsablePhoneNumber) async {
    if (_userInfoService.token == null) {
      log('Token is null, cannot update');
      return false;
    }

    // 1. Find base Auth URL
    final String authBaseUrl = ApiEndpoints.loginEndpoint
        .substring(0, ApiEndpoints.loginEndpoint.indexOf('/realms/'));

    // 2. Build Admin API URL
    final String adminApiEndpoint =
        '${authBaseUrl}/admin/realms/province_settat/users/${_userInfoService.id}';

    log('Attempting to update user at Keycloak Admin API: $adminApiEndpoint');

    // 3. Build Body
    List<String> nameParts = _userInfoService.userFullName.split(' ');
    String firstName = nameParts.first;
    String lastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final body = json.encode({
      "id": _userInfoService.id,
      "username": _userInfoService.username,
      "firstName": firstName,
      "lastName": lastName,
      "attributes": {
        "responsableName": [responsableName],
        "responsablePhoneNumber": [responsablePhoneNumber],
      }
    });

    try {
      final response = await http.put(
        Uri.parse(adminApiEndpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${_userInfoService.token}',
        },
        body: body,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 204 ||
          response.statusCode == 201) {
        log('User profile updated successfully via Keycloak Admin API');
        return true;
      } else {
        log('Failed to update user profile: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      log('Error calling updateUserProfile: $e');
      return false;
    }
  }

  // --- PRIVATE HELPERS ---

  Future<bool> _getUserInfoByToken(String token) async {
    log('calling getUserInfoByToken ... ', name: ' --- Trace ---');
    try {
      final url = Uri.parse(ApiEndpoints.getUserInfoByToken);
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final responseData = json.decode(response.body);
        log('Body : ${response.body}', name: 'Body');
        _userInfoService.fromJson(responseData);
        log(_userInfoService.toString(), name: 'profile');
        log('Finish calling getUserInfoByToken ', name: ' --- Trace ---');
        await _getUserRole();
        return true;
      } else {
        log('Error or empty body: ${response.statusCode} ${response.body}');
        return false;
      }
    } catch (e) {
      log('Exception: $e');
      return false;
    }
  }

  _getEntrepriseId(String id) async {
    // Vérifier que l'ID n'est pas null ou vide
    if (id.isEmpty || id == 'null') {
      log('Invalid enterprise ID: $id', name: 'ERROR');
      return null;
    }

    final url = Uri.parse(ApiEndpoints.getEntreprise + id);
    final headers = {
      'Content-Type': 'application/json',
    };

    log('Fetching enterprise with URL: $url', name: 'DEBUG');

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        _userInfoService.fromJsonEntreprise(responseData);
        log('Enterprise data loaded: $responseData', name: 'DEBUG');
        return responseData;
      } else if (response.statusCode == 404) {
        log('Enterprise not found with ID: $id', name: 'WARNING');
        // Créer des informations par défaut
        _userInfoService.userFullName = _userInfoService.userFullName;
        _userInfoService.username = 'Entreprise non trouvée';
        return null;
      } else {
        log('Error fetching enterprise: ${response.statusCode} ${response.body}');
        return null;
      }
    } catch (e) {
      log('Exception fetching enterprise: $e');
      return null;
    }
  }

  _getTechnicianId() async {
    log('calling getTechnicianId ... ', name: ' --- Trace ---');
    final url = Uri.parse(ApiEndpoints.getTechnician);
    final headers = {
      'Content-Type': 'application/json',
    };
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final responseData = json.decode(response.body);
      _userInfoService.tecId = responseData['id'];
      log(_userInfoService.toString(), name: '=== Finish Tracing ===');
    } else {
      log('Error or empty body: ${response.statusCode} ${response.body}');
      return null;
    }
  }

  Future<void> _getUserRole() async {
    log('calling getUserRole ... ', name: ' --- Trace ---');
    final url = Uri.parse(ApiEndpoints.getUserRole);
    final headers = {
      'Content-Type': 'application/json',
    };
    log(ApiEndpoints.getUserRole, name: 'role URL');
    final response = await http.get(url, headers: headers);

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      log('Body : ${response.body}', name: 'Role Body');
      final responseData = json.decode(response.body);

      // CORRECTION 1: Vérifier que enterpriseId n'est pas null
      String enterpriseId = '';
      if (responseData['enterpriseId'] != null) {
        enterpriseId = responseData['enterpriseId'].toString();
      }

      _userInfoService.enterpriseId = enterpriseId;
      log('enterpriseId: $enterpriseId', name: 'Enterprise ID');
      log(responseData['administration'].toString(), name: '--- ROLE ---');

      if (responseData['administration'] == 'province') {
        _userInfoService.spaceType = SpaceType.province;
        await _getTechnicianId();
      } else if (responseData['administration'] == 'architecte') {
        _userInfoService.spaceType = SpaceType.architecte;
        log('enterpriseId: $enterpriseId', name: 'Enterprise ID');

        // CORRECTION 2: Ne pas appeler _getEntrepriseId si enterpriseId est vide
        if (enterpriseId.isNotEmpty) {
          await _getEntrepriseId(enterpriseId);
        } else {
          log('Warning: enterpriseId is empty for architecte',
              name: 'UserRole');
          // Option: Utiliser une valeur par défaut ou demander à l'utilisateur
          _userInfoService.enterpriseId = 'default_or_unknown';
        }
      } else if (responseData['administration'] == 'bet') {
        _userInfoService.spaceType = SpaceType.bet;
        if (enterpriseId.isNotEmpty) {
          await _getEntrepriseId(enterpriseId);
        } else {
          log('Warning: enterpriseId is empty for bet', name: 'UserRole');
        }
      } else if (responseData['administration'] == 'admin') {
        _userInfoService.spaceType = SpaceType.admin;
        log('Admin space detected', name: 'UserRole');
      }
    } else {
      log('Error: ${response.statusCode} ${response.body}', name: 'role');
    }
  }
}
