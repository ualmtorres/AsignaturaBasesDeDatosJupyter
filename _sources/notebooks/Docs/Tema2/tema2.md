# Tema 2. Modelado conceptual de bases de datos

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

Antes de crear una sola tabla hay que entender bien el problema: qué cosas interesan a la organización, qué se sabe de cada una y cómo se relacionan entre sí. Este tema presenta las herramientas para describirlo de forma precisa e independiente del SGBD: el modelo Entidad-Relación y los diagramas de clases de UML. También explica cómo se traduce ese diseño a las tablas del modelo relacional, que es lo que finalmente se implementa en MySQL.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Situar el diseño conceptual dentro del proceso de diseño de una base de datos.
* Identificar entidades, atributos, relaciones, claves y cardinalidades en la descripción de un problema.
* Dibujar diagramas Entidad-Relación con entidades débiles, relaciones n-arias y recursivas, generalización y agregación.
* Traducir un diagrama Entidad-Relación a un esquema de tablas con sus claves primarias y ajenas.
* Tomar decisiones de diseño razonadas y expresar el mismo modelo con un diagrama de clases UML.

**Duración estimada:** 9 horas.

**Presentación del tema:** [Tema 2. Modelado conceptual de bases de datos (PDF)](tema2-presentacion.pdf)

## 1. Diseño de bases de datos

### 1.1 Por qué un modelo conceptual

Diseñar una base de datos exige saber qué datos se van a guardar, cómo se relacionan y qué restricciones deben cumplir. Casi todos los SGBD que se usan en las organizaciones son relacionales, y en el modelo relacional todo se expresa con un único concepto: la tabla (relación). Es un modelo muy potente para almacenar y consultar, pero poco expresivo para describir la realidad. En una tabla no se distingue a simple vista si una columna es un dato propio, una referencia a otra tabla o parte de una relación entre varias.

Por eso el diseño se hace en dos pasos:

1. Primero se describe el problema con un **modelo conceptual** (Entidad-Relación o UML), que ofrece conceptos cercanos a la forma en que pensamos: objetos, propiedades, asociaciones, jerarquías…
2. Después ese **esquema conceptual** se traduce de forma sistemática al modelo relacional, que es el que entiende el SGBD.

### 1.2 Proceso de diseño de una base de datos

El diseño conceptual es solo una de las fases del proceso completo:

```{figure} images/proceso-diseno.png
:width: 100%
:alt: Fases del diseño de los datos (requisitos, diseño conceptual, lógico y físico) y de las operaciones (análisis funcional, diseño de programas, implementación de transacciones).

Fases del diseño de una base de datos y de sus aplicaciones.
```

Requisitos
: Se recogen y analizan las necesidades de la organización, normalmente entrevistando a los usuarios. Se obtienen dos tipos de requisitos: qué datos hay que guardar y qué operaciones hay que hacer con ellos.

Diseño conceptual
: Los requisitos de datos se describen con un modelo de alto nivel (E-R o UML). El resultado es el **esquema conceptual**. Es independiente del SGBD: el mismo diagrama sirve para MySQL, PostgreSQL u Oracle.

Diseño lógico
: El esquema conceptual se transforma en el modelo de datos del SGBD elegido. En nuestro caso se obtiene un conjunto de tablas: el **esquema lógico**.

Diseño físico
: Se deciden las estructuras de almacenamiento y los índices para que las operaciones sean eficientes. Es el **esquema interno** de la arquitectura ANSI/SPARC (Tema 1).

En paralelo, los requisitos funcionales dan lugar al análisis de las operaciones, al diseño de los programas y a la implementación de las transacciones. La línea discontinua de la figura separa lo que no depende del SGBD (requisitos y diseño conceptual) de lo que sí depende.

En este tema nos ocupamos del diseño conceptual y del paso al modelo relacional. El modelo relacional se estudia a fondo en el Tema 3, y la normalización, que permite comprobar la calidad de las tablas obtenidas, en el Tema 5.

## 2. El modelo Entidad-Relación

### 2.1 Entidades, atributos y relaciones

El **modelo Entidad-Relación** (E-R) fue propuesto por Peter Chen en 1976. Describe la realidad con tres conceptos:

* **Entidades:** los objetos del mundo real que nos interesan y que se distinguen unos de otros, como el cliente Juan López.
* **Atributos:** las propiedades que describen a las entidades, como su nombre o su NIF.
* **Relaciones:** las asociaciones entre entidades, como «Juan López es titular de la cuenta 254».

Su gran ventaja es la notación gráfica, el **diagrama E-R**. Es lo bastante sencilla para discutirla con usuarios que no son informáticos y lo bastante precisa para traducirla después a tablas.

### 2.2 Entidades y conjuntos de entidades

Entidad
: Objeto que existe y se puede distinguir de los demás: Juan López, con DNI 37465748. Puede ser concreta (una persona, un libro) o abstracta (un curso, un color).

Conjunto de entidades
: Agrupación de entidades del mismo tipo, que comparten las mismas propiedades: Clientes, Libros, Asignaturas.

En el diagrama dibujamos **conjuntos de entidades**, no entidades individuales. Cuando escribimos `Cliente` en un rectángulo nos referimos a todos los clientes. Cada cliente concreto será, al final, una fila de la tabla `Cliente`.

### 2.3 Atributos y dominios

Los **atributos** son las características que describen a las entidades de un conjunto (nombreCliente, NIF…). El **dominio** de un atributo es el conjunto de valores que puede tomar: un NIF válido, una fecha, un número entre 1 y 5…

Según su estructura, los atributos pueden ser:

| Tipo de atributo | Qué es | Ejemplo |
|---|---|---|
| Simple | Un único valor atómico | NIF, año de nacimiento |
| Compuesto | Formado por varios componentes | dirección: tipo de calle, nombre y número |
| Multivaluado | Puede tomar varios valores a la vez | teléfonos de un cliente |
| Derivado | Se calcula a partir de otros atributos | antigüedad, a partir de la fecha de la primera compra |

