import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:val_studio/data/local_studio_repository.dart';
import 'package:val_studio/data/studio_seed.dart';
import 'package:val_studio/domain/models/addon.dart';
import 'package:val_studio/domain/models/appointment.dart';
import 'package:val_studio/domain/services/pricing_duration_calculator.dart';
import 'package:val_studio/domain/services/slot_engine.dart';
import 'package:val_studio/main.dart';
import 'package:val_studio/state/studio_controller.dart';

void main() {
  group('PricingDurationCalculator', () {
    test('calculates exact COP values for Glazed Donut Pearl (M + Removal)',
        () {
      final design = StudioSeed.designs.first; // 75 min, $105.000 COP
      final quote = PricingDurationCalculator.calculate(
        design: design,
        length: NailLength.m, // +10 min, +$15.000
        hasRemoval: true, // +20 min, +$20.000
        selectedAddons: const [],
      );

      expect(quote.totalDurationMin, 105); // 1h 45min
      expect(quote.formattedDuration, '1h 45min');
      expect(quote.totalPriceUsd, 140000.0);
      expect(quote.formattedPrice, '\$140.000 COP');
      expect(quote.depositUsd, 35000.0);
    });

    test('adds art and retail addons accurately in COP', () {
      final design = StudioSeed.designs.first;
      final chrome = StudioSeed.addons.firstWhere((a) => a.code == 'chrome');
      final oil = StudioSeed.addons.firstWhere((a) => a.code == 'cuticle_oil');

      final quote = PricingDurationCalculator.calculate(
        design: design,
        length: NailLength.l, // +25m, +$30.000
        hasRemoval: false,
        selectedAddons: [chrome, oil], // +15m, +$42.000
      );

      expect(quote.totalDurationMin, 75 + 25 + 15);
      expect(quote.totalPriceUsd, 105000 + 30000 + 18000 + 24000);
      expect(quote.depositUsd, 45000.0);
    });
  });

  group('SlotEngine', () {
    test('excludes overlapping slots and respects style compatibility', () {
      final date = DateTime(2027, 1, 15);
      final tech = StudioSeed.technicians.first; // 09:00 - 19:00
      final blocked = Appointment(
        id: 'b1',
        bookingCode: 'VAL-1',
        clientName: 'Test',
        clientWhatsapp: '123',
        clientNotes: '',
        designTitle: 'Test',
        designImage: 'assets/images/glazed_pearl.jpg',
        technicianId: tech.id,
        technicianName: tech.name,
        selectedLength: 'M',
        hasRemoval: false,
        selectedAddonLabels: const [],
        totalDurationMin: 120,
        totalPriceUsd: 50,
        depositUsd: 15,
        startAt: DateTime(2027, 1, 15, 10, 0),
        endAt: DateTime(2027, 1, 15, 12, 0),
        status: AppointmentStatus.confirmed,
      );

      final slots = SlotEngine.generateAvailableSlots(
        date: date,
        durationMin: 90,
        technicians: [tech],
        existingAppointments: [blocked],
        requiredStyleTag: '3D',
        nowOverride: DateTime(2027, 1, 14, 12, 0),
      );

      // 09:00-10:30 overlaps with 10:00-12:00 -> must NOT appear
      expect(
        slots.any((s) => s.startAt == DateTime(2027, 1, 15, 9, 0)),
        isFalse,
      );
      // 12:00-13:30 starts right when blocked ends -> MUST appear
      expect(
        slots.any((s) => s.startAt == DateTime(2027, 1, 15, 12, 0)),
        isTrue,
      );
    });
  });

  testWidgets('VAL STUDIO renders hero configurator and updates live price',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final controller = StudioController(LocalStudioRepository());
    await controller.init();

    await tester.pumpWidget(ValStudioApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('VAL STUDIO'), findsOneWidget);
    expect(find.text('1h 45min · \$140.000 COP'), findsOneWidget);
    expect(find.byKey(const Key('book_hero_cta')), findsOneWidget);

    // Tap Length L -> should increase time & price live
    await tester.ensureVisible(find.text('L').first);
    await tester.tap(find.text('L').first);
    await tester.pumpAndSettle();

    expect(find.text('2h · \$155.000 COP'), findsOneWidget);
  });
}
