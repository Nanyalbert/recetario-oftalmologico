# Recetario oftalmológico

Aplicación web responsiva e independiente para confeccionar, guardar, imprimir y analizar recetas oftálmicas. El proyecto no pertenece a BlackEnterprise ni reutiliza su base de código.

## Incluye

- Acceso con usuario y contraseña de Supabase Auth.
- Formulario por OD/OI con esfera, cilindro, eje, adición y agudeza visual.
- Diagnósticos por ojo (miopía, hipermetropía, tipos de astigmatismo, presbicia y anisometropía).
- Datos del paciente, profesional, tipo de receta, DP, prisma y observaciones.
- Impresión A4 con espacio para firma y sello, y los logos institucional y Black Óptica configurables.
- Historial filtrable y exportación CSV.
- Resumen de recetas, pacientes únicos, profesionales, diagnósticos y distribución diaria.
- Configuración por institución, profesionales separados y controles de acceso con Row Level Security (RLS).

## Puesta en marcha

1. Crear un proyecto Supabase dedicado y privado para esta aplicación.
2. En Supabase SQL Editor, ejecutar el archivo `supabase.sql` completo.
3. Crear un usuario administrador desde **Authentication → Users** (no habilitar registros públicos).
4. Ejecutar una sola vez, sustituyendo los valores, el bloque SQL de instalación del primer centro:

```sql
insert into public.institutions (name, contact)
values ('Nombre de la institución', 'Dirección o contacto')
returning id;

insert into public.doctors (institution_id, full_name, license_number)
values ('ID_INSTITUCION', 'Nombre del profesional', 'Matrícula');

insert into public.profiles (user_id, institution_id, role)
values ('ID_AUTH_USER', 'ID_INSTITUCION', 'admin');
```

   Para asociar un perfil médico a su profesional y mostrarlo preseleccionado, crear también la fila de `doctors` y completar `doctor_id` en `profiles`. Los IDs se consultan desde la consola de Supabase. Para agregar profesionales y usuarios, iniciar sesión como administrador y usar las tablas de administración de Supabase.
5. En `config.js`, pegar `Project URL` y la clave pública `anon` / `publishable` del proyecto. No pegar nunca la clave `service_role`.
6. Servir la carpeta con un servidor web estático (por ejemplo `npx serve .`) o publicarla en hosting HTTPS. No abrir `index.html` con `file://`.

La primera versión no incluye carga de imágenes. Los logos se referencian por URL HTTPS en **Configuración → Identidad de impresión**. Usar URLs estables y permitidas por la institución.

## Seguridad y alcance

- Las recetas se guardan en PostgreSQL de Supabase; nombres y correcciones no se guardan en `localStorage` ni en este repositorio.
- RLS limita las lecturas y escrituras a miembros autenticados de la misma institución. Los usuarios no pueden eliminar recetas desde la app.
- La sesión y su token se guardan solo en `sessionStorage` para esta pestaña del navegador.
- Antes de incorporar pacientes reales: limitar accesos, configurar MFA y políticas de respaldo/retención en Supabase, verificar el proyecto y sus obligaciones de privacidad y habilitar HTTPS. Nunca compartir datos reales de pacientes en tickets, ramas, issues o el repositorio.
- La impresión es un formato de asistencia y debe ser revisada y firmada/sellada por el profesional. La app no diagnostica ni sustituye el juicio clínico.
- Esta entrega no fue desplegada y no se conectó a una base real.

## Notas

- La interfaz carga hasta las 300 recetas más recientes por institución en la primera versión. El panel de estadísticas se calcula sobre ese conjunto cargado.
- Sin URL/clave Supabase válidas, el formulario se muestra pero no guarda datos.
- Logo institucional y logo de Black Óptica pueden configurarse por separado.
