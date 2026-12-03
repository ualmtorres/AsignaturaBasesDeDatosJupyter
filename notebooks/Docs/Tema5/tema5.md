# Tema 5. Diseño de bases de datos relacionales mediante normalización

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

En el Tema 2 obtuvimos las tablas de una base de datos a partir de un diagrama Entidad-Relación. Pero ¿cómo sabemos si esas tablas están bien diseñadas? Una tabla mal diseñada repite información y provoca errores al insertar, modificar o borrar datos. Este tema da la respuesta formal: las **dependencias funcionales** describen qué atributos determinan a otros, y las **formas normales** dicen cuándo una tabla está libre de esos problemas y cómo descomponerla si no lo está.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Reconocer la redundancia y las anomalías de inserción, eliminación y modificación de un esquema.
* Identificar las dependencias funcionales de un problema y razonar con ellas usando los axiomas de Armstrong.
* Calcular la clausura de un conjunto de atributos y usarla para encontrar claves y comprobar dependencias.
* Obtener recubrimientos canónicos y coberturas mínimas, y proyectar dependencias sobre una relación.
* Comprobar si una descomposición es sin pérdida y si conserva las dependencias.
* Determinar en qué forma normal (1FN, 2FN, 3FN, FNBC) está una relación y normalizarla.

**Duración estimada:** 9 horas.

**Presentación del tema:** [Tema 5. Diseño de bases de datos relacionales mediante normalización (PDF)](tema5-presentacion.pdf)

## 1. Diseño y anomalías

### 1.1 Dos formas de diseñar

Hay dos caminos para llegar a un esquema relacional:

Diseño por análisis (descendente)
: Se crea un esquema conceptual (E-R o UML), se transforma en tablas con las reglas del Tema 2 y, después, se comprueba que las tablas obtenidas están normalizadas, corrigiéndolas si hace falta.

Diseño por síntesis (ascendente)
: Se parte de una lista de atributos y de las dependencias funcionales entre ellos, y un algoritmo construye las tablas directamente (apartado 6).

En los dos casos hace falta una teoría que diga cuándo un esquema es bueno y cómo mejorarlo. Esa teoría es la normalización.

### 1.2 Información redundante y anomalías

Observa esta tabla, que guarda los empleados junto con los datos de su departamento:

```{figure} images/empleado-departamento.png
:width: 100%
:alt: Tabla con empleados y los datos de su departamento; los datos del departamento 010 Ventas se repiten en tres filas.

Una tabla con empleados y departamentos.
```

Los datos de cada departamento se repiten en todos sus empleados: es **redundancia**. Además, la tabla mezcla dos conceptos distintos, lo que hace confusa su semántica. Esta redundancia provoca tres tipos de **anomalías de actualización**:

Anomalía de inserción
: Para dar de alta un empleado hay que repetir los datos de su departamento, y tienen que coincidir con los que ya hay en otras filas. Y no se puede dar de alta un departamento que todavía no tiene empleados, salvo rellenando con nulos los datos del empleado.

Anomalía de eliminación
: Si se borra el último empleado de un departamento (Jose Leal), se pierden también los datos del departamento (Compras).

Anomalía de modificación
: Si cambia el nombre de un departamento hay que modificarlo en todas sus filas. Si se olvida alguna, la base de datos queda inconsistente: el mismo departamento tendría dos nombres.

La causa de todas ellas es la misma: la tabla guarda información de dos conceptos. La solución es separarlos:

```{figure} images/diseno-alternativo.png
:width: 100%
:alt: La tabla de empleados con NumDep y una tabla aparte de departamentos.

Diseño alternativo: cada departamento se guarda una sola vez.
```

La normalización hace esta descomposición de forma sistemática, guiada por las dependencias funcionales.

## 2. Dependencias funcionales

### 2.1 Definición

Una **dependencia funcional** (DF) es una restricción entre dos conjuntos de atributos X e Y de una relación R. Decimos que Y depende funcionalmente de X, y lo escribimos X → Y, si dos tuplas que coinciden en X coinciden también en Y:

$$\forall t_1, t_2 \in r(R):\; t_1[X] = t_2[X] \Rightarrow t_1[Y] = t_2[Y]$$

X es la **parte izquierda** o **determinante** e Y la **parte derecha**. Dicho de otro modo: conocido el valor de X, el valor de Y es único.

Volvamos al banco de los temas 3 y 4. Si reunimos Cliente, CtaCli, Cuenta y Sucursal en una sola tabla, aparecen claramente estas dependencias:

```{figure} images/banco-df.png
:width: 100%
:alt: Tabla del banco con cliente, cuenta y sucursal; Johnson aparece tres veces con el mismo domicilio y las cuentas de Perrydge repiten ciudad y activo.

Las DF se ven como valores que se repiten juntos.
```

* {dniCli} → {nombreCli, domicilio}: Johnson aparece tres veces, una por cuenta, siempre con el mismo domicilio.
* {numeroCta} → {saldo, nombreSuc}: cada cuenta tiene un saldo y pertenece a una sucursal.
* {nombreSuc} → {ciudadSuc, activo}: las dos cuentas de Perrydge repiten su ciudad y su activo.

Cada una de estas repeticiones es redundancia, y cada DF señala por dónde habría que dividir la tabla.

### 2.2 Propiedades

