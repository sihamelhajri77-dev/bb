import '../enums/space_type.dart';

class UserInfoService {
  //Private static instance of the singleton
  static final UserInfoService _instance = UserInfoService._internal();

  //Private named constructor
  UserInfoService._internal();

  //Factory constructor to return the singleton instance
  factory UserInfoService() {
    return _instance;
  }

  //Properties for storing user information
  String? token;
  String? _accessToken;
  String id = '';
  String keycloakId = '';
  String personId = '';
  String tecId = '';
  String userFullName = '';
  String username = '';
  String firstName = '';
  String lastName = '';
  String email = '';
  String responsableName = '';
  String responsablePhoneNumber = '';
  SpaceType spaceType = SpaceType.architecte;

  String enterpriseId = '';

  /// Get the current access token for API calls
  String get accessToken => _accessToken ?? token ?? '';

  /// Set the access token
  set accessToken(String value) => _accessToken = value;

  //Method to set user information
  void setUserInfo({
    required String id,
    required String userFullName,
    required String username,
    required String responsableName,
    required String responsablePhoneNumber,
    required String firstName,
    required String lastName,
    required String email,
  }) {
    this.id = id;
    this.userFullName = userFullName;
    this.username = username;
    this.responsableName = responsableName;
    this.firstName = firstName;
    this.lastName = lastName;
    this.email = email;
    this.responsablePhoneNumber = responsablePhoneNumber;
  }

  //Method to clear user information
  void clearUserInfo() {
    id = '';
    keycloakId = '';
    personId = '';
    userFullName = '';
    username = '';
    responsableName = '';
    username = '';
    firstName = '';
    lastName = '';
    responsablePhoneNumber = '';
    token = null;
  }

  void fromJson(data) {
    id = data['id'];

    // NEW: Logic to capture the Keycloak UUID
    // If the ID is long (UUID), it's the Keycloak ID.
    if (data['id'] != null && data['id'].toString().length > 15) {
      keycloakId = data['id'];
    }

    userFullName = data['firstName'] + ' ' + data['lastName'];
    firstName = data['firstName'];
    lastName = data['lastName'];
    email = data['email'];
    username = data['username'];

    responsableName = data['attributes'] != null &&
            data['attributes']['responsableName'] != null
        ? (data['attributes']['responsableName'] as List).first.toString()
        : 'NULL';

    responsablePhoneNumber = data['attributes'] != null &&
            data['attributes']['responsablePhoneNumber'] != null
        ? (data['attributes']['responsablePhoneNumber'] as List)
            .first
            .toString()
        : 'NULL';
  }

  void fromJsonEntreprise(data) {
    userFullName = data['name'];
    username = 'ICE: ' + data['ice'] + ' - IFF: ' + data['iff'];
  }

  @override
  String toString() {
    return 'UserInfoService(id: $id, keycloakId: $keycloakId, personId: $personId, userFullName: $userFullName, username: $username, role: ${spaceType.name})';
  }
}
