import 'package:flutter/widgets.dart';

class Prestation {
  String id;
  String label;
  String sortieId;

  // Quantities
  double initialQuantity;
  double quantityConsumed;
  String unit;

  // UI State
  bool isExpanded;
  bool isValidate;
  TextEditingController controller;

  Prestation({
    this.id = '',
    this.label = '',
    this.sortieId = '',
    this.initialQuantity = 0.0,
    this.quantityConsumed = 0.0,
    this.unit = '',
    this.isExpanded = false,
    this.isValidate = false,
    TextEditingController? controller,
  }) : controller = controller ?? TextEditingController();

  double get remainingQuantity => initialQuantity - quantityConsumed;

  bool addToQuantityConsumed(double newQuantity) {
    if (newQuantity > remainingQuantity) return false;
    quantityConsumed += newQuantity;
    return true;
  }

  void setSortieId(String sortieId) {
    this.sortieId = sortieId;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  /// Création depuis JSON
  factory Prestation.fromJson(Map<String, dynamic> json) {
    final nested = json['priceSchedule'] ??
        json['priceScheduleList'] ??
        json['price'] ??
        json;
    return Prestation(
        id: json['priceScheduleId']?.toString() ??
            nested['id']?.toString() ??
            '',
        label: nested['serviceDescription']?.toString() ??
            nested['priceLabel']?.toString() ??
            nested['label']?.toString() ??
            '',
        initialQuantity:
            _parseDouble(nested['quantity'] ?? nested['initialQuantity']),
        quantityConsumed:
            _parseDouble(json['quantityConsumed'] ?? json['consumedQuantity']),
        unit: nested['unit']?.toString() ?? '');
  }

  // AJOUTER CE FACTORY DEMANDÉ PAR L'UTILISATEUR
  factory Prestation.fromPriceSchedule(Map<String, dynamic> json) {
    final nested = json['priceSchedule'] ?? json['price'] ?? json;
    return Prestation(
        id: json['priceScheduleId'] ?? nested['id'] ?? '',
        label: nested['serviceDescription'] ??
            nested['priceLabel'] ??
            nested['label'] ??
            '',
        initialQuantity: _parseDouble(nested['quantity']),
        quantityConsumed: _parseDouble(json['quantityConsumed']),
        unit: nested['unit'] ?? '');
  }

  /// Conversion en JSON
  Map<String, dynamic> toJson() {
    return {
      'priceScheduleId': id,
      'priceSchedule': {
        'serviceDescription': label,
        'quantity': initialQuantity,
        'unit': unit,
      },
      'quantityConsumed': quantityConsumed,
      'sortieId': sortieId,
      'isExpanded': isExpanded,
      'isValidate': isValidate,
    };
  }
}