* **No son simétricas.** X → Y no implica Y → X. Cada cuenta es de una sucursal, pero una sucursal tiene varias cuentas.
* **Dependen del esquema, no de los datos.** Una DF es una afirmación sobre el mundo real que debe cumplirse en todas las instancias posibles. Unos datos concretos pueden demostrar que una DF no se cumple (basta un contraejemplo), pero nunca que se cumple. En la tabla del banco no hay dos clientes con el mismo nombre, pero nombreCli → domicilio no es una DF: mañana puede abrir una cuenta otro Smith.
* Una instancia es **legal** si satisface todas las DF de R. El SGBD debería rechazar cualquier modificación que lleve a una instancia no legal.

### 2.3 Claves y dependencias funcionales

Las claves se pueden definir con dependencias funcionales. Un conjunto de atributos K es **clave** de R si:

1. K determina funcionalmente todos los atributos de R (K → R), y
2. ningún subconjunto propio de K lo hace (es mínimo).

Por ejemplo, en una tabla de productos {idProducto} → {codigoBarras, nombre, precioActual}, y en las líneas de pedido {idProducto, idPedido} → {cantidad, precioCobro}. Recuerda la terminología del Tema 2:

* **Superclave:** cualquier conjunto que cumple la condición 1, como {idProducto, nombre}.
* **Clave candidata:** cualquier superclave mínima. Si el código de barras también identifica al producto, {codigoBarras} es otra clave candidata.
* **Clave primaria:** la clave candidata elegida.
* **Atributo primo:** el que forma parte de alguna clave candidata. Lo necesitaremos para las formas normales.

## 3. Razonamiento con dependencias funcionales

### 3.1 Clausura de un conjunto de dependencias

Normalmente conocemos las dependencias obvias de un problema, pero de ellas se deducen otras. Si {NumSS} → {NumDep} y {NumDep} → {NombreDep}, también se cumple {NumSS} → {NombreDep}, aunque nadie la haya escrito.

Dado un conjunto F de dependencias, su **clausura F+** es el conjunto de todas las dependencias que se pueden inferir de F, incluidas las de F. Para obtenerlas necesitamos reglas de inferencia.

### 3.2 Axiomas de Armstrong

Los tres **axiomas de Armstrong** permiten inferir todas las dependencias de F+:

A1. Reflexividad
: Si Y ⊆ X, entonces X → Y. Por ejemplo, {numeroCta, numeroTrans} → {numeroCta}. Son las dependencias **triviales**.

A2. Aumento
: Si X → Y, entonces XZ → YZ. De {numeroCta} → {saldo} se deduce {numeroCta, nombreSuc} → {saldo, nombreSuc}.

A3. Transitividad
: Si X → Y e Y → Z, entonces X → Z. De {numeroCta} → {nombreSuc} y {nombreSuc} → {ciudadSuc} se deduce {numeroCta} → {ciudadSuc}.

Son **correctos** (solo infieren dependencias que se cumplen) y **completos** (con ellos se pueden inferir todas las de F+). De ellos se derivan otras reglas que simplifican las demostraciones:

A4. Descomposición
: Si X → YZ, entonces X → Y y X → Z.

A5. Unión
: Si X → Y y X → Z, entonces X → YZ.

A6. Pseudotransitividad
: Si X → Y y WY → Z, entonces WX → Z. Por ejemplo, de {idProducto} → {codigoBarras} y {codigoBarras, idPedido} → {cantidad} se deduce {idProducto, idPedido} → {cantidad}.

Por la regla de descomposición, toda dependencia X → {A1, …, An} equivale a n dependencias X → Ai con un solo atributo a la derecha.

### 3.3 Clausura de un conjunto de atributos (X+)

F+ puede ser enorme, así que en la práctica no se calcula. Se calcula, en cambio, la **clausura de un conjunto de atributos X**, X+: el conjunto de todos los atributos que dependen funcionalmente de X. El algoritmo es muy sencillo:

```text
resultado := X
repetir
  para cada β → γ en F
    si β ⊆ resultado entonces resultado := resultado ∪ γ
hasta que resultado no cambie
```

Veámoslo con EMP_PROJ, la relación de empleados y proyectos de Elmasri y Navathe: R = (SSN, PNUMBER, HOURS, ENAME, PNAME, PLOCATION), con F = {SSN → ENAME, PNUMBER → {PNAME, PLOCATION}, {SSN, PNUMBER} → HOURS}.

| Paso | DF aplicada | {SSN, PNUMBER}+ |
|---|---|---|
| Inicio | | {SSN, PNUMBER} |
| 1 | SSN → ENAME | {SSN, PNUMBER, ENAME} |
| 2 | PNUMBER → {PNAME, PLOCATION} | {SSN, PNUMBER, ENAME, PNAME, PLOCATION} |
| 3 | {SSN, PNUMBER} → HOURS | {SSN, PNUMBER, ENAME, PNAME, PLOCATION, HOURS} |

Del mismo modo, {SSN}+ = {SSN, ENAME} y {PNUMBER}+ = {PNUMBER, PNAME, PLOCATION}.

X+ sirve para responder tres preguntas sin calcular F+:

* **¿Es X superclave?** Sí, si X+ contiene todos los atributos de R.
* **¿Se cumple X → Y?** Sí, si Y ⊆ X+.
* **¿Cuáles son las claves candidatas?** Los conjuntos X mínimos con X+ = R.

