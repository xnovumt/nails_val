import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/cop_formatter.dart';
import '../../domain/models/addon.dart';
import '../../domain/models/nail_design.dart';
import '../../domain/services/pricing_duration_calculator.dart';

class DesignHeroConfigurator extends StatelessWidget {
  const DesignHeroConfigurator({
    super.key,
    required this.design,
    required this.quote,
    required this.selectedLength,
    required this.hasRemoval,
    required this.addons,
    required this.selectedAddonCodes,
    required this.onLengthChanged,
    required this.onRemovalChanged,
    required this.onToggleAddon,
    required this.onBookPressed,
  });

  final NailDesign design;
  final QuoteBreakdown quote;
  final NailLength selectedLength;
  final bool hasRemoval;
  final List<DesignAddon> addons;
  final Set<String> selectedAddonCodes;
  final ValueChanged<NailLength> onLengthChanged;
  final ValueChanged<bool> onRemovalChanged;
  final ValueChanged<String> onToggleAddon;
  final VoidCallback onBookPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Editorial hero photo with live floating duration/price & technique pills
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1.0,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  design.imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: ValColors.surfaceWarm,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.spa_outlined,
                      size: 48,
                      color: ValColors.blushDeep,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 92,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.35),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _GlassPill(text: design.title),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      _GlassPill(
                        text:
                            '${quote.formattedDuration} · ${quote.formattedPrice}',
                        bold: true,
                      ),
                      _GlassPill(
                        text: '${design.technique} · Nivel ${design.artLevel}',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Interactive Configurator Card (matching approved VAL STUDIO mockup)
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ValColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: ValColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Largo:', style: textTheme.titleMedium),
                  for (final len in NailLength.values)
                    _LengthPill(
                      label: len.code,
                      selected: selectedLength == len,
                      onTap: () => onLengthChanged(len),
                    ),
                  if (selectedLength.extraPriceUsd > 0)
                    Text(
                      '+${selectedLength.extraDurationMin}m · +${CopFormatter.format(selectedLength.extraPriceUsd)}',
                      style: textTheme.bodySmall,
                    ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: ValColors.border),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¿Traes retiro previo?',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          '+${PricingDurationCalculator.removalDurationMin} min · +${CopFormatter.format(PricingDurationCalculator.removalPriceUsd)}',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: hasRemoval,
                    activeTrackColor: ValColors.blushDeep,
                    onChanged: onRemovalChanged,
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: ValColors.border),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: addons.map((addon) {
                  final selected = selectedAddonCodes.contains(addon.code);
                  return FilterChip(
                    selected: selected,
                    showCheckmark: false,
                    avatar: Icon(
                      selected ? Icons.check : Icons.add,
                      size: 16,
                      color: selected ? ValColors.espresso : ValColors.inkMuted,
                    ),
                    label: Text(
                      '${addon.label} (+${CopFormatter.format(addon.extraPriceUsd)})',
                    ),
                    onSelected: (_) => onToggleAddon(addon.code),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          key: const Key('book_hero_cta'),
          onPressed: onBookPressed,
          child: Text(
            'Reservar este diseño · Seña ${quote.formattedDeposit}',
          ),
        ),
      ],
    );
  }
}

class _LengthPill extends StatelessWidget {
  const _LengthPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? ValColors.blush : ValColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? ValColors.blushDeep : ValColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: ValColors.espresso,
          ),
        ),
      ),
    );
  }
}

class _GlassPill extends StatelessWidget {
  const _GlassPill({required this.text, this.bold = false});

  final String text;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.84),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: ValColors.espresso,
            ),
          ),
        ),
      ),
    );
  }
}
