import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/cop_formatter.dart';
import '../../domain/models/appointment.dart';
import '../../state/studio_controller.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final items = controller.appointments;

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Citas & Historial')),
      body: items.isEmpty
          ? const Center(
              child: Text('Aún no tienes citas reservadas.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final appt = items[index];
                final dateStr =
                    DateFormat('dd/MM/yyyy · hh:mm a').format(appt.startAt);
                final statusColor = switch (appt.status) {
                  AppointmentStatus.confirmed => ValColors.success,
                  AppointmentStatus.pendingDeposit => ValColors.warning,
                  AppointmentStatus.completed => ValColors.espresso,
                  AppointmentStatus.cancelled => ValColors.danger,
                };

                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: ValColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: ValColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              appt.designImage,
                              width: 54,
                              height: 54,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(appt.designTitle,
                                    style: textTheme.titleMedium),
                                Text(
                                  '$dateStr · ${appt.technicianName}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              appt.status.labelEs,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Código ${appt.bookingCode} · Largo ${appt.selectedLength} · ${appt.totalDurationMin} min · Total ${CopFormatter.format(appt.totalPriceUsd)} (Seña ${CopFormatter.format(appt.depositUsd)} COP)',
                        style: textTheme.bodySmall,
                      ),
                      if (appt.blocksSchedule) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => controller.updateAppointmentStatus(
                              appt.id,
                              AppointmentStatus.cancelled,
                            ),
                            child: const Text(
                              'Cancelar y liberar horario',
                              style: TextStyle(color: ValColors.danger),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
    );
  }
}