En EMP_PROJ, {SSN, PNUMBER}+ = R y ni {SSN}+ ni {PNUMBER}+ lo son, así que {SSN, PNUMBER} es la única clave candidata. Un truco útil para buscar claves: un atributo que no aparece en la parte derecha de ninguna dependencia tiene que estar en todas las claves, porque nada lo determina.

### 3.4 Equivalencia de conjuntos de dependencias

Cada vez que se modifica la base de datos, el SGBD debería comprobar que se siguen cumpliendo las dependencias. Cuantas menos haya que comprobar, mejor, así que interesa sustituir F por un conjunto más pequeño pero que exprese lo mismo:

* F **cubre** a E si toda dependencia de E se puede inferir de F, es decir, E ⊆ F+.
* E y F son **equivalentes** si E+ = F+: E cubre a F y F cubre a E.

Para comprobar que F cubre a E basta con calcular, para cada X → Y de E, X+ con las dependencias de F y ver si contiene a Y.

### 3.5 Atributos raros

Un atributo es **raro** en una dependencia si se puede quitar sin cambiar F+:

* A es raro en la **parte izquierda** de α → β si (α − A)+, calculada con F, contiene β. Por ejemplo, con F = {AB → C, A → C}, B es raro en AB → C: A ya determina C.
* A es raro en la **parte derecha** de α → β si A ∈ α+ calculada con F' = (F − {α → β}) ∪ {α → (β − A)}, es decir, si A se sigue deduciendo sin esa parte. Con F = {AB → CD, A → E, E → C}, C es raro en AB → CD: con F' = {AB → D, A → E, E → C}, {AB}+ = {A, B, D, E, C} contiene C.

### 3.6 Recubrimiento canónico y cobertura mínima

Un **recubrimiento canónico** Fc de F es un conjunto de dependencias tal que:

* Fc es equivalente a F;
* ninguna dependencia de Fc tiene atributos raros;
* no hay dos dependencias de Fc con la misma parte izquierda.

Se obtiene aplicando repetidamente la regla de unión y eliminando atributos raros hasta que nada cambie:

```{figure} images/recubrimiento.png
:width: 50%
:alt: Pasos del recubrimiento canónico de {A → BC, A → B, B → C, AB → C}: unión, C raro en A → BC, A raro en AB → C, resultado {A → B, B → C}.

Recubrimiento canónico de F = {A → BC, B → C, A → B, AB → C}.
```

1. Por la regla de unión, A → BC y A → B se juntan en A → BC.
2. C es raro en A → BC, porque A → B y B → C ya implican A → C. Queda A → B.
3. A es raro en AB → C, porque B → C. Queda B → C, que ya estaba.

El resultado es Fc = {A → B, B → C}. Puede haber varios recubrimientos canónicos distintos, según el orden en que se eliminen los atributos raros.

La **cobertura mínima** (Elmasri y Navathe) es casi lo mismo, pero con un solo atributo en la parte derecha de cada dependencia. F es mínimo si:

1. cada dependencia tiene un solo atributo a la derecha;
2. no se puede quitar ningún atributo de una parte izquierda sin perder la equivalencia;
3. no se puede quitar ninguna dependencia sin perder la equivalencia.

El algoritmo separa primero las partes derechas, después elimina los atributos sobrantes de las partes izquierdas y por último las dependencias redundantes. La cobertura mínima es el punto de partida del algoritmo de síntesis (apartado 6.1).

### 3.7 Proyección de dependencias funcionales

Al normalizar, una relación R se divide en relaciones con parte de sus atributos. Si R1 = πL(R), en R1 se cumplen las dependencias de F+ cuyos atributos están todos en L. **No basta con mirar las dependencias de F**: algunas de las que se cumplen en R1 solo aparecen en F+.

Algoritmo (Garcia-Molina, Ullman y Widom): para cada subconjunto X de los atributos de R1, se calcula X+ con las dependencias de R y se añade X → A para cada atributo A de R1 que esté en X+ y no en X. Después se simplifica el resultado.

Ejemplo: R = (A, B, C, D) con F = {A → B, B → C, C → D}, y R1 = (A, C, D).

* {A}+ = {A, B, C, D}: da A → C y A → D (A → B no, porque B no está en R1).
* {C}+ = {C, D}: da C → D.
* {D}+ = {D}: no da nada.
* No hace falta calcular los superconjuntos de {A}, porque {A}+ ya contiene todo R1.

Las dependencias de R1 son {A → C, C → D}, ya que A → D se infiere de las otras dos. Fíjate en que A → C no estaba en F.

## 4. Descomposición de relaciones

### 4.1 Propiedades de una descomposición

La normalización parte de una relación R (a veces, una **relación universal** con todos los atributos de la base de datos) y la descompone en D = {R1, R2, …, Rm}, de forma que cada atributo de R aparece en al menos una Ri. Una buena descomposición debe tener dos propiedades:

Reunión sin pérdida (obligatoria)
: La reunión natural de las Ri devuelve exactamente R, sin tuplas espurias. Si no se cumple, la descomposición cambia la información: no hay manera de saber qué tuplas son reales.

Conservación de dependencias (deseable)
: Cada dependencia de F se puede comprobar dentro de alguna Ri (formalmente, la unión de las proyecciones de F sobre las Ri es equivalente a F). Si no se cumple, para comprobar una dependencia hay que reunir tablas, algo costoso que los SGBD no hacen automáticamente.

