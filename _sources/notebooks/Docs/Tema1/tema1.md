# Tema 1. Introducción a las bases de datos

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

Este tema presenta los conceptos sobre los que se apoya el resto de la asignatura: qué es una base de datos, qué hace el software que la gestiona, cómo se organiza ese software por niveles y con qué modelos describimos los datos. Termina con una visión del SGBD en funcionamiento: cómo se crea una base de datos, qué hace su administrador, cómo se protegen las operaciones mediante transacciones y qué componentes tiene un SGBD.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Distinguir entre dato, base de datos, sistema gestor de bases de datos (SGBD) y sistema de bases de datos.
* Enumerar las funciones de un SGBD y explicar qué problemas de los sistemas de archivos resuelve.
* Describir los tres niveles de la arquitectura ANSI/SPARC y los dos tipos de independencia de datos.
* Reconocer los principales modelos de datos y saber cuándo se usa cada uno.
* Explicar las propiedades ACID de las transacciones y las tareas del administrador de la base de datos.

**Duración estimada:** 3 horas.

**Presentación del tema:** [Tema 1. Introducción a las bases de datos (PDF)](tema1-presentacion.pdf)

## 1. Bases de datos y SGBD

### 1.1 Las bases de datos están en todas partes

Piensa en lo que has hecho hoy. Quizá has consultado una nota en el campus virtual, has pagado con el móvil, has comprado algo por Internet o has visto una serie en una plataforma de streaming. Detrás de todas esas acciones hay una base de datos que guarda información y la devuelve en milisegundos: tus calificaciones, el saldo de tu cuenta, el catálogo de productos, el punto exacto en que dejaste el último capítulo.

```{figure} images/mundo-bd.png
:width: 75%
:alt: Una base de datos en el centro rodeada de servicios que la usan: campus virtual, banca online, comercio electrónico, redes sociales, streaming y apps móviles.

Las bases de datos están detrás de casi cualquier servicio que usamos a diario.
```

Las organizaciones no solo *guardan* sus datos en bases de datos: **basan su actividad en ellas**. Una universidad no puede matricular a un estudiante, un banco no puede hacer una transferencia y una tienda online no puede servir un pedido si su base de datos no está disponible. Por eso se dice que la base de datos es el **núcleo de los sistemas de información** de una organización.

### 1.2 Datos, bases de datos y SGBD

Conviene fijar desde el principio tres conceptos que se usan continuamente y que a veces se confunden.

Dato
: Un hecho aislado que se puede registrar. Por ejemplo, «el saldo de la cuenta 12 es 100 €». Un dato por sí solo tiene poco valor: lo adquiere al relacionarse con otros (de quién es la cuenta, qué movimientos ha tenido).

Base de datos
: Un conjunto de datos **relacionados** entre sí que **persisten** durante un periodo de tiempo. Por ejemplo, los clientes, cuentas y movimientos de un banco. Las dos palabras en negrita son importantes: los datos de una base de datos no son una colección arbitraria, sino que describen una parte del mundo real (un banco, una universidad, una biblioteca), y no desaparecen al apagar el ordenador.

Sistema Gestor de Bases de Datos (SGBD)
: El software que facilita **definir**, **construir** y **manipular** la base de datos. En inglés se llama *Database Management System* (DBMS). Ejemplos: MySQL, PostgreSQL, Oracle, SQL Server o MongoDB.

Las tres tareas que facilita un SGBD son:

* **Definir** la base de datos: indicar qué datos se van a guardar, de qué tipo son y qué restricciones deben cumplir. Por ejemplo, que una cuenta tiene un número, un titular y un saldo, y que el número no se puede repetir.
* **Construir** la base de datos: almacenar los datos en un soporte controlado por el SGBD.
* **Manipular** la base de datos: consultar los datos, añadir datos nuevos, modificarlos y borrarlos.

En esta asignatura usaremos **MySQL** como SGBD. En el [Lab 00](../../Labs/Lab00/entorno.ipynb) tienes el entorno preparado para trabajar con él desde Jupyter.

### 1.3 Funciones de un SGBD

