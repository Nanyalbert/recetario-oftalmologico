# Recetario oftalmológico

Aplicación web independiente para cargar, imprimir y contabilizar recetas oftálmicas. No pertenece a BlackEnterprise ni reutiliza su base de código.

## Cómo se usa

- **Médicos:** abrir el enlace de carga `?modo=carga`. El acceso crea una sesión anónima automáticamente: no pide correo, contraseña ni una cuenta por profesional. Se elige el oftalmólogo de una lista y se completa/imprime la receta.
- **Administrador:** abrir el enlace principal sin `?modo=carga` e ingresar con la cuenta administradora. Desde allí se administran médicos, logos y datos institucionales, historial, exportación y estadísticas.
- La carga anónima solo puede crear recetas; las reglas de Supabase bloquean la lectura y edición del historial desde ese acceso.

## Funciones

- Corrección por OD/OI: esfera, cilindro, eje, adición, agudeza visual, distancia pupilar y prisma.
- Ametropías seleccionables por ojo, tipo de receta y observaciones.
- Impresión A4 con espacio para firma y sello, y logos configurables.
- Registro de recetas, filtros, exportación CSV y estadísticas por fecha y diagnóstico.
- Control por institución con Row Level Security (RLS).

## Configuración de Supabase

El proyecto dedicado ya está conectado; `config.js` solo contiene el URL y la clave publicable. Nunca colocar una clave `service_role` en el navegador.

1. En **Authentication → Sign-in / Providers**, habilitar **Anonymous Sign-Ins** para permitir el acceso de carga sin credenciales.
2. Conviene activar CAPTCHA/Turnstile y mantener el límite de solicitudes para desalentar el abuso del enlace.
3. Invitar un correo como administrador en **Authentication → Users**. Asociar su UUID a la institución ejecutando en SQL Editor:

```sql
insert into public.profiles (user_id, institution_id, role)
select 'UUID_DEL_USUARIO', id, 'admin'
from public.institutions
order by created_at
limit 1;
```

4. El administrador inicia sesión, agrega los profesionales reales y configura institución y logos en **Configuración**.
5. Publicar el sitio con HTTPS. El enlace médico será el sitio publicado seguido de `?modo=carga`; el enlace administrador será el mismo sitio sin ese parámetro.

La tabla `profiles` se crea automáticamente para sesiones anónimas, con `capture_only=true`. El rol se determina desde el atributo de Auth de Supabase, no desde información enviada por el navegador. Las políticas RLS no permiten a esos usuarios consultar ni modificar recetas existentes.

## Datos y privacidad

- Los datos clínicos se guardan en la base privada de Supabase; no se escriben en este repositorio ni en el almacenamiento local del navegador.
- Supabase conserva los usuarios anónimos hasta que se limpien. Antes de usar pacientes reales, definir retención y eliminación periódica de cuentas temporales, respaldos, acceso administrativo y obligaciones de privacidad aplicables.
- La receta generada debe ser revisada y firmada/sellada por el profesional. La aplicación no diagnostica ni reemplaza el criterio clínico.
- El repositorio no se debe usar para guardar datos reales de pacientes.
