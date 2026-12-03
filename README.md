# RED BULL enterprise — Agencia de Viajes

Proyecto académico de desarrollo web front-end basado en la base de datos `AgenciaViajesWeb`.

## Tecnologías
- HTML5, CSS3 y JavaScript puro con ES Modules.
- Bootstrap 5 por CDN.
- `fetch()` para cargar los JSON iniciales.
- `localStorage` para conservar cambios en el navegador.
- GitHub Pages para publicar el sitio estático.

## Estructura
- `index.html`: inicio y buscador.
- `vuelos.html`: catálogo, filtros y reservas.
- `hoteles.html`: catálogo, filtros y reservas.
- `reservas.html`: consulta y cancelación.
- `registro.html`: alta de turistas.
- `api.js`: capa única de datos y reglas.
- `data/`: datos iniciales extraídos de `WEB_DATOS.sql`.
- `sql/`: scripts SQL originales.

## Ejecutar localmente
1. Abrir esta carpeta en Visual Studio Code.
2. Instalar la extensión **Live Server**.
3. Clic derecho en `index.html` → **Open with Live Server**.
4. No abrir los HTML con doble clic: los módulos ES y `fetch()` necesitan un servidor local.

## Publicar en GitHub Pages
1. Subir todo el contenido del proyecto a la raíz del repositorio.
2. GitHub → Settings → Pages.
3. Build and deployment: **Deploy from a branch**.
4. Branch: `main`; folder: `/ (root)`.
5. Guardar. `index.html` debe estar en la raíz.

## Importante sobre los datos
GitHub Pages no ejecuta SQL Server. Esta versión carga los JSON iniciales y persiste las modificaciones en el `localStorage` del navegador. No es una base de datos compartida entre usuarios. Para conectar SQL Server se necesitará un backend/API desplegado aparte.

## Turista de prueba
El catálogo incluye turistas T00001 a T00012. En reservas se selecciona el turista manualmente; no hay autenticación de usuarios.

## Reiniciar
En la página **Mis reservas**, usar **Restaurar datos iniciales** para borrar el estado local y volver a cargar los JSON originales.
