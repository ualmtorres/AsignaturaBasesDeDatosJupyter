# Lab 01. Actividad. Aplicación de gestión de una biblioteca

Manuel Torres

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

Esta actividad tiene como objetivo desarrollar una aplicación de bases de datos para la gestión de una biblioteca. La aplicación permitirá administrar libros, usuarios y ejemplares, así como gestionar los préstamos y devoluciones de los ejemplares. Además, se incluirán funcionalidades para consultar el estado de los préstamos y obtener listados de libros prestados.

**Objetivos**

* Desarrollar una base de datos en Microsoft Access para la gestión de una biblioteca.
* Aprender a crear tablas en Access e introducir restricciones básicas.
* Crear el diagrama de la base de datos introduciendo los conceptos de claves primarias, claves ajenas, integridad referencial y operaciones en cascada.
* Realizar una primera toma de contacto con las consultas SQL en Access.
* Aprender a realizar consultas parametrizadas en Access.
* Presentar los resultados de las consultas en formularios de Access.
* Realizar operaciones de inserción, actualización y eliminación de datos en Access.

## Descripción del problema

Una biblioteca ha contactado con nosotros para desarrollar un sistema de gestión de libros, usuarios y préstamos.

En cuanto a los requerimientos de datos se han identificado los siguientes:

* Los libros tienen un identificador, que es único en toda la base de datos, un título, un autor, una editorial, el año de publicación y una categoría (novela, ensayo, poesía, teatro, ...).
* Los usuarios tienen un identificador, que es único en toda la base de datos, un nombre, un apellido, un correo electrónico, un teléfono y se corresponden con un tipo de usuario (estudiante, profesor, personal de la biblioteca).
* De cada libro se guardan los ejemplares que hay en la biblioteca, que tienen un identificador, que es único en toda la base de datos, y lo denominan numero de inventario. También se guarda el estado de conservación del ejemplar (bueno, regular, malo).
* Los préstamos se realizan a un usuario y de un ejemplar de un libro. Cada préstamo tiene un identificador, que es único en toda la base de datos, una fecha de préstamo, una fecha de límite de devolución y una fecha de devolución por parte del usuario. Cada préstamo se corresponde con un único ejemplar de un libro y un único usuario. Un ejemplar de un libro puede estar en préstamo a un único usuario en un momento dado.
* También se desea guardar un histórico de préstamos de los ejemplares, que incluya los préstamos que se han realizado en el pasado, aunque ya hayan sido devueltos. En la historia de préstamos se guarda el identificador del usuario, el identificador del ejemplar, la fecha de préstamo, la fecha de límite de devolución y la fecha de devolución por parte del usuario.
* Para un mayor control de los valores de las categorías de los libros, los tipos de usuarios y los estados de conservación de los ejemplares, se desea que estos valores se guarden en tablas independientes. Estos valores serán seleccionados a la hora de gestionar los libros, los usuarios y los ejemplares desde la aplicación.

En cuanto a los requerimientos de la aplicación se han identificado los siguientes:

* En el apartado de administración de la biblioteca, la aplicación debe permitir la gestión de los libros, los usuarios y los ejemplares.
  * La aplicación debe permitir el alta de los libros, los usuarios y los ejemplares.
  * La aplicación también debe permitir la gestión de las categorías de los libros, los tipos de usuarios y los estados de conservación de los ejemplares.
* En el apartado de operaciones de préstamos, la aplicación debe permitir
  * Realizar un préstamo de un ejemplar a un usuario.
  * Devolver un ejemplar prestado.
  * Consultar los préstamos actuales de un usuario así como su histórico de préstamos.
  * Consultar los ejemplares prestados y los ejemplares disponibles en inventario de un libro.
  * Obtener un listado de los libros que están en préstamo actualmente.

## Desarrollo de la aplicación

Para el desarrollo de la aplicación se utilizará Microsoft Access. Se deberá crear una base de datos con las tablas necesarias para la gestión de los libros y préstamos de la biblioteca. También se deberán crear las consultas y los formularios necesarios para cubrir los requerimientos de la aplicación.

A continuación se detallan los pasos a seguir para el desarrollo de la aplicación y se ilustran con capturas de pantalla de la aplicación en funcionamiento.

### Creación del modelo de datos

Para la creación del modelo de datos se deberá crear el diagrama entidad-relación de la base de datos y transformarlo en tablas. Dichas tablas se definirán en Access con los campos necesarios, respetando la definición de claves primarias y restricciones de integridad referencial.

### Pantalla de inicio

La pantalla de inicio deberá ser un formulario similar al siguiente:

![](images/biblioteca-inicio.png)

### Inicialización de la base de datos

Para poder realizar las operaciones de préstamo, necesitamos tener una serie de datos. Para ello, se comenzará creando los formularios necesarios para la gestión de los libros, los usuarios y los ejemplares. Serán necesarios los siguientes formularios:

* Formulario tabular de categorías de libros para su gestión.
* Formulario tabular de estados de conservación de los ejemplares para su gestión.
* Formulario tabular de tipos de usuarios para su gestión.
* Formulario de alta de libros en modo de entrada de datos. El alta de libros tomará los valores de las categorías de libros de la tabla de categorías mediante un cuadro combinado.
* Formulario de alta de ejemplares en modo de entrada de datos. El alta de ejemplares tomará los valores de los estados de conservación de los ejemplares de la tabla de estados mediante un cuadro combinado.
* Formulario de alta de usuarios en modo de entrada de datos. El alta de usuarios tomará los valores de los tipos de usuarios de la tabla de tipos mediante un cuadro combinado.

### Préstamo de un ejemplar

