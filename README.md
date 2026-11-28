# GestoPago Frontend - Plataforma Transaccional Web y Móvil (Flutter & Dart)

Solución tecnológica integral multiplataforma desarrollada en **Flutter y Dart** que consume y unifica los servicios bancarios y transaccionales del backend de **GestoPago**. Permite que un usuario pueda acceder con las mismas credenciales tanto desde la **aplicación web** como desde la **aplicación móvil**, garantizando total paridad de funcionalidades, seguridad, validación de referencias, flujo transaccional con 2FA y consulta de historial.

---

## 1. Arquitectura del Proyecto

El frontend implementa una **Arquitectura Limpia por Capas** basada en separación de responsabilidades y gestión reactiva del estado con **Provider**:

```
frotend/
├── android/                        # Configuración nativa para despliegue móvil Android
├── web/                            # Configuración nativa para despliegue Web responsivo (PWA)
├── pubspec.yaml                    # Dependencias y configuración del proyecto Flutter
├── lib/
│   ├── main.dart                   # Punto de entrada, proveedores globales y watchdog de inactividad
│   ├── core/
│   │   ├── constants/
│   │   │   ├── api_constants.dart  # URLs base (Web / Emulador / Dispositivo), endpoints y headers
│   │   │   ├── app_colors.dart     # Paleta de colores dark fintech (Slate, Sky, Emerald)
│   │   │   └── app_theme.dart      # Tema Material 3 adaptativo con tipografía Inter
│   │   └── utils/
│   │       ├── formatters.dart     # Formateo de moneda ($ MXN), fechas y enmascaramiento de datos
│   │       ├── validators.dart     # Validaciones de formularios, teléfono a 10 dígitos y referencias
│   │       └── provider_logos.dart # Mapeo de logotipos oficiales (CFE, Telcel, Izzi, Movistar, etc.)
│   ├── data/
│   │   ├── models/                 # DTOs de serialización/deserialización JSON
│   │   │   ├── user_model.dart
│   │   │   ├── product_model.dart
│   │   │   ├── account_model.dart
│   │   │   ├── payment_request_model.dart
│   │   │   ├── payment_response_model.dart
│   │   │   └── transaction_record_model.dart
│   │   └── services/               # Consumo de servicios REST y persistencia
│   │       ├── api_client.dart     # Cliente HTTP con intercepción de errores semánticos (400, 404, 422, 504)
│   │       ├── auth_service.dart   # Servicio de autenticación (/api/v1/auth/login)
│   │       ├── product_service.dart# Consulta dinámica del catálogo (/api/v1/productos)
│   │       ├── account_service.dart# Consulta de cuenta y saldo (/cuentas/{id}/saldo)
│   │       ├── payment_service.dart# Procesamiento transaccional de pagos (/api/v1/pagos)
│   │       └── storage_service.dart# Persistencia segura de sesión e historial (SharedPreferences)
│   ├── providers/                  # Capa de Estado y Lógica de Negocio (ChangeNotifier)
│   │   ├── auth_provider.dart      # Sesión de usuario, temporizador de 5 minutos y saldo activo
│   │   ├── catalog_provider.dart   # Catálogo dinámico, búsqueda en vivo y filtros por categoría
│   │   ├── payment_provider.dart   # Flujo de pago en 2 fases (Desafío OTP 2FA + Confirmación)
│   │   └── history_provider.dart   # Historial por usuario y detalle de tickets digitales
│   └── presentation/               # Interfaz de Usuario y Componentes Visuales
│       ├── widgets/
│       │   ├── responsive_layout.dart    # Adaptabilidad Web Desktop / Tablet / Móvil
│       │   ├── provider_logo_widget.dart # Logotipo con caché y respaldo de marca
│       │   ├── digital_ticket_widget.dart# Comprobante / Tirilla digital estilo financiero
│       │   ├── custom_text_field.dart    # Campos de entrada reutilizables
│       │   └── status_badge.dart         # Badges de estado (EXITOSA, PENDIENTE, RECHAZADA)
│       └── screens/
│           ├── login_screen.dart         # Inicio de sesión seguro con botón de credenciales demo
│           ├── home_screen.dart          # Contenedor principal con NavigationRail (Web) y NavigationBar (Móvil)
│           ├── catalog_screen.dart       # Catálogo con logotipos, búsqueda y tarjetas de pago
│           ├── reference_validation_screen.dart # Consulta y validación estricta de referencias
│           ├── payment_confirmation_screen.dart # Resumen, saldo, confirmación explícita y modal 2FA
│           ├── payment_result_screen.dart# Visualización de resultado, folio y ticket digital
│           ├── history_screen.dart       # Historial de transacciones del usuario autenticado
│           └── profile_screen.dart       # Tarjeta bancaria, saldo disponible y cierre de sesión
```

