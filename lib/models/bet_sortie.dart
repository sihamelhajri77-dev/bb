class BetSortie {
  BetSortie({
    required this.id,
    required this.lotId,
    required this.technicianId,
    required this.planningDate,
    required this.reelDate,
    required this.visitType,
    required this.progressRate,
    required this.siteState,
    required this.workRate,
    required this.isValidated,
    required this.attachedDocument,
    required this.createdAt,
  });

  final String id;
  final String lotId;
  final String technicianId;
  final String? planningDate;
  final String? reelDate;
  final List<String> visitType;
  final int progressRate;
  final String? siteState;
  final String? workRate;
  final bool isValidated;
  final List<String> attachedDocument;
  final String? createdAt;

  String get planningDateLabel => _formatDate(planningDate);
  String get reelDateLabel => _formatDate(reelDate);
  String get createdAtLabel => _formatDate(createdAt);
  String get visitTypeLabel => visitType.isEmpty ? '-' : visitType.join(', ');

  factory BetSortie.fromJson(Map<String, dynamic> json) {
    return BetSortie(
      id: (json['id'] ?? '').toString(),
      lotId: (json['lotId'] ?? '').toString(),
      technicianId: (json['technicianId'] ?? '').toString(),
      planningDate: json['planningDate']?.toString(),
      reelDate: json['reelDate']?.toString(),
      visitType: (json['visitType'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      progressRate: _readInt(json['progressRate']),
      siteState: json['siteState']?.toString(),
      workRate: json['workRate']?.toString(),
      isValidated: json['validate'] == true,
      attachedDocument: (json['attachedDocument'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      createdAt: json['createdAt']?.toString(),
    );
  }

  static int _readInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return '-';
    final date = DateTime.tryParse(raw);
    if (date == null) {
      return raw.split('T').first;
    }
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
