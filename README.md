# Cotopaxi Rescue

Base Flutter para una aplicación de rescate y monitoreo en rutas de ascenso del
Cotopaxi y Chimborazo.

## Arquitectura

- `lib/domain`: entidades, contratos de repositorio y casos de uso; no depende
  de Flutter ni de servicios externos.
- `lib/data`: modelos, fuentes de datos y adaptadores de repositorio.
- `lib/presentation`: interfaz; no accede directamente a sensores, Supabase ni
  APIs.

La pantalla inicial es únicamente una confirmación de arranque. Las integraciones
se preparan mediante dependencias, sin configurar servicios ni implementar
funcionalidades todavía.

## Verificación

```shell
flutter pub get
flutter analyze
flutter test
```
