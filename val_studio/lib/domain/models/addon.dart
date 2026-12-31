enum NailLength { s, m, l }

extension NailLengthX on NailLength {
  String get code => switch (this) {
        NailLength.s => 'S',
        NailLength.m => 'M',
        NailLength.l => 'L',
      };

  int get extraDurationMin => switch (this) {
        NailLength.s => 0,
        NailLength.m => 10,
        NailLength.l => 25,
      };

  double get extraPriceUsd => switch (this) {
        NailLength.s => 0,
        NailLength.m => 15000,
        NailLength.l => 30000,
      };
}

class DesignAddon {
  const DesignAddon({
    required this.code,
    required this.label,
    required this.category,
    required this.extraDurationMin,
    required this.extraPriceUsd,
  });

  final String code;
  final String label;
  final String category; // 'art' | 'retail'
  final int extraDurationMin;
  final double extraPriceUsd;

  factory DesignAddon.fromMap(Map<String, dynamic> map) {
    return DesignAddon(
      code: map['code']?.toString() ?? '',
      label: map['label']?.toString() ?? '',
      category: map['category']?.toString() ?? 'art',
      extraDurationMin: (map['extra_duration_min'] as num?)?.toInt() ?? 0,
      extraPriceUsd: (map['extra_price_usd'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'label': label,
        'category': category,
        'extra_duration_min': extraDurationMin,
        'extra_price_usd': extraPriceUsd,
      };
}