Un SGBD hace mucho más que guardar datos. Sus funciones principales son:

1. **Definir.** Permite crear bases de datos y especificar sus esquemas (su estructura) mediante un lenguaje especializado, el **DDL** (*Data Definition Language*, lenguaje de definición de datos).
2. **Manipular.** Permite consultar y modificar los datos mediante un **DML** (*Data Manipulation Language*, lenguaje de manipulación de datos). En los SGBD relacionales, DDL y DML forman parte del mismo lenguaje: **SQL**.
3. **Almacenar.** Guarda grandes volúmenes de datos (miles de millones de filas no son raros) y permite acceder a ellos de forma eficiente, por ejemplo mediante índices.
4. **Recuperar.** Si se produce un fallo (un corte de luz, un error del disco, la caída del servidor), el SGBD es capaz de devolver la base de datos a un estado correcto.
5. **Controlar la concurrencia.** Muchos usuarios trabajan a la vez sobre los mismos datos. El SGBD agrupa las operaciones en **transacciones** y evita que se interfieran entre sí.
6. **Proteger.** Controla quién puede ver o modificar cada dato mediante usuarios y permisos.

### 1.4 Sistema de bases de datos

Un **sistema de bases de datos** es el conjunto formado por:

* la base de datos,
* el SGBD, y
* los programas que interactúan con el SGBD.

```{figure} images/sistema-bd.png
:width: 50%
:alt: El usuario se comunica con un programa de usuario, que se comunica con el SGBD, que accede a la definición de los datos y a los datos.

Componentes de un sistema de bases de datos.
```

El usuario nunca accede directamente a los ficheros donde se guardan los datos: lo hace siempre a través de un programa (una aplicación web, una app móvil, una herramienta como MySQL Workbench o un cuaderno Jupyter), y ese programa se comunica con el SGBD. Observa también en la figura que el SGBD guarda **dos tipos de información**: los propios datos y la **definición de los datos** (los metadatos: qué tablas hay, qué columnas tienen, de qué tipo son…). Volveremos a esta idea al hablar del diccionario de datos.

### 1.5 SGBD frente a sistemas de gestión de archivos

Antes de los SGBD, las aplicaciones guardaban sus datos directamente en ficheros mediante el **sistema de gestión de archivos** (SGA) del sistema operativo. Cada programa definía el formato de sus propios ficheros y los leía y escribía por su cuenta. Este enfoque plantea varios problemas que los SGBD vinieron a resolver:

| Sistema de gestión de archivos | Sistema gestor de bases de datos |
|---|---|
| Hay que saber en qué archivos están los datos | Se accede por nombre lógico, sin saber dónde se almacenan |
| No hay esquema, solo un listado de archivos | El esquema se guarda en el diccionario de datos |
| No hay lenguaje de consulta | Lenguaje declarativo de consulta (SQL) |
| Problemas con los accesos concurrentes | Control de concurrencia mediante transacciones |
| Todos los usuarios ven lo mismo | Cada usuario puede tener su propia vista |

Un ejemplo ayuda a verlo. Supongamos que la secretaría de una facultad guarda los estudiantes en un fichero `alumnos.csv` y las notas en `notas.csv`. Para obtener «los estudiantes con alguna asignatura suspensa» hay que escribir un programa que abra ambos ficheros, los recorra y cruce los datos. Si mañana se añade una columna a `alumnos.csv`, todos los programas que leen ese fichero pueden dejar de funcionar. Si dos personas modifican el fichero a la vez, una puede sobrescribir los cambios de la otra. Con un SGBD, la misma pregunta se resuelve con una consulta SQL de pocas líneas, y el SGBD se encarga del formato de almacenamiento, de los accesos simultáneos y de los permisos.

### 1.6 Desarrollo de la base de datos

Como la base de datos es el núcleo del sistema de información, es también un **elemento crítico**: un error en su diseño se arrastra a todas las aplicaciones que la usan y es muy costoso de corregir más adelante. Por eso su diseño exige un **análisis exhaustivo de los datos y de los procesos** de la organización.

