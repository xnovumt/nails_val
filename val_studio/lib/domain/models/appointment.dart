enum AppointmentStatus { pendingDeposit, confirmed, completed, cancelled }

extension AppointmentStatusX on AppointmentStatus {
  String get dbValue => switch (this) {
        AppointmentStatus.pendingDeposit => 'pending_deposit',
        AppointmentStatus.confirmed => 'confirmed',
        AppointmentStatus.completed => 'completed',
        AppointmentStatus.cancelled => 'cancelled',
      };

  String get labelEs => switch (this) {
        AppointmentStatus.pendingDeposit => 'Pendiente de seña',
        AppointmentStatus.confirmed => 'Confirmada',
        AppointmentStatus.completed => 'Completada',
        AppointmentStatus.cancelled => 'Cancelada',
      };

  static AppointmentStatus fromDb(String value) => switch (value) {
        'pending_deposit' => AppointmentStatus.pendingDeposit,
        'confirmed' => AppointmentStatus.confirmed,
        'completed' => AppointmentStatus.completed,
        'cancelled' => AppointmentStatus.cancelled,
        _ => AppointmentStatus.confirmed,
      };
}

class Appointment {
  const Appointment({
    required this.id,
    required this.bookingCode,
    required this.clientName,
    required this.clientWhatsapp,
    required this.clientNotes,
    required this.designTitle,
    required this.designImage,
    required this.technicianId,
    required this.technicianName,
    required this.selectedLength,
    required this.hasRemoval,
    required this.selectedAddonLabels,
    required this.totalDurationMin,
    required this.totalPriceUsd,
    required this.depositUsd,
    required this.startAt,
    required this.endAt,
    required this.status,
    this.isCustomInspo = false,
  });

  final String id;
  final String bookingCode;
  final String clientName;
  final String clientWhatsapp;
  final String clientNotes;
  final String designTitle;
  final String designImage;
  final String technicianId;
  final String technicianName;
  final String selectedLength;
  final bool hasRemoval;
  final List<String> selectedAddonLabels;
  final int totalDurationMin;
  final double totalPriceUsd;
  final double depositUsd;
  final DateTime startAt;
  final DateTime endAt;
  final AppointmentStatus status;
  final bool isCustomInspo;

  bool get blocksSchedule =>
      status == AppointmentStatus.pendingDeposit ||
      status == AppointmentStatus.confirmed;

  Appointment copyWith({AppointmentStatus? status}) {
    return Appointment(
      id: id,
      bookingCode: bookingCode,
      clientName: clientName,
      clientWhatsapp: clientWhatsapp,
      clientNotes: clientNotes,
      designTitle: designTitle,
      designImage: designImage,
      technicianId: technicianId,
      technicianName: technicianName,
      selectedLength: selectedLength,
      hasRemoval: hasRemoval,
      selectedAddonLabels: selectedAddonLabels,
      totalDurationMin: totalDurationMin,
      totalPriceUsd: totalPriceUsd,
      depositUsd: depositUsd,
      startAt: startAt,
      endAt: endAt,
      status: status ?? this.status,
      isCustomInspo: isCustomInspo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'booking_code': bookingCode,
        'client_name': clientName,
        'client_whatsapp': clientWhatsapp,
        'client_notes': clientNotes,
        'design_title': designTitle,
        'design_image': designImage,
        'technician_id': technicianId,
        'technician_name': technicianName,
        'selected_length': selectedLength,
        'has_removal': hasRemoval,
        'selected_addon_labels': selectedAddonLabels,
        'total_duration_min': totalDurationMin,
        'total_price_usd': totalPriceUsd,
        'deposit_usd': depositUsd,
        'start_at': startAt.toIso8601String(),
        'end_at': endAt.toIso8601String(),
        'status': status.dbValue,
        'is_custom_inspo': isCustomInspo,
      };

  factory Appointment.fromJson(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'].toString(),
      bookingCode: map['booking_code']?.toString() ?? 'VAL-000',
      clientName: map['client_name']?.toString() ?? '',
      clientWhatsapp: map['client_whatsapp']?.toString() ?? '',
      clientNotes: map['client_notes']?.toString() ?? '',
      designTitle: map['design_title']?.toString() ?? '',
      designImage:
          map['design_image']?.toString() ?? 'assets/images/glazed_pearl.jpg',
      technicianId: map['technician_id']?.toString() ?? '',
      technicianName: map['technician_name']?.toString() ?? 'Especialista',
      selectedLength: map['selected_length']?.toString() ?? 'M',
      hasRemoval: map['has_removal'] == true,
      selectedAddonLabels: (map['selected_addon_labels'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const <String>[],
      totalDurationMin: (map['total_duration_min'] as num?)?.toInt() ?? 60,
      totalPriceUsd: (map['total_price_usd'] as num?)?.toDouble() ?? 40,
      depositUsd: (map['deposit_usd'] as num?)?.toDouble() ?? 15,
      startAt: DateTime.parse(map['start_at'].toString()),
      endAt: DateTime.parse(map['end_at'].toString()),
      status: AppointmentStatusX.fromDb(map['status']?.toString() ?? 'confirmed'),
      isCustomInspo: map['is_custom_inspo'] == true,
    );
  }
}
