# Tema 3. Modelo relacional

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

El modelo relacional es el modelo de datos de casi todos los SGBD que se usan en las organizaciones, incluido MySQL. En el Tema 2 llegamos hasta él desde el diseño conceptual. Ahora lo estudiamos por dentro con sus tres componentes: cómo representa los datos, cómo se definen las tablas y sus restricciones en SQL y cómo se consultan con el álgebra relacional, el lenguaje formal en el que se apoya SQL. El tema termina con las extensiones objeto-relacionales y con la alternativa que ofrece MySQL: las columnas JSON.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Explicar los conceptos del modelo relacional: relación, atributo, dominio, tupla, esquema, instancia y clave.
* Definir tablas en SQL con sus tipos de datos y sus restricciones de integridad, incluidas las claves ajenas.
* Escribir consultas en álgebra relacional con selección, proyección, operaciones de conjuntos, reuniones, división y renombrado.
* Traducir expresiones del álgebra relacional a SQL y al revés.
* Expresar restricciones de integridad con el álgebra relacional.
* Conocer las extensiones objeto-relacionales de SQL:1999 y el uso de JSON en MySQL.

**Duración estimada:** 6 horas.

**Presentación del tema:** [Tema 3. Modelo relacional (PDF)](tema3-presentacion.pdf)

## 1. Conceptos del modelo relacional

### 1.1 El modelo relacional

El modelo relacional fue propuesto por Edgar F. Codd, investigador de IBM, en un artículo de 1970. Su idea era sencilla y potente: representar todos los datos como **tablas** (en terminología formal, **relaciones**) y consultarlos con operaciones matemáticas sobre esas tablas, sin que el usuario tenga que saber cómo están almacenadas. Hoy es el modelo más extendido.

Como todo modelo de datos (Tema 1), tiene tres componentes:

1. **Estructura:** relaciones, atributos, tuplas y dominios.
2. **Manipulación:** el álgebra relacional y, en la práctica, SQL.
3. **Integridad:** claves primarias, claves ajenas y otras restricciones que limitan los valores válidos.

### 1.2 Una relación es una tabla

```{figure} images/relacion-tabla.png
:width: 90%
:alt: Tabla de películas con las columnas idPelicula, titulo, anio, duracion y genero; se señalan un atributo y una tupla.

Una relación representada como tabla.
```

Cada **fila** (tupla) representa un elemento, aquí una película, y cada **columna** (atributo) una propiedad. Cada celda contiene un único valor.

### 1.3 Conceptos

Atributo
: Nombre de una columna: `titulo`, `anio`.

Dominio
: Conjunto de valores permitidos para un atributo: los enteros, las cadenas de hasta 100 caracteres, las fechas… En SQL se corresponde con el tipo de datos de la columna.

Esquema de relación
: Nombre de la relación y lista de sus atributos: `Peliculas(idPelicula, titulo, anio, duracion, genero)`.

Esquema de la base de datos
: Conjunto de los esquemas de relación de una base de datos: `Peliculas`, `Actores`, `Reparto`…

Tupla
: Cada fila de una relación: `(3, 'Alien', 1979, 117, 'cienciaFiccion')`.

Instancia
: Conjunto de tuplas de una relación en un momento determinado.

La distinción entre **esquema** e **instancia** es fundamental. El esquema se define una vez y cambia muy pocas veces; la instancia cambia con cada `INSERT`, `UPDATE` o `DELETE`. Los SGBD solo guardan la instancia actual. Si necesitas la historia de los datos, tienes que modelarla expresamente, por ejemplo con una tabla de movimientos o con los almacenes de datos que se ven en otras asignaturas.

### 1.4 Propiedades de una relación

Formalmente, una relación es un **conjunto** de tuplas. De ahí se derivan sus propiedades:

* **No hay tuplas repetidas.** Un conjunto no tiene elementos duplicados.
* **El orden no importa:** ni el de las filas ni el de las columnas. Dos tablas con las mismas filas en distinto orden son la misma relación.
* **Los valores son atómicos.** Una celda no contiene listas ni estructuras. Un cliente con dos teléfonos no se guarda como `'950111111, 950222222'` en una columna, sino en otra tabla (es lo que en el Tema 2 llamamos atributo multivaluado).
* **Puede haber valores nulos** (`NULL`), que representan un valor desconocido o que no se aplica. `NULL` no es cero ni la cadena vacía, y en SQL cualquier comparación con `NULL` da «desconocido».

Las tablas de SQL se apartan de la teoría en un punto: **sí admiten filas duplicadas** si no tienen clave primaria, y una consulta puede devolver filas repetidas. Por eso SQL tiene `DISTINCT`, como veremos.

### 1.5 Claves

Una **clave** es un conjunto de atributos cuyo valor no se repite en ninguna tupla de la relación. Puede ser simple, como el NIF de una persona o `idPelicula`, o compuesta, como `(titulo, anio)` si suponemos que no se estrenan dos películas con el mismo título el mismo año.

Lo importante es que **una clave tiene que cumplirse en cualquier instancia posible**, no solo en la actual. En la tabla de ejemplo no hay dos títulos iguales, pero `titulo` no es clave: mañana se puede estrenar otra película con el mismo título. Saber qué es clave es conocer el problema, no mirar los datos.