### 4.2 Descomposición sin pérdida

R1 y R2 son una **descomposición sin pérdida** de R si para toda instancia legal r:

$$\pi_{R_1}(r) \bowtie \pi_{R_2}(r) = r$$

En caso contrario es **con pérdida**: el nombre es engañoso, porque lo que se obtiene son tuplas de más, pero al no poder distinguir cuáles sobran se pierde información.

```{figure} images/descomposicion-perdida.png
:width: 45%
:alt: Cuentas 4 y 5 de Perrydge y Mianus en Horseneck; al separar por ciudadSuc y reunir aparecen dos tuplas espurias.

Una descomposición con pérdida.
```

Al dividir (numeroCta, nombreSuc, ciudadSuc) en (numeroCta, ciudadSuc) y (nombreSuc, ciudadSuc), la reunión por ciudadSuc combina cada cuenta de Horseneck con todas sus sucursales: aparecen la cuenta 4 en Mianus y la 5 en Perrydge, que no existen.

Para dos relaciones hay una condición sencilla: la descomposición es sin pérdida si y solo si se cumple al menos una de estas dependencias:

$$R_1 \cap R_2 \to R_1 \qquad R_1 \cap R_2 \to R_2$$

Es decir, **los atributos comunes deben ser superclave de una de las dos relaciones**. En el ejemplo, R1 ∩ R2 = {ciudadSuc}, que no es clave de ninguna. En cambio, dividirla en (numeroCta, nombreSuc) y (nombreSuc, ciudadSuc) es sin pérdida, porque nombreSuc → ciudadSuc.

### 4.3 Prueba de reunión sin pérdida

Para descomposiciones en más de dos relaciones se usa el algoritmo de la matriz (Elmasri y Navathe):

1. Se crea una matriz con una fila por cada Ri y una columna por cada atributo Aj de R.
2. Cada celda (i, j) recibe el símbolo aj si Ri contiene Aj, y bij en caso contrario.
3. Se repite hasta que la matriz no cambie: para cada X → Y de F, en las filas que coinciden en las columnas de X se igualan los valores de las columnas de Y. Si alguna tiene un símbolo a, se pone ese a; si no, uno de sus b.
4. La descomposición es sin pérdida si alguna fila acaba con todos sus símbolos a.

Los símbolos a representan valores conocidos de una tupla de R y los b, valores desconocidos. Una fila con todo a significa que esa tupla se puede reconstruir sin ambigüedad a partir de las relaciones de la descomposición.

```{figure} images/chase-ejemplo1.png
:width: 100%
:alt: Matrices sucesivas del algoritmo para R = (X, Y, Z, W) descompuesta en (X, Y), (Y, Z) y (Z, W); al final la fila R1 tiene a1 a2 a3 a4.

Ejemplo 1: R = (X, Y, Z, W), F = {X → Y, Y → Z, Z → W}.
```

En el primer ejemplo, X → Y no cambia nada (ninguna fila coincide en X). Con Y → Z, las filas R1 y R2 coinciden en Y (a2) y R2 tiene a3 en Z, así que R1 pasa a tener a3. Con Z → W, las tres filas coinciden en Z y R3 tiene a4, que se copia a las otras dos. La fila R1 queda con todo a: la descomposición es sin pérdida.

```{figure} images/chase-ejemplo2.png
:width: 100%
:alt: Matriz para EMP_PROJ descompuesta en (SSN, ENAME), (PNUMBER, PNAME, PLOCATION) y (SSN, PNUMBER, HOURS); la fila R3 acaba con todo a.

Ejemplo 2: EMP_PROJ descompuesta en tres relaciones.
```

En el segundo, SSN → ENAME copia a4 de R1 a R3 (coinciden en SSN) y PNUMBER → {PNAME, PLOCATION} copia a5 y a6 de R2 a R3. La fila R3 queda con todo a: sin pérdida.

Si se descompone EMP_PROJ en (ENAME, PLOCATION) y (SSN, PNUMBER, HOURS, PNAME, PLOCATION), ninguna dependencia cambia la matriz, porque las dos filas no coinciden ni en SSN ni en PNUMBER, y ninguna fila tiene todo a: es con pérdida. Lo confirma la condición para dos relaciones: el atributo común, PLOCATION, no es clave de ninguna.

## 5. Formas normales

### 5.1 Normalización

La **normalización** es un proceso de descomposición que elimina la redundancia y las anomalías, guiado por las dependencias funcionales. Codd definió la primera, segunda y tercera formas normales (1FN, 2FN, 3FN), y más tarde se propuso la forma normal de Boyce-Codd (FNBC). Cada una exige la anterior: una relación en FNBC está también en 3FN, 2FN y 1FN.

Las descomposiciones que se hacen al normalizar son siempre **sin pérdida**. La conservación de dependencias se puede garantizar hasta la 3FN, pero no siempre en FNBC.

### 5.2 Primera forma normal (1FN)

Una relación está en **1FN** si los dominios de sus atributos solo contienen valores atómicos (indivisibles): no hay atributos multivaluados ni relaciones anidadas. Es la relación «plana» del modelo relacional clásico. Los modelos objeto-relacionales y los documentos JSON (Tema 3) relajan esta condición.

