import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/theme/app_theme.dart';
import 'data/local_studio_repository.dart';
import 'data/studio_repository.dart';
import 'data/supabase_studio_repository.dart';
import 'state/studio_controller.dart';
import 'ui/screens/admin_studio_screen.dart';
import 'ui/screens/appointments_screen.dart';
import 'ui/screens/custom_inspo_screen.dart';
import 'ui/screens/lookbook_screen.dart';
import 'ui/widgets/mobile_shell.dart';

const String kSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String kSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  StudioRepository repository;
  if (kSupabaseUrl.isNotEmpty && kSupabaseAnonKey.isNotEmpty) {
    await Supabase.initialize(
      url: kSupabaseUrl,
      publishableKey: kSupabaseAnonKey,
    );
    repository = SupabaseStudioRepository(Supabase.instance.client);
  } else {
    repository = LocalStudioRepository();
  }

  final controller = StudioController(repository);
  await controller.init();

  runApp(ValStudioApp(controller: controller));
}

class ValStudioApp extends StatelessWidget {
  const ValStudioApp({super.key, required this.controller});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VAL STUDIO — Reserva por Diseño',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: MobileFirstShell(
        child: _HomeShell(controller: controller),
      ),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({required this.controller});

  final StudioController controller;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final pages = [
          LookbookScreen(
            controller: widget.controller,
            onOpenBookings: () => setState(() => _tabIndex = 2),
            onOpenAdmin: () => setState(() => _tabIndex = 3),
          ),
          CustomInspoScreen(controller: widget.controller),
          AppointmentsScreen(controller: widget.controller),
          AdminStudioScreen(controller: widget.controller),
        ];

        return Scaffold(
          body: IndexedStack(index: _tabIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            backgroundColor: ValColors.surface,
            indicatorColor: ValColors.blush,
            onDestinationSelected: (i) => setState(() => _tabIndex = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome),
                label: 'Lookbook',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_a_photo_outlined),
                selectedIcon: Icon(Icons.add_a_photo),
                label: 'Tu Inspo',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Mis Citas',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Estudio',
              ),
            ],
          ),
        );
      },
    );
  }
}