Como vimos en el Tema 2, de entre las claves candidatas se elige una como **clave primaria**.

## 2. Definición de esquemas en SQL

### 2.1 SQL y el modelo relacional

SQL es el lenguaje de las bases de datos relacionales. Nació en IBM en los años 70 y se convirtió en estándar ANSI en 1986 e ISO en 1987. Desde entonces se ha revisado muchas veces; la versión actual es SQL:2023. Cada SGBD implementa el estándar con sus propias extensiones, así que siempre conviene consultar la documentación del que se use. En la asignatura usamos MySQL 8.4.

SQL agrupa sus sentencias en tres sublenguajes:

| Sublenguaje | Para qué sirve | Sentencias |
|---|---|---|
| DDL (*Data Definition Language*) | Definir el esquema | `CREATE`, `ALTER`, `DROP` |
| DML (*Data Manipulation Language*) | Consultar y modificar los datos | `SELECT`, `INSERT`, `UPDATE`, `DELETE` |
| DCL (*Data Control Language*) | Controlar el acceso | `GRANT`, `REVOKE` |

En este tema vemos el DDL. El DML se estudia en el Tema 4 y en el [Lab 03](../../Labs/Lab03/lab03.md), y el DCL en el Tema 6.

### 2.2 Tipos de datos básicos en MySQL

| Categoría | Tipos | Uso |
|---|---|---|
| Cadenas | `CHAR(n)`, `VARCHAR(n)`, `TEXT` | Longitud fija, variable o textos largos |
| Enteros | `INT`, `SMALLINT`, `BIGINT` | Identificadores, cantidades |
| Decimales | `DECIMAL(p, d)` | Importes exactos, como `DECIMAL(10,2)` |
| Reales | `FLOAT`, `DOUBLE` | Medidas aproximadas |
| Lógicos | `BOOLEAN` | Verdadero o falso (en MySQL es un `TINYINT(1)`) |
| Temporales | `DATE`, `TIME`, `DATETIME`, `TIMESTAMP` | Fechas y horas |
| Semiestructurados | `JSON` | Documentos JSON validados |

Dos consejos prácticos:

* **Nunca uses `FLOAT` ni `DOUBLE` para importes.** Los números reales en coma flotante no representan exactamente valores como 0,10, y las sumas acumulan errores de redondeo. Para dinero, `DECIMAL`.
* **`CHAR(n)`** ocupa siempre n caracteres y es adecuado para valores de longitud fija (un NIF, un código postal). **`VARCHAR(n)`** ocupa lo que mide el valor y es lo habitual para nombres y textos.

### 2.3 Crear, modificar y eliminar tablas

Una tabla se crea con `CREATE TABLE`, indicando su nombre, sus columnas con su tipo y sus restricciones:

```sql
CREATE TABLE Peliculas (
  idPelicula INT PRIMARY KEY,
  titulo VARCHAR(100) NOT NULL,
  anio INT,
  duracion INT,
  genero VARCHAR(20)
);
```

La sentencia se compila y se guarda en el diccionario de datos (Tema 1). El esquema se puede modificar después con `ALTER TABLE`:

```sql
-- Añadir una columna: las filas existentes reciben NULL
ALTER TABLE Peliculas ADD pais VARCHAR(40);

-- Añadir una columna con valor por defecto
ALTER TABLE Peliculas ADD idioma VARCHAR(20) DEFAULT 'español';

-- Eliminar una columna: se pierden sus datos
ALTER TABLE Peliculas DROP COLUMN pais;
```

Y se elimina con `DROP TABLE`, que borra a la vez el esquema y todos los datos:

```sql
DROP TABLE Peliculas;
```

`DROP TABLE` no pide confirmación ni se puede deshacer con `ROLLBACK`. En los scripts es habitual escribir `DROP TABLE IF EXISTS` para que no falle si la tabla no existe.

### 2.4 Restricciones de integridad

Las **restricciones de integridad** son reglas que deben cumplir los datos. Se declaran en el esquema y el SGBD las comprueba en cada modificación, rechazando las que las incumplen. Así la integridad no depende de que cada programa haga bien sus comprobaciones.

| Restricción | Qué garantiza | Ejemplo |
|---|---|---|
| `NOT NULL` | La columna siempre tiene valor | `titulo VARCHAR(100) NOT NULL` |
| `DEFAULT` | Valor si no se indica otro | `idioma VARCHAR(20) DEFAULT 'español'` |
| `PRIMARY KEY` | Identifica cada fila: única y no nula | `PRIMARY KEY (idPelicula)` |
| `UNIQUE` | Valores únicos, pero admite `NULL` | `email VARCHAR(80) UNIQUE` |
| `FOREIGN KEY` | El valor existe en la tabla referenciada | `FOREIGN KEY (idEstudio) REFERENCES Estudios (idEstudio)` |
| `CHECK` | Se cumple una condición | `CHECK (anio >= 1888)` |

`UNIQUE` sirve para declarar las claves candidatas que no se eligieron como primarias, como el email de un usuario. MySQL comprueba las restricciones `CHECK` desde la versión 8.0.16; las versiones anteriores las aceptaban sin dar error y no hacían nada, algo que conviene saber si se trabaja con bases de datos antiguas.

### 2.5 Integridad referencial