**Atributos multivaluados.** Si cada departamento puede estar en varias ciudades, DEPARTMENT(DNAME, DNUMBER, DMGRSSN, DLOCATIONS) no está en 1FN: DLOCATIONS contiene conjuntos como {Bellaire, Sugarland, Houston}. La solución recomendada es crear una relación nueva con el atributo multivaluado y la clave: DEPARTMENT(DNAME, <u>DNUMBER</u>, DMGRSSN) y DEPT_LOCATIONS(<u>DNUMBER</u>, <u>DLOCATION</u>). Es el paso a tablas de un atributo multivaluado del Tema 2. Hay alternativas, pero son peores:

* Repetir la fila del departamento por cada ciudad introduce redundancia.
* Crear columnas DLOCATION1, DLOCATION2… fija un número máximo de ciudades y llena la tabla de nulos.

**Relaciones anidadas.** Si EMP_PROJ guarda para cada empleado una lista de proyectos con sus horas, se separa la relación anidada en otra relación que lleva la clave de la externa: EMP_PROJ1(<u>SSN</u>, ENAME) y EMP_PROJ2(<u>SSN</u>, <u>PNUMBER</u>, HOURS). La clave de la nueva relación es la clave de la externa más la clave parcial de la anidada.

Un ejemplo frecuente son los grupos repetidos: un pedido con varias líneas de producto, Pedido(Num_Pedido, Fecha, Num_Proveedor, Nombre_Proveedor, Direccion_Proveedor, {Num_Producto, Descripcion, Precio, Cantidad, Precio_Total_Producto}, Precio_Total_Pedido). En 1FN queda:

* **Pedidos** (<u>Num_Pedido</u>, Fecha, Num_Proveedor, Nombre_Proveedor, Direccion_Proveedor, Precio_Total_Pedido)
* **ProductosPedido** (<u>*Num_Pedido*</u>, <u>Num_Producto</u>, Descripcion, Precio, Cantidad, Precio_Total_Producto)

### 5.3 Segunda forma normal (2FN)

Una relación está en **2FN** si está en 1FN y **todo atributo no primo depende totalmente de cada clave candidata**, es decir, no depende de una parte de ninguna clave. Una **dependencia parcial** es aquella en la que un atributo no primo depende de un subconjunto propio de una clave. Solo puede haberla si alguna clave es compuesta.

```{figure} images/emp-proj-df.png
:width: 50%
:alt: EMP_PROJ con tres dependencias: {SSN, PNUMBER} → HOURS, SSN → ENAME y PNUMBER → {PNAME, PLOCATION}.

Dependencias funcionales de EMP_PROJ.
```

En EMP_PROJ, la clave es {SSN, PNUMBER}. HOURS depende de la clave completa, pero ENAME depende solo de SSN y PNAME y PLOCATION solo de PNUMBER: son dependencias parciales. Por eso el nombre de cada empleado se repite en todos sus proyectos y los datos de cada proyecto en todos sus empleados. La solución es llevar cada parte de la clave, con los atributos que dependen de ella, a una relación propia:

```{figure} images/emp-proj-2fn.png
:width: 100%
:alt: Datos de EMP_PROJ con la redundancia marcada y su descomposición en EP1, EP2 y EP3.

Normalización de EMP_PROJ a 2FN.
```

* EP1(<u>SSN</u>, <u>PNUMBER</u>, HOURS), con la dependencia de la clave completa;
* EP2(<u>SSN</u>, ENAME);
* EP3(<u>PNUMBER</u>, PNAME, PLOCATION).