Distinguir estos tipos es importante porque cada uno se traduce de forma distinta a tablas. Un atributo compuesto se suele descomponer en varias columnas. Un multivaluado necesita una tabla aparte (una tabla `Telefono` con el cliente y el número). Un derivado normalmente no se guarda: se calcula en la consulta.

### 2.4 Relaciones y conjuntos de relaciones

Relación
: Asociación entre varias entidades: Juan Pérez es titular de la cuenta 254.

Conjunto de relaciones
: Agrupación de relaciones del mismo tipo entre conjuntos de entidades. Por ejemplo, Titular relaciona el conjunto Cliente con el conjunto Cuenta.

```{figure} images/relaciones-instancias.png
:width: 45%
:alt: Clientes a la izquierda y cuentas a la derecha unidos por líneas; cada línea es una relación del conjunto Titular.

Cada línea es una relación; todas juntas forman el conjunto de relaciones Titular.
```

La mayoría de las relaciones son **binarias** (relacionan dos conjuntos), pero también pueden ser **n-arias** (apartado 4.1).

### 2.5 Atributos descriptivos y papeles

Las relaciones también pueden tener atributos, llamados **atributos descriptivos**. Piensa en el puesto que ocupa un empleado. No es un atributo del empleado, porque puede trabajar en varias empresas con puestos distintos. Tampoco es de la empresa. Pertenece a la relación entre ambos: TrabajaEn.

El **papel** (rol) de una entidad en una relación es la función que desempeña en ella. Normalmente coincide con el nombre del conjunto de entidades y no hace falta indicarlo. Pero en las **relaciones recursivas**, que relacionan un conjunto consigo mismo, es imprescindible. En Supervisa, un empleado actúa como supervisor y otro como supervisado.

```{figure} images/papeles.png
:width: 85%
:alt: A la izquierda, Empleado TrabajaEn Empresa con el atributo puesto en la relación. A la derecha, Empleado Supervisa a Empleado con los papeles supervisor y supervisado.

Atributo descriptivo de una relación y papeles en una relación recursiva.
```

### 2.6 Cardinalidad de asignación

La **cardinalidad de asignación** indica con cuántas entidades de un conjunto se puede relacionar una entidad del otro. Dados dos conjuntos A y B:

Uno a uno (1:1)
: Cada entidad de A se relaciona como mucho con una de B, y viceversa. Una sucursal tiene un director, y un director dirige una sucursal.

Uno a muchos (1:M)
: Una entidad de A se puede relacionar con varias de B, pero cada una de B con una sola de A. Una sucursal tiene muchos empleados; cada empleado trabaja en una sucursal. Vista desde el otro lado, es muchos a uno (M:1).

Muchos a muchos (M:N)
: Una entidad de A se relaciona con varias de B y una de B con varias de A. Un cliente puede ser titular de varias cuentas y una cuenta puede tener varios titulares.

```{figure} images/cardinalidad.png
:width: 90%
:alt: Tres diagramas de puntos unidos por líneas que ilustran las cardinalidades 1:1, 1:M y M:N.

Cardinalidades de asignación.
```

La cardinalidad no es una cuestión de gusto: la impone la realidad que se modela, y hay que preguntarla a los usuarios. Además, determina cómo se pasa la relación a tablas (apartado 6) y expresa **dependencias funcionales**, que se estudian en el Tema 5.

### 2.7 Claves de un conjunto de entidades

Una **clave** es un conjunto de atributos que identifica a cada entidad del conjunto, es decir, que no se repite en dos entidades distintas.

* **Clave simple:** un solo atributo, como el NIF de una persona o el ISBN de un libro.
* **Clave compuesta:** varios atributos, como el número de pedido y el número de línea en las líneas de un pedido.

Hay tres tipos de claves, cada uno contenido en el anterior:

```{figure} images/claves.png
:width: 45%
:alt: Tres recuadros anidados: superclave, clave candidata y clave primaria.

Superclave, clave candidata y clave primaria.
```

Superclave
: Cualquier conjunto de atributos que identifica a la entidad, aunque le sobren atributos: {NIF, nombre} identifica a un estudiante, pero el nombre sobra.

Clave candidata
: Superclave mínima: si se le quita cualquier atributo, deja de identificar. Puede haber varias: {NIF} y {email}.

Clave primaria
: La clave candidata elegida por el diseñador para identificar las entidades: NIF.

Al elegir la clave primaria conviene que sea estable (que no cambie con el tiempo) y corta. Por eso es tan habitual añadir un identificador numérico artificial (`idCliente`, `idPedido`), que en MySQL se genera con `AUTO_INCREMENT`.

### 2.8 Entidades fuertes y débiles

Una **entidad fuerte** tiene clave propia. Una **entidad débil** no la tiene: para identificarse depende de otra entidad, llamada **dominante**.

El ejemplo típico son las líneas de una factura. El número de línea (1, 2, 3…) solo identifica una línea **dentro de su factura**, porque todas las facturas tienen una línea 1. A ese atributo se le llama **discriminador**. La clave de una línea es la combinación de la clave de la factura y el discriminador: (numeroFactura, numeroLinea).

```{figure} images/entidad-debil.png
:width: 70%
:alt: Factura relacionada mediante el doble rombo Contiene con la entidad débil LineaFactura, dibujada con doble rectángulo; numeroLinea tiene un subrayado discontinuo.

Entidad débil LineaFactura y su entidad dominante Factura.
```

Las entidades débiles:

* existen solo mientras existe su entidad dominante (si se borra la factura, se borran sus líneas);
* se relacionan 1:M con la dominante: una factura tiene muchas líneas y cada línea pertenece a una factura;
* tienen como atributos los suyos propios más, a efectos de identificación, la clave de la dominante.