Una **clave ajena** solo puede tomar valores que existan en la clave de la tabla referenciada, o `NULL`. Es la restricción de **integridad referencial**, y es la que mantiene unidas las tablas que obtuvimos al pasar a tablas el diagrama E-R:

```sql
CREATE TABLE Cuenta (
  numeroCta INT PRIMARY KEY,
  saldo DECIMAL(12,2) NOT NULL,
  nombreSuc VARCHAR(20) NOT NULL,
  FOREIGN KEY (nombreSuc) REFERENCES Sucursal (nombreSuc)
    ON DELETE RESTRICT
    ON UPDATE CASCADE
);
```

Con esta definición no se puede crear una cuenta en una sucursal que no existe. Las cláusulas `ON DELETE` y `ON UPDATE` indican qué hacer cuando se borra o se modifica la fila referenciada:

* **`RESTRICT`** (o `NO ACTION`): se impide la operación. No se puede cerrar una sucursal que tiene cuentas.
* **`CASCADE`:** el cambio se propaga. Si cambia el nombre de la sucursal, cambia también en sus cuentas; si se borrase, se borrarían sus cuentas.
* **`SET NULL`:** la clave ajena pasa a `NULL`. Solo es posible si la columna admite nulos.

La elección depende del significado de los datos. `CASCADE` en el borrado es adecuado para las entidades débiles (las transacciones de una cuenta), pero peligroso en general: un solo `DELETE` puede borrar en cadena muchas filas de otras tablas.

## 3. Álgebra relacional

### 3.1 Qué es el álgebra relacional

El **álgebra relacional** es un lenguaje de consulta formal, también propuesto por Codd. Tiene dos características esenciales:

* Cada operación recibe una o dos relaciones y **devuelve una relación**. Por eso las operaciones se pueden encadenar para formar expresiones, igual que las operaciones aritméticas.
* Es **procedimental**: una expresión indica qué operaciones hacer y en qué orden.

No se usa directamente en ningún SGBD comercial, pero es la base de SQL. Cuando el SGBD recibe una consulta SQL, el procesador de consultas (Tema 1) la traduce a una expresión del álgebra o a una representación equivalente, busca otra expresión equivalente más eficiente y la ejecuta. Entender el álgebra ayuda a entender qué hace realmente una consulta SQL.

| Operación | Símbolo | Qué hace | En SQL |
|---|---|---|---|
| Selección | σ | Filtra filas que cumplen una condición | `WHERE` |
| Proyección | π | Se queda con algunas columnas | `SELECT columnas` |
| Unión, intersección, diferencia | ∪ ∩ − | Operaciones de conjuntos | `UNION`, `INTERSECT`, `EXCEPT` |
| Producto cartesiano | × | Combina cada fila con todas las demás | `CROSS JOIN` |
| Reunión (*join*) | ⋈ | Combina filas relacionadas | `JOIN … ON` |
| Reunión externa | ⟕ ⟖ ⟗ | Reunión que conserva filas sin pareja | `LEFT JOIN`, `RIGHT JOIN` |
| División | ÷ | Consultas con «todos» | `NOT EXISTS` anidados |
| Renombrar, asignar | ρ ← | Cambiar nombres, guardar resultados | `AS`, vistas |

### 3.2 Base de datos de ejemplo

Todos los ejemplos usan la base de datos de un banco:

```{figure} images/banco-esquema.png
:width: 100%
:alt: Esquemas de Sucursal, Empleado, Cuenta, Cliente y CtaCli, e instancias de Sucursal y Empleado.

Esquema del banco y tablas Sucursal y Empleado.
```

```{figure} images/banco-cuentas.png
:width: 90%
:alt: Instancias de Cuenta, CtaCli y Cliente.

Tablas Cuenta, CtaCli y Cliente.
```

`CtaCli` es la tabla de la relación M:N entre clientes y cuentas: Johnson es titular de tres cuentas y la cuenta 5 tiene tres titulares.

### 3.3 Selección (σ)

La **selección** devuelve las tuplas de una relación que cumplen un **predicado**. Se escribe $\sigma_{predicado}(R)$. El predicado puede combinar comparaciones (=, ≠, <, >, ≤, ≥) con los conectores ∧ (y), ∨ (o) y ¬ (no).

Sucursales de Brooklyn, y sucursales de Brooklyn con un activo de más de 8 millones:

$$\sigma_{\text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal}) \qquad \sigma_{\text{ciudadSuc} = \text{'Brooklyn'} \wedge \text{activo} > 8000000}(\text{Sucursal})$$

```{figure} images/seleccion.png
:width: 100%
:alt: Resultado de las dos selecciones: Downtown y Brighton en la primera, solo Downtown en la segunda; equivalente en SQL.

Selección y su equivalente en SQL.
```

En SQL, la selección es la cláusula `WHERE`:

```sql
SELECT * FROM Sucursal
WHERE ciudadSuc = 'Brooklyn' AND activo > 8000000;
```

### 3.4 Proyección (π)

La **proyección** devuelve la relación solo con las columnas indicadas: $\pi_{A_1, \ldots, A_n}(R)$. Como el resultado es una relación, es decir, un conjunto, **elimina las tuplas repetidas**.

```{figure} images/proyeccion.png
:width: 45%
:alt: Proyección de nombreEmp y telefono sobre Empleado.

Proyección de nombre y teléfono de los empleados.
```

