class MeetingDto {
  String? id;
  String? instructionId;
  String? instructionLabel;
  String? instructionDescription;
  String? status;
  String? dateStatus;
  String? motif;
  Map<String, dynamic>? technician;
  String? lot;
  String? lotId;
  String? componentId;
  String? delay;
  String? observation;
  String? meetingId; // For internal unique ID if different from 'id'
  String? meetingDate;
  String? createdBy;
  List<dynamic>? statusHistory;

  MeetingDto({
    this.id,
    this.instructionId,
    this.instructionLabel,
    this.instructionDescription,
    this.status,
    this.dateStatus,
    this.motif,
    this.technician,
    this.lot,
    this.lotId,
    this.componentId,
    this.delay,
    this.observation,
    this.meetingId,
    this.meetingDate,
    this.createdBy,
    this.statusHistory,
  });

  factory MeetingDto.fromJson(Map<String, dynamic> json) {
    return MeetingDto(
      id: json['id'],
      instructionId: json['instructionId'],
      instructionLabel: json['instructionLabel'],
      instructionDescription: json['instructionDescription'],
      status: json['status'],
      dateStatus: json['dateStatus'],
      motif: json['motif'],
      technician: json['technician'] != null
          ? json['technician'] as Map<String, dynamic>
          : null,
      lot: json['lot'],
      lotId: json['lotId'],
      componentId: json['componentId'],
      delay: json['delay'],
      observation: json['observation'],
      meetingId: json['meetingId'],
      meetingDate: json['meetingDate'],
      createdBy: json['createdBy'],
      statusHistory: json['statusHistory'] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'instructionId': instructionId,
      'instructionLabel': instructionLabel,
      'instructionDescription': instructionDescription,
      'status': status,
      'dateStatus': dateStatus,
      'motif': motif,
      'technician': technician,
      'lot': lot,
      'lotId': lotId,
      'componentId': componentId,
      'delay': delay,
      'observation': observation,
      'meetingId': meetingId,
      'meetingDate': meetingDate,
      'createdBy': createdBy,
      'statusHistory': statusHistory,
    };
  }
}