```{figure} images/desarrollo-bd.png
:width: 50%
:alt: El equipo del proyecto en el centro recibe información de dirección, secretaría, profesorado, estudiantes, servicios TIC y biblioteca.

El equipo del proyecto sintetiza lo que aportan los distintos usuarios (ejemplo: una universidad).
```

En este análisis:

* Los **usuarios con más experiencia** de cada área identifican los procesos, las actividades y las entidades que manejan. En una universidad, la secretaría conoce el proceso de matrícula, el profesorado conoce la evaluación y la biblioteca conoce los préstamos.
* El **equipo del proyecto** sintetiza toda esa información en un modelo del negocio y en una estructura de la información común para toda la organización.

Las técnicas para hacer este diseño de forma sistemática (el modelo Entidad-Relación y el paso al modelo relacional) se estudian en los temas siguientes.

## 2. Arquitectura e independencia de datos

### 2.1 Arquitectura ANSI/SPARC

Una de las grandes ventajas de los SGBD es que ofrecen una **visión abstracta de los datos**: ocultan los detalles de cómo se almacenan realmente. La arquitectura **ANSI/SPARC**, propuesta en los años 70 por el comité de estándares estadounidense, organiza esa abstracción en **tres niveles**, cada uno descrito por un esquema:

```{figure} images/ansi-sparc.png
:width: 90%
:alt: Tres niveles: varias vistas en el nivel externo, el nivel conceptual en el centro y el nivel físico abajo.

Los tres niveles de la arquitectura ANSI/SPARC.
```

Nivel externo
: Las **vistas** o parcelas de la base de datos que ve cada usuario o aplicación. Cada una se describe con un **esquema externo**. Puede haber muchas.

Nivel conceptual
: Describe **todos los datos** de la organización y las relaciones entre ellos, sin entrar en cómo se almacenan. Se describe con el **esquema conceptual**, y hay uno solo.

Nivel interno (físico)
: Describe **cómo se almacenan** los datos en disco: ficheros, estructuras de almacenamiento, índices… Se describe con el **esquema interno**.

Veámoslo con la base de datos de una universidad:

* **Esquema conceptual:** las tablas `Estudiante`, `Asignatura` y `Matricula`, con todas sus columnas y restricciones.
* **Esquemas externos:** la secretaría ve los datos personales y las matrículas de todos los estudiantes; un profesor ve solo la lista de estudiantes de sus asignaturas; un estudiante ve solo su propio expediente. En SQL, estas vistas se implementan con `CREATE VIEW` y con permisos.
* **Esquema interno:** en MySQL, cada tabla se guarda en ficheros del motor de almacenamiento InnoDB, organizada como un árbol B+ por la clave primaria, con índices adicionales sobre algunas columnas.

### 2.2 Independencia de datos

La consecuencia más importante de separar los niveles es la **independencia de datos**: la capacidad de modificar un esquema sin afectar a los esquemas de nivel superior. Hay dos tipos.

**Independencia física.** Se puede modificar el esquema interno sin afectar al esquema conceptual. Por ejemplo, si las consultas por apellido son lentas, el administrador puede crear un índice:

```sql
CREATE INDEX idx_apellidos ON Estudiante (apellidos);
```

Las tablas no cambian, las consultas se escriben igual y las aplicaciones no se enteran: simplemente van más rápido.

**Independencia lógica.** Se puede modificar el esquema conceptual sin afectar a los esquemas externos. Por ejemplo, si hay que guardar el correo institucional de cada estudiante:

```sql
ALTER TABLE Estudiante ADD COLUMN email VARCHAR(100);
```

Las vistas y los programas que ya existían siguen funcionando, porque no usan la columna nueva.

La independencia lógica es más difícil de conseguir que la física. Si en lugar de añadir una columna se elimina una que una vista utiliza, esa vista dejará de funcionar. Aun así, los SGBD permiten absorber muchos cambios redefiniendo las vistas sin tocar las aplicaciones.

Sin independencia de datos, cualquier cambio en el almacenamiento o en la estructura obligaría a revisar y recompilar todas las aplicaciones. Es exactamente el problema que tenían los sistemas de archivos.