La diferencia con SQL se ve en $\pi_{\text{nombreSuc}}(\text{Empleado})$. Hay seis empleados, pero el resultado tiene solo cuatro tuplas (Downtown, Perrydge, Mianus y Brighton), porque Downtown y Perrydge aparecerían dos veces. SQL, en cambio, **no elimina duplicados** salvo que se pida con `DISTINCT`:

```sql
SELECT nombreSuc FROM Empleado;           -- 6 filas, con repetidos
SELECT DISTINCT nombreSuc FROM Empleado;  -- 4 filas: la proyección del álgebra
```

SQL no elimina duplicados por defecto porque es una operación costosa (hay que ordenar o agrupar el resultado) y muchas veces no hace falta.

### 3.5 Composición de operaciones

Como cada operación devuelve una relación, su resultado puede ser la entrada de otra. Nombre y teléfono de los empleados de la sucursal Downtown:

$$\pi_{\text{nombreEmp}, \text{telefono}}(\sigma_{\text{nombreSuc} = \text{'Downtown'}}(\text{Empleado}))$$

```{figure} images/composicion.png
:width: 90%
:alt: La selección se queda con Smith y Kortz; la proyección, con su nombre y teléfono.

Primero se seleccionan las filas y después se proyectan las columnas.
```

Las expresiones se leen de dentro hacia fuera. En SQL, la misma consulta combina `SELECT` (proyección) y `WHERE` (selección):

```sql
SELECT nombreEmp, telefono
FROM Empleado
WHERE nombreSuc = 'Downtown';
```

### 3.6 Operaciones de conjuntos

Como las relaciones son conjuntos, se les pueden aplicar las operaciones de conjuntos. Las dos relaciones deben ser **compatibles**: el mismo número de atributos y con dominios iguales dos a dos. No se puede unir una lista de nombres con una lista de saldos.

Unión (R ∪ S)
: Tuplas que están en R, en S o en ambas.

Diferencia (R − S)
: Tuplas de R que no están en S. No es conmutativa: R − S no es lo mismo que S − R.

Intersección (R ∩ S)
: Tuplas que están en R y en S. No es una operación básica, porque equivale a R − (R − S).

Todas las personas del banco, sean empleados o clientes:

$$\pi_{\text{nombreEmp}}(\text{Empleado}) \cup \pi_{\text{nombreCli}}(\text{Cliente})$$

```{figure} images/union.png
:width: 100%
:alt: Unión de los nombres de empleados y de clientes; Smith aparece una sola vez.

Unión de empleados y clientes.
```

Smith es empleado y cliente, pero en la unión aparece una sola vez: el resultado tiene 12 tuplas y no 13.

```{figure} images/diferencia-interseccion.png
:width: 100%
:alt: Clientes que no son empleados (Johnson, Hayes, Turner, Williams, Lindsay, Green) y personas que son ambas cosas (Smith).

Diferencia e intersección.
```

En SQL se escriben `UNION`, `EXCEPT` e `INTERSECT`; MySQL admite las dos últimas desde la versión 8.0.31. A diferencia de `SELECT`, estas operaciones sí eliminan duplicados, salvo que se escriba `UNION ALL`:

```sql
SELECT nombreCli FROM Cliente
EXCEPT
SELECT nombreEmp FROM Empleado;
```

### 3.7 Producto cartesiano (×)

El **producto cartesiano** R × S combina cada tupla de R con todas las tuplas de S:

* tiene las columnas de R más las de S;
* tiene tantas tuplas como el producto del número de tuplas de R y de S;
* si un atributo aparece en las dos relaciones, se distingue con la notación `relación.atributo` (R.B y S.B).

```{figure} images/producto.png
:width: 45%
:alt: R con dos tuplas y S con tres; R × S tiene seis tuplas y las columnas A, R.B, S.B, C, D.

Producto cartesiano de R y S.
```

El producto por sí solo rara vez tiene sentido: combina cada empleado con todas las sucursales, también con las que no son la suya. Su utilidad es que, seguido de una selección, permite combinar las filas relacionadas. Eso es la reunión. Ten en cuenta su tamaño: el producto de dos tablas de 10 000 filas tiene 100 millones.

### 3.8 Reunión natural ($\bowtie$)

La **reunión natural** R ⋈ S combina las tuplas de R y S que **coinciden en los atributos comunes** (los que tienen el mismo nombre), y esos atributos aparecen una sola vez en el resultado. Equivale a un producto, una selección de las tuplas con valores iguales y una proyección que elimina las columnas repetidas.

```{figure} images/reunion-natural.png
:width: 90%
:alt: R ⋈ S combina las tuplas que coinciden en B; la tupla (9, 10, 11) de S desaparece.

Reunión natural de R y S por el atributo común B.
```

Las tuplas sin pareja desaparecen del resultado: la tupla (9, 10, 11) de S no coincide con ninguna de R.

### 3.9 Reunión theta ($\bowtie_\theta$)

La **reunión theta** combina las tuplas que cumplen una condición θ cualquiera, no solo la igualdad de los atributos comunes. Equivale a una selección sobre el producto: $R \bowtie_\theta S = \sigma_\theta(R \times S)$. A diferencia de la natural, conserva todas las columnas.

