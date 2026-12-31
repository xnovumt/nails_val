import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/cop_formatter.dart';
import '../../domain/models/addon.dart';
import '../../domain/models/appointment.dart';
import '../../domain/models/technician.dart';
import '../../domain/services/pricing_duration_calculator.dart';
import '../../domain/services/slot_engine.dart';
import '../../state/studio_controller.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.controller,
    required this.designTitle,
    required this.designImage,
    required this.styleTag,
    required this.selectedLength,
    required this.hasRemoval,
    required this.addonLabels,
    required this.quote,
    this.isCustomInspo = false,
  });

  final StudioController controller;
  final String designTitle;
  final String designImage;
  final String? styleTag;
  final NailLength selectedLength;
  final bool hasRemoval;
  final List<String> addonLabels;
  final QuoteBreakdown quote;
  final bool isCustomInspo;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late DateTime _selectedDate;
  Technician? _selectedTechnician;
  TimeSlot? _selectedSlot;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now().add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whatsappCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final compatibleTechs = widget.controller.technicians
        .where((t) =>
            widget.styleTag == null || t.supportsStyle(widget.styleTag!))
        .toList();

    final slots = widget.controller.getSlotsForDate(
      date: _selectedDate,
      durationMin: widget.quote.totalDurationMin,
      styleTag: widget.styleTag,
      specificTechnician: _selectedTechnician,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Agenda Inteligente')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            // Quote Summary Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ValColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: ValColors.border),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      widget.designImage,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.designTitle, style: textTheme.titleMedium),
                        const SizedBox(height: 3),
                        Text(
                          'Largo ${widget.selectedLength.code}'
                          '${widget.hasRemoval ? ' · Con retiro' : ''}'
                          '${widget.addonLabels.isNotEmpty ? ' · ${widget.addonLabels.join(', ')}' : ''}',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bloque exacto: ${widget.quote.formattedDuration} · Total ${widget.quote.formattedPrice}',
                          style: textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ValColors.espresso,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('1. Especialista compatible', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ChoiceChip(
                    label: const Text('Cualquiera disponible'),
                    selected: _selectedTechnician == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _selectedTechnician = null;
                      _selectedSlot = null;
                    }),
                  ),
                  const SizedBox(width: 8),
                  for (final tech in compatibleTechs) ...[
                    ChoiceChip(
                      label: Text('${tech.name} ★ ${tech.rating}'),
                      selected: _selectedTechnician?.id == tech.id,
                      showCheckmark: false,
                      onSelected: (_) => setState(() {
                        _selectedTechnician = tech;
                        _selectedSlot = null;
                      }),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('2. Elige tu día', style: textTheme.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 14,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final date = DateTime.now().add(Duration(days: index));
                  final isSelected = date.year == _selectedDate.year &&
                      date.month == _selectedDate.month &&
                      date.day == _selectedDate.day;
                  final weekday = DateFormat('EEE').format(date);
                  return InkWell(
                    onTap: () => setState(() {
                      _selectedDate = date;
                      _selectedSlot = null;
                    }),
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 60,
                      decoration: BoxDecoration(
                        color:
                            isSelected ? ValColors.espresso : ValColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: ValColors.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekday.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              color: isSelected
                                  ? Colors.white70
                                  : ValColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${date.day}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : ValColors.espresso,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '3. Horarios donde cabe tu bloque (${widget.quote.formattedDuration})',
              style: textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            if (slots.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: ValColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'No hay bloques libres para esa duración en este día. Prueba otro día o especialista.',
                ),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: slots.take(12).map((slot) {
                  final selected = _selectedSlot?.startAt == slot.startAt &&
                      _selectedSlot?.technician.id == slot.technician.id;
                  return ChoiceChip(
                    selected: selected,
                    showCheckmark: false,
                    label: Text(
                      '${slot.formattedStart} · ${slot.technician.name.split(' ').first}',
                    ),
                    onSelected: (_) => setState(() => _selectedSlot = slot),
                  );
                }).toList(),
              ),
            const SizedBox(height: 22),
            Text('4. Tus datos para confirmar', style: textTheme.titleMedium),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
              validator: (v) =>
                  (v == null || v.trim().length < 2) ? 'Ingresa tu nombre' : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _whatsappCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'WhatsApp (para recordatorio)',
                hintText: '+57 300 000 0000',
              ),
              validator: (v) => (v == null || v.trim().length < 7)
                  ? 'Ingresa un WhatsApp válido'
                  : null,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notas o alergias (opcional)',
                hintText: 'Ej. Prefiero punta almendrada corta',
              ),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: _submitting ? null : _submit,
              child: _submitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Confirmar cita · Seña ${widget.quote.formattedDeposit}',
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona un horario disponible.')),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    try {
      final appt = await widget.controller.confirmBooking(
        clientName: _nameCtrl.text,
        clientWhatsapp: _whatsappCtrl.text,
        clientNotes: _notesCtrl.text,
        designTitle: widget.designTitle,
        designImage: widget.designImage,
        slot: _selectedSlot!,
        length: widget.selectedLength,
        removal: widget.hasRemoval,
        addonLabels: widget.addonLabels,
        quote: widget.quote,
        isCustomInspo: widget.isCustomInspo,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BookingReceiptScreen(appointment: appt),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class BookingReceiptScreen extends StatelessWidget {
  const BookingReceiptScreen({super.key, required this.appointment});

  final Appointment appointment;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dateStr = DateFormat('dd/MM/yyyy · hh:mm a').format(appointment.startAt);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: ValColors.blush,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  size: 38,
                  color: ValColors.espresso,
                ),
              ),
              const SizedBox(height: 18),
              Text('¡Cita reservada!', style: textTheme.headlineMedium),
              const SizedBox(height: 6),
              Text(
                'Código ${appointment.bookingCode} · Seña ${CopFormatter.format(appointment.depositUsd, withCurrency: true)} asegurada',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: ValColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: ValColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RowInfo('Diseño', appointment.designTitle),
                    _RowInfo('Fecha y hora', dateStr),
                    _RowInfo('Especialista', appointment.technicianName),
                    _RowInfo('Duración exacta', '${appointment.totalDurationMin} min'),
                    _RowInfo(
                      'Total / Seña',
                      '${CopFormatter.format(appointment.totalPriceUsd)} / ${CopFormatter.format(appointment.depositUsd, withCurrency: true)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                onPressed: () async {
                  final msg = Uri.encodeComponent(
                    'Hola VAL STUDIO! Confirmé mi cita ${appointment.bookingCode} '
                    'para "${appointment.designTitle}" el $dateStr con ${appointment.technicianName}.',
                  );
                  final uri = Uri.parse('https://wa.me/?text=$msg');
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.chat_bubble_outline_rounded),
                label: const Text('Enviar comprobante por WhatsApp'),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Volver al Lookbook'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowInfo extends StatelessWidget {
  const _RowInfo(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 13.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
