import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/addon.dart';
import '../domain/models/appointment.dart';
import '../domain/models/nail_design.dart';
import '../domain/models/technician.dart';
import 'studio_repository.dart';
import 'studio_seed.dart';

class LocalStudioRepository implements StudioRepository {
  static const _appointmentsKey = 'val_studio_appointments_v1';
  static const _designsKey = 'val_studio_designs_v1';

  @override
  bool get isCloudConnected => false;

  @override
  String get backendLabel => 'Modo Local (Listo para Supabase)';

  @override
  Future<List<NailDesign>> fetchDesigns() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_designsKey);
    if (raw == null || raw.isEmpty) {
      return List<NailDesign>.from(StudioSeed.designs);
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => NailDesign.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<DesignAddon>> fetchAddons() async {
    return List<DesignAddon>.from(StudioSeed.addons);
  }

  @override
  Future<List<Technician>> fetchTechnicians() async {
    return List<Technician>.from(StudioSeed.technicians);
  }

  @override
  Future<List<Appointment>> fetchAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_appointmentsKey);
    if (raw == null || raw.isEmpty) {
      final seeded = StudioSeed.initialAppointments();
      await _saveAppointments(seeded);
      return seeded;
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<Appointment> createAppointment(Appointment appointment) async {
    final current = await fetchAppointments();
    final updated = [appointment, ...current];
    await _saveAppointments(updated);
    return appointment;
  }

  @override
  Future<void> updateAppointmentStatus(
    String id,
    AppointmentStatus status,
  ) async {
    final current = await fetchAppointments();
    final updated = current
        .map((a) => a.id == id ? a.copyWith(status: status) : a)
        .toList();
    await _saveAppointments(updated);
  }

  @override
  Future<NailDesign> createDesign(NailDesign design) async {
    final current = await fetchDesigns();
    final updated = [design, ...current];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _designsKey,
      jsonEncode(updated.map((d) => d.toMap()).toList()),
    );
    return design;
  }

  Future<void> _saveAppointments(List<Appointment> appointments) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _appointmentsKey,
      jsonEncode(appointments.map((a) => a.toJson()).toList()),
    );
  }
}