```{figure} images/reunion-theta.png
:width: 100%
:alt: U ⋈ (A < D) V devuelve cinco tuplas con todas las columnas de U y V.

Reunión theta con la condición A < D.
```

Cuando la condición es una igualdad se llama **equirreunión** (*equi-join*), y es con diferencia la más habitual: es el `JOIN … ON` de SQL.

### 3.10 Un ejemplo de reunión

Nombres de los empleados de las sucursales de Brooklyn. Hay tres expresiones equivalentes, de la más larga a la más compacta:

$$\pi_{\text{nombreEmp}}(\sigma_{\text{Sucursal.nombreSuc} = \text{Empleado.nombreSuc} \wedge \text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal} \times \text{Empleado}))$$

$$\pi_{\text{nombreEmp}}(\sigma_{\text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal} \bowtie_{\text{Sucursal.nombreSuc} = \text{Empleado.nombreSuc}} \text{Empleado}))$$

$$\pi_{\text{nombreEmp}}(\sigma_{\text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal} \bowtie \text{Empleado}))$$

Las tres devuelven Smith, Kortz y Kravitz. La última usa la reunión natural, porque `nombreSuc` es el único atributo común. En SQL:

```sql
SELECT e.nombreEmp
FROM Sucursal s JOIN Empleado e ON s.nombreSuc = e.nombreSuc
WHERE s.ciudadSuc = 'Brooklyn';
```

Que haya varias expresiones equivalentes es justo lo que aprovecha el optimizador del SGBD. Por ejemplo, es más eficiente seleccionar primero las sucursales de Brooklyn y después reunirlas con los empleados que reunir todo y seleccionar al final, porque así la reunión trabaja con menos filas.

### 3.11 Reunión externa

La reunión pierde las tuplas que no tienen pareja. A veces queremos conservarlas: por ejemplo, para ver todas las sucursales, tengan empleados o no. La **reunión externa** conserva esas tuplas y completa con `NULL` las columnas de la otra relación:

* **Izquierda** (R ⟕ S): todas las tuplas de R.
* **Derecha** (R ⟖ S): todas las tuplas de S.
* **Completa** (R ⟗ S): todas las tuplas de ambas.

Las sucursales de Horseneck con sus empleados, σ<sub>ciudadSuc = 'Horseneck'</sub>(Sucursal) ⟕ Empleado:

```{figure} images/reunion-externa.png
:width: 45%
:alt: Perrydge con Hansen y Dubitzky, Mianus con Henson y Round Hill con NULL.

Reunión externa izquierda: Round Hill no tiene empleados, pero aparece.
```

```sql
SELECT s.nombreSuc, e.nombreEmp
FROM Sucursal s LEFT JOIN Empleado e ON s.nombreSuc = e.nombreSuc
WHERE s.ciudadSuc = 'Horseneck';
```

La reunión externa completa combina las dos. Por ejemplo, todas las personas del banco con su teléfono, si son empleados, y su domicilio, si son clientes:

```{figure} images/reunion-externa-completa.png
:width: 50%
:alt: Lista de empleados y clientes; los que no son clientes no tienen domicilio y los que no son empleados no tienen teléfono.

Reunión externa completa de Empleado y Cliente por el nombre.
```

MySQL no tiene `FULL OUTER JOIN`. Se obtiene con la `UNION` de un `LEFT JOIN` y un `RIGHT JOIN`.

### 3.12 Renombrar (ρ)

La operación **renombrar** cambia el nombre de una relación: $\rho_X(R)$ llama X a la relación R, y $\rho_{X(A_1, \ldots, A_n)}(R)$ cambia también el nombre de sus atributos.

Es imprescindible cuando la misma relación aparece dos veces en una consulta (una **autorreunión**), porque si no, no habría forma de distinguir sus atributos. Empleados que trabajan en la misma sucursal que Smith:

$$\pi_{\text{E.nombreEmp}}(\sigma_{\text{E.nombreSuc} = \text{G.nombreSuc} \wedge \text{G.nombreEmp} = \text{'Smith'}}(\rho_E(\text{Empleado}) \times \rho_G(\text{Empleado})))$$

El resultado es Smith y Kortz. En SQL, el renombrado son los alias de tabla:

```sql
SELECT E.nombreEmp
FROM Empleado E, Empleado G
WHERE E.nombreSuc = G.nombreSuc
  AND G.nombreEmp = 'Smith';
```

### 3.13 Asignación (←)

La **asignación** guarda el resultado de una expresión en una relación temporal, para usarla después. Permite escribir las consultas largas por pasos, como en un programa:

$$\text{SucBrooklyn} \leftarrow \pi_{\text{nombreSuc}}(\sigma_{\text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal}))$$

$$\text{Resultado} \leftarrow \pi_{\text{nombreEmp}}(\text{SucBrooklyn} \bowtie \text{Empleado})$$

En SQL, este papel lo cumplen las vistas (`CREATE VIEW`) y las expresiones de tabla con `WITH`, que se estudian en el Tema 4.

### 3.14 División (÷)

La **división** responde a las consultas que contienen la palabra «todos». Dadas R(A, B) y S(B), R ÷ S devuelve los valores de A que aparecen en R combinados con **todas** las tuplas de S.

Clientes que tienen cuenta en todas las sucursales de Brooklyn:

1. S: las sucursales de Brooklyn, $\pi_{\text{nombreSuc}}(\sigma_{\text{ciudadSuc} = \text{'Brooklyn'}}(\text{Sucursal}))$, que son Downtown y Brighton.
2. R: cada cliente con las sucursales en las que tiene cuenta, $\pi_{\text{nombreCli}, \text{nombreSuc}}(\text{Cuenta} \bowtie \text{CtaCli} \bowtie \text{Cliente})$.
3. R ÷ S: los clientes que aparecen en R con Downtown **y** con Brighton.

```{figure} images/division.png
:width: 45%
:alt: R con los pares cliente-sucursal, S con Downtown y Brighton, y R ÷ S con Johnson.

Solo Johnson tiene cuenta en las dos sucursales de Brooklyn.
```

SQL no tiene un operador de división. Se expresa con una doble negación, «clientes para los que no existe ninguna sucursal de Brooklyn en la que no tengan cuenta», con dos `NOT EXISTS` anidados, o contando: clientes cuyo número de sucursales de Brooklyn con cuenta es igual al número total de sucursales de Brooklyn. Lo veremos en el Tema 4.

## 4. Restricciones con álgebra relacional

### 4.1 Expresar restricciones con el álgebra

El álgebra sirve también para expresar qué datos se pueden guardar. Basta con dos formas de restricción:

R = ∅
: La expresión R no debe devolver ninguna tupla. Se lee «no puede haber…».

R ⊆ S
: Todas las tuplas de R deben estar también en S. Se lee «todo… debe…».

Las dos son equivalentes, porque R ⊆ S es lo mismo que R − S = ∅.

### 4.2 Ejemplos

**Integridad referencial.** Las sucursales de los empleados tienen que existir:

$$\pi_{\text{nombreSuc}}(\text{Empleado}) \subseteq \pi_{\text{nombreSuc}}(\text{Sucursal})$$

En SQL es la `FOREIGN KEY` de `Empleado`.

**Clave primaria.** No puede haber dos empleados distintos con el mismo DNI:

$$\sigma_{\text{E.dniEmp} = \text{F.dniEmp} \wedge \text{E.nombreEmp} \neq \text{F.nombreEmp}}(\rho_E(\text{Empleado}) \times \rho_F(\text{Empleado})) = \emptyset$$

En SQL es la `PRIMARY KEY` (o `UNIQUE`) sobre `dniEmp`.

**Restricción de valor.** Ningún saldo puede ser negativo:

$$\sigma_{\text{saldo} < 0}(\text{Cuenta}) = \emptyset$$

En SQL es `CHECK (saldo >= 0)`.

Las restricciones que SQL no puede declarar directamente, porque afectan a varias tablas de forma compleja, se implementan con disparadores (*triggers*). Es lo que se hace en el [Lab 03](../../Labs/Lab03/lab03.md) para impedir, por ejemplo, que un usuario sancionado reciba un préstamo.

## 5. Modelo objeto-relacional

### 5.1 Extensiones objeto-relacionales

En los años 90, el auge de la programación orientada a objetos llevó a ampliar el modelo relacional con algunas de sus ideas:

* atributos de **tipos estructurados**: compuestos, colecciones de valores e incluso relaciones anidadas;
* **tipos definidos por el usuario**, con herencia;
* **métodos** asociados a los tipos;
* **identificadores de objeto** y **referencias** entre tuplas.

Estas extensiones se incorporaron al estándar en SQL:1999 (también llamado SQL3). Su implantación es desigual:

| SGBD | Soporte objeto-relacional |
|---|---|
| Oracle | Amplio |
| PostgreSQL | Tipos compuestos, arrays, herencia de tablas |
| SQL Server, Db2 | Parcial |
| MySQL 8.4 | No; ofrece columnas JSON |
| SQLite | No |

### 5.2 Relaciones anidadas

Las relaciones anidadas permiten atributos con valores no atómicos, rompiendo la propiedad de atomicidad del apartado 1.4. Por ejemplo, `Actores(nombre, direccion(calle, ciudad), fechaNac, peliculas(titulo, anio, duracion))`:

```{figure} images/relaciones-anidadas.png
:width: 100%
:alt: Tabla de actores en la que cada fila contiene varias direcciones y una tabla anidada de películas, repetida en los dos actores.

Relación anidada de actores y películas.
```

El problema salta a la vista: los datos de cada película se repiten en todos sus actores. Esa **redundancia** puede llevar a inconsistencias, por ejemplo si se corrige la duración de una película en un actor y no en otro.

### 5.3 Referencias

La solución es guardar, en lugar de la película, una **referencia** a ella. `{R}` indica una referencia a una tupla de R, y `{*R}` un conjunto de referencias: `Actores(nombre, direccion(calle, ciudad), fechaNac, peliculas({*Peliculas}))`.

```{figure} images/referencias.png
:width: 50%
:alt: Cada actor tiene referencias que apuntan a las películas, guardadas una sola vez.

Los actores referencian las películas en lugar de copiarlas.
```

Cada película se guarda una sola vez. Observa que la solución se parece mucho a la del modelo relacional puro: una tabla de películas y una relación M:N con los actores, solo que con punteros en lugar de claves ajenas.

### 5.4 Tipos definidos por el usuario

