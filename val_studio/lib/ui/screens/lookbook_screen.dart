import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/cop_formatter.dart';
import '../../domain/models/nail_design.dart';
import '../../state/studio_controller.dart';
import '../widgets/design_hero_configurator.dart';
import 'booking_screen.dart';
import 'custom_inspo_screen.dart';

class LookbookScreen extends StatelessWidget {
  const LookbookScreen({
    super.key,
    required this.controller,
    required this.onOpenBookings,
    required this.onOpenAdmin,
  });

  final StudioController controller;
  final VoidCallback onOpenBookings;
  final VoidCallback onOpenAdmin;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeDesign = controller.activeDesign;
    final designs = controller.filteredDesigns;

    return Scaffold(
      body: SafeArea(
        child: controller.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: controller.init,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
                  children: [
                    // Editorial Top Bar
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Panel del Estudio',
                          onPressed: onOpenAdmin,
                          icon: const Icon(Icons.tune_rounded, size: 22),
                        ),
                        Expanded(
                          child: Text(
                            'VAL STUDIO',
                            textAlign: TextAlign.center,
                            style: textTheme.displaySmall,
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              tooltip: 'Mis citas',
                              onPressed: onOpenBookings,
                              icon: const Icon(
                                Icons.shopping_bag_outlined,
                                size: 23,
                              ),
                            ),
                            if (controller.activeBookingsCount > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                    vertical: 1,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: ValColors.blushDeep,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${controller.activeBookingsCount}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Search bar
                    TextField(
                      onChanged: controller.setSearchQuery,
                      decoration: const InputDecoration(
                        hintText: 'Buscar diseño, técnica o estilo...',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Style filter pills
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: controller.availableStyles.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final style = controller.availableStyles[index];
                          final selected = controller.selectedStyle == style;
                          return ChoiceChip(
                            label: Text(style),
                            selected: selected,
                            showCheckmark: false,
                            onSelected: (_) => controller.setSelectedStyle(style),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Featured Interactive Configurator
                    if (activeDesign != null)
                      DesignHeroConfigurator(
                        design: activeDesign,
                        quote: controller.activeQuote,
                        selectedLength: controller.selectedLength,
                        hasRemoval: controller.hasRemoval,
                        addons: controller.addons,
                        selectedAddonCodes: controller.selectedAddonCodes,
                        onLengthChanged: controller.setLength,
                        onRemovalChanged: controller.setHasRemoval,
                        onToggleAddon: controller.toggleAddon,
                        onBookPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BookingScreen(
                                controller: controller,
                                designTitle: activeDesign.title,
                                designImage: activeDesign.imageAsset,
                                styleTag: activeDesign.styleTag,
                                selectedLength: controller.selectedLength,
                                hasRemoval: controller.hasRemoval,
                                addonLabels: controller.selectedAddons
                                    .map((a) => a.label)
                                    .toList(),
                                quote: controller.activeQuote,
                              ),
                            ),
                          );
                        },
                      ),
                    const SizedBox(height: 26),
                    // Lookbook Section Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Explora el Lookbook',
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${designs.length} diseños',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (designs.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: ValColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: ValColors.border),
                        ),
                        child: const Text(
                          'No encontramos diseños con ese filtro. Prueba otro estilo o sube tu propia foto de inspiración.',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.74,
                        ),
                        itemCount: designs.length,
                        itemBuilder: (context, index) {
                          final design = designs[index];
                          final isSelected = activeDesign?.id == design.id;
                          return _LookbookCard(
                            design: design,
                            isSelected: isSelected,
                            onTap: () => controller.selectDesign(design),
                          );
                        },
                      ),
                    const SizedBox(height: 22),
                    // Custom Inspo Banner
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: ValColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: ValColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: ValColors.surface,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.add_a_photo_outlined,
                              color: ValColors.espresso,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '¿Traes otra idea de Pinterest?',
                                  style: textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Sube tu foto, elige nivel de arte y reserva el tiempo exacto.',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: ValColors.espresso,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      CustomInspoScreen(controller: controller),
                                ),
                              );
                            },
                            child: const Text('Subir'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _LookbookCard extends StatelessWidget {
  const _LookbookCard({
    required this.design,
    required this.isSelected,
    required this.onTap,
  });

  final NailDesign design;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: ValColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? ValColors.espresso : ValColors.border,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(design.imageAsset, fit: BoxFit.cover),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        design.styleTag,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    design.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${design.technique} · ${design.baseDurationMin}m',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Desde ${CopFormatter.format(design.basePriceUsd, withCurrency: true)}',
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 13,
                      color: ValColors.blushDeep,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