## 3. Modelos de datos

### 3.1 Qué es un modelo de datos

Un **modelo de datos** es una notación para describir los datos. Dicho de forma más precisa, es un conjunto de herramientas para:

1. **Describir los datos:** qué información se guarda.
2. **Expresar las relaciones** entre ellos: cómo se conectan.
3. **Establecer la semántica:** qué significa cada dato.
4. **Definir restricciones:** qué valores son válidos.

Todo modelo de datos proporciona, además, unas **operaciones** para consultar y modificar los datos. En el modelo relacional, por ejemplo, la estructura son las tablas, las restricciones son las claves y las operaciones son las del álgebra relacional y SQL.

### 3.2 Tipos de modelos de datos

| Grupo | Modelos | Uso típico |
|---|---|---|
| Los más utilizados | Relacional (y sus extensiones objeto-relacionales); semiestructurado (JSON, XML) | Sistemas de gestión, intercambio de datos, aplicaciones web |
| NoSQL | Documentos, clave-valor, columnas anchas, grafos | Grandes volúmenes distribuidos, estructura flexible |
| Para análisis | Multidimensional; vectorial | Almacenes de datos; búsqueda semántica e inteligencia artificial |
| Históricos | Jerárquico; red | Sistemas antiguos que aún siguen en uso |
| De alto nivel (diseño) | Entidad-Relación; UML | Diseño conceptual, independiente del SGBD |

En esta asignatura usaremos el **modelo Entidad-Relación** para el diseño y el **modelo relacional** (con SQL) para la implementación.

### 3.3 Modelo relacional

El modelo relacional, propuesto por E. F. Codd en 1970, representa los datos como **filas** (tuplas) de **tablas** (relaciones). Cada columna es un **atributo** y cada fila describe un elemento:

**Tabla `Peliculas`**

| titulo | anio | duracion | genero |
|---|--:|--:|---|
| Lo que el viento se llevó | 1939 | 231 | drama |
| La guerra de las galaxias | 1977 | 124 | cienciaFicción |
| Wayne's World | 1992 | 95 | comedia |

Su gran ventaja es la sencillez: todo son tablas, y las consultas se expresan de forma **declarativa**, indicando *qué* queremos y no *cómo* obtenerlo:

```sql
SELECT titulo, anio
FROM Peliculas
WHERE anio > 1970;
```

El resultado de una consulta es, a su vez, otra tabla:

| titulo | anio |
|---|--:|
| La guerra de las galaxias | 1977 |
| Wayne's World | 1992 |

El modelo relacional es el más extendido en los sistemas de gestión y es el protagonista de esta asignatura. Lo estudiaremos con detalle en los temas 3 y 4.

### 3.4 Modelo semiestructurado

El modelo semiestructurado representa los datos como **árboles o grafos**. Tiene dos rasgos característicos:

* Los datos son **autodescriptivos**: cada valor va acompañado de su etiqueta, así que no hace falta un esquema separado para interpretarlos.
* La estructura es **flexible**: no todos los elementos tienen que tener los mismos campos.

Hoy su formato más extendido es **JSON**, el que usan casi todas las API web y bases de datos documentales como MongoDB. **XML** sigue muy presente en documentos, configuración e intercambio entre organizaciones. Fíjate en que la segunda película no tiene duración ni género, algo que en una tabla relacional obligaría a usar valores nulos:

```json
[
  {
    "título": "Star Wars",
    "año": 1977,
    "duración": 124,
    "género": "sciFi"
  },
  {
    "título": "Alien",
    "año": 1979
  }
]
```

```xml
<Películas>
  <Película>
    <Título>Star Wars</Título>
    <Año>1977</Año>
    <Duración>124</Duración>
    <Género>sciFi</Género>
  </Película>
  <Película>
    <Título>Alien</Título>
    <Año>1979</Año>
  </Película>
</Películas>
```

Los SGBD relacionales actuales también admiten datos semiestructurados. MySQL, por ejemplo, tiene un tipo de columna `JSON` y funciones para consultarlo.

