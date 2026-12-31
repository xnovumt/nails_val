import '../domain/models/addon.dart';
import '../domain/models/appointment.dart';
import '../domain/models/nail_design.dart';
import '../domain/models/technician.dart';

class StudioSeed {
  static const List<NailDesign> designs = [
    NailDesign(
      id: 'd-glazed',
      slug: 'glazed-pearl',
      title: 'Glazed Donut Pearl',
      subtitle:
          'Acabado perla translúcido efecto espejo suave sobre base lechosa.',
      styleTag: 'Minimalista',
      technique: 'Soft Gel',
      artLevel: 2,
      baseDurationMin: 75,
      basePriceUsd: 105000,
      imageAsset: 'assets/images/glazed_pearl.jpg',
      isFeatured: true,
    ),
    NailDesign(
      id: 'd-french',
      slug: 'micro-french-coquette',
      title: 'Micro French Coquette',
      subtitle:
          'Francesa ultrafina con detalle de micro-perla en dedo anular.',
      styleTag: 'Coquette',
      technique: 'Rubber Base',
      artLevel: 1,
      baseDurationMin: 65,
      basePriceUsd: 75000,
      imageAsset: 'assets/images/micro_french.jpg',
    ),
    NailDesign(
      id: 'd-aura',
      slug: 'blush-aura-chrome',
      title: 'Blush Aura Chrome',
      subtitle:
          'Difuminado aura rosa empolvado sellado con polvo chrome espejo.',
      styleTag: 'Chrome',
      technique: 'Soft Gel',
      artLevel: 2,
      baseDurationMin: 85,
      basePriceUsd: 120000,
      imageAsset: 'assets/images/blush_aura.jpg',
    ),
    NailDesign(
      id: 'd-3d',
      slug: 'sculpted-3d-gold',
      title: 'Sculpted 3D & Gold Leaf',
      subtitle:
          'Relieve cristalino 3D esculpido a mano con hoja de oro 24k.',
      styleTag: '3D',
      technique: 'Gel-X',
      artLevel: 3,
      baseDurationMin: 105,
      basePriceUsd: 155000,
      imageAsset: 'assets/images/sculpted_3d.jpg',
    ),
    NailDesign(
      id: 'd-bridal',
      slug: 'bridal-milk-bath',
      title: 'Bridal Milk Bath',
      subtitle:
          'Efecto baño de leche con flores secas encapsuladas para eventos.',
      styleTag: 'Novia',
      technique: 'Soft Gel',
      artLevel: 2,
      baseDurationMin: 90,
      basePriceUsd: 130000,
      imageAsset: 'assets/images/bridal_milk.jpg',
    ),
    NailDesign(
      id: 'd-velvet',
      slug: 'velvet-cat-eye',
      title: 'Velvet Cat-Eye Rose',
      subtitle:
          'Efecto magnético aterciopelado champagne rose con brillo 360°.',
      styleTag: 'Cat-Eye',
      technique: 'Rubber Base',
      artLevel: 2,
      baseDurationMin: 75,
      basePriceUsd: 88000,
      imageAsset: 'assets/images/velvet_cat_eye.jpg',
    ),
  ];

  static const List<DesignAddon> addons = [
    DesignAddon(
      code: 'chrome',
      label: 'Efecto Chrome',
      category: 'art',
      extraDurationMin: 15,
      extraPriceUsd: 18000,
    ),
    DesignAddon(
      code: 'accent_3d',
      label: 'Acento 3D',
      category: 'art',
      extraDurationMin: 20,
      extraPriceUsd: 25000,
    ),
    DesignAddon(
      code: 'encapsulated',
      label: 'Encapsulado',
      category: 'art',
      extraDurationMin: 15,
      extraPriceUsd: 22000,
    ),
    DesignAddon(
      code: 'cuticle_oil',
      label: 'Aceite de Cutícula (Llevar)',
      category: 'retail',
      extraDurationMin: 0,
      extraPriceUsd: 24000,
    ),
  ];

  static const List<Technician> technicians = [
    Technician(
      id: 't-val',
      name: 'Valentina R.',
      specialty: 'Directora · Soft Gel & Editorial 3D',
      supportedStyles: [
        'Minimalista',
        'Coquette',
        'Chrome',
        '3D',
        'Novia',
        'Cat-Eye',
      ],
      workStartHour: 9,
      workEndHour: 19,
      rating: 5.0,
    ),
    Technician(
      id: 't-cam',
      name: 'Camila M.',
      specialty: 'Especialista · Chrome & Cat-Eye',
      supportedStyles: ['Minimalista', 'Chrome', 'Cat-Eye', 'Coquette'],
      workStartHour: 10,
      workEndHour: 20,
      rating: 4.9,
    ),
    Technician(
      id: 't-sof',
      name: 'Sofía L.',
      specialty: 'Especialista · Novias & Rubber Base',
      supportedStyles: ['Minimalista', 'Coquette', 'Novia'],
      workStartHour: 9,
      workEndHour: 18,
      rating: 4.9,
    ),
  ];

  static List<Appointment> initialAppointments() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final slot1Start = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 10, 0);
    final slot2Start = DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 14, 0);

    return [
      Appointment(
        id: 'appt-seed-1',
        bookingCode: 'VAL-1042',
        clientName: 'Mariana Torres',
        clientWhatsapp: '+57 300 555 0192',
        clientNotes: 'Prefiere punta almendrada suave.',
        designTitle: 'Glazed Donut Pearl',
        designImage: 'assets/images/glazed_pearl.jpg',
        technicianId: 't-val',
        technicianName: 'Valentina R.',
        selectedLength: 'M',
        hasRemoval: true,
        selectedAddonLabels: const ['Efecto Chrome'],
        totalDurationMin: 120,
        totalPriceUsd: 158000,
        depositUsd: 40000,
        startAt: slot1Start,
        endAt: slot1Start.add(const Duration(minutes: 120)),
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'appt-seed-2',
        bookingCode: 'VAL-1043',
        clientName: 'Laura Gómez',
        clientWhatsapp: '+57 312 555 0144',
        clientNotes: '',
        designTitle: 'Micro French Coquette',
        designImage: 'assets/images/micro_french.jpg',
        technicianId: 't-sof',
        technicianName: 'Sofía L.',
        selectedLength: 'S',
        hasRemoval: false,
        selectedAddonLabels: const [],
        totalDurationMin: 65,
        totalPriceUsd: 75000,
        depositUsd: 25000,
        startAt: slot2Start,
        endAt: slot2Start.add(const Duration(minutes: 65)),
        status: AppointmentStatus.confirmed,
      ),
    ];
  }
}
