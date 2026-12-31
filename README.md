# VAL STUDIO — Lookbook Comprable & Configurador Visual (Flutter Web + Mobile + Supabase)

Aplicación **Mobile First** construida en **Flutter** (compila para **Android** y **Web** desde una sola base de código) que implementa el modelo **Opción 1: Reserva por Diseño**, resolviendo el desajuste entre inspiración, duración real y precio en estudios de uñas.

---

## Estructura del Proyecto

```text
nails_val/
├── RAZONAMIENTO_INVESTIGACION.md   # Investigación de mercado y selección del Top 3
├── MEMORIA_PROYECTO.md             # Memoria viva de decisiones y avances
├── mockups/                        # Mockups visuales del Top 3
├── supabase/
│   └── schema.sql                  # Tablas, RLS, seed y función RPC anti-solapamientos
└── val_studio/                     # Aplicación Flutter (Android + Web)
    ├── assets/images/              # 6 fotografías editoriales del Lookbook
    ├── lib/
    │   ├── core/theme/             # Paleta editorial VAL STUDIO y tipografía
    │   ├── domain/
    │   │   ├── models/             # NailDesign, DesignAddon, Technician, Appointment
    │   │   └── services/           # PricingDurationCalculator y SlotEngine
    │   ├── data/                   # StudioRepository + Local + Supabase
    │   ├── state/                  # StudioController (manejo de estado reactivo)
    │   ├── ui/
    │   │   ├── widgets/            # MobileFirstShell y DesignHeroConfigurator
    │   │   └── screens/            # Lookbook, CustomInspo, Booking, Appointments, Admin
    │   └── main.dart               # Arranque automático Local / Supabase Cloud
    └── test/widget_test.dart       # Pruebas unitarias y de widgets
```

---

## Cómo ejecutar la app

### 1. En Web (Microsoft Edge / navegador)
```powershell
cd val_studio
flutter run -d edge
```

### 2. En tu celular Android físico (por cable USB)
1. Activa **Depuración USB** en tu celular Android y conéctalo al PC.
2. Ejecuta:
```powershell
cd val_studio
flutter run
```
También ya tienes el APK compilado listo para instalar en:
`val_studio/build/app/outputs/flutter-apk/app-debug.apk`

---

## Cómo conectar tu Supabase (2 minutos)

La app funciona **100% sin configuración previa** en **Modo Local** (con persistencia en el dispositivo). Cuando quieras conectarla a tu base de datos real en Supabase:

1. Abre tu proyecto en **Supabase → SQL Editor → New Query**.
2. Pega y ejecuta el archivo completo [`supabase/schema.sql`](supabase/schema.sql).
3. Ejecuta Flutter pasando tu URL y tu clave pública (*Publishable / Anon Key*):
```powershell
cd val_studio
flutter run -d edge `
  --dart-define=SUPABASE_URL=https://TU_PROYECTO.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=TU_PUBLISHABLE_KEY
```
La app detectará automáticamente las credenciales y cambiará del **Modo Local** a **Supabase Cloud (PostgreSQL)**.

---

## Guía rápida para aprender Flutter con este proyecto

- **Widgets y Diseño Editorial:** revisa `lib/core/theme/app_theme.dart` y `lib/ui/widgets/design_hero_configurator.dart`.
- **Responsive Mobile-First:** revisa `lib/ui/widgets/mobile_shell.dart` (`LayoutBuilder`).
- **Estado Reactivo:** revisa `lib/state/studio_controller.dart` (`ChangeNotifier`) y cómo se conecta con `ListenableBuilder` en `lib/main.dart`.
- **Lógica de Negocio Pura (Testeable):** revisa `lib/domain/services/pricing_duration_calculator.dart` y `lib/domain/services/slot_engine.dart`.
- **Pruebas Automatizadas:** revisa `test/widget_test.dart` y corre `flutter test`.