### 3.5 Modelos jerárquico y en red

Son los modelos de los primeros SGBD, en los años 60 y 70. Los dos guardan los datos en **registros** unidos por **enlaces** (punteros), y se diferencian en la forma de organizarlos.

En el **modelo jerárquico**, los registros se organizan en **árboles**: cada registro tiene un único padre. El ejemplo más conocido es IMS, de IBM (1966), que se usó en el programa Apolo y todavía funciona en grandes bancos.

```{figure} images/modelo-jerarquico.png
:width: 90%
:alt: Árbol con clientes y sus cuentas; la cuenta 2 aparece duplicada bajo Ángel y bajo Alberto.

Modelo jerárquico: clientes y sus cuentas.
```

El problema aparece cuando un dato tiene dos «padres». La cuenta 2 es compartida por Ángel y Alberto, y en un árbol hay que **duplicarla**. Esa redundancia es peligrosa: si se actualiza el saldo en una copia y no en la otra, la base de datos queda inconsistente.

En el **modelo en red** (estándar CODASYL, SGBD como IDMS), los registros se organizan en **grafos**: un registro puede tener varios padres, así que la cuenta compartida aparece una sola vez.

```{figure} images/modelo-red.png
:width: 70%
:alt: Clientes a la izquierda y cuentas a la derecha unidos por enlaces; la cuenta 2 está enlazada con Ángel y con Alberto.

Modelo en red: la cuenta 2 se comparte sin duplicarla.
```

Los dos modelos tenían una limitación común: para consultar los datos, el programador tenía que **navegar** por los enlaces registro a registro y conocer la estructura física. El modelo relacional sustituyó los punteros por valores (las claves) y la navegación por consultas declarativas, y por eso acabó desplazándolos.

### 3.6 Modelo Entidad-Relación

El modelo Entidad-Relación (E-R), propuesto por P. Chen en 1976, es un **modelo de alto nivel**: sirve para diseñar la base de datos de forma independiente del SGBD que se vaya a usar. Representa la base de datos como:

* **Conjuntos de entidades** (rectángulos): los objetos del mundo real sobre los que guardamos información, como actores, películas o estudios.
* **Relaciones** (rombos): las asociaciones entre entidades, como «un actor actúa en una película».
* **Atributos** (óvalos): las propiedades de cada entidad. Los subrayados forman la clave.

```{figure} images/modelo-er.png
:width: 70%
:alt: Diagrama E-R con las entidades Actores, Películas y Estudios y las relaciones Actúa en y Pertenece a.

Diagrama Entidad-Relación de una base de datos de películas.
```

La flecha que apunta a *Estudios* indica que cada película pertenece **como mucho a un** estudio, mientras que un estudio puede tener muchas películas. El modelado conceptual con el modelo E-R se estudia en el Tema 2.

### 3.7 UML en bases de datos

UML (*Unified Modeling Language*) es el lenguaje estándar de modelado en ingeniería del software. Sus **diagramas de clases** también sirven para diseñar bases de datos, como alternativa al modelo E-R:

* las **clases** equivalen a los conjuntos de entidades, con sus atributos dentro de la caja (PK marca la clave primaria);
* las **asociaciones** equivalen a las relaciones, y la **multiplicidad** (`0..1`, `0..*`) indica cuántos objetos pueden participar en cada extremo.

```{figure} images/modelo-uml.png
:width: 65%
:alt: Diagrama de clases UML con Estudios, Películas y Actores y sus asociaciones con multiplicidades.

El mismo diseño expresado en UML.
```

El diagrama expresa lo mismo que el E-R anterior: una película pertenece a 0 o 1 estudios (`0..1`), un estudio tiene cualquier número de películas (`0..*`) y la relación entre actores y películas es de muchos a muchos.

### 3.8 Modelos NoSQL

Con el crecimiento de la Web aparecieron aplicaciones con volúmenes de datos enormes, repartidos entre muchos servidores y con estructuras que cambian con frecuencia. Para ellas surgieron los SGBD **NoSQL** (*Not only SQL*), que renuncian a parte de las garantías del modelo relacional a cambio de escalabilidad y flexibilidad. Hay cuatro familias principales:

