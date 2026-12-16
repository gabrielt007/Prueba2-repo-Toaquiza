# Cotopaxi Rescue

Aplicación Flutter para rescate y monitoreo en rutas de ascenso del Cotopaxi y
Chimborazo.

## Arquitectura

- `lib/domain`: entidades, contratos y casos de uso sin dependencias de Flutter,
  sensores ni Supabase.
- `lib/data`: adaptadores de acelerómetro/ubicación y repositorios Supabase.
- `lib/presentation`: pantallas y controles que interactúan con casos de uso.

## Configuración de Supabase

La URL y la clave publishable/anon se reciben al compilar o ejecutar; no se
guardan en el repositorio. En PowerShell:

```powershell
$env:SUPABASE_URL = "https://<project-ref>.supabase.co"
$env:SUPABASE_PUBLISHABLE_KEY = "<publishable-or-anon-key>"
flutter run --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_PUBLISHABLE_KEY=$env:SUPABASE_PUBLISHABLE_KEY"
```

La app requiere políticas RLS que permitan lecturas e inserciones del rol anon
en `positions`, `fall_events` y `chat_messages`. Habilita estas tablas en la
publicación Realtime del proyecto para recibir posiciones y alertas en vivo.

## Seguimiento de posición

Al entrar como andinista se solicita permiso de ubicación. Si se concede, se
inserta su posición en `positions` cada 15 segundos; al salir se cancela el
seguimiento. Si se deniega, la pantalla permanece abierta y explica el uso de la
ubicación. El rescatista ve el último punto recibido en un mapa OpenStreetMap
actualizado mediante Supabase Realtime.

## Clima

El rescatista consulta la temperatura actual y la velocidad del viento de la
última posición conocida con la API gratuita de Open-Meteo. La tarjeta permite
actualizar manualmente y muestra una opción de reintento si la solicitud falla.

## Detección de caídas

Se evalúa la magnitud del acelerómetro (incluida la gravedad): caída libre bajo
`2 m/s²`, seguida por impacto de al menos `20 m/s²` en un máximo de `2 s`. Al
confirmarse, comienza una cuenta regresiva de 20 segundos. Los umbrales viven en
el caso de uso `DetectFall`; el panel del simulador está fuera de la vista
principal.

La ubicación se incluye si el servicio está habilitado y hay permiso; si no está
disponible, la alerta se guarda con coordenadas nulas. Android e iOS solicitan
el permiso de ubicación al necesitarlo.

## Verificación

```shell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```
