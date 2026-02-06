// class LotDto {
//   String id;
//   String titled;
//   String numberLot;
//   String numbMarch;
//
//   List<Map<String, dynamic>> objects = [];
//   List<Map<String, dynamic>> recommendations = [];
//   List<Map<String, dynamic>> constats = [];
//
//   LotDto({
//     required this.id,
//     required this.titled,
//     required this.numberLot,
//     required this.numbMarch,
//   });
//
//   //Factory constructor to create a LotDto object from a JSON object
//   factory LotDto.fromJson(Map<String, dynamic> json) {
//     return LotDto(
//       id: json['id'].toString(),
//       titled: json['titled'].toString(),
//       numberLot: json['numberLot'].toString(),
//       numbMarch: json['numbMarch'].toString(),
//     );
//   }
// }

class LotDto {
  String id;
  String titled;
  String numberLot;
  String numbMarch;

  String? delayExecuteDay;
  String? prevStartDate;
  String? visiteId;
  String? decision;

  List<Map<String, dynamic>> objects = [];
  List<Map<String, dynamic>> recommendations = [];
  List<Map<String, dynamic>> constats = [];

  LotDto({
    required this.id,
    required this.titled,
    required this.numberLot,
    required this.numbMarch,
    this.delayExecuteDay,
    this.prevStartDate,
    this.visiteId,
    this.decision,
  });

  factory LotDto.fromJson(Map<String, dynamic> json) {
    return LotDto(
      id: json['id']?.toString() ?? '',
      titled: json['titled']?.toString() ?? '',
      numberLot: json['numberLot']?.toString() ?? '',
      numbMarch: json['numbMarch']?.toString() ?? '',
      delayExecuteDay: json['delayExecuteDay']?.toString(),
      prevStartDate: json['prevStartDate']?.toString(),
      // Backend uses 'sortieId', fallback to 'visiteId' for compatibility
      visiteId: json['sortieId']?.toString() ?? json['visiteId']?.toString(),
      decision: json['decision']?.toString(),
    );
  }
}
