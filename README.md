# Diciembre, tú y yo — proyecto inicial

Este paquete contiene el primer proyecto de la aplicación: interfaz de bienvenida, tema vino tinto/dorado, PWA manifest, inicio de sesión Google preparado con Supabase y esquema SQL inicial con aislamiento por calendarios.

**Importante:** no está publicada ni lista para uso real todavía. Las funciones de creación/unión de calendarios, animaciones finales, carga de medios, copias automáticas, límites de retos y revelación de autores requieren completar backend y probar las políticas antes de guardar recuerdos reales.

## Requisitos
- Node.js 20 o superior
- Una cuenta de Supabase
- Una cuenta de Google para configurar OAuth
- Un servicio de despliegue como Vercel

## 1. Preparar el proyecto
Descomprime el ZIP y abre la carpeta en un editor. En una terminal ejecuta:

```bash
npm install
cp .env.example .env.local
```

Completa `.env.local` con la URL y la clave anon/public de tu proyecto Supabase. Nunca pongas la clave `service_role` en el navegador ni la compartas por chat.

## 2. Configurar Supabase
1. Crea un proyecto nuevo en Supabase.
2. Abre SQL Editor.
3. Ejecuta el contenido de `supabase/schema.sql`.
4. En Authentication > Providers, habilita Google.
5. Configura las credenciales OAuth en Google Cloud y Supabase.
6. En Authentication > URL Configuration, agrega las URLs locales y las de producción autorizadas.

## 3. Ejecutar localmente
```bash
npm run dev
```
Abre http://localhost:3000.

## 4. Publicar
Cuando compile y pase las pruebas, conecta el repositorio a Vercel, configura las mismas variables de entorno y publica. Después configura en Supabase las URLs de producción para OAuth.

## 5. Antes de usar con fotos y recuerdos reales
Hay que completar y probar:
- RPC segura para crear y aceptar invitaciones a calendarios.
- Reglas RLS revisadas para impedir acceso cruzado entre calendarios.
- Buckets privados de Storage y políticas por membresía.
- Tareas programadas del servidor para desbloqueos, vencimientos y respaldos.
- Backups automáticos de base de datos y archivos en almacenamiento independiente.
- Validación de fechas en servidor, no en el reloj del teléfono.
- Registro real de autores ocultos hasta el 31.
- PWA completa (service worker, iconos, instalación y pruebas Android).
- Pruebas de recuperación de cuenta y restauración de backups.

## Nota de privacidad
Cada calendario debe tener miembros autorizados. El enlace de invitación debe ser secreto, revocable y de un solo uso o con caducidad. No publiques medios en buckets públicos. La app no debe mostrar el email de Google a otros participantes.
