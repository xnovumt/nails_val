import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models/addon.dart';
import '../domain/models/appointment.dart';
import '../domain/models/nail_design.dart';
import '../domain/models/technician.dart';
import 'studio_repository.dart';

class SupabaseStudioRepository implements StudioRepository {
  SupabaseStudioRepository(this._client);

  final SupabaseClient _client;

  @override
  bool get isCloudConnected => true;

  @override
  String get backendLabel => 'Supabase Cloud (PostgreSQL)';

  @override
  Future<List<NailDesign>> fetchDesigns() async {
    final rows = await _client
        .from('designs')
        .select()
        .eq('is_active', true)
        .order('is_featured', ascending: false);
    return (rows as List)
        .map((e) => NailDesign.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<DesignAddon>> fetchAddons() async {
    final rows = await _client
        .from('design_addons')
        .select()
        .eq('is_active', true)
        .inFilter('category', ['art', 'retail']);
    return (rows as List)
        .map((e) => DesignAddon.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<Technician>> fetchTechnicians() async {
    final rows = await _client
        .from('technicians')
        .select()
        .eq('is_active', true)
        .order('rating', ascending: false);
    return (rows as List)
        .map((e) => Technician.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<List<Appointment>> fetchAppointments() async {
    final rows = await _client
        .from('appointments')
        .select('*, technicians(name)')
        .order('start_at', ascending: true);

    return (rows as List).map((raw) {
      final map = Map<String, dynamic>.from(raw as Map);
      final tech = map['technicians'] as Map?;
      return Appointment(
        id: map['id'].toString(),
        bookingCode: map['booking_code'].toString(),
        clientName: map['client_name'].toString(),
        clientWhatsapp: map['client_whatsapp'].toString(),
        clientNotes: map['client_notes']?.toString() ?? '',
        designTitle: map['design_title'].toString(),
        designImage: 'assets/images/glazed_pearl.jpg',
        technicianId: map['technician_id'].toString(),
        technicianName: tech?['name']?.toString() ?? 'Especialista',
        selectedLength: map['selected_length']?.toString() ?? 'M',
        hasRemoval: map['has_removal'] == true,
        selectedAddonLabels: (map['selected_addons'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        totalDurationMin: (map['total_duration_min'] as num).toInt(),
        totalPriceUsd: (map['total_price_usd'] as num).toDouble(),
        depositUsd: (map['deposit_usd'] as num).toDouble(),
        startAt: DateTime.parse(map['start_at'].toString()),
        endAt: DateTime.parse(map['end_at'].toString()),
        status: AppointmentStatusX.fromDb(map['status'].toString()),
      );
    }).toList();
  }

  @override
  Future<Appointment> createAppointment(Appointment appointment) async {
    final inserted = await _client
        .from('appointments')
        .insert({
          'booking_code': appointment.bookingCode,
          'client_name': appointment.clientName,
          'client_whatsapp': appointment.clientWhatsapp,
          'client_notes': appointment.clientNotes,
          'design_title': appointment.designTitle,
          'technician_id': appointment.technicianId,
          'selected_length': appointment.selectedLength,
          'has_removal': appointment.hasRemoval,
          'selected_addons': appointment.selectedAddonLabels,
          'total_duration_min': appointment.totalDurationMin,
          'total_price_usd': appointment.totalPriceUsd,
          'deposit_usd': appointment.depositUsd,
          'start_at': appointment.startAt.toUtc().toIso8601String(),
          'end_at': appointment.endAt.toUtc().toIso8601String(),
          'status': appointment.status.dbValue,
        })
        .select()
        .single();

    return Appointment(
      id: inserted['id'].toString(),
      bookingCode: appointment.bookingCode,
      clientName: appointment.clientName,
      clientWhatsapp: appointment.clientWhatsapp,
      clientNotes: appointment.clientNotes,
      designTitle: appointment.designTitle,
      designImage: appointment.designImage,
      technicianId: appointment.technicianId,
      technicianName: appointment.technicianName,
      selectedLength: appointment.selectedLength,
      hasRemoval: appointment.hasRemoval,
      selectedAddonLabels: appointment.selectedAddonLabels,
      totalDurationMin: appointment.totalDurationMin,
      totalPriceUsd: appointment.totalPriceUsd,
      depositUsd: appointment.depositUsd,
      startAt: appointment.startAt,
      endAt: appointment.endAt,
      status: appointment.status,
      isCustomInspo: appointment.isCustomInspo,
    );
  }

  @override
  Future<void> updateAppointmentStatus(
    String id,
    AppointmentStatus status,
  ) async {
    await _client
        .from('appointments')
        .update({'status': status.dbValue})
        .eq('id', id);
  }

  @override
  Future<NailDesign> createDesign(NailDesign design) async {
    final inserted = await _client
        .from('designs')
        .insert({
          'slug': design.slug,
          'title': design.title,
          'subtitle': design.subtitle,
          'style_tag': design.styleTag,
          'technique': design.technique,
          'art_level': design.artLevel,
          'base_duration_min': design.baseDurationMin,
          'base_price_usd': design.basePriceUsd,
          'image_url': design.imageAsset,
          'is_featured': design.isFeatured,
        })
        .select()
        .single();
    return NailDesign.fromMap(Map<String, dynamic>.from(inserted));
  }
}
