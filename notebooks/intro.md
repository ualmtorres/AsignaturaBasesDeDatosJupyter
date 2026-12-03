# Bases de datos

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Grado en Ingeniería Informática. Universidad de Almería

---

La asignatura Bases de datos es una asignatura obligatoria del [Grado en Ingeniería Informática](https://www.ual.es/estudios/grados/presentacion/4015) de la UAL. En la asignatura se estudian los aspectos fundamentales de las bases de datos, introduciendo una serie de conceptos teóricos para pasar después a tratar metodologías de diseño de bases de datos y lenguajes de consulta. Concretamente, en esta asignatura se estudia el modelo Entidad-Relación así como UML para el modelado conceptual de bases de datos, se estudia el modelo relacional y sus lenguajes de consulta formales asociados, y se estudia SQL como ejemplo de lenguaje de consulta comercial. Además, también se estudia el diseño de bases de datos relacionales mediante normalización, para finalizar con una breve introducción al procesamiento de transacciones y al control de acceso discrecional como mecanismo de seguridad.

**Objetivos**

* Establecer las diferencias entre el enfoque de bases de datos y el de gestión de archivos.
* Conocer los modelos de datos más frecuentes en bases de datos.
* Analizar la arquitectura de un Sistema de Gestión de Bases de Datos.
* Crear modelos conceptuales usando modelado Entidad-Relación y UML.
* Estudiar el modelo relacional y los lenguajes de consulta formales definidos para este modelo.
* Saber definir, consultar y manipular una base de datos relacional con SQL.
* Estudiar el proceso de normalización para el diseño de bases de datos relacionales.
* Conocer los problemas que originan la ejecución concurrente de transacciones.
* Aprender las órdenes SQL para la definición de transacciones.
* Estudiar la concesión y revocación de privilegios como mecanismo de seguridad en bases de datos y su aplicación en SQL.

## Introducción

Las bases de datos son fundamentales en el mundo actual, ya que permiten almacenar, organizar y gestionar grandes volúmenes de datos de manera eficiente. Son esenciales en los sistemas de información, facilitando la toma de decisiones, el análisis de datos y la automatización de procesos. En esta asignatura, se abordarán los conceptos clave y las técnicas necesarias para diseñar, implementar y gestionar bases de datos.

La asignatura está estructurada en varios temas que cubren desde la introducción a las bases de datos y su arquitectura, hasta el modelado conceptual y relacional, lenguajes de consulta como SQL, y el diseño de bases de datos mediante normalización. Además, se explorarán aspectos avanzados como el procesamiento de transacciones y la seguridad en bases de datos.

En el grupo docente, se proporcionarán presentaciones y enlaces de interés para cada tema, mientras que en el grupo de trabajo se realizarán actividades prácticas en laboratorios, utilizando herramientas como Microsoft Access, MySQL Workbench, SQL y la creación de APIs REST para bases de datos MySQL. Estos recursos y actividades están diseñados para proporcionar una comprensión profunda y práctica de los conceptos estudiados.

## Sobre la Guía docente

### Materias con las que se relaciona en el Plan de estudios

* Ingeniería del software
* Sistemas de información
* Sistemas inteligentes

### Conocimientos recomendables

* Lenguajes de programación
* Estructuras de datos

## Contenidos

* [Tema 1. Introducción a las bases de datos](Docs/Tema1/tema1) (3 horas)
* [Tema 2. Modelado conceptual de bases de datos](Docs/Tema2/tema2) (9 horas)
* [Tema 3. Modelo relacional](Docs/Tema3/tema3) (6 horas)
* [Tema 4. Lenguajes de consulta](Docs/Tema4/tema4) (8 horas)
* [Tema 5. Diseño de bases de datos relacionales mediante normalización](Docs/Tema5/tema5) (9 horas)
* [Tema 6. Transacciones y seguridad](Docs/Tema6/tema6) (6 horas)

## Cómo seguir la asignatura

* Material disponible en
  * Aula Virtual UAL
  * [Repositorio GitHub](https://ualmtorres.github.io/AsignaturaBasesDeDatos/)
* Metodología docente
  * Clases participativas
  * Contenido práctico
  * Elaboración de trabajos prácticos
  * Tutorías

## Cómo usar este libro

Los laboratorios con SQL son notebooks de Jupyter que se pueden ejecutar: cada ejemplo y cada ejercicio es una celda que se envía directamente a un servidor MySQL. Para ello, antes de comenzar hay que poner en marcha el entorno de la asignatura con Docker, como se explica en [Lab 00. Configuración del entorno de trabajo](Labs/Lab00/entorno.ipynb).

## Grupo de trabajo

* [Lab 00. Configuración del entorno de trabajo](Labs/Lab00/entorno.ipynb)
* [Lab 01. Desarrollo de bases de datos con Microsoft Access](Labs/Lab01/lab01)
* [Lab 02. Diseño de bases de datos con MySQL Workbench](Labs/Lab02/lab02)
* [Lab 03. SQL](Labs/Lab03/lab03)
* [Lab 04. Creación de una API REST para MySQL con FastAPI](Labs/Lab04/lab04)

## Recursos de interés

* [Bases de datos de ejemplo](https://github.com/ualmtorres/SampleDatabases)
* [Conversaciones con ChatGPT - Bases de Datos](https://ualmtorres.github.io/ConversacionesConChatGPTBD/)
* [Whiteboard Grupo A](https://uales-my.sharepoint.com/:wb:/g/personal/mtorres_ual_es/EariNhJWihdGue2aNz0rfCQB68b8nm2RPVvWY3SAeeEKUQ?e=eB620Q)
* [Whiteboard Grupo B](https://uales-my.sharepoint.com/:wb:/g/personal/mtorres_ual_es/Ea_TEtmwBoZOsrRldHIHWt8B7XL_7jMeT2LEzkxhmwEWpA?e=cs7Evw)

## Licencia

Licencia CC BY-NC-ND 4.0

Copyright (c) 2026 [Manuel Torres - Departamento de Informática - Universidad de Almería]

Este proyecto está licenciado bajo la Licencia CC BY-NC-ND 4.0. Esto significa que puedes compartir el proyecto siempre que cites al autor, no lo uses para fines comerciales y no realices obras derivadas.
