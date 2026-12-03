# Bases de datos

La asignatura Bases de datos es una asignatura obligatoria del [Grado en Ingeniería Informática](https://www.ual.es/estudios/grados/presentacion/4015) de la UAL. Este repositorio contiene el libro Jupyter de la asignatura, con los contenidos del grupo docente (teoría) y del grupo de trabajo (laboratorios).

## Estructura

* `notebooks/`: contenido del libro.
  * `intro.md`: portada.
  * `Docs/TemaN/`: temas del grupo docente.
  * `Labs/LabNN/`: laboratorios. Los de SQL son notebooks ejecutables.
* `setup-environment/`: entorno Docker con JupyterLab y MySQL para ejecutar los notebooks.
* `_config.yml` y `_toc.yml`: configuración e índice del libro.
* `construir-jupyterbook.sh` y `construir-pdf.sh`: construcción del libro en HTML y PDF.

## Entorno de trabajo

```bash
cd setup-environment
docker compose up -d
```

* JupyterLab: <http://localhost:8888> (sin contraseña). La carpeta `work` es la carpeta `notebooks` del repositorio.
* MySQL 8.4: `localhost:3306` desde el equipo y `mysql:3306` desde los notebooks. Usuario `bd`, contraseña `bd`.

## Construcción del libro

```bash
pip install jupyter-book==1.0.4.post1
./construir-jupyterbook.sh     # HTML en _build/html
./construir-pdf.sh             # PDF en _build/pdf
```

Los notebooks se publican con las salidas guardadas (`execute_notebooks: "off"`). Si se modifica un notebook con ejemplos, hay que volver a ejecutarlo en el entorno antes de construir el libro.

## Soluciones

Las soluciones de los ejercicios no forman parte de este repositorio.

## Licencia

Licencia CC BY-NC-ND 4.0

Copyright (c) 2026 [Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería]

Este proyecto está licenciado bajo la Licencia CC BY-NC-ND 4.0. Esto significa que puedes compartir el proyecto siempre que cites al autor, no lo uses para fines comerciales y no realices obras derivadas.