La operación de préstamo de un ejemplar se realizará a partir del número de inventario del ejemplar. Se accederá a un formulario que se presentará vacío si el ejemplar está disponible, o con los datos del préstamo si el ejemplar está prestado. El formulario incluye un botón para completar la devolución del ejemplar. El formulario de préstamo se muestra a continuación para el caso de un ejemplar disponible (no prestado). Obsérvese que tanto el número de inventario como el id de usuario se seleccionan a partir de cuadros combinados sobre las tablas correspondientes. Esto impide que se introduzcan valores incorrectos.

![](images/biblioteca-nuevo-prestamo.png)

Si el ejemplar está prestado, el formulario se mostrará con los datos del préstamo, y se permitirá la devolución del ejemplar mediante un botón. El formulario de préstamo se muestra a continuación para el caso de un ejemplar prestado. El cuadro combinado del id de usuario muestra el nombre del usuario que tiene el ejemplar prestado en lugar de mostrar el id del usuario.

![](images/biblioteca-devolucion.png)

Tras completar la devolución del ejemplar, se insertará el préstamo en el histórico de préstamos, se eliminará como préstamo actual y se cerrará el formulario de devolución. Esto se puede realizar mediante una macro que realice las tres operaciones.

**Creación de la consulta de inserción en el histórico de préstamos**

La consulta de inserción en el histórico de préstamos se puede realizar mediante una consulta `INSERT` de SQL. La sintaxis general de una consulta `INSERT` es la siguiente:

```sql
INSERT INTO <Tabla>
VALUES (<valores>);
```

donde `<Tabla>` es el nombre de la tabla en la que se insertarán los valores y `<valores>` es una lista de valores separados por comas que se insertarán en la tabla. La lista de valores deberá incluir los valores de todos los campos de la tabla y además en el orden en el que están definidos en la tabla.

Sin embargo, si se desea insertar una fila incompleta en la tabla (p.e., porque no se conoce el valor de un campo o porque toma un valor autonumérico generado por la base de datos), es posible especificar los campos en los que se insertarán los valores. Esta sería su sintaxis:

```sql
INSERT INTO <Tabla> (<campo1>, <campo2>, ..., <campoN>)
VALUES (<valor1>, <valor2>, ..., <valorN>);
```

Para el caso de la inserción en el histórico de préstamos, como puede que no se conozcan todos los valores de la fila, se especificarán los campos en los que se insertarán los valores. La sintaxis de la consulta podría ser similar a la siguiente:

```sql
INSERT INTO <TablaHistoricoPrestamos>(<numeroInventario>, <idUsuario>, <fechaPrestamo>, <fechaLimite>, <fechaDevolucion>)
VALUES (<numeroInventario>, <idUsuario>, <fechaPrestamo>, <fechaLimite>, <fechaDevolucion>);
```

Los valores de la consulta se obtienen de los controles del formulario de devolución con la siguiente sintaxis:

* `<numeroInventario>`: `Forms!frmDevolucion!txtNumeroInventario`, donde `frmDevolucion` es el nombre del formulario de devolución y `txtNumeroInventario` es el nombre del control del número de inventario.
* `<idUsuario>`: `Forms!frmDevolucion!cboIdUsuario`, donde `frmDevolucion` es el nombre del formulario de devolución y `cboIdUsuario` es el nombre del control del id de usuario.
* `<fechaPrestamo>`: `Forms!frmDevolucion!txtFechaPrestamo`, donde `frmDevolucion` es el nombre del formulario de devolución y `txtFechaPrestamo` es el nombre del control de la fecha de préstamo.
* `<fechaLimite>`: `Forms!frmDevolucion!txtFechaLimite`, donde `frmDevolucion` es el nombre del formulario de devolución y `txtFechaLimite` es el nombre del control de la fecha de límite de devolución.
* `<fechaDevolucion>`: `Forms!frmDevolucion!txtFechaDevolucion`, donde `frmDevolucion` es el nombre del formulario de devolución y `txtFechaDevolucion` es el nombre del control de la fecha de devolución.

**Nota.** El valor del campo `id` del histórico de préstamos se generará automáticamente por la base de datos, por lo que no sería necesario incluirlo en la consulta de inserción.

### Préstamos de un usuario

La operación de préstamos de un usuario se realizará a partir del id de usuario. Tras su selección se podrán consultar los préstamos actuales del usuario y su histórico de préstamos mediante sendos botones de acción. Los datos serán presentados en un formulario tabular similar al siguiente para los préstamos actuales de un usuario.

![](images/biblioteca-prestamos-usuario.png)

Para el histórico de préstamos de un usuario, se presentará un formulario similar al siguiente.

![](images/biblioteca-historico-usuario.png)

### Información sobre libros

La aplicación debe permitir la consulta de los ejemplares existentes de un libro, así como los ejemplares que se encuentran en préstamo. Para ello, se accederá a un formulario similar al siguiente. Obsérvese que la operación comienza introduciendo el id de libro mediante un cuadro de texto en el formulario de menú. Se mostrarán los ejemplares disponibles y los ejemplares prestados en sendos formularios detalle respecto al libro seleccionado.

![](images/biblioteca-ejemplares-libro.png)

La aplicación también permitirá ver todos los ejemplares de un libro que se encuentran en préstamo actualmente. Para ello, se accederá a un formulario similar al siguiente a partir del id de libro.

![](images/biblioteca-prestamos-actuales.png)

## Entrega de la práctica

La práctica se entregará en un archivo ZIP con el siguiente esquema de nombre `<apellido1><apellido2><nombre>_biblioteca.zip`. El archivo ZIP contendrá los siguientes elementos:

1. Un documento en formato PDF con la captura del diagrama entidad-relación.
2. Un documento en formato PDF con la captura de la transformación en tablas siguiendo la notación de Crow's Foot.
3. El archivo de base de datos de Microsoft Access con la base de datos de la aplicación.
