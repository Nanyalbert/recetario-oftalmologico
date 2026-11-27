# Recetario oftalmol�gico

Aplicaci�n web responsiva e independiente para confeccionar, guardar, imprimir y analizar recetas oft�lmicas. El proyecto no pertenece a BlackEnterprise ni reutiliza su base de c�digo.

## Incluye

- Acceso con usuario y contrase�a de Supabase Auth.
- Formulario por OD/OI con esfera, cilindro, eje, adici�n y agudeza visual.
- Diagn�sticos por ojo (miop�a, hipermetrop�a, tipos de astigmatismo, presbicia y anisometrop�a).
- Datos del paciente, profesional, tipo de receta, DP, prisma y observaciones.
- Impresi�n A4 con espacio para firma y sello, y los logos institucional y Black �ptica configurables.
- Historial filtrable y exportaci�n CSV.
- Resumen de recetas, pacientes �nicos, profesionales, diagn�sticos y distribuci�n diaria.
- Configuraci�n por instituci�n, profesionales separados y controles de acceso con Row Level Security (RLS).

## Puesta en marcha

1. Crear un proyecto Supabase dedicado y privado para esta aplicaci�n.
2. En Supabase SQL Editor, ejecutar el archivo `supabase.sql` completo.
3. Crear un usuario administrador desde **Authentication  Users** (no habilitar registros p�blicos).
4. Ejecutar una sola vez, sustituyendo los valores, el bloque SQL de instalaci�n del primer centro:

```sql
insert into public.institutions (name, contact)
values ('Nombre de la instituci�n', 'Direcci�n o contacto')
returning id;

insert into public.doctors (institution_id, full_name, license_number)
values ('ID_INSTITUCION', 'Nombre del profesional', 'Matr�cula');

insert into public.profiles (user_id, institution_id, role)
values ('ID_AUTH_USER', 'ID_INSTITUCION', 'admin');
```

   Para asociar un perfil m�dico a su profesional y mostrarlo preseleccionado, crear tambi�n la fila de `doctors` y completar `doctor_id` en `profiles`. Los IDs se consultan desde la consola de Supabase. Para agregar profesionales y usuarios, iniciar sesi�n como administrador y usar las tablas de administraci�n de Supabase.
5. En `config.js`, pegar `Project URL` y la clave p�blica `anon` / `publishable` del proyecto. No pegar nunca la clave `service_role`.
6. Servir la carpeta con un servidor web est�tico (por ejemplo `npx serve .`) o publicarla en hosting HTTPS. No abrir `index.html` con `file://`.

La primera versi�n no incluye carga de im�genes. Los logos se referencian por URL HTTPS en **Configuraci�n  Identidad de impresi�n**. Usar URLs estables y permitidas por la instituci�n.

## Seguridad y alcance

- Las recetas se guardan en PostgreSQL de Supabase; nombres y correcciones no se guardan en `localStorage` ni en este repositorio.
- RLS limita las lecturas y escrituras a miembros autenticados de la misma instituci�n. Los usuarios no pueden eliminar recetas desde la app.
- La sesi�n y su token se guardan solo en `sessionStorage` para esta pesta�a del navegador.
- Antes de incorporar pacientes reales: limitar accesos, configurar MFA y pol�ticas de respaldo/retenci�n en Supabase, verificar el proyecto y sus obligaciones de privacidad y habilitar HTTPS. Nunca compartir datos reales de pacientes en tickets, ramas, issues o el repositorio.
- La impresi�n es un formato de asistencia y debe ser revisada y firmada/sellada por el profesional. La app no diagnostica ni sustituye el juicio cl�nico.
- Esta entrega no fue desplegada y no se conect� a una base real.

## Notas

- La interfaz carga hasta las 300 recetas m�s recientes por instituci�n en la primera versi�n. El panel de estad�sticas se calcula sobre ese conjunto cargado.
- Sin URL/clave Supabase v�lidas, el formulario se muestra pero no guarda datos.
- Logo institucional y logo de Black �ptica pueden configurarse por separado.

