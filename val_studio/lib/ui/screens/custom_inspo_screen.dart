import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/addon.dart';
import '../../domain/models/nail_design.dart';
import '../../domain/services/pricing_duration_calculator.dart';
import '../../state/studio_controller.dart';
import 'booking_screen.dart';

class CustomInspoScreen extends StatefulWidget {
  const CustomInspoScreen({super.key, required this.controller});

  final StudioController controller;

  @override
  State<CustomInspoScreen> createState() => _CustomInspoScreenState();
}

class _CustomInspoScreenState extends State<CustomInspoScreen> {
  Uint8List? _pickedBytes;
  String? _pickedName;
  int _artLevel = 2;
  NailLength _length = NailLength.m;
  bool _hasRemoval = false;

  NailDesign get _virtualDesign {
    final (duration, price, label) = switch (_artLevel) {
      1 => (70, 80000.0, 'Nivel 1 · Sencillo'),
      2 => (90, 115000.0, 'Nivel 2 · Detallado'),
      _ => (115, 155000.0, 'Nivel 3 · Arte 3D / Editorial'),
    };
    return NailDesign(
      id: 'custom-inspo',
      slug: 'custom-inspo',
      title: 'Diseño Personalizado ($label)',
      subtitle: _pickedName ?? 'Referencia subida por clienta',
      styleTag: _artLevel == 3 ? '3D' : 'Minimalista',
      technique: 'Soft Gel',
      artLevel: _artLevel,
      baseDurationMin: duration,
      basePriceUsd: price,
      imageAsset: 'assets/images/blush_aura.jpg',
    );
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      imageQuality: 85,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _pickedBytes = bytes;
      _pickedName = file.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final quote = PricingDurationCalculator.calculate(
      design: _virtualDesign,
      length: _length,
      hasRemoval: _hasRemoval,
      selectedAddons: const [],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Sube tu Inspiración')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          InkWell(
            onTap: _pickPhoto,
            borderRadius: BorderRadius.circular(22),
            child: Container(
              height: 220,
              decoration: BoxDecoration(
                color: ValColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: ValColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              child: _pickedBytes != null
                  ? Image.memory(_pickedBytes!, fit: BoxFit.cover)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_upload_outlined,
                          size: 40,
                          color: ValColors.blushDeep,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Toca para subir tu foto de referencia',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'PNG o JPG · Calculamos el bloque exacto para tu cita',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Nivel de complejidad del arte', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          RadioGroup<int>(
            groupValue: _artLevel,
            onChanged: (v) => setState(() => _artLevel = v ?? 2),
            child: Column(
              children: [
                for (final level in [
                  (1, 'Nivel 1 · Minimalista / Francesa', '70 min · \$80.000 COP'),
                  (2, 'Nivel 2 · Chrome / Aura / Detalles', '90 min · \$115.000 COP'),
                  (3, 'Nivel 3 · Relieve 3D / Editorial', '115 min · \$155.000 COP'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RadioListTile<int>(
                      value: level.$1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: _artLevel == level.$1
                              ? ValColors.espresso
                              : ValColors.border,
                        ),
                      ),
                      tileColor: ValColors.surface,
                      title: Text(level.$2, style: textTheme.titleMedium),
                      subtitle: Text(level.$3, style: textTheme.bodySmall),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: ValColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ValColors.border),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text('Largo:', style: textTheme.titleMedium),
                    const SizedBox(width: 12),
                    for (final len in NailLength.values) ...[
                      ChoiceChip(
                        label: Text(len.code),
                        selected: _length == len,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _length = len),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Expanded(
                      child: Text('¿Traes retiro previo? (+20 min · +\$20.000)'),
                    ),
                    Switch.adaptive(
                      value: _hasRemoval,
                      activeTrackColor: ValColors.blushDeep,
                      onChanged: (v) => setState(() => _hasRemoval = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BookingScreen(
                    controller: widget.controller,
                    designTitle: _virtualDesign.title,
                    designImage: _virtualDesign.imageAsset,
                    styleTag: _virtualDesign.styleTag,
                    selectedLength: _length,
                    hasRemoval: _hasRemoval,
                    addonLabels: _pickedName != null
                        ? ['Foto: $_pickedName']
                        : const ['Inspiración personalizada'],
                    quote: quote,
                    isCustomInspo: true,
                  ),
                ),
              );
            },
            child: Text(
              'Elegir horario · ${quote.formattedDuration} · Seña ${quote.formattedDeposit}',
            ),
          ),
        ],
      ),
    );
  }
}