**La 2FN se comprueba con todas las claves candidatas, no solo con la primaria.** En la relación de parcelas LOTS, cada parcela tiene un identificador propio (PROPERTY_ID#) y también se identifica por su condado y su número de parcela dentro del condado, así que hay dos claves candidatas. El impuesto (TAX_RATE) depende solo del condado, que es una parte de la clave {COUNTY_NAME, LOT#}:

```{figure} images/lots-2fn.png
:width: 100%
:alt: LOTS con cuatro dependencias y su descomposición en LOTS1 y LOTS2.

Normalización de LOTS a 2FN.
```

Aunque la clave primaria sea simple, LOTS no está en 2FN. Se descompone en LOTS1(PROPERTY_ID#, COUNTY_NAME, LOT#, AREA, PRICE) y LOTS2(COUNTY_NAME, TAX_RATE).

En el ejemplo de los pedidos, {Num_Producto} → {Descripcion, Precio} es una dependencia parcial de la clave de ProductosPedido, que se descompone en ProductosPedido(<u>Num_Pedido</u>, <u>Num_Producto</u>, Cantidad, Precio_Total_Producto) y Productos(<u>Num_Producto</u>, Descripcion, Precio).

### 5.4 Tercera forma normal (3FN)

Una relación está en **3FN** si está en 2FN y **ningún atributo no primo depende transitivamente de una clave**. Una **dependencia transitiva** es la que se produce cuando K → X y X → A, siendo X un conjunto de atributos que no es superclave. La solución es llevar X y los atributos que dependen de él a una relación nueva.

Hay una definición equivalente que no necesita comprobar antes la 2FN, porque la incluye: R está en 3FN si para **toda dependencia no trivial X → A de R** se cumple una de estas condiciones:

* X es superclave de R, o
* A es un atributo primo.

```{figure} images/emp-dept-3fn.png
:width: 100%
:alt: EMP_DEPT con SSN → DNUMBER y DNUMBER → {DNAME, DMGRSSN}, descompuesta en ED1 y ED2.

Normalización de EMP_DEPT a 3FN.
```

En EMP_DEPT, SSN → DNUMBER y DNUMBER → {DNAME, DMGRSSN}. DNUMBER no es superclave y DNAME y DMGRSSN no son primos: hay una dependencia transitiva, y por eso los datos del departamento se repiten en cada empleado. Es exactamente el problema del apartado 1.2. Se descompone en ED1(ENAME, <u>SSN</u>, BDATE, ADDRESS, DNUMBER) y ED2(<u>DNUMBER</u>, DNAME, DMGRSSN).

```{figure} images/lots-3fn.png
:width: 100%
:alt: LOTS1 con AREA → PRICE, descompuesta en LOTS1A y LOTS1B.

Normalización de LOTS1 a 3FN.
```

En LOTS1, el precio de una parcela depende de su área (AREA → PRICE). AREA no es superclave y PRICE no es primo, así que viola la 3FN. Se descompone en LOTS1A(PROPERTY_ID#, COUNTY_NAME, LOT#, AREA) y LOTS1B(AREA, PRICE).

En los pedidos, {Num_Proveedor} → {Nombre_Proveedor, Direccion_Proveedor} es una dependencia transitiva: Pedidos queda como Pedidos(<u>Num_Pedido</u>, Fecha, *Num_Proveedor*, Precio_Total_Pedido) y Proveedores(<u>Num_Proveedor</u>, Nombre_Proveedor, Direccion_Proveedor).

Con el banco del apartado 2.1 ocurre lo mismo. La tabla con todos los atributos tiene como clave {dniCli, numeroCta}; tiene dependencias parciales (de dniCli y de numeroCta) y una transitiva (numeroCta → nombreSuc → {ciudadSuc, activo}). Normalizarla devuelve justamente las cuatro tablas de partida: Cliente, Cuenta, Sucursal y CtaCli.

### 5.5 Forma normal de Boyce-Codd (FNBC)

Una relación está en **FNBC** si para **toda dependencia no trivial X → A de R, X es superclave de R**. Es la definición de la 3FN sin la excepción de los atributos primos, y por eso es más estricta. Se propuso como una forma normal más sencilla que la 3FN y resultó ser más exigente.

Una relación en 3FN no está en FNBC solo en un caso: cuando hay una dependencia X → A en la que X no es superclave y A es primo. En la práctica es poco frecuente, y la mayoría de las relaciones en 3FN están también en FNBC.

```{figure} images/lots-fnbc.png
:width: 50%
:alt: LOTS1A con la dependencia AREA → COUNTY_NAME y su descomposición en LOTS1AX y LOTS1AY.

LOTS1A con la nueva dependencia AREA → COUNTY_NAME.
```

Supongamos que en LOTS1A todas las parcelas de una misma área están en el mismo condado: AREA → COUNTY_NAME. AREA no es superclave, pero COUNTY_NAME es primo (forma parte de la clave {COUNTY_NAME, LOT#}), así que LOTS1A está en 3FN y no en FNBC. Hay redundancia: el condado se repite en todas las parcelas de cada área. Se descompone en LOTS1AX(<u>PROPERTY_ID#</u>, LOT#, AREA) y LOTS1AY(<u>AREA</u>, COUNTY_NAME).

El precio de esta descomposición es que **se pierde la dependencia** {COUNTY_NAME, LOT#} → PROPERTY_ID#, porque sus atributos han quedado en tablas distintas. Ocurre lo mismo con el ejemplo clásico de TEACH(STUDENT, COURSE, INSTRUCTOR), en el que cada profesor imparte un solo curso:

| STUDENT | COURSE | INSTRUCTOR |
|---|---|---|
| Narayan | Database | Mark |
| Smith | Database | Navathe |
| Smith | Operating Systems | Ammar |
| Smith | Theory | Schulman |
| Wallace | Database | Mark |
| Wallace | Operating Systems | Ahamad |
| Wong | Database | Omiecinski |
| Zelaya | Database | Navathe |

Las dependencias son {STUDENT, COURSE} → INSTRUCTOR e INSTRUCTOR → COURSE, y las claves candidatas, {STUDENT, COURSE} y {STUDENT, INSTRUCTOR}. Está en 3FN, porque COURSE es primo, pero no en FNBC, porque INSTRUCTOR no es superclave: el curso de cada profesor se repite en cada uno de sus alumnos. La descomposición en FNBC es (INSTRUCTOR, COURSE) y (INSTRUCTOR, STUDENT), que es sin pérdida, pero ya no se puede comprobar en una sola tabla que un alumno no tenga dos profesores del mismo curso.

### 5.6 3FN frente a FNBC

| | 3FN | FNBC |
|---|---|---|
| Condición para X → A | X superclave o A primo | X superclave |
| Redundancia por dependencias funcionales | Puede quedar alguna | Ninguna |
| Reunión sin pérdida | Siempre se consigue | Siempre se consigue |
| Conservación de dependencias | Siempre se consigue | No siempre |
| Algoritmo | Síntesis | Descomposición sucesiva |

El criterio habitual es buscar la FNBC y, si con ella se pierde una dependencia importante, quedarse en 3FN.

## 6. Algoritmos de diseño

### 6.1 Síntesis en 3FN

El **algoritmo de síntesis** (Bernstein) construye un esquema en 3FN a partir de los atributos y las dependencias:

1. Se calcula una cobertura mínima G de F.
2. Para cada parte izquierda X de G, se crea una relación con X y todos los atributos A tales que X → A está en G.
3. Si ninguna de las relaciones contiene una clave de R, se añade una con una clave candidata.
4. Se eliminan las relaciones contenidas en otras.

Garantiza las tres propiedades: 3FN, reunión sin pérdida y conservación de dependencias. Con EMP_PROJ, la cobertura mínima es {SSN → ENAME, PNUMBER → PNAME, PNUMBER → PLOCATION, {SSN, PNUMBER} → HOURS}, y se obtienen R1 = (SSN, ENAME), R2 = (PNUMBER, PNAME, PLOCATION) y R3 = (SSN, PNUMBER, HOURS). R3 contiene la clave, así que no hace falta añadir nada.

El paso 3 es importante. Con el banco, la síntesis da Cliente(dniCli, nombreCli, domicilio), Cuenta(numeroCta, saldo, nombreSuc) y Sucursal(nombreSuc, ciudadSuc, activo), y ninguna contiene la clave {dniCli, numeroCta}. El paso 3 añade (dniCli, numeroCta): es la tabla CtaCli, que guarda qué clientes son titulares de qué cuentas. Sin ella, se perdería esa información.

### 6.2 Descomposición en FNBC

```text
resultado := {R}
mientras alguna Ri de resultado no esté en FNBC:
  elegir una X → Y de Ri con X no superclave de Ri
  sustituir Ri por (X ∪ Y) y (Ri − (Y − X))
```

Cada paso es sin pérdida, porque los atributos comunes, X, son superclave de X ∪ Y. El resultado está en FNBC, pero puede perder dependencias. Conviene tomar como Y todos los atributos de Ri que dependen de X (X+ ∩ Ri), para hacer menos pasos.

Con LOTS y las cinco dependencias, el algoritmo separa primero COUNTY_NAME → TAX_RATE, dando (COUNTY_NAME, TAX_RATE) y (PROPERTY_ID#, COUNTY_NAME, LOT#, AREA, PRICE). Después, AREA → {PRICE, COUNTY_NAME} viola la FNBC en la segunda, que se divide en (COUNTY_NAME, AREA, PRICE) y (PROPERTY_ID#, LOT#, AREA).

### 6.3 Normalización en la práctica

* **Partir del E-R.** Un buen diagrama Entidad-Relación suele producir tablas en 3FN. La normalización sirve entonces para comprobarlas y para detectar dependencias que se pasaron por alto, como el impuesto del condado en LOTS.
* **Desnormalizar.** A veces se acepta redundancia controlada para evitar reuniones en consultas muy frecuentes, por ejemplo guardando el total de cada pedido. Debe ser una decisión consciente, y la consistencia de los datos repetidos se mantiene con disparadores (Tema 4).
* **Análisis de datos.** Los almacenes de datos usan esquemas en estrella, desnormalizados a propósito, porque se consultan mucho y se modifican poco.
* Hay formas normales más altas, la 4FN y la 5FN, basadas en dependencias multivaluadas y de reunión. Quedan fuera de esta asignatura.

## Resumen

* La **redundancia** provoca anomalías de **inserción**, **eliminación** y **modificación**. Su causa es guardar varios conceptos en una misma tabla.
* Una **dependencia funcional** X → Y indica que el valor de X determina el de Y. Es una propiedad del esquema, no de los datos.
* Los **axiomas de Armstrong** (reflexividad, aumento y transitividad) permiten inferir todas las dependencias de **F+**. La **clausura X+** sirve para encontrar claves y comprobar dependencias.
* El **recubrimiento canónico** y la **cobertura mínima** son conjuntos de dependencias equivalentes a F sin redundancia ni **atributos raros**. Las dependencias de una relación descompuesta se obtienen por **proyección**.
* Una descomposición debe ser **sin pérdida** (los atributos comunes son superclave de una de las partes, o lo confirma la prueba de la matriz) y, si es posible, **conservar las dependencias**.
* **1FN**: valores atómicos. **2FN**: sin dependencias parciales de una clave. **3FN**: sin dependencias transitivas; toda X → A tiene X superclave o A primo. **FNBC**: toda X → A tiene X superclave.
* La **síntesis** da 3FN sin pérdida y conservando dependencias; la **descomposición en FNBC** es sin pérdida pero puede perder dependencias.

## Ejercicios de autoevaluación

**Ejercicio 1.** Una tabla Matricula(dniAlumno, nombreAlumno, codAsignatura, nombreAsignatura, creditos, nota) guarda las notas de los alumnos. Indica sus dependencias funcionales, su clave y las anomalías que presenta.

:::{dropdown} Solución
Dependencias: dniAlumno → nombreAlumno, codAsignatura → {nombreAsignatura, creditos} y {dniAlumno, codAsignatura} → nota. La clave es {dniAlumno, codAsignatura}.

Anomalías: el nombre del alumno se repite en todas sus asignaturas y los datos de la asignatura en todos sus alumnos. No se puede dar de alta una asignatura sin alumnos (inserción), al borrar al último alumno de una asignatura se pierden sus créditos (eliminación) y cambiar los créditos de una asignatura obliga a modificar muchas filas (modificación). Tiene dependencias parciales, así que no está en 2FN: se descompone en Alumno(dniAlumno, nombreAlumno), Asignatura(codAsignatura, nombreAsignatura, creditos) y Matricula(dniAlumno, codAsignatura, nota).
:::

**Ejercicio 2.** Sea R(A, B, C, D, E) con F = {A → B, BC → D, D → E, E → C}. Calcula {A, C}+ y encuentra todas las claves candidatas.

:::{dropdown} Solución
{A, C}+: se parte de {A, C}; con A → B se añade B; con BC → D, D; con D → E, E. Resultado: {A, B, C, D, E}, así que {A, C} es superclave, y es clave porque {A}+ = {A, B} y {C}+ = {C}.

A no aparece en ninguna parte derecha, así que está en todas las claves. {A, D}+ = {A, D, B, E, C} y {A, E}+ = {A, E, B, C, D}, y {A, B}+ = {A, B} no lo es. Las claves candidatas son {A, C}, {A, D} y {A, E}. Los atributos primos son A, C, D y E; solo B no es primo.
:::

**Ejercicio 3.** ¿En qué forma normal está la relación del ejercicio 2? Normalízala a 3FN con el algoritmo de síntesis.

:::{dropdown} Solución
A → B es una dependencia parcial: B no es primo y depende de A, que es parte de las claves. No está en 2FN, así que está solo en 1FN.

Las dependencias ya forman una cobertura mínima. La síntesis crea una relación por cada parte izquierda: (A, B), (B, C, D), (D, E) y (E, C). Ninguna contiene una clave, así que se añade (A, C). El resultado está en 3FN, es sin pérdida y conserva todas las dependencias.
:::

**Ejercicio 4.** Obtén un recubrimiento canónico de F = {A → BC, B → C, AB → D, A → D}.

:::{dropdown} Solución
1. Unión: A → BC y A → D se juntan en A → BCD. Queda {A → BCD, B → C, AB → D}.
2. C es raro en A → BCD, porque A → B y B → C. Queda A → BD.
3. B es raro en AB → D, porque A → D ya se cumple. Queda A → D, que se une con A → BD.

Resultado: Fc = {A → BD, B → C}.
:::

**Ejercicio 5.** Sea R(A, B, C, D) con F = {A → B, C → D}. ¿Es sin pérdida la descomposición {(A, B), (C, D)}? ¿Y {(A, B, C), (C, D)}?

:::{dropdown} Solución
La primera es con pérdida: las dos relaciones no tienen atributos comunes, así que su reunión es un producto cartesiano que combina cada (A, B) con cada (C, D). En la prueba de la matriz, ninguna fila consigue todo a.

La segunda es sin pérdida: el atributo común es C, y C → D, así que C es clave de (C, D). En la matriz, C → D copia a4 a la fila de (A, B, C), que queda con todo a.
:::

**Ejercicio 6.** Sea R(A, B, C) con F = {A → B, B → C}. Se descompone en R1 = (A, B) y R2 = (A, C). ¿Es sin pérdida? ¿Conserva las dependencias? Propón una descomposición mejor.

:::{dropdown} Solución
Es sin pérdida, porque R1 ∩ R2 = {A} y A → B (A es clave de R1). Pero no conserva las dependencias: la proyección de F sobre R1 es {A → B} y sobre R2 es {A → C}; B → C no se puede comprobar en ninguna de las dos. Para impedir que dos tuplas con el mismo B tengan distinto C, habría que reunir las tablas.

Es mejor (A, B) y (B, C): es sin pérdida (B → C) y conserva A → B y B → C.
:::

**Ejercicio 7.** Explica por qué TEACH está en 3FN y no en FNBC, y qué se gana y qué se pierde al descomponerla.

:::{dropdown} Solución
La dependencia INSTRUCTOR → COURSE no tiene una superclave a la izquierda, así que viola la FNBC; pero COURSE es primo (forma parte de la clave {STUDENT, COURSE}), así que no viola la 3FN.

Al descomponer en (INSTRUCTOR, COURSE) y (INSTRUCTOR, STUDENT) se elimina la redundancia (el curso de cada profesor se guarda una vez), pero se pierde {STUDENT, COURSE} → INSTRUCTOR: el SGBD ya no puede impedir, con una clave, que un alumno tenga dos profesores del mismo curso. Habría que comprobarlo con un disparador.
:::

## Bibliografía

* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 14 y 15.
* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulo 7.
* H. Garcia-Molina, J. D. Ullman, J. Widom. *Database Systems: The Complete Book*, 2.ª ed. Pearson, 2009. Capítulo 3.
* E. F. Codd. «Further Normalization of the Data Base Relational Model». En R. Rustin (ed.), *Data Base Systems*. Prentice-Hall, 1972.

## Recursos

* [Presentación del tema (PDF)](tema5-presentacion.pdf)
* [Tema 2. Modelado conceptual de bases de datos](../Tema2/tema2.md): paso a tablas de los diagramas E-R.
* [Lab 02. Diseño de bases de datos con MySQL Workbench](../../Labs/Lab02/lab02.md): diseño y modificación de esquemas.