| Modelo | Idea | Ejemplo de dato | SGBD |
|---|---|---|---|
| Documentos | Documentos JSON con estructura flexible | `{"título": "Star Wars", "año": 1977}` | MongoDB |
| Clave-valor | Acceso muy rápido a un valor a partir de su clave | `sesion:42 → "ana"` | Redis |
| Columnas anchas | Filas con muchas columnas repartidas entre servidores | `fila → col1, col2, …` | Cassandra |
| Grafos | Nodos y aristas: las relaciones son lo principal | `(Ana)-[:SIGUE]->(Luis)` | Neo4j |

Los modelos NoSQL no sustituyen al relacional: lo complementan. Es habitual que una misma organización use un SGBD relacional para su gestión y uno NoSQL para, por ejemplo, la caché de sesiones o un sistema de recomendaciones.

## 4. El SGBD en funcionamiento

### 4.1 Creación de la base de datos y diccionario de datos

Los SGBD ofrecen **lenguajes e interfaces distintos** para cada tipo de usuario: herramientas gráficas, lenguajes de consulta, bibliotecas para lenguajes de programación… Para crear la base de datos se usa el **DDL**:

1. Se **especifica el esquema conceptual** con sentencias DDL.
2. El SGBD **compila** esas sentencias.
3. El resultado se guarda en el **diccionario de datos** (también llamado catálogo).

```{figure} images/creacion-bd.png
:width: 90%
:alt: Una sentencia CREATE TABLE pasa por el compilador DDL y su resultado se guarda en el diccionario de datos.

Las sentencias DDL se compilan y su resultado se guarda en el diccionario de datos.
```

El diccionario de datos **almacena metadatos** (datos sobre los datos): qué tablas existen, qué columnas tienen, de qué tipo son, qué restricciones, índices y permisos hay… El SGBD lo **consulta en cada operación**: antes de ejecutar una consulta comprueba que las tablas y columnas existen, que el usuario tiene permiso y qué índices puede usar.

En MySQL, el diccionario se puede consultar con SQL mediante las vistas de `INFORMATION_SCHEMA`. Por ejemplo, para ver las columnas de una tabla:

```sql
SELECT COLUMN_NAME, DATA_TYPE, IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'bd' AND TABLE_NAME = 'Peliculas';
```

Además del DDL y el DML, los SGBD relacionales incluyen un **DCL** (*Data Control Language*) para gestionar permisos, con sentencias como `GRANT` y `REVOKE`.

### 4.2 Funciones del administrador de la base de datos

El **administrador de la base de datos** (DBA, *Database Administrator*) es la persona o equipo que tiene el **control centralizado** de la base de datos. Sus funciones son:

1. **Definir el esquema conceptual** con el DDL.
2. **Definir el esquema interno:** decidir los índices y las estructuras de almacenamiento para que el sistema tenga un buen rendimiento.
3. **Modificar los esquemas** cuando cambian los requisitos de la organización.
4. **Gestionar la seguridad:** crear cuentas de usuario y concederles permisos y autorizaciones.
5. **Especificar las restricciones de integridad** que deben cumplir los datos (por ejemplo, que el saldo de una cuenta no puede ser negativo).
6. **Mantener el sistema en operación:** planificar copias de seguridad, recuperar el sistema tras un fallo y vigilar el rendimiento.

En organizaciones pequeñas estas tareas las suele hacer el propio equipo de desarrollo. En los servicios de bases de datos en la nube, parte de ellas (copias de seguridad, actualizaciones, réplicas) las asume el proveedor.

### 4.3 Gestión de transacciones

Las operaciones DML se agrupan en **transacciones**: unidades de trabajo que se ejecutan de forma **atómica** y **aislada** respecto a las demás, y cuyo efecto debe **perdurar** en la base de datos. El ejemplo clásico es una transferencia bancaria de 100 € de la cuenta 1 a la cuenta 2:

