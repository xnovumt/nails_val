import '../models/appointment.dart';
import '../models/technician.dart';

class TimeSlot {
  const TimeSlot({
    required this.technician,
    required this.startAt,
    required this.endAt,
  });

  final Technician technician;
  final DateTime startAt;
  final DateTime endAt;

  String get formattedStart {
    final hour24 = startAt.hour;
    final minute = startAt.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    return '$hour12:$minute $period';
  }
}

class SlotEngine {
  static const int stepMinutes = 30;

  /// Computes every non-overlapping slot where [durationMin] fits completely
  /// inside the technician's working hours without colliding with active bookings.
  static List<TimeSlot> generateAvailableSlots({
    required DateTime date,
    required int durationMin,
    required List<Technician> technicians,
    required List<Appointment> existingAppointments,
    String? requiredStyleTag,
    Technician? specificTechnician,
    DateTime? nowOverride,
  }) {
    final now = nowOverride ?? DateTime.now();
    final eligibleTechs = technicians.where((t) {
      if (specificTechnician != null && t.id != specificTechnician.id) {
        return false;
      }
      if (requiredStyleTag != null && !t.supportsStyle(requiredStyleTag)) {
        return false;
      }
      return true;
    }).toList();

    final slots = <TimeSlot>[];

    for (final tech in eligibleTechs) {
      var cursor = DateTime(date.year, date.month, date.day, tech.workStartHour);
      final dayEnd = DateTime(date.year, date.month, date.day, tech.workEndHour);

      while (!cursor.add(Duration(minutes: durationMin)).isAfter(dayEnd)) {
        final slotEnd = cursor.add(Duration(minutes: durationMin));

        final isInPast = cursor.isBefore(now.add(const Duration(minutes: 30)));
        if (!isInPast) {
          final hasConflict = existingAppointments.any((appt) {
            if (!appt.blocksSchedule || appt.technicianId != tech.id) {
              return false;
            }
            return appt.startAt.isBefore(slotEnd) && appt.endAt.isAfter(cursor);
          });

          if (!hasConflict) {
            slots.add(TimeSlot(
              technician: tech,
              startAt: cursor,
              endAt: slotEnd,
            ));
          }
        }

        cursor = cursor.add(const Duration(minutes: stepMinutes));
      }
    }

    slots.sort((a, b) {
      final timeCmp = a.startAt.compareTo(b.startAt);
      if (timeCmp != 0) return timeCmp;
      return b.technician.rating.compareTo(a.technician.rating);
    });

    return slots;
  }
}
