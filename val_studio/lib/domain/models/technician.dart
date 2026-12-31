class Technician {
  const Technician({
    required this.id,
    required this.name,
    required this.specialty,
    required this.supportedStyles,
    required this.workStartHour,
    required this.workEndHour,
    required this.rating,
  });

  final String id;
  final String name;
  final String specialty;
  final List<String> supportedStyles;
  final int workStartHour;
  final int workEndHour;
  final double rating;

  bool supportsStyle(String styleTag) {
    if (supportedStyles.isEmpty) return true;
    return supportedStyles.contains(styleTag);
  }

  factory Technician.fromMap(Map<String, dynamic> map) {
    final styles = (map['supported_styles'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    return Technician(
      id: map['id'].toString(),
      name: map['name']?.toString() ?? '',
      specialty: map['specialty']?.toString() ?? '',
      supportedStyles: styles,
      workStartHour: (map['work_start_hour'] as num?)?.toInt() ?? 9,
      workEndHour: (map['work_end_hour'] as num?)?.toInt() ?? 19,
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
    );
  }
}
