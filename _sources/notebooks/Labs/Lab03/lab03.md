# Lab 03. SQL

Manuel Torres

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

En este laboratorio se practica SQL sobre la base de datos de gestión de préstamos de una biblioteca (`PrestamosBiblioteca`). En una primera actividad se trabajan las consultas de combinación de tablas, agregación, subconsultas y vistas. En una segunda actividad se dota a la base de datos de comportamiento mediante procedimientos almacenados, _triggers_ y eventos programados.

Las actividades son notebooks de Jupyter: cada ejercicio tiene una celda `%%sql` en la que se escribe y se ejecuta la solución contra el servidor MySQL del entorno de la asignatura.

**Prerrequisitos**

* Tener configurado el entorno de trabajo de la asignatura ([Lab 00](../Lab00/entorno.ipynb)).

## Recursos

* [Tutorial interactivo de SQL](../../Docs/Tema4/sql-tutorial.ipynb)
* [Tutorial SQL](https://ualmtorres.github.io/howtos/GEBD_BD/sql.html)
* [Tutorial: Aprendiendo SQL con una base de datos bancaria](https://ualmtorres.github.io/BancoSQL/)

## Base de datos

Los scripts de creación y carga de la base de datos están en la carpeta `data` del laboratorio:

* `data/biblioteca-schema.sql`: crea el esquema `PrestamosBiblioteca` y sus tablas.
* `data/biblioteca-datos.sql`: carga los datos de ejemplo.

Cada notebook incluye una celda que ejecuta ambos scripts, de modo que la base de datos se puede dejar en su estado inicial en cualquier momento.

![Esquema de la base de datos de la biblioteca](images/biblioteca-schema.png)

## Actividades

* [Actividad. Consultas SQL](sql-consultas.ipynb)
* [Actividad. Procedimientos almacenados y triggers](sql-procedures-triggers.ipynb)