SQL:1999 permite definir tipos simples, que dan un nombre nuevo a un tipo primitivo y evitan mezclar, por ejemplo, notas con edades, y tipos estructurados, con componentes que pueden ser otros tipos o colecciones (`ARRAY`, `MULTISET`):

```sql
CREATE TYPE TipoNota AS INTEGER;

CREATE TYPE TipoDireccion AS (
  calle VARCHAR(50),
  ciudad VARCHAR(50)
) NOT FINAL;

CREATE TYPE TipoPersona AS (
  nombre VARCHAR(50),
  fechaNac DATE,
  direccion TipoDireccion,
  aficiones VARCHAR(50) ARRAY[10],
  METHOD edad() RETURNS INTEGER
) NOT FINAL;
```

* Los componentes se acceden con la notación punto: `direccion.ciudad`.
* `FINAL` o `NOT FINAL` indica si el tipo admite subtipos.
* `METHOD` declara un método, cuyo cuerpo se define aparte con `CREATE METHOD`.

### 5.5 Herencia y tablas tipadas

`UNDER` crea un subtipo que hereda los componentes de su supertipo, y `CREATE TABLE … OF` crea una tabla cuyas filas son objetos de un tipo:

```sql
CREATE TYPE TipoAlumno UNDER TipoPersona AS (
  notaIngreso DECIMAL(4,2)
);

CREATE TABLE Alumno OF TipoAlumno;
```

Es la sintaxis del estándar; cada SGBD la adapta a su manera. PostgreSQL, por ejemplo, usa `CREATE TYPE` para los tipos compuestos y `INHERITS` para la herencia de tablas. Este código no funciona en MySQL.

### 5.6 La alternativa actual: JSON en MySQL

MySQL no implementa los tipos de SQL:1999, pero desde la versión 5.7 tiene el tipo `JSON`. Una columna JSON guarda valores compuestos y colecciones dentro de una fila, y MySQL comprueba que el documento sea un JSON válido:

```sql
CREATE TABLE Actores (
  nombre VARCHAR(50) PRIMARY KEY,
  datos JSON
);

INSERT INTO Actores VALUES ('Fisher',
  '{"direcciones": [{"calle": "Maple", "ciudad": "Hollywood"}],
    "aficiones": ["escribir"]}');

SELECT datos->>'$.direcciones[0].ciudad'
FROM Actores
WHERE nombre = 'Fisher';
```

El operador `->>` extrae un valor del documento con una ruta (`$` es la raíz). Es la opción práctica cuando los datos tienen una estructura flexible, pero conviene usarla con moderación: dentro de un JSON no hay claves ajenas, ni tipos por campo, ni restricciones, y las consultas son más difíciles de optimizar. Los datos estructurados siguen yendo en tablas.

## Resumen

* El modelo relacional representa los datos como **relaciones** (tablas) de **tuplas** (filas) con **atributos** (columnas) que toman valores atómicos de un **dominio**. El **esquema** es estable; la **instancia** cambia con cada modificación.
* Una **clave** no se repite en ninguna tupla de ninguna instancia posible. Se deduce del problema, no de los datos.
* SQL tiene tres sublenguajes: **DDL**, **DML** y **DCL**. Las tablas se definen con `CREATE TABLE`, se modifican con `ALTER TABLE` y se eliminan con `DROP TABLE`.
* Las **restricciones de integridad** (`NOT NULL`, `PRIMARY KEY`, `UNIQUE`, `FOREIGN KEY`, `CHECK`) las comprueba el SGBD. Las claves ajenas definen qué hacer al borrar o modificar con `RESTRICT`, `CASCADE` o `SET NULL`.
* El **álgebra relacional** opera sobre relaciones y devuelve relaciones: **selección** (σ), **proyección** (π), **unión**, **diferencia** e **intersección**, **producto** (×), **reuniones** natural, theta y externas, **renombrar** (ρ), **asignación** (←) y **división** (÷). Es la base de SQL y de su optimización.
* Las restricciones se expresan en álgebra con **R = ∅** o **R ⊆ S**.
* Las extensiones **objeto-relacionales** de SQL:1999 añaden tipos estructurados, herencia, métodos y referencias. MySQL no las implementa y ofrece columnas **JSON**.

## Ejercicios de autoevaluación

Usa la base de datos del banco del apartado 3.2.

**Ejercicio 1.** Escribe en álgebra relacional y en SQL: números de las cuentas de la sucursal Perrydge con un saldo superior a 35 000 €.

:::{dropdown} Solución
$\pi_{\text{numeroCta}}(\sigma_{\text{nombreSuc} = \text{'Perrydge'} \wedge \text{saldo} > 35000}(\text{Cuenta}))$

```sql
SELECT numeroCta
FROM Cuenta
WHERE nombreSuc = 'Perrydge' AND saldo > 35000;
```

El resultado es la cuenta 4.
:::

**Ejercicio 2.** Nombres de los clientes que tienen alguna cuenta en una sucursal de Horseneck.

:::{dropdown} Solución
$\pi_{\text{nombreCli}}(\sigma_{\text{ciudadSuc} = \text{'Horseneck'}}(\text{Sucursal} \bowtie \text{Cuenta} \bowtie \text{CtaCli} \bowtie \text{Cliente}))$

