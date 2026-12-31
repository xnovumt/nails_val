import 'package:flutter/foundation.dart';

import '../data/studio_repository.dart';
import '../domain/models/addon.dart';
import '../domain/models/appointment.dart';
import '../domain/models/nail_design.dart';
import '../domain/models/technician.dart';
import '../domain/services/pricing_duration_calculator.dart';
import '../domain/services/slot_engine.dart';

class StudioController extends ChangeNotifier {
  StudioController(this._repository);

  final StudioRepository _repository;

  bool isLoading = true;
  String? errorMessage;

  List<NailDesign> designs = [];
  List<DesignAddon> addons = [];
  List<Technician> technicians = [];
  List<Appointment> appointments = [];

  // Lookbook filter state
  String searchQuery = '';
  String selectedStyle = 'Todos';

  // Active design configurator state (Hero & Detail)
  NailDesign? activeDesign;
  NailLength selectedLength = NailLength.m;
  bool hasRemoval = true;
  final Set<String> selectedAddonCodes = <String>{};

  bool get isCloudConnected => _repository.isCloudConnected;
  String get backendLabel => _repository.backendLabel;

  List<String> get availableStyles => const [
        'Todos',
        'Minimalista',
        'Coquette',
        'Chrome',
        '3D',
        'Novia',
        'Cat-Eye',
      ];

  List<NailDesign> get filteredDesigns {
    return designs.where((d) {
      final matchesStyle =
          selectedStyle == 'Todos' || d.styleTag == selectedStyle;
      final q = searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          d.title.toLowerCase().contains(q) ||
          d.technique.toLowerCase().contains(q) ||
          d.styleTag.toLowerCase().contains(q);
      return matchesStyle && matchesSearch;
    }).toList();
  }

  List<DesignAddon> get selectedAddons =>
      addons.where((a) => selectedAddonCodes.contains(a.code)).toList();

  QuoteBreakdown get activeQuote {
    final design = activeDesign ??
        (designs.isNotEmpty
            ? designs.first
            : const NailDesign(
                id: 'fallback',
                slug: 'glazed-pearl',
                title: 'Glazed Donut Pearl',
                subtitle: '',
                styleTag: 'Minimalista',
                technique: 'Soft Gel',
                artLevel: 2,
                baseDurationMin: 75,
                basePriceUsd: 105000,
                imageAsset: 'assets/images/glazed_pearl.jpg',
              ));
    return PricingDurationCalculator.calculate(
      design: design,
      length: selectedLength,
      hasRemoval: hasRemoval,
      selectedAddons: selectedAddons,
    );
  }

  int get activeBookingsCount =>
      appointments.where((a) => a.blocksSchedule).length;

  Future<void> init() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.fetchDesigns(),
        _repository.fetchAddons(),
        _repository.fetchTechnicians(),
        _repository.fetchAppointments(),
      ]);
      designs = results[0] as List<NailDesign>;
      addons = results[1] as List<DesignAddon>;
      technicians = results[2] as List<Technician>;
      appointments = results[3] as List<Appointment>;
      if (designs.isNotEmpty) {
        activeDesign = designs.firstWhere(
          (d) => d.isFeatured,
          orElse: () => designs.first,
        );
      }
    } catch (e) {
      errorMessage = 'No se pudo cargar el catálogo: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String value) {
    searchQuery = value;
    notifyListeners();
  }

  void setSelectedStyle(String style) {
    selectedStyle = style;
    notifyListeners();
  }

  void selectDesign(NailDesign design) {
    activeDesign = design;
    selectedLength = NailLength.m;
    hasRemoval = false;
    selectedAddonCodes.clear();
    notifyListeners();
  }

  void setLength(NailLength length) {
    selectedLength = length;
    notifyListeners();
  }

  void setHasRemoval(bool value) {
    hasRemoval = value;
    notifyListeners();
  }

  void toggleAddon(String code) {
    if (selectedAddonCodes.contains(code)) {
      selectedAddonCodes.remove(code);
    } else {
      selectedAddonCodes.add(code);
    }
    notifyListeners();
  }

  List<TimeSlot> getSlotsForDate({
    required DateTime date,
    required int durationMin,
    String? styleTag,
    Technician? specificTechnician,
  }) {
    return SlotEngine.generateAvailableSlots(
      date: date,
      durationMin: durationMin,
      technicians: technicians,
      existingAppointments: appointments,
      requiredStyleTag: styleTag,
      specificTechnician: specificTechnician,
    );
  }

  Future<Appointment> confirmBooking({
    required String clientName,
    required String clientWhatsapp,
    required String clientNotes,
    required String designTitle,
    required String designImage,
    required TimeSlot slot,
    required NailLength length,
    required bool removal,
    required List<String> addonLabels,
    required QuoteBreakdown quote,
    bool isCustomInspo = false,
  }) async {
    final codeNum = 1050 + appointments.length;
    final appt = Appointment(
      id: 'appt-${DateTime.now().millisecondsSinceEpoch}',
      bookingCode: 'VAL-$codeNum',
      clientName: clientName.trim(),
      clientWhatsapp: clientWhatsapp.trim(),
      clientNotes: clientNotes.trim(),
      designTitle: designTitle,
      designImage: designImage,
      technicianId: slot.technician.id,
      technicianName: slot.technician.name,
      selectedLength: length.code,
      hasRemoval: removal,
      selectedAddonLabels: addonLabels,
      totalDurationMin: quote.totalDurationMin,
      totalPriceUsd: quote.totalPriceUsd,
      depositUsd: quote.depositUsd,
      startAt: slot.startAt,
      endAt: slot.endAt,
      status: AppointmentStatus.confirmed,
      isCustomInspo: isCustomInspo,
    );

    final saved = await _repository.createAppointment(appt);
    appointments = [saved, ...appointments];
    notifyListeners();
    return saved;
  }

  Future<void> updateAppointmentStatus(
    String id,
    AppointmentStatus status,
  ) async {
    await _repository.updateAppointmentStatus(id, status);
    appointments = appointments
        .map((a) => a.id == id ? a.copyWith(status: status) : a)
        .toList();
    notifyListeners();
  }

  Future<void> addCustomCatalogDesign({
    required String title,
    required String subtitle,
    required String styleTag,
    required String technique,
    required int artLevel,
    required int baseDurationMin,
    required double basePriceUsd,
  }) async {
    final slug = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final design = NailDesign(
      id: 'd-${DateTime.now().millisecondsSinceEpoch}',
      slug: '$slug-${DateTime.now().millisecond}',
      title: title.trim(),
      subtitle: subtitle.trim(),
      styleTag: styleTag,
      technique: technique,
      artLevel: artLevel,
      baseDurationMin: baseDurationMin,
      basePriceUsd: basePriceUsd,
      imageAsset: 'assets/images/glazed_pearl.jpg',
    );
    final saved = await _repository.createDesign(design);
    designs = [saved, ...designs];
    notifyListeners();
  }
}