## 3. Diagramas Entidad-Relación

### 3.1 Notación

Un diagrama E-R es un grafo que representa conjuntos de entidades, atributos y relaciones. En la asignatura usamos esta notación:

```{figure} images/notacion-er.png
:width: 90%
:alt: Símbolos: rectángulo, doble rectángulo, rombo, doble rombo, atributos con círculo (relleno para la clave), círculo doble para multivaluado, círculo discontinuo para derivado y flecha.

Símbolos de los diagramas E-R.
```

* **Rectángulos:** conjuntos de entidades. Doble contorno para las entidades débiles.
* **Rombos:** conjuntos de relaciones. Doble contorno para la relación de identificación entre una entidad débil y su dominante.
* **Atributos:** se dibujan con un círculo unido a su entidad o relación. El círculo relleno marca la clave, el doble los atributos multivaluados y el discontinuo los derivados.
* **Líneas:** unen los elementos anteriores.

### 3.2 Cardinalidad en el diagrama

La cardinalidad se indica **a la llegada**: una flecha apunta al conjunto que actúa como «1» y una línea sin flecha llega al que actúa como «muchos».

```{figure} images/cardinalidad-diagrama.png
:width: 60%
:alt: Sucursal Dirige Director con flechas a ambos lados (1:1); Empleado TrabajaEn Sucursal con flecha hacia Sucursal (M:1); Cliente Titular Cuenta sin flechas (M:N).

Representación de las cardinalidades 1:1, M:1 y M:N.
```

En el ejemplo M:1, la flecha llega a `Sucursal`: cada empleado trabaja en **una** sucursal. También se puede anotar en cada extremo el mínimo y el máximo con la forma mín..máx: `0..1`, `1..1`, `0..m`, `1..m`, o un rango concreto como `2..2` (un partido tiene exactamente dos equipos). El mínimo indica si la participación es opcional (0) u obligatoria (1).

### 3.3 Ejemplos

El primer ejemplo modela los pedidos de una librería online:

```{figure} images/ejemplo-libreria.png
:width: 100%
:alt: Libro Incluye Pedido EsDe Cliente, con sus atributos; Incluye tiene los atributos unidadesCompradas y precioDeCompra.

Pedidos de una librería.
```

Veamos cómo se lee:

* Un pedido **incluye** varios libros, y un libro aparece en muchos pedidos: es una relación M:N.
* Las unidades compradas y el precio de compra no son del libro ni del pedido, sino de cada libro dentro de cada pedido. Por eso son atributos descriptivos de `Incluye`. El precio de compra se guarda aparte del precio actual del libro porque este puede cambiar y el pedido debe conservar lo que se pagó.
* Un pedido **es de** un único cliente (la flecha llega a `Cliente`), y un cliente puede tener muchos pedidos: M:1.

El segundo ejemplo es un banco en el que las transacciones dependen de su cuenta:

```{figure} images/ejemplo-cuentas.png
:width: 100%
:alt: Cuenta Tiene Transaccion (débil), UsadaPor entre Cuenta y OperadorAutorizado, y RealizadaPor entre Transaccion y OperadorAutorizado.

Cuentas, transacciones y operadores autorizados.
```

`Transaccion` es una entidad débil: su número (discriminador) solo la identifica dentro de su cuenta. Cada transacción la realiza un único operador autorizado (`RealizadaPor`, M:1), y cada cuenta puede ser usada por varios operadores (`UsadaPor`, M:N).

### 3.4 Notaciones alternativas

No existe una notación E-R única, y conviene reconocer las más habituales.

**Atributos dentro de la entidad.** Cuando hay muchos atributos, los círculos ocupan mucho espacio. Una alternativa es escribirlos dentro del rectángulo, con la clave subrayada. La cardinalidad se escribe entonces con mín..máx en cada extremo de la relación:

```{figure} images/notacion-alternativa.png
:width: 100%
:alt: Libro, Pedido y Cliente con los atributos dentro; cardinalidades (1..m), (0..m), (0..m) y (1..1); Cuenta Tiene Transaccion con el discriminador subrayado de forma discontinua.

Notación con los atributos dentro de la entidad y cardinalidades mín..máx.
```