---

## 2. Servicios REST Consumidos del Backend

| Módulo | Método | Endpoint | Descripción |
| :--- | :---: | :--- | :--- |
| **Autenticación** | `POST` | `/api/v1/auth/login` | Valida credenciales de usuario y contraseña; retorna token JWT y tiempo de expiración (300 segundos). |
| **Catálogo** | `GET` | `/api/v1/productos` | Obtiene el catálogo dinámico sincronizado desde GestoPago hacia Redis / PostgreSQL. |
| **Cuenta** | `GET` | `/cuentas/{numeroCuenta}` | Consulta estatus y datos del titular de la cuenta bancaria vinculada. |
| **Saldo** | `GET` | `/cuentas/{numeroCuenta}/saldo` | Consulta el saldo disponible en tiempo real para autorizar compras. |
| **Pago (Fase 1: 2FA)** | `POST` | `/api/v1/pagos` | Envía `dobleAutenticacion: null`. Valida existencia y saldo; despacha código OTP de 6 dígitos al correo con Brevo API. |
| **Pago (Fase 2: Cobro)** | `POST` | `/api/v1/pagos` | Envía el OTP en `dobleAutenticacion`. Bloquea el saldo con concurrencia pesimista, consume `sendTx.do` en GestoPago y retorna ticket de pago. |

---

## 3. Cumplimiento de Requerimientos Obligatorios

1. **Autenticación unificada**: El usuario inicia sesión con las mismas credenciales (`username` y `password`) en Web y Móvil. Cuenta con cierre automático por inactividad tras 5 minutos (300s) y botón para cerrar sesión de inmediato.
2. **Catálogo dinámico**: Obtiene los servicios desde las APIs sin datos simulados fijos, presentando el nombre, descripción, precio, categoría y **logotipo oficial de cada proveedor**.
3. **Validación de referencias**: El botón de pago permanece inhabilitado hasta que la referencia cumpla estrictamente con la estructura requerida (ej. 10 dígitos para telefonía o 12-30 para CFE). Muestra retroalimentación clara si es válida o inválida.
4. **Procesamiento y confirmación de pagos**: 
   - Pantalla de resumen antes de confirmar.
   - Confirmación explícita del usuario mediante desafío 2FA enviado por correo.
   - Distingue claramente entre transacciones **Exitosas** (`00`), **Pendientes de Conciliación** (`02` / `504 Timeout`) y **Rechazadas** (`422` / `400`).
   - Muestra el folio oficial de operación, código trace de auditoría y ticket de pago.
5. **Historial de pagos**: Listado filtrable de operaciones pertenecientes únicamente al usuario logueado, mostrando servicio, logotipo, fecha, referencia, importe, folio y modal interactivo para consultar el comprobante digital completo.
6. **Soporte Web y Móvil**: La aplicación compila nativamente para Web (navegadores de escritorio/tablets) y para Móviles Android/iOS mediante Material Design 3 responsivo.

---

## 4. Instrucciones de Ejecución

### Prerrequisitos
* Tener instalado el SDK de Flutter (versión $\ge 3.0.0$) y Dart.
* Tener en ejecución el backend de Spring Boot en el puerto `8080`.

### A. Para ejecutar la versión Web:
```bash
cd frotend
flutter pub get
flutter run -d chrome
```

### B. Para compilar la versión Web para producción:
```bash
flutter build web --release
```
Los archivos optimizados se generarán en la carpeta `build/web/`.

### C. Para ejecutar la versión Móvil (Emulador Android o Dispositivo):
```bash
cd frotend
flutter pub get
flutter run -d android
```

### D. Para generar el APK móvil instalable:
```bash
flutter build apk --release
```

---

## 5. Credenciales Sembradas de Prueba
Para pruebas de evaluación, el sistema cuenta con la cuenta sembrada automáticamente al arrancar el backend:
* **Usuario / Correo**: `lopezpao869@gmail.com`
* **Contraseña**: `Password123!`
* **Número de Cuenta Bancaria**: `5730094736`
* **Saldo Inicial**: `$1,500.00 MXN`
* **Producto Estándar**: ID `1` - Recarga Telefónica y Pagos de Servicios (`$250.00 MXN`)
