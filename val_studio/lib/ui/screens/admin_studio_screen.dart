import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/cop_formatter.dart';
import '../../domain/models/appointment.dart';
import '../../state/studio_controller.dart';

class AdminStudioScreen extends StatelessWidget {
  const AdminStudioScreen({super.key, required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeAppts =
        controller.appointments.where((a) => a.blocksSchedule).toList();
    final depositsTotal =
        activeAppts.fold<double>(0, (sum, a) => sum + a.depositUsd);
    final projectedTotal =
        activeAppts.fold<double>(0, (sum, a) => sum + a.totalPriceUsd);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel del Estudio'),
        actions: [
          IconButton(
            tooltip: 'Agregar diseño al Lookbook',
            onPressed: () => _showAddDesignDialog(context),
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: controller.isCloudConnected
                  ? ValColors.success.withValues(alpha: 0.12)
                  : ValColors.surfaceWarm,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  controller.isCloudConnected
                      ? Icons.cloud_done_outlined
                      : Icons.storage_outlined,
                  size: 18,
                  color: ValColors.espresso,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Backend: ${controller.backendLabel}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: ValColors.espresso,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _KpiCard(
                  label: 'Citas activas',
                  value: '${activeAppts.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Señas cobradas',
                  value: CopFormatter.format(depositsTotal),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiCard(
                  label: 'Proyectado',
                  value: CopFormatter.format(projectedTotal),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Agenda en vivo', style: textTheme.headlineMedium),
          const SizedBox(height: 10),
          for (final appt in controller.appointments)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ValColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ValColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${appt.clientName} · ${appt.bookingCode}',
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          appt.status.labelEs,
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${appt.designTitle} · ${DateFormat('dd/MM hh:mm a').format(appt.startAt)} · ${appt.totalDurationMin}m',
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('Completar'),
                          onPressed: () => controller.updateAppointmentStatus(
                            appt.id,
                            AppointmentStatus.completed,
                          ),
                        ),
                        ActionChip(
                          label: const Text('Cancelar'),
                          onPressed: () => controller.updateAppointmentStatus(
                            appt.id,
                            AppointmentStatus.cancelled,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showAddDesignDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController(text: '95000');
    final durationCtrl = TextEditingController(text: '80');
    var style = 'Minimalista';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nuevo diseño al Lookbook'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Nombre del diseño'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Precio base (COP)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: durationCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Duración (min)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) return;
              await controller.addCustomCatalogDesign(
                title: titleCtrl.text,
                subtitle: 'Nuevo diseño editorial de temporada.',
                styleTag: style,
                technique: 'Soft Gel',
                artLevel: 2,
                baseDurationMin: int.tryParse(durationCtrl.text) ?? 80,
                basePriceUsd: double.tryParse(priceCtrl.text) ?? 95000,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ValColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ValColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }
}
