# Memoria del Proyecto — `nails_val`

> Archivo vivo de memoria del proyecto. Registrar aquí decisiones cerradas, contexto del negocio, arquitectura acordada y próximos pasos.

---

## 1. Visión y Objetivo del Proyecto
- **Tipo de negocio:** Estudio de estética especializado en uñas (*nail studio*).
- **Premisa estratégica:** Implementar un modelo web/software **ya validado en el mercado** (comprobado en ingresos, ventas, retención y exposición), adaptado para resolver un **problema real y concreto** de un estudio de uñas.
- **Principio rector de diseño:** **Mobile First** (optimizado para uso con una mano, carga ultrarrápida desde Instagram/TikTok/WhatsApp y experiencia tipo app/PWA).

## 2. Hallazgos Clave Validados (Resumen Ejecutivo)
- **Mercado global validado:** GlossGenius (~$200M ARR), Fresha (~$140M+ ARR), Vagaro (~$100M+ ARR), Booksy y Boulevard prueban que la monetización real viene de: (1) reserva móvil sin fricción (<90s), (2) pagos/anticipos embebidos anti no-show, (3) recurrencia/membresías y (4) adquisición/retención automatizada.
- **Referentes directos de uñas:** Paintbox (lookbook comprable), MiniLuxe (membresías + higiene visible), Chillhouse (servicios + retail *press-ons*), Sundays Studio (suscripciones).
- **Dolores críticos detectados:**
  1. Desajuste entre foto de inspiración, precio y tiempo real en agenda.
  2. No-shows sin anticipo (horas perdidas irrecuperables).
  3. Abandono >50% en tráfico Instagram/TikTok cuando la reserva depende de DMs manuales.
  4. Horas muertas entre semana vs. saturación en fines de semana.
  5. Pérdida de clientas en el ciclo natural de retoque (cada 2–4 semanas).

## 3. Top 3 Opciones de Negocio Seleccionadas
1. **Lookbook Comprable & Configurador Visual ("Reserva por Diseño"):** Catálogo visual editorial que calcula duración y precio exacto según técnica, largo, retiro y nivel de Nail Art antes de mostrar horarios y cobrar seña.
2. **Nail Club + Motor de Turnos Flash ("Suscripción & Yield Management"):** Membresías mensuales con créditos, tarjeta digital en Apple/Google Wallet con recordatorio automático a los 21 días y llenado inteligente de horas muertas / cancelaciones vía lista de espera.
3. **Estudio Social-First ("Del Reel a la Cita Pagada + Bucle Viral"):** Micro-app tipo Link-in-Bio optimizada para tráfico de Instagram/TikTok, doble ruta (reserva express 60s con anticipo o WhatsApp pre-estructurado), deep links por diseño y sistema de referidos dobles (*Give & Get*).

## 4. Artefactos Generados
- `RAZONAMIENTO_INVESTIGACION.md`: Investigación completa, tabla comparativa y desglose conceptual, narrativo y técnico del Top 3.
- `MEMORIA_PROYECTO.md`: Este archivo de memoria persistente.
- `README.md`: Guía de ejecución Web/Android, conexión a Supabase y ruta de aprendizaje Flutter.
- `supabase/schema.sql`: Esquema PostgreSQL completo (6 tablas, RLS, seed y función RPC `get_available_slots`).
- `val_studio/`: Aplicación Flutter completa (Android + Web) con 6 fotografías editoriales propias, motor de cotización en vivo, agenda inteligente anti-solapamientos, flujo "Sube tu Inspo", Mis Citas y Panel del Estudio.
- Compilaciones verificadas:
  - Web producción: `val_studio/build/web/`
  - Android APK: `val_studio/build/app/outputs/flutter-apk/app-debug.apk`
- Mockups visuales Mobile-First del Top 3:
  - `mockups/opcion1_lookbook_configurador.jpg`
  - `mockups/opcion2_nail_club_turnos_flash.jpg`
  - `mockups/opcion3_social_first_bucle_viral.jpg`

## 5. Estado Actual y Decisiones Pendientes
- [x] Investigación profunda de modelos validados de mercado.
- [x] Creación de archivo de razonamiento (`RAZONAMIENTO_INVESTIGACION.md`).
- [x] Creación de archivo de memoria (`MEMORIA_PROYECTO.md`).
- [x] Selección del Top 3 y generación de mockups ilustrativos Mobile First.
- [x] **Opción elegida:** Opción 1 — **VAL STUDIO (Lookbook Comprable & Configurador Visual / "Reserva por Diseño")**.
- [x] **Tecnología elegida:** **Flutter** (Android + Web) + **Supabase (PostgreSQL)**.
- [x] **Entorno completo instalado:** `Flutter 3.50.4 (stable)`, `Dart 3.14.4`, `Android SDK (platform-tools, android-35/36, build-tools, CMake)` y extensiones VS Code.
- [x] **Implementación completa y verificada:** `flutter analyze` (0 issues), `flutter test` (4/4 pasando), `flutter build web --release` (`OK`) y `flutter build apk --debug` (`OK`).
- [x] **Desplegado en producción (Vercel):** https://nailsval.vercel.app (repo `xnovumt/nails_val`, commit `462d904`, `READY`).
- [ ] **Pendiente opcional:** Desactivar Vercel Authentication si se requiere acceso público sin login en `*.vercel.app`, y conectar credenciales de Supabase (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) en Vercel Environment Variables.

## 6. Historial de Decisiones
- **2026-12-30:** Inicio del proyecto `nails_val`. Investigación de mercado completada y Top 3 estructurado con enfoque Mobile First.
- **2026-12-30:** Usuario selecciona **Opción 1 (VAL STUDIO)** y define **Flutter** como framework principal.
- **2026-12-30:** Instalación completa de Flutter SDK + Android SDK CLI y construcción integral de `val_studio` + `supabase/schema.sql`, verificado para Web y Android APK.
- **2026-12-30:** Despliegue en producción en Vercel (`https://nailsval.vercel.app`) y migración de todo el tarifario a Pesos Colombianos (COP) basado en precios reales de mercado en Colombia.