```sql
START TRANSACTION;
UPDATE Cuenta SET saldo = saldo - 100 WHERE numero = 1;
UPDATE Cuenta SET saldo = saldo + 100 WHERE numero = 2;
COMMIT;
```

Si el sistema falla entre las dos sentencias, no puede quedar el cargo hecho y el abono sin hacer: o se ejecutan las dos o no se ejecuta ninguna. Las garantías que ofrece un SGBD sobre las transacciones se resumen en las **propiedades ACID**:

Atomicidad (*Atomicity*)
: La transacción se ejecuta entera o no se ejecuta. Si algo falla a mitad, el SGBD deshace lo que se hubiera hecho (`ROLLBACK`).

Consistencia (*Consistency*)
: La base de datos pasa de un estado válido a otro válido. Por ejemplo, peticiones concurrentes de compra no pueden dejar un stock negativo.

Aislamiento (*Isolation*)
: El efecto de una transacción es el mismo que si se ejecutara en solitario, aunque haya otras ejecutándose a la vez.

Durabilidad (*Durability*)
: Una vez confirmada la transacción (`COMMIT`), su efecto no se pierde, aunque el sistema falle justo después.

Las transacciones, junto con la seguridad, se estudian a fondo en el Tema 6.

### 4.4 Estructura de un SGBD

Para terminar, veamos cómo encajan todas las piezas dentro de un SGBD.

```{figure} images/estructura-sgbd.png
:width: 100%
:alt: Usuarios, interfaces y componentes internos de un SGBD: precompilador DML, procesador de consultas, compilador DDL, gestor de la base de datos, gestor de archivos, archivos de datos y diccionario de datos.

Estructura de un SGBD.
```

Cada tipo de usuario accede al SGBD por una vía distinta:

* Los **usuarios finales** usan **programas de aplicación** ya hechos (la web de matrícula, la app del banco). No necesitan saber que hay una base de datos detrás.
* Los **programadores de aplicaciones** escriben esos programas en un lenguaje de propósito general (el *lenguaje anfitrión*: Python, Java…) e incluyen en ellos llamadas al SGBD. El **precompilador DML** traduce esas llamadas y el resultado forma parte del **código objeto** de la aplicación.
* Los **usuarios avanzados** escriben directamente **consultas** en SQL, que analiza y optimiza el **procesador de consultas**.
* El **administrador** define el **esquema** con sentencias DDL, que traduce el **compilador DDL** y que se guardan en el **diccionario de datos**.

Todas las peticiones llegan al **gestor de la base de datos**, el corazón del SGBD, que comprueba los permisos y las restricciones, coordina las transacciones y pide los datos al **gestor de archivos**. Este, a su vez, lee y escribe en disco los **archivos de datos**. El gestor de la base de datos consulta continuamente el **diccionario de datos**, que también reside en disco.

## Resumen

* Una **base de datos** es un conjunto de datos relacionados que persisten en el tiempo. El **SGBD** es el software que permite definirla, construirla y manipularla, y el **sistema de bases de datos** incluye además los programas que la usan.
* Los SGBD resuelven los problemas de los **sistemas de archivos**: acceso por nombre lógico, esquema explícito, lenguaje de consulta, control de concurrencia y vistas por usuario.
* La **arquitectura ANSI/SPARC** separa tres niveles (externo, conceptual e interno). Esa separación proporciona **independencia física** y **lógica** de los datos.
* Un **modelo de datos** sirve para describir datos, relaciones, semántica y restricciones. El **relacional** es el más extendido; el **E-R** y **UML** se usan para el diseño, y los modelos **semiestructurado** y **NoSQL** dan flexibilidad y escalabilidad.
* El **DDL** define el esquema, que se guarda en el **diccionario de datos**; el **DML** consulta y modifica los datos. El **DBA** tiene el control centralizado de la base de datos.
* Las **transacciones** garantizan las propiedades **ACID**: atomicidad, consistencia, aislamiento y durabilidad.

## Ejercicios de autoevaluación

**Ejercicio 1.** Explica con tus palabras la diferencia entre una base de datos, un SGBD y un sistema de bases de datos. Pon un ejemplo de cada uno relacionado con la Universidad de Almería.

