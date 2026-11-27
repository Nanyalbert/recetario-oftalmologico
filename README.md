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

## Conectar el primer administrador

La versión de prueba ya está conectada al proyecto Supabase dedicado. `config.js` contiene el URL del proyecto y su clave pública (`sb_publishable_`); nunca se coloca `service_role` en el navegador. También se crearon los datos de prueba `Consultorio de prueba` y `Profesional de prueba`.

1. En Supabase, abrir **Authentication → Users** e invitar el correo del administrador. Mantener desactivados los registros públicos.
2. Copiar el UUID de ese usuario y ejecutar una vez en SQL Editor:

```sql
insert into public.profiles (user_id, institution_id, role)
select 'UUID_DEL_USUARIO', id, 'admin'
from public.institutions
where name = 'Consultorio de prueba'
limit 1;
```

3. El administrador acepta la invitación y define su contraseña. Luego inicia sesión en el recetario con ese correo y contraseña.
4. Desde **Configuración**, puede cargar el nombre y los logos de la institución, y agregar los profesionales reales.
5. Servir la carpeta en HTTPS (por ejemplo, con un hosting estático) o localmente con `npx serve .`; no abrir `index.html` con `file://`.

Para instalar una instancia nueva, crear un proyecto Supabase y ejecutar `supabase.sql` en SQL Editor antes de seguir estos pasos. El repositorio de GitHub contiene solo código y configuración publicable; no guardar datos reales de pacientes allí.

La primera versión no incluye carga de imágenes. Los logos se referencian por URL HTTPS en **Configuración → Identidad de impresión**.
## Seguridad y alcance

- Las recetas se guardan en PostgreSQL de Supabase; nombres y correcciones no se guardan en `localStorage` ni en este repositorio.
- RLS limita las lecturas y escrituras a miembros autenticados de la misma institución. Los usuarios no pueden eliminar recetas desde la app.
- La sesión y su token se guardan solo en `sessionStorage` para esta pestaña del navegador.
- Antes de incorporar pacientes reales: limitar accesos, configurar MFA y políticas de respaldo/retención en Supabase, verificar el proyecto y sus obligaciones de privacidad y habilitar HTTPS. Nunca compartir datos reales de pacientes en tickets, ramas, issues o el repositorio.
- La impresión es un formato de asistencia y debe ser revisada y firmada/sellada por el profesional. La app no diagnostica ni sustituye el juicio clínico.
- La base dedicada y el esquema están activos; el primer usuario debe invitarse y vincularse como administrador antes de iniciar sesión. La app todavía no está desplegada en hosting.

## Notas

- La interfaz carga hasta las 300 recetas más recientes por institución en la primera versión. El panel de estadísticas se calcula sobre ese conjunto cargado.
- Sin URL/clave Supabase válidas, el formulario se muestra pero no guarda datos.
- Logo institucional y logo de Black Óptica pueden configurarse por separado.

