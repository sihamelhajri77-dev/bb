import 'package:my_project/models/dtos/get/lot_dto.dart';
import 'package:my_project/models/prestation.dart';

class Sortie {
  String id;
  String marketId;
  String marketName;
  String marketNumber;
  String programedDate;
  String visitNumber;
  String workStateValue;
  String workRateValue;
  double progressRate;

  // Délais et dates d'exécution
  String? delayExecuteDay;
  String? prevStartDate;
  String? dateEffectStart;
  String? decision;

  DateTime currentDate = DateTime.now().toLocal();
  bool isValidated = false;
  bool isPriceListIsValidated = false;

  // Listes pour OrdinaryVisit
  List<Map<String, dynamic>> objects = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> recommendations = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> constats = <Map<String, dynamic>>[];

  // Bordereau des prix pour TakeAttachment
  List<Prestation> cardItemsPrestations = [];

  // Photos liées à la sortie
  List<String> photos = [];

  Sortie({
    this.id = '',
    this.marketId = '',
    this.marketName = '',
    this.marketNumber = '',
    this.programedDate = '',
    this.visitNumber = '',
    this.progressRate = 0.0,
    this.workStateValue = '',
    this.workRateValue = '',
    this.delayExecuteDay,
    this.prevStartDate,
    this.dateEffectStart,
    this.decision,
    List<Prestation>? cardItemsPrestations,
  }) : this.cardItemsPrestations = cardItemsPrestations ?? [];

  void clear() {
    id = '';
    marketId = '';
    marketName = '';
    marketNumber = '';
    programedDate = '';
    visitNumber = '';
    workStateValue = '';
    workRateValue = '';
    progressRate = 0.0;
    delayExecuteDay = null;
    prevStartDate = null;
    dateEffectStart = null;
    currentDate = DateTime.now().toLocal();
    isValidated = false;
    isPriceListIsValidated = false;

    objects.clear();
    recommendations.clear();
    constats.clear();
    cardItemsPrestations.clear();
    photos.clear();
  }

  void setLot(LotDto lot) {
    marketId = lot.id;
    marketName = lot.titled;
    marketNumber = lot.numbMarch;
    delayExecuteDay = lot.delayExecuteDay?.toString();
    prevStartDate = lot.prevStartDate;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'marketId': marketId,
      'marketName': marketName,
      'marketNumber': marketNumber,
      'programedDate': programedDate,
      'visitNumber': visitNumber,
      'workStateValue': workStateValue,
      'workRateValue': workRateValue,
      'progressRate': progressRate,
      'delayExecuteDay': delayExecuteDay,
      'prevStartDate': prevStartDate,
      'dateEffectStart': dateEffectStart,
      'currentDate': currentDate.toIso8601String(),
      'isValidated': isValidated,
      'isPriceListIsValidated': isPriceListIsValidated,
      'objects': objects,
      'recommendations': recommendations,
      'constats': constats,
      'cardItemsPrestations':
          cardItemsPrestations.map((p) => p.toJson()).toList(),
      'photos': photos,
    };
  }

  factory Sortie.fromJson(Map<String, dynamic> json) {
    // HELPER: Safely parse progressRate
    double safeProgress(dynamic val) {
      if (val == null) return 0.0;
      if (val is int) return val.toDouble();
      if (val is double) return val;
      return double.tryParse(val.toString()) ?? 0.0;
    }

    var lot = json['lotDto'];
    String mId = lot != null ? (lot['id'] ?? '') : '';
    String mName = lot != null ? (lot['titled'] ?? '') : '';
    String mNum = lot != null ? (lot['numbMarch']?.toString() ?? '') : '';

    return Sortie(
      id: json['id'] ?? '',
      marketId: mId,
      marketName: mName,
      marketNumber: mNum,

      programedDate: json['planningDate'] != null
          ? json['planningDate'].toString().split('T').first
          : '',

      visitNumber: json['visitNumber']?.toString() ?? '',
      progressRate: safeProgress(json['progressRate']),
      workStateValue: json['siteState'] ?? '',
      workRateValue: json['workRate'] ?? '',

      delayExecuteDay: json['delayExecuteDay'],
      prevStartDate: json['prevStartDate'],
      dateEffectStart: json['dateEffectStart'],
      decision: json['decision'],

      // --- FIX: Manually Map the Prestations (as the old code did) ---
      cardItemsPrestations:
          (json['priceSchedulePhaseS'] as List<dynamic>?)?.map((e) {
                final map = e as Map<String, dynamic>;
                return Prestation(
                  id: map['id'],
                  // MAP serviceDescription -> label
                  label: map['serviceDescription'] ?? '',
                  initialQuantity: map['quantity'],
                  // HANDLE nested quantityConsumedlast
                  quantityConsumed: map['quantityConsumedlast'] == null
                      ? 0
                      : (map['quantityConsumedlast']['quantityConsumed'] ?? 0),
                  unit: map['unit'],
                );
              }).toList() ??
              [],
    )
      ..photos = (json['attachedDocuments'] as List<dynamic>?)
              ?.map(
                  (e) => e is Map ? (e['name'] ?? '').toString() : e.toString())
              .toList() ??
          []
      ..objects = List<Map<String, dynamic>>.from(json['objects'] ?? [])
      ..recommendations =
          List<Map<String, dynamic>>.from(json['recommendations'] ?? [])
      ..constats = (json['observations'] as List<dynamic>?)
              ?.map((e) => {
                    "id": "",
                    "label":
                        e is Map ? (e['text'] ?? '').toString() : e.toString(),
                    "state": true
                  })
              .toList() ??
          []
      ..isValidated = json['validate'] ?? false;
  }
}