:::{dropdown} Solución
La **base de datos** son los datos de la universidad: estudiantes, asignaturas, matrículas, calificaciones… El **SGBD** es el software que los gestiona, por ejemplo Oracle o MySQL. El **sistema de bases de datos** es el conjunto completo: esa base de datos, el SGBD y las aplicaciones que la usan, como la web de matrícula o el campus virtual.
:::

**Ejercicio 2.** Una empresa guarda sus pedidos en hojas de cálculo que comparten varios empleados por correo electrónico. Identifica al menos tres problemas de este enfoque y explica cómo los resolvería un SGBD.

:::{dropdown} Solución
Algunos problemas: **varias copias** del mismo fichero que se desincronizan (redundancia e inconsistencia); **accesos concurrentes**, porque dos empleados modifican el mismo pedido y uno pierde sus cambios; **no hay lenguaje de consulta**, así que una pregunta como «pedidos pendientes de clientes de Almería» exige filtrar a mano; **no hay control de acceso**, porque cualquiera que reciba el fichero ve todos los datos; y **no hay recuperación ante fallos**. Un SGBD mantiene una única copia de los datos, controla la concurrencia con transacciones, ofrece SQL para consultar, gestiona usuarios y permisos y permite recuperar el sistema mediante copias de seguridad.
:::

**Ejercicio 3.** Indica si cada uno de estos cambios pone a prueba la independencia física o la lógica: (a) mover la base de datos a un disco SSD más rápido; (b) dividir la tabla `Cliente` en `Cliente` y `DireccionCliente`; (c) crear un índice sobre la columna `fecha` de `Pedido`.

:::{dropdown} Solución
(a) **Física**: cambia el almacenamiento, no el esquema conceptual. (b) **Lógica**: cambia el esquema conceptual; las vistas que usaban `Cliente` tendrán que redefinirse (por ejemplo, como una combinación de las dos tablas) para que las aplicaciones no se vean afectadas. (c) **Física**: un índice es parte del esquema interno.
:::

**Ejercicio 4.** ¿Qué modelo de datos elegirías para cada caso? (a) La contabilidad de una empresa; (b) la red de «seguidores» de una red social; (c) el catálogo de una tienda online en la que cada tipo de producto tiene atributos distintos; (d) el diseño inicial de la base de datos de una biblioteca, antes de elegir SGBD.

:::{dropdown} Solución
(a) **Relacional**: datos muy estructurados y necesidad de transacciones ACID. (b) **Grafos**: lo importante son las relaciones entre usuarios. (c) **Documentos** (o semiestructurado): cada producto puede tener campos distintos. (d) **Entidad-Relación** o **UML**: son modelos de alto nivel, independientes del SGBD.
:::

**Ejercicio 5.** En la transferencia bancaria de la sección 4.3, ¿qué propiedad ACID se vería comprometida en cada caso? (a) Se cae el servidor después del primer `UPDATE`; (b) otra transacción lee el saldo de la cuenta 1 entre los dos `UPDATE` y lo usa para conceder un préstamo; (c) tras el `COMMIT`, un corte de luz hace que se pierda la transferencia.

:::{dropdown} Solución
(a) **Atomicidad**: el cargo se habría hecho sin el abono. (b) **Aislamiento**: la otra transacción ha visto un estado intermedio. (c) **Durabilidad**: una transacción confirmada no puede perderse.
:::

## Bibliografía

* H. Garcia-Molina, J. D. Ullman, J. Widom. *Database Systems: The Complete Book*, 2.ª ed. Pearson, 2009. Capítulo 1.
* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulo 1.
* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 1 y 2.
* [Documentación de MySQL 8.4](https://dev.mysql.com/doc/refman/8.4/en/).

## Recursos

* [Presentación del tema (PDF)](tema1-presentacion.pdf)
* [Lab 00. Entorno de trabajo](../../Labs/Lab00/entorno.ipynb): MySQL y Jupyter para probar las sentencias SQL de este tema.
