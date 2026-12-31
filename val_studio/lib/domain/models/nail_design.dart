class NailDesign {
  const NailDesign({
    required this.id,
    required this.slug,
    required this.title,
    required this.subtitle,
    required this.styleTag,
    required this.technique,
    required this.artLevel,
    required this.baseDurationMin,
    required this.basePriceUsd,
    required this.imageAsset,
    this.isFeatured = false,
  });

  final String id;
  final String slug;
  final String title;
  final String subtitle;
  final String styleTag;
  final String technique;
  final int artLevel;
  final int baseDurationMin;
  final double basePriceUsd;
  final String imageAsset;
  final bool isFeatured;

  factory NailDesign.fromMap(Map<String, dynamic> map) {
    return NailDesign(
      id: map['id'].toString(),
      slug: map['slug']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      subtitle: map['subtitle']?.toString() ?? '',
      styleTag: map['style_tag']?.toString() ?? 'Minimalista',
      technique: map['technique']?.toString() ?? 'Soft Gel',
      artLevel: (map['art_level'] as num?)?.toInt() ?? 1,
      baseDurationMin: (map['base_duration_min'] as num?)?.toInt() ?? 60,
      basePriceUsd: (map['base_price_usd'] as num?)?.toDouble() ?? 40,
      imageAsset: map['image_url']?.toString() ?? 'assets/images/glazed_pearl.jpg',
      isFeatured: map['is_featured'] == true,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'slug': slug,
        'title': title,
        'subtitle': subtitle,
        'style_tag': styleTag,
        'technique': technique,
        'art_level': artLevel,
        'base_duration_min': baseDurationMin,
        'base_price_usd': basePriceUsd,
        'image_url': imageAsset,
        'is_featured': isFeatured,
      };
}