**Notación pata de gallo (crow's foot).** Es la que usa MySQL Workbench (Lab 02) y muchas herramientas de modelado. Cada extremo de la línea lleva dos símbolos: el más alejado de la entidad indica el mínimo (círculo para 0, barra para 1) y el más cercano el máximo (barra para 1, «pata» para muchos).

```{figure} images/pata-gallo.png
:width: 100%
:alt: Leyenda de la notación pata de gallo y diagrama Libro, Incluye, Pedido, EsDe y Cliente con estos símbolos.

Notación pata de gallo.
```

Como en la notación de flechas, la cardinalidad se lee **desde el otro extremo**. Junto a `Cliente` hay «uno y solo uno»: cada pedido es de exactamente un cliente. Junto a `Pedido`, en el lado de `EsDe`, hay «cero o muchos»: un cliente tiene cero o muchos pedidos.

### 3.5 Atributos compuestos, multivaluados y derivados

```{figure} images/atributos-compuestos.png
:width: 45%
:alt: Cliente con sus atributos; direccionCliente se descompone en tipoCalle, nombreCalle y numeroCalle; telefonosCliente con doble círculo; antiguedadCliente con círculo discontinuo.

Atributos compuestos, multivaluados y derivados.
```

* **Compuesto:** sus componentes cuelgan del atributo. `direccionCliente` se descompone en tipo, nombre y número de calle.
* **Multivaluado:** doble círculo. Un cliente puede tener varios teléfonos.
* **Derivado:** círculo discontinuo. La antigüedad del cliente se calcula a partir de la fecha de su primera compra, así que no hace falta guardarla.

Con los atributos dentro de la entidad, los componentes se escriben con sangría, los multivaluados con su cardinalidad, como `telefonosCliente (1..m)`, y los derivados con una barra delante: `/antiguedadCliente`.

## 4. Relaciones n-arias y recursivas

### 4.1 Relaciones de grado mayor que dos

El **grado** (o aridad) de una relación es el número de conjuntos de entidades que participan en ella. La mayoría son binarias, pero a veces una asociación solo tiene sentido con tres o más participantes a la vez. Es una relación **ternaria** (grado 3), o en general n-aria.

```{figure} images/ternaria.png
:width: 80%
:alt: Persona, Equipo y Proyecto unidos por el rombo Usa.

Relación ternaria Usa.
```

`Usa` registra que una persona usa un equipo **en** un proyecto concreto. No es lo mismo que tres relaciones binarias. Si solo guardásemos qué equipos usa cada persona y en qué proyectos trabaja, no sabríamos con qué equipo trabaja cada persona en cada proyecto.

### 4.2 Transformar una relación n-aria en binarias

Algunos modelos y herramientas solo admiten relaciones binarias. En ese caso la relación n-aria se convierte en un **conjunto de entidades**, y este se relaciona M:1 con cada uno de los conjuntos originales:

```{figure} images/naria-binarias.png
:width: 80%
:alt: Usa convertida en entidad, relacionada con Persona, Equipo y Proyecto mediante UsaPersona, UsaEquipo y UsaProyecto.

La relación ternaria Usa expresada con relaciones binarias.
```

Cada entidad `Usa` representa una combinación concreta de persona, equipo y proyecto.

### 4.3 Relaciones recursivas

Una **relación recursiva** relaciona un conjunto de entidades consigo mismo. Los papeles distinguen el significado de cada extremo.

```{figure} images/recursivas.png
:width: 100%
:alt: Empleado Supervisa Empleado (supervisor y supervisado) y Producto FormadoPor Producto (compuesto y componente).

Relaciones recursivas 1:M y M:N.
```

* **Supervisa (1:M):** un empleado supervisa a varios empleados, y cada empleado tiene como mucho un supervisor.
* **FormadoPor (M:N):** un producto está formado por otros productos (un ordenador, por una placa, una memoria y un disco), que a su vez pueden formar parte de varios productos.

## 5. Generalización y agregación

### 5.1 Generalización

La **generalización** distingue entidades de nivel superior (más genéricas) y entidades de nivel inferior (más específicas). Es la misma idea que las superclases y subclases de la programación orientada a objetos:

* el conjunto superior tiene los atributos comunes;
* los conjuntos inferiores añaden sus atributos particulares y **heredan** los comunes, incluida la clave.

```{figure} images/generalizacion.png
:width: 45%
:alt: Cuenta generaliza a CuentaCorriente y CuentaAhorro mediante un triángulo Es un.

Las cuentas corrientes y las de ahorro son casos particulares de cuenta.
```

Toda cuenta tiene número y saldo. Las corrientes tienen además un límite de descubierto y las de ahorro un tipo de interés.

### 5.2 Tipos de generalización

Una generalización se caracteriza con dos propiedades independientes:

Total o parcial
: Es **total** si toda entidad del conjunto superior pertenece a algún conjunto inferior: todo profesor es de tiempo completo o de tiempo parcial. Es **parcial** si puede haber entidades que solo están en el superior: una persona puede no ser ni estudiante ni empleado.

Disjunta o solapada
: Es **disjunta** (exclusiva) si cada entidad pertenece como mucho a un conjunto inferior: una cuenta es corriente o de ahorro, no las dos cosas. Es **solapada** si puede pertenecer a varios: una película puede ser de drama y de animación a la vez.

### 5.3 Notación de la generalización

La generalización se dibuja con un triángulo «Es un» que une el conjunto superior con los inferiores. Junto a él se anota el tipo:

```{figure} images/generalizacion-notacion.png
:width: 90%
:alt: Profesor generaliza a ProfesorTiempoCompleto y ProfesorTiempoParcial, con la anotación (total, exclusiva).

Generalización total y exclusiva de Profesor.
```

`ProfesorTiempoCompleto` y `ProfesorTiempoParcial` heredan `NIFProfesor` y el resto de atributos de `Profesor`, y añaden los suyos.

### 5.4 Agregación

El modelo E-R no permite relacionar un conjunto de relaciones con otros conjuntos: las relaciones unen entidades, no relaciones. A veces, sin embargo, lo necesitamos. Supongamos que queremos registrar que un coche pertenece a una **pareja**, no a una persona.

La solución es la **agregación**: el conjunto de relaciones, junto con las entidades que relaciona, se trata como si fuera un conjunto de entidades. Se dibuja encerrándolo en un recuadro, que puede participar en otras relaciones:

```{figure} images/agregacion.png
:width: 80%
:alt: Persona y la relación recursiva Pareja encerradas en un recuadro; el recuadro se relaciona con Coche mediante EsDe.

Agregación de Persona y Pareja.
```

## 6. Paso a tablas

### 6.1 Reglas generales

Un diagrama E-R se puede transformar en un conjunto de tablas de forma casi mecánica. En general:

* **Cada conjunto de entidades** se convierte en una tabla con su nombre y una columna por atributo. La clave del conjunto pasa a ser la clave primaria.
* **Cada conjunto de relaciones** se convierte en una tabla con su nombre. Sus columnas son las claves primarias de los conjuntos de entidades que relaciona, más una columna por cada atributo descriptivo.

Pero **no siempre es así**. Las relaciones 1:M y 1:1, las relaciones de identificación de las entidades débiles, la generalización y la agregación tienen reglas propias, que permiten ahorrar tablas. Las vemos a continuación.

En los esquemas de tablas usamos esta notación: `Tabla (columna1, columna2, …)`, con la clave primaria **subrayada** y las claves ajenas en *cursiva*. En los diagramas de tablas, al estilo de MySQL Workbench, la marca PK señala las columnas de la clave primaria y FK las claves ajenas.

### 6.2 Relaciones M:N

La relación M:N se convierte en una tabla cuya clave primaria es la unión de las claves de los conjuntos que relaciona. Para la relación ternaria `Usa`:

* **Persona** (<u>NIFPersona</u>, nombrePersona, direccionPersona, cargoPersona)
* **Equipo** (<u>idEquipo</u>, IPEquipo, localizacionEquipo)
* **Proyecto** (<u>idProyecto</u>, nombreProyecto, duracionProyecto, presupuestoProyecto)
* **Usa** (<u>*NIFPersona*</u>, <u>*idEquipo*</u>, <u>*idProyecto*</u>)

```{figure} images/tablas-mn.png
:width: 100%
:alt: Tablas Persona, Usa, Equipo y Proyecto; Usa tiene como clave primaria las tres claves ajenas.

Tablas de la relación M:N Usa.
```

Cada columna de `Usa` es a la vez parte de la clave primaria y clave ajena hacia su tabla. Una relación así, en la que la clave ajena forma parte de la clave primaria, se llama **relación de identificación**, y MySQL Workbench la dibuja con línea continua.

### 6.3 Relaciones 1:M

En una relación 1:M **no hace falta tabla para la relación**. Basta con añadir a la tabla del lado «muchos» la clave primaria del lado «uno», como clave ajena. En la librería, cada pedido es de un único cliente, así que la tabla `Pedido` recibe `idCliente`:

* **Cliente** (<u>idCliente</u>, nombreCliente, apellidosCliente, direccionCliente)
* **Pedido** (<u>idPedido</u>, fechaPedido, importePedido, estadoPedido, *idCliente*)
* **Libro** (<u>ISBN</u>, tituloLibro, autorLibro, precioLibro)
* **Incluye** (<u>*idPedido*</u>, <u>*ISBN*</u>, unidadesCompradas, precioDeCompra)

```{figure} images/tablas-1m.png
:width: 55%
:alt: Tablas Pedido y Cliente unidas por una línea discontinua; idCliente es clave ajena en Pedido.

La relación 1:M EsDe se resuelve con una clave ajena.
```

Aquí `idCliente` es clave ajena pero **no** forma parte de la clave primaria de `Pedido`: es una **relación de no identificación**, que Workbench dibuja con línea discontinua. `Incluye`, que es M:N, sí necesita su propia tabla.

¿Por qué no se pone la clave ajena en el lado «uno»? Porque un cliente puede tener muchos pedidos, y una columna solo puede guardar un valor. Tendríamos que repetir el cliente en varias filas o guardar listas de pedidos en una columna, y ambas cosas son errores de diseño.

### 6.4 Relaciones 1:1

En una relación 1:1 basta también con una clave ajena, en cualquiera de las dos tablas. Conviene ponerla en la tabla que participa de forma total. Si toda sucursal tiene director, la clave ajena va en `Sucursal`, y así nunca queda vacía. Para que la relación siga siendo 1:1 y no se convierta en 1:M, la clave ajena se declara `UNIQUE`:

```sql
CREATE TABLE Sucursal (
  idSucursal INT PRIMARY KEY,
  ciudad VARCHAR(45),
  NIFDirector CHAR(9) NOT NULL UNIQUE,
  FOREIGN KEY (NIFDirector) REFERENCES Empleado (NIFEmpleado)
);
```

```{figure} images/tablas-1a1.png
:width: 55%
:alt: Tablas Empleado y Sucursal; Sucursal tiene la clave ajena NIFDirector.

Relación 1:1 entre Sucursal y su director.
```

Si las dos entidades participan de forma total y siempre se consultan juntas, se pueden incluso fusionar en una sola tabla.

### 6.5 Entidades débiles

Para una entidad débil se crea una tabla con sus atributos más la clave primaria de la entidad dominante. Su clave primaria es la **clave de la dominante más el discriminador**. No se crea tabla para la relación de identificación, porque ya está representada por la clave ajena. En sus relaciones con otros conjuntos, la entidad débil se comporta como una fuerte cuya clave es esa clave compuesta.

* **Cuenta** (<u>numeroCuenta</u>, saldoCuenta)
* **Transaccion** (<u>*numeroCuenta*</u>, <u>numeroTransaccion</u>, fechaTransaccion, valorTransaccion, *idOperador*)
* **OperadorAutorizado** (<u>idOperador</u>, nombreOperador)
* **UsadaPor** (<u>*numeroCuenta*</u>, <u>*idOperador*</u>)

```{figure} images/tablas-debil.png
:width: 55%
:alt: Tablas Cuenta y Transaccion; numeroCuenta forma parte de la clave primaria de Transaccion.

La entidad débil Transaccion hereda la clave de Cuenta.
```

Fíjate en los tres casos del ejemplo:

* `Transaccion` tiene una clave ajena hacia `Cuenta` que forma parte de su clave primaria (identificación).
* `Transaccion` tiene otra hacia `OperadorAutorizado` que no forma parte de su clave primaria (relación M:1 `RealizadaPor`).
* `UsadaPor`, que es M:N, tiene su propia tabla.

Además, como una transacción no existe sin su cuenta, la clave ajena suele declararse con `ON DELETE CASCADE`: al borrar una cuenta se borran sus transacciones.

### 6.6 Relaciones recursivas

Las reglas son las mismas que para cualquier relación, con la particularidad de que la clave ajena apunta a la **propia tabla**, y hace falta darle un nombre distinto según el papel:

* **Supervisa (1:M):** **Empleado** (<u>NIFEmpleado</u>, nombreEmpleado, telefonoEmpleado, *NIFSupervisor*). `NIFSupervisor` es clave ajena hacia `Empleado`. Admite nulos, porque el director general no tiene supervisor.
* **FormadoPor (M:N):** **Producto** (<u>idProducto</u>, nombreProducto, precioProducto) y **FormadoPor** (<u>*idProductoPadre*</u>, <u>*idProductoHijo*</u>). La clave de `Producto` aparece dos veces, con un nombre para cada papel.

```{figure} images/tablas-recursivas.png
:width: 55%
:alt: Tabla Empleado con una clave ajena a sí misma, y tablas Producto y FormadoPor.

Paso a tablas de las relaciones recursivas.
```

### 6.7 Generalización

La forma más general crea una tabla para el conjunto superior y otra para cada inferior. Las tablas inferiores llevan la clave del superior, que es a la vez su clave primaria y clave ajena:

* **Profesor** (<u>NIFProfesor</u>, nombreProfesor, direccionProfesor, titulacionProfesor)
* **ProfesorTiempoCompleto** (<u>*NIFProfesor*</u>, categoriaPTC, tramosDocentesPTC, tramosInvestigacionPTC)
* **ProfesorTiempoParcial** (<u>*NIFProfesor*</u>, numeroHorasPTP)

```{figure} images/tablas-generalizacion.png
:width: 55%
:alt: Tabla Profesor relacionada 1:1 con ProfesorTiempoCompleto y ProfesorTiempoParcial.

Paso a tablas de la generalización.
```

Hay dos alternativas, útiles según el caso:

* **Una sola tabla** con todos los atributos y una columna discriminadora (`tipoProfesor`). Es sencilla y rápida de consultar, pero deja muchas columnas vacías.
* **Solo tablas para los conjuntos inferiores**, repitiendo en cada una los atributos comunes. Solo es posible si la generalización es total y disjunta, porque si no, habría profesores que no estarían en ninguna tabla o que estarían en dos.

### 6.8 Agregación

La agregación se trata como un conjunto de entidades cuya clave es la de la relación agregada. En el ejemplo, `Coche` recibe como clave ajena compuesta la clave de `Pareja`:

* **Persona** (<u>idPersona</u>, nombrePersona)
* **Pareja** (<u>*idPersona1*</u>, <u>*idPersona2*</u>)
* **Coche** (<u>idCoche</u>, matricula, *idPersona1*, *idPersona2*)

```{figure} images/tablas-agregacion.png
:width: 85%
:alt: Tablas Persona, Pareja y Coche; Coche tiene una clave ajena compuesta hacia Pareja.

Paso a tablas de la agregación.
```

### 6.9 Del esquema relacional a SQL

El esquema de tablas se implementa con sentencias `CREATE TABLE`: `PRIMARY KEY` declara la clave primaria y `FOREIGN KEY … REFERENCES` las claves ajenas. Estas son las tablas `Cliente` y `Pedido` de la librería en MySQL:

```sql
CREATE TABLE Cliente (
  idCliente INT PRIMARY KEY,
  nombreCliente VARCHAR(45),
  apellidosCliente VARCHAR(45),
  direccionCliente VARCHAR(100)
);

CREATE TABLE Pedido (
  idPedido INT PRIMARY KEY,
  fechaPedido DATETIME,
  importePedido DECIMAL(10,2),
  estadoPedido VARCHAR(20),
  idCliente INT NOT NULL,
  FOREIGN KEY (idCliente) REFERENCES Cliente (idCliente)
);
```

El `NOT NULL` de `idCliente` refleja que todo pedido tiene que ser de un cliente: es la participación total que en el diagrama expresa el mínimo 1. MySQL Workbench genera este código automáticamente a partir del modelo, como se ve en el [Lab 02](../../Labs/Lab02/lab02.md). El lenguaje SQL se estudia en detalle en los temas 3 y 4.

## 7. Decisiones de diseño

Un mismo problema admite varios diagramas correctos. Estas son dos de las dudas más frecuentes.

### 7.1 ¿Atributo o conjunto de entidades?

Conviene modelar algo como un conjunto de entidades, y no como un atributo, cuando sus valores:

* existen por sí mismos, como una lista cerrada de categorías profesionales que hay que mantener;
* se usan en varios sitios o tienen atributos propios, como el sueldo asociado a cada categoría.

```{figure} images/atributo-entidad.png
:width: 90%
:alt: Categoria como conjunto de entidades relacionado con Persona mediante Tiene; Persona Usa Equipo en Proyecto; Responsable une Proyecto y Persona.

Categoria se modela como conjunto de entidades porque tiene atributos propios.
```

Si la categoría fuera un simple atributo de `Persona`, el sueldo de cada categoría se repetiría en todas las personas que la tienen. Subir el sueldo de una categoría obligaría a cambiar muchas filas, con el riesgo de dejar alguna sin cambiar.

### 7.2 ¿Es necesaria la relación?

Una relación sobra si la información que guarda ya se deduce de otras. Solo se mantiene si su significado es distinto.

```{figure} images/relacion-redundante.png
:width: 60%
:alt: Persona, Equipo y Proyecto con la relación ternaria UsaEn; la relación binaria Usa entre Persona y Equipo aparece discontinua como redundante.

La relación binaria Usa es redundante si los equipos solo se usan dentro de proyectos.
```

Si una persona solo puede usar equipos a través de sus proyectos, la relación binaria `Usa` sobra: qué equipos usa cada persona se obtiene de la ternaria `UsaEn`. Si, en cambio, una persona puede tener asignado un equipo con independencia de los proyectos, las dos relaciones significan cosas distintas y hay que mantener ambas. Otra vez, la respuesta la dan los requisitos, no el diagrama.

## 8. Modelado con UML

### 8.1 UML para modelar bases de datos

UML (*Unified Modeling Language*) es el lenguaje estándar de modelado de la ingeniería del software. Sus **diagramas de clases** sirven también para el diseño conceptual de bases de datos, y son muy habituales cuando el mismo equipo diseña la base de datos y las aplicaciones orientadas a objetos que la usan. Las equivalencias con el modelo E-R son:

| Modelo E-R | UML |
|---|---|
| Conjunto de entidades | Clase |
| Atributo | Atributo de la clase |
| Relación binaria | Asociación, con nombre y multiplicidad (0..1, 1..*) |
| Relación n-aria | Asociación n-aria (rombo, desde UML 1.3) |
| Atributos descriptivos | Clase asociación |
| Generalización | Generalización (triángulo vacío) |
| Entidad débil | Composición y asociación cualificada |

UML añade además métodos (operaciones), modificadores de visibilidad (`+` público, `-` privado, `#` protegido) y estereotipos, que no tienen equivalente en el modelo E-R.

### 8.2 Asociaciones y clases asociación

```{figure} images/uml-clases.png
:width: 100%
:alt: Clases Cliente, Pedido y Producto; Cliente realiza Pedido (1..1 a 0..*); Pedido contiene Producto (0..* a 1..*) con la clase asociación LineaPedido.

Diagrama de clases de un sistema de pedidos.
```

La **multiplicidad** se escribe en cada extremo de la asociación, junto a la clase a la que se refiere, y se lee desde el otro extremo. Un cliente realiza `0..*` pedidos y cada pedido lo realiza `1..1` cliente. Equivale a la notación mín..máx del modelo E-R.

Los atributos descriptivos de una asociación se modelan con una **clase asociación**, unida a la asociación con una línea discontinua. `LineaPedido` guarda la cantidad y el precio de venta de cada producto en cada pedido. La barra (`/`) delante de un atributo indica que es derivado, como el subtotal (cantidad por precio).

### 8.3 Generalización

La generalización se dibuja con un **triángulo vacío** que apunta a la superclase. Sus restricciones se escriben entre llaves: `{completa}` o `{incompleta}`, y `{disjunta}` o `{solapada}`. Corresponden a total/parcial y disjunta/solapada del modelo E-R.

```{figure} images/uml-generalizacion.png
:width: 75%
:alt: EstudiantePosgrado generaliza a AyudanteDocente y AyudanteInvestigacion con la restricción {incompleta, disjunta}.

Generalización incompleta y disjunta en UML.
```

### 8.4 Agregación y composición

UML tiene un tipo especial de asociación para las relaciones **todo-parte**, con dos variantes:

* **Agregación** (rombo vacío en el lado del todo): la parte puede existir sin el todo. Un componente puede estar en el almacén sin pertenecer a ningún sistema.
* **Composición** (rombo relleno): la parte no existe sin su todo. Si se elimina el todo, se eliminan sus partes.

```{figure} images/uml-todo-parte.png
:width: 80%
:alt: Notación de agregación (rombo vacío) y composición (rombo relleno) y ejemplo Sistema agregación Componente.

Agregación y composición en UML.
```

La agregación de UML no tiene nada que ver con la agregación del modelo E-R (apartado 5.4), aunque se llamen igual.

### 8.5 Entidades débiles en UML

UML no tiene entidades débiles, pero se expresan combinando dos elementos:

* una **composición**, porque la transacción no existe sin su cuenta;
* una **asociación cualificada**, cuyo calificador (el pequeño recuadro junto a `Cuenta`) es el discriminador. Indica que, dentro de una cuenta, `numeroTransaccion` identifica a una única transacción.

```{figure} images/uml-debil.png
:width: 30%
:alt: Cuenta con el calificador numeroTransaccion y una composición hacia Transaccion con multiplicidad 0..*.

La entidad débil Transaccion en UML.
```

### 8.6 Perfil UML para el modelado de datos

Para dibujar el **modelo físico** (las tablas) con UML, Scott W. Ambler propuso un perfil con estereotipos específicos, publicado en agiledata.org:

```{figure} images/uml-perfil.png
:width: 55%
:alt: Clase Poliza con el estereotipo «table», columnas marcadas con «PK», «Surrogate», «AK» y «FK», una columna calculada y un disparador.

Tabla dibujada con el perfil UML de modelado de datos.
```

* Cada tabla es una clase con el estereotipo `«table»`.
* `«PK»`, `«FK»` y `«AK»` marcan las claves primaria, ajena y alternativa (candidata no elegida).
* `«Surrogate»` indica una clave artificial, sin significado en el negocio, como un `AUTO_INCREMENT`.
* La barra marca las columnas calculadas, y los disparadores (Tema 4 y Lab 03) se escriben como operaciones con el estereotipo `«trigger»`.

## Resumen

* El diseño de una base de datos pasa por **requisitos**, **diseño conceptual**, **diseño lógico** y **diseño físico**. El esquema conceptual es independiente del SGBD.
* El modelo **Entidad-Relación** describe la realidad con **conjuntos de entidades**, **atributos** (simples, compuestos, multivaluados, derivados) y **conjuntos de relaciones**, que pueden tener atributos descriptivos y papeles.
* La **cardinalidad** (1:1, 1:M, M:N) y la participación (mínimos) las impone la realidad. En el diagrama se expresan con flechas, con mín..máx o con la notación **pata de gallo**.
* La **clave primaria** es la clave candidata elegida. Las **entidades débiles** se identifican con la clave de su dominante más un **discriminador**.
* Las relaciones pueden ser **n-arias** y **recursivas**. La **generalización** (total/parcial, disjunta/solapada) modela jerarquías y la **agregación** permite relacionar relaciones.
* En el **paso a tablas**, las relaciones M:N generan tabla; las 1:M y 1:1 se resuelven con una **clave ajena**; las entidades débiles heredan la clave de la dominante.
* Los **diagramas de clases UML** expresan lo mismo con clases, asociaciones con multiplicidad, clases asociación, generalización, agregación y composición.

## Ejercicios de autoevaluación

**Ejercicio 1.** Una biblioteca presta libros a sus socios. De cada libro se guarda el ISBN, el título y los autores (puede tener varios). De cada socio, su número, nombre y teléfono. De cada préstamo interesa la fecha de préstamo y la de devolución. Identifica los conjuntos de entidades, sus atributos y claves, la relación entre ellos, su cardinalidad y sus atributos descriptivos.

:::{dropdown} Solución
* **Libro** (clave ISBN; título; autores, que es un atributo multivaluado).
* **Socio** (clave numeroSocio; nombre; teléfono).
* **Presta** es una relación entre Socio y Libro con los atributos descriptivos fechaPrestamo y fechaDevolucion. Si un socio puede tener varios libros prestados y un libro se presta a lo largo del tiempo a muchos socios, la relación es M:N.

Un matiz importante: en una biblioteca real se prestan **ejemplares**, no libros, porque puede haber varias copias del mismo título. Lo habitual es añadir el conjunto Ejemplar (débil o con número de inventario propio), relacionado 1:M con Libro, y hacer que el préstamo sea entre Socio y Ejemplar. Es la base de datos del Lab 03.
:::

**Ejercicio 2.** Indica la cardinalidad de estas relaciones y justifícala: (a) un país y su capital; (b) un estudiante y las asignaturas en que se matricula; (c) una factura y el cliente al que se emite; (d) un vuelo y los pasajeros que lo toman.

:::{dropdown} Solución
(a) **1:1**: cada país tiene una capital y cada capital lo es de un país. (b) **M:N**: un estudiante se matricula de varias asignaturas y cada asignatura tiene muchos estudiantes. (c) **M:1**: cada factura se emite a un cliente y un cliente recibe muchas facturas. (d) **M:N**: un vuelo tiene muchos pasajeros y un pasajero toma muchos vuelos. Si se registra el asiento, sería un atributo descriptivo de la relación.
:::

**Ejercicio 3.** En un hotel, cada habitación se identifica por su número dentro de cada planta (la habitación 1 de la planta 2, la 1 de la planta 3…). ¿Qué tipo de entidad es la habitación? ¿Cuál es su clave? Escribe las tablas resultantes.

:::{dropdown} Solución
Habitacion es una **entidad débil** cuya dominante es Planta. El número de habitación es el discriminador, y la clave es (numeroPlanta, numeroHabitacion). Las tablas son **Planta** (<u>numeroPlanta</u>, …) y **Habitacion** (<u>*numeroPlanta*</u>, <u>numeroHabitacion</u>, tipo, precio), con numeroPlanta como clave ajena hacia Planta. Si cada habitación tuviera un número único en todo el hotel (201, 301…), sería una entidad fuerte con clave propia.
:::

**Ejercicio 4.** Pasa a tablas este diagrama: Departamento (codDepartamento, nombre) —Pertenece (M:1, hacia Departamento)— Empleado (NIF, nombre, salario), y Empleado —Participa (M:N, con el atributo horas)— Proyecto (codProyecto, titulo).

:::{dropdown} Solución
* **Departamento** (<u>codDepartamento</u>, nombre)
* **Empleado** (<u>NIF</u>, nombre, salario, *codDepartamento*). La relación M:1 Pertenece se resuelve con una clave ajena en el lado «muchos».
* **Proyecto** (<u>codProyecto</u>, titulo)
* **Participa** (<u>*NIF*</u>, <u>*codProyecto*</u>, horas). La relación M:N genera tabla, con el atributo descriptivo como columna.
:::

**Ejercicio 5.** En una clínica, las personas pueden ser médicos, pacientes o ambas cosas, y hay personas registradas (por ejemplo, acompañantes) que no son ni lo uno ni lo otro. ¿Qué tipo de generalización es? ¿Qué alternativas de paso a tablas son posibles?

:::{dropdown} Solución
Es una generalización **parcial** (hay personas que no son ni médicos ni pacientes) y **solapada** (una persona puede ser médico y paciente a la vez). Se puede usar una tabla por conjunto (Persona, Medico, Paciente, con la clave de Persona en las dos últimas) o una sola tabla Persona con columnas que indiquen si es médico o paciente. La opción de crear solo tablas para los conjuntos inferiores **no** es válida: la generalización no es total, así que las personas que no son ni médicos ni pacientes no tendrían tabla, y como es solapada, los datos comunes se repetirían.
:::

**Ejercicio 6.** Dibuja con UML el diagrama de la librería del apartado 3.3 (Libro, Pedido, Cliente) e indica cómo representas los atributos unidadesCompradas y precioDeCompra.

:::{dropdown} Solución
Tres clases (Libro, Pedido y Cliente) con sus atributos:

* Entre Cliente y Pedido hay una asociación con multiplicidad `1..1` junto a Cliente y `0..*` junto a Pedido.
* Entre Pedido y Libro hay una asociación con multiplicidad `1..*` junto a Libro (un pedido incluye al menos un libro) y `0..*` junto a Pedido.
* Los atributos unidadesCompradas y precioDeCompra van en una **clase asociación** (por ejemplo, LineaPedido) unida con línea discontinua a la asociación entre Pedido y Libro.
:::

## Bibliografía

* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulo 6.
* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 3, 4 y 9.
* H. Garcia-Molina, J. D. Ullman, J. Widom. *Database Systems: The Complete Book*, 2.ª ed. Pearson, 2009. Capítulo 4.
* S. W. Ambler. [UML Data Modeling Profile](http://www.agiledata.org/essays/umlDataModelingProfile.html). Agile Data.
* [Documentación de MySQL Workbench](https://dev.mysql.com/doc/workbench/en/).

## Recursos

* [Presentación del tema (PDF)](tema2-presentacion.pdf)
* [Lab 01. Desarrollo de bases de datos con Microsoft Access](../../Labs/Lab01/lab01.md): creación de tablas y relaciones a partir de un diseño.
* [Lab 02. Diseño de bases de datos con MySQL Workbench](../../Labs/Lab02/lab02.md): modelado con la notación pata de gallo, generación del SQL e ingeniería inversa.