Las reuniones naturales usan los atributos comunes `nombreSuc`, `numeroCta` y `dniCli`. Las cuentas de Horseneck son la 3 y la 4 (Perrydge) y la 5 (Mianus), así que el resultado es Smith, Hayes, Turner, Williams y Lindsay. Es más eficiente aplicar la selección a Sucursal antes de reunir:

```sql
SELECT DISTINCT c.nombreCli
FROM Sucursal s
  JOIN Cuenta k ON s.nombreSuc = k.nombreSuc
  JOIN CtaCli ck ON k.numeroCta = ck.numeroCta
  JOIN Cliente c ON ck.dniCli = c.dniCli
WHERE s.ciudadSuc = 'Horseneck';
```

El `DISTINCT` hace falta porque un cliente con dos cuentas en Horseneck aparecería dos veces.
:::

**Ejercicio 3.** Sucursales que no tienen ningún empleado. Resuélvelo de dos formas: con una diferencia y con una reunión externa.

:::{dropdown} Solución
Con diferencia: $\pi_{\text{nombreSuc}}(\text{Sucursal}) - \pi_{\text{nombreSuc}}(\text{Empleado})$.

Con reunión externa: se hace Sucursal ⟕ Empleado y se seleccionan las tuplas en las que el empleado es nulo.

```sql
SELECT s.nombreSuc
FROM Sucursal s LEFT JOIN Empleado e ON s.nombreSuc = e.nombreSuc
WHERE e.dniEmp IS NULL;
```

El resultado es Redwood, Round Hill, Pownal y North Town. Fíjate en que se usa `IS NULL` y no `= NULL`, que nunca es verdadero.
:::

**Ejercicio 4.** Explica qué devuelve esta expresión y escríbela en SQL: $\pi_{\text{nombreCli}}(\text{Cliente}) \cap \pi_{\text{nombreEmp}}(\text{Empleado})$. ¿Por qué puede dar un resultado incorrecto si hay personas con el mismo nombre?

:::{dropdown} Solución
Devuelve los nombres que aparecen a la vez entre los clientes y entre los empleados; con los datos de ejemplo, Smith. En SQL: `SELECT nombreCli FROM Cliente INTERSECT SELECT nombreEmp FROM Empleado;`.

Compara nombres, que no son claves. Si un empleado Smith y una clienta Smith son personas distintas, la consulta las confunde. Lo correcto sería comparar por el DNI: $\pi_{\text{dniCli}}(\text{Cliente}) \cap \rho_{(\text{dniCli})}(\pi_{\text{dniEmp}}(\text{Empleado}))$. Para que funcione, el DNI de un empleado y el de un cliente tienen que identificar a la misma persona, y en los datos de ejemplo no es así: son códigos internos de cada tabla.
:::

**Ejercicio 5.** Escribe la sentencia `CREATE TABLE` de `CtaCli` con sus claves y explica qué pasaría con `ON DELETE CASCADE` en la clave ajena hacia `Cuenta`.

:::{dropdown} Solución
```sql
CREATE TABLE CtaCli (
  dniCli INT,
  numeroCta INT,
  PRIMARY KEY (dniCli, numeroCta),
  FOREIGN KEY (dniCli) REFERENCES Cliente (dniCli),
  FOREIGN KEY (numeroCta) REFERENCES Cuenta (numeroCta)
    ON DELETE CASCADE
);
```

La clave primaria es compuesta, porque es la tabla de una relación M:N. Con `ON DELETE CASCADE`, al cerrar (borrar) una cuenta se borran automáticamente las filas que la asocian con sus titulares, que es lo razonable: esas filas no tienen sentido sin la cuenta. Los clientes no se borran.
:::

**Ejercicio 6.** Expresa con el álgebra relacional la restricción «toda cuenta tiene al menos un titular».

:::{dropdown} Solución
$\pi_{\text{numeroCta}}(\text{Cuenta}) \subseteq \pi_{\text{numeroCta}}(\text{CtaCli})$, o de forma equivalente $\pi_{\text{numeroCta}}(\text{Cuenta}) - \pi_{\text{numeroCta}}(\text{CtaCli}) = \emptyset$.

Esta restricción no se puede declarar con una clave ajena: la clave ajena de CtaCli garantiza lo contrario (que las cuentas de CtaCli existen). En SQL habría que implementarla con disparadores o en la lógica de la aplicación.
:::

## Bibliografía

* E. F. Codd. «A Relational Model of Data for Large Shared Data Banks». *Communications of the ACM*, 13(6), 1970.
* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulos 2, 3 y 29.
* H. Garcia-Molina, J. D. Ullman, J. Widom. *Database Systems: The Complete Book*, 2.ª ed. Pearson, 2009. Capítulos 2, 7 y 10.
* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 5, 6 y 8.
* [Documentación de MySQL 8.4](https://dev.mysql.com/doc/refman/8.4/en/): tipos de datos, `CREATE TABLE` y el tipo `JSON`.

## Recursos

* [Presentación del tema (PDF)](tema3-presentacion.pdf)
* [Tutorial de SQL](../Tema4/sql-tutorial.ipynb): consultas ejecutables con jupysql.
* [Lab 03. SQL](../../Labs/Lab03/lab03.md): consultas, procedimientos y disparadores sobre la base de datos de una biblioteca.
