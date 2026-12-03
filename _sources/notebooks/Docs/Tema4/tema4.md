# Tema 4. Lenguajes de consulta: SQL

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

SQL es el lenguaje con el que se trabaja a diario con cualquier base de datos relacional. En el Tema 3 vimos el álgebra relacional, que explica qué hace una consulta, y la parte de SQL que define tablas. En este tema aprendemos SQL como lo usa un profesional: consultar una o varias tablas, anidar consultas, resumir datos con agregados, definir vistas, modificar los datos y declarar restricciones. También programar dentro del SGBD con procedimientos almacenados y disparadores, y preparar datos para analizarlos.

Todos los ejemplos usan MySQL 8.4 y los resultados que se muestran son los que devuelve realmente sobre la base de datos de ejemplo. Puedes reproducirlos cargando [el script de la base de datos](data/banco.sql) en el entorno del [Lab 00](../../Labs/Lab00/entorno.ipynb). El [tutorial de SQL](sql-tutorial.ipynb) de este tema tiene muchos más ejemplos ejecutables sobre otra base de datos.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Escribir consultas SQL con filtros, expresiones, valores nulos, ordenación, límites y fechas.
* Combinar tablas con los distintos tipos de `JOIN`, incluidas las reuniones externas y las autorreuniones.
* Usar subconsultas, correlacionadas o no, `EXISTS`, `ALL`, `ANY`, expresiones `WITH` y consultas recursivas.
* Resumir datos con funciones de agregación, `GROUP BY` y `HAVING`, y definir vistas.
* Insertar, modificar y eliminar datos respetando las restricciones de integridad.
* Programar procedimientos almacenados y disparadores en MySQL.
* Aplicar SQL a la preparación de datos: limpieza, valores atípicos, nuevas variables e imputación.

**Duración estimada:** 8 horas.

**Presentación del tema:** [Tema 4. Lenguajes de consulta: SQL (PDF)](tema4-presentacion.pdf)

## 1. Consultas básicas

### 1.1 SQL

SQL (*Structured Query Language*) es el lenguaje más extendido para consultar y manipular bases de datos relacionales. Todos los SGBD relacionales ofrecen una interfaz SQL, y las aplicaciones lo usan desde sus lenguajes de programación (Python, Java, PHP…). Además de consultas, SQL sirve para definir datos, gestionar la seguridad o programar procedimientos.

Es un estándar con una larga historia:

| Versión | Novedades principales |
|---|---|
| SQL-86 | Primer estándar |
| SQL-92 | `JOIN` y reuniones externas, más tipos de datos |
| SQL:1999 | Disparadores, consultas recursivas, tipos objeto-relacionales |
| SQL:2003 | Funciones de ventana, XML |
| SQL:2016 | JSON |
| SQL:2023 | Versión actual |

Cada SGBD implementa el estándar a su manera y añade extensiones propias (sus «dialectos»). Lo que aprendas en MySQL te sirve casi entero en PostgreSQL, Oracle o SQL Server, pero hay diferencias que iremos señalando.

### 1.2 Estructura de una consulta

Una consulta típica tiene tres cláusulas, cada una relacionada con una operación del álgebra relacional (Tema 3):

```sql
SELECT A1, A2, ..., An   -- proyección: columnas del resultado
FROM   R1, R2, ..., Rm   -- producto cartesiano: tablas que intervienen
WHERE  P;                -- selección: condición que deben cumplir las filas
```

Su significado es $\pi_{A_1, \ldots, A_n}(\sigma_P(R_1 \times R_2 \times \cdots \times R_m))$. `SELECT *` devuelve todas las columnas. Es solo el significado: el SGBD no calcula realmente el producto cartesiano, sino un plan de ejecución equivalente y mucho más eficiente.

SQL no distingue mayúsculas de minúsculas en las palabras reservadas. Lo habitual es escribirlas en mayúsculas para que se lean mejor. Los nombres de tablas y columnas, en cambio, pueden distinguirlas según el sistema operativo y la configuración de MySQL, así que conviene escribirlos siempre igual.

### 1.3 Base de datos de ejemplo

Usamos la base de datos bancaria del Tema 3, con algunas columnas más en `Empleado`:

* **Sucursal** (<u>nombreSuc</u>, ciudadSuc, activo)
* **Empleado** (<u>dniEmp</u>, nombreEmp, telefono, *nombreSuc*, sueldo, complemento, fechaEntrada, *jefe*)
* **Cuenta** (<u>numeroCta</u>, saldo, *nombreSuc*)
* **Cliente** (<u>dniCli</u>, nombreCli, domicilio)
* **CtaCli** (<u>*dniCli*</u>, <u>*numeroCta*</u>)
* **Movimiento** (<u>idMovimiento</u>, *numeroCta*, fecha, importe), que usaremos con los disparadores.

`jefe` es una clave ajena a la propia tabla `Empleado`. Los empleados son estos:

| dniEmp | nombreEmp | nombreSuc | sueldo | complemento | fechaEntrada | jefe |
|--:|---|---|--:|--:|---|--:|
| 10 | Smith | Downtown | 2800 | 300 | 2015-03-02 | NULL |
| 11 | Kortz | Downtown | 1900 | NULL | 2018-09-17 | 10 |
| 12 | Hansen | Perrydge | 2300 | 150 | 2016-01-11 | 10 |
| 13 | Dubitzky | Perrydge | 1700 | NULL | 2021-06-01 | 12 |
| 14 | Henson | Mianus | 1800 | 0 | 2019-11-04 | 12 |
| 15 | Kravitz | Brighton | 2100 | 200 | 2020-02-24 | 10 |

Hay ocho sucursales (Downtown y Brighton en Brooklyn; Perrydge, Mianus y Round Hill en Horseneck; Redwood en Palo Alto; Pownal en Bennington y North Town en Rye), seis cuentas y siete clientes.

### 1.4 Primeras consultas

Nombres de los empleados de la sucursal Downtown:

```sql
SELECT nombreEmp
FROM Empleado
WHERE nombreSuc = 'Downtown';
```

El resultado es Smith y Kortz. Los literales de texto se escriben entre comillas simples. MySQL también acepta comillas dobles, pero el estándar las reserva para nombres de columnas y tablas, así que es mejor acostumbrarse a las simples.

Una diferencia importante con el álgebra relacional: **SQL no elimina las filas repetidas** salvo que se lo pidamos. `SELECT nombreSuc FROM Empleado` devuelve seis filas, con Downtown y Perrydge repetidas. Para quedarse con los valores distintos se usa `DISTINCT`:

```sql
SELECT DISTINCT nombreSuc
FROM Empleado;
```

| nombreSuc |
|---|
| Brighton |
| Downtown |
| Mianus |
| Perrydge |

El comportamiento por defecto equivale a escribir `SELECT ALL`.

### 1.5 Expresiones y alias de columna

En `SELECT` se pueden calcular expresiones con operadores aritméticos y funciones. `AS` da nombre a la columna resultante, algo útil cuando la columna es una expresión o tiene un nombre poco claro:

```sql
SELECT numeroCta, saldo, saldo * 1.08 AS saldoEnDolares
FROM Cuenta;
```

| numeroCta | saldo | saldoEnDolares |
|--:|--:|--:|
| 1 | 10000 | 10800 |
| 2 | 20000 | 21600 |
| … | … | … |

### 1.6 Condiciones

La condición del `WHERE` combina comparaciones (`=`, `<>`, `<`, `>`, `<=`, `>=`) con los conectores `AND`, `OR` y `NOT`. Sucursales de Brooklyn con un activo de más de 7 500 000:

```sql
SELECT nombreSuc, activo
FROM Sucursal
WHERE ciudadSuc = 'Brooklyn' AND activo > 7500000;
```

El resultado es Downtown (9 000 000); Brighton, la otra sucursal de Brooklyn, se queda fuera con 7 100 000.

Cuando se compara una columna con una lista de valores, `IN` es más cómodo que encadenar `OR`. Estas dos consultas son equivalentes y devuelven Redwood, Pownal y North Town:

```sql
SELECT nombreSuc, ciudadSuc FROM Sucursal
WHERE ciudadSuc = 'Palo Alto' OR ciudadSuc = 'Bennington' OR ciudadSuc = 'Rye';

SELECT nombreSuc, ciudadSuc FROM Sucursal
WHERE ciudadSuc IN ('Palo Alto', 'Bennington', 'Rye');
```

`NOT IN` es su negación.

### 1.7 Rangos y búsqueda aproximada

`BETWEEN a AND b` comprueba si un valor está en un rango, **incluidos los extremos**. Cuentas con saldo entre 20 000 y 50 000:

```sql
SELECT numeroCta, saldo
FROM Cuenta
WHERE saldo BETWEEN 20000 AND 50000;
```

Devuelve las cuentas 2, 3, 4 y 5. Equivale a `saldo >= 20000 AND saldo <= 50000`.

`LIKE` busca texto que encaja con un patrón con dos comodines: `%` representa cualquier cadena (también vacía) y `_`, exactamente un carácter.

```sql
SELECT nombreCli, domicilio
FROM Cliente
WHERE domicilio LIKE 'Fragata%';
```

| nombreCli | domicilio |
|---|---|
| Smith | Fragata Azul nº 8 |

Otros ejemplos: `nombreCli LIKE '%son'` devuelve los nombres que terminan en «ez» (Johnson y Hayes) y `nombreCli LIKE '_a%'`, los que tienen una «é» en la segunda posición (Johnson). En MySQL, `LIKE` no distingue mayúsculas de minúsculas con la intercalación (*collation*) por defecto.

### 1.8 Valores nulos

`NULL` representa un valor desconocido o que no se aplica. Tiene dos reglas que conviene memorizar:

* **Se comprueba con `IS NULL` o `IS NOT NULL`, nunca con `=`.** Una comparación con `NULL` no es verdadera ni falsa, sino «desconocida», y `WHERE` solo se queda con las filas en las que la condición es verdadera. `WHERE complemento = NULL` no devuelve ninguna fila.
* **Cualquier operación aritmética con `NULL` da `NULL`.**

```sql
SELECT nombreEmp, complemento
FROM Empleado
WHERE complemento IS NULL;
```

Devuelve Kortz y Dubitzky. Observa que Henson tiene complemento 0, que no es lo mismo que no tener complemento.

La función `COALESCE(x, v)` devuelve `x` si no es nulo y `v` en caso contrario. Sirve para tratar los nulos como un valor concreto:

```sql
SELECT nombreEmp, sueldo, complemento,
       sueldo + complemento AS total,
       sueldo + COALESCE(complemento, 0) AS totalCorrecto
FROM Empleado;
```

| nombreEmp | sueldo | complemento | total | totalCorrecto |
|---|--:|--:|--:|--:|
| Smith | 2800 | 300 | 3100 | 3100 |
| Kortz | 1900 | NULL | NULL | 1900 |
| Hansen | 2300 | 150 | 2450 | 2450 |
| Dubitzky | 1700 | NULL | NULL | 1700 |
| Henson | 1800 | 0 | 1800 | 1800 |
| Kravitz | 2100 | 200 | 2300 | 2300 |

### 1.9 Ordenar y limitar resultados

`ORDER BY` ordena el resultado por una o varias columnas, de forma ascendente por defecto o descendente con `DESC`. Va después del `WHERE`. Sucursales ordenadas por ciudad y, dentro de cada ciudad, por activo decreciente:

```sql
SELECT nombreSuc, ciudadSuc, activo
FROM Sucursal
ORDER BY ciudadSuc, activo DESC;
```

El resultado empieza por Pownal (Bennington), sigue con Downtown y Brighton (Brooklyn, de mayor a menor activo) y con Round Hill, Perrydge y Mianus (Horseneck), y termina con Redwood (Palo Alto) y North Town (Rye).

`LIMIT n` devuelve solo las n primeras filas. Combinado con `ORDER BY` da los «n mejores»:

```sql
SELECT nombreEmp, sueldo
FROM Empleado
ORDER BY sueldo DESC
LIMIT 3;
```

El resultado es Smith (2800), Hansen (2300) y Kravitz (2100). **Sin `ORDER BY`, el orden de las filas no está garantizado**: el SGBD las devuelve en el orden que le resulte más cómodo, que puede cambiar de una ejecución a otra. `LIMIT` no es estándar; en el estándar y en Oracle se escribe `FETCH FIRST 3 ROWS ONLY`.

### 1.10 Fechas

Los literales de fecha se escriben como cadenas con el formato `'AAAA-MM-DD'`, y MySQL ofrece muchas funciones para trabajar con ellas:

| Función | Resultado |
|---|---|
| `YEAR(f)`, `MONTH(f)`, `DAY(f)` | Año, mes y día |
| `CURDATE()`, `NOW()` | Fecha actual; fecha y hora actuales |
| `DATEDIFF(f2, f1)` | Días entre dos fechas |
| `TIMESTAMPDIFF(unidad, f1, f2)` | Diferencia en la unidad indicada (`YEAR`, `MONTH`, `DAY`…) |
| `DATE_ADD(f, INTERVAL n unidad)` | Suma un intervalo |
| `DATE_FORMAT(f, formato)` | Da formato: `%d` día, `%m` mes, `%Y` año con cuatro cifras, `%b` mes abreviado |

```sql
SELECT nombreEmp, YEAR(fechaEntrada) AS anio,
       DATE_FORMAT(fechaEntrada, '%d/%m/%Y') AS fecha,
       TIMESTAMPDIFF(YEAR, fechaEntrada, '2026-12-01') AS antiguedad
FROM Empleado;
```

Para Smith (entrada el 2 de marzo de 2015) devuelve 2015, `02/03/2015` y 11 años de antigüedad. Hemos usado una fecha fija en lugar de `CURDATE()` para que el resultado no cambie con el tiempo. No restes fechas con `-`: MySQL las convierte a números y el resultado no tiene sentido; usa `DATEDIFF` o `TIMESTAMPDIFF`.

## 2. Combinación de tablas

### 2.1 Varias tablas en el FROM

Cuando el `FROM` tiene varias tablas, se combinan con un producto cartesiano: 8 sucursales por 6 empleados dan 48 filas, cada empleado combinado con todas las sucursales. La condición del `WHERE` se queda con las combinaciones que tienen sentido, las de la sucursal de cada empleado. Si un nombre de columna aparece en las dos tablas, se distingue con `tabla.columna`:

```sql
SELECT Empleado.nombreEmp
FROM Sucursal, Empleado
WHERE Sucursal.nombreSuc = Empleado.nombreSuc
  AND Sucursal.ciudadSuc = 'Brooklyn';
```

El resultado son los empleados de Brooklyn: Smith, Kortz y Kravitz. Si olvidas la condición de reunión, obtendrás las 48 combinaciones: es uno de los errores más frecuentes.

### 2.2 Operadores JOIN

SQL-92 introdujo operadores específicos para combinar tablas. Las cuatro formas siguientes, con `WHERE ciudadSuc = 'Brooklyn'`, devuelven lo mismo:

```sql
FROM Sucursal CROSS JOIN Empleado              -- producto cartesiano
WHERE Sucursal.nombreSuc = Empleado.nombreSuc

FROM Sucursal s JOIN Empleado e                -- reunión con condición
  ON s.nombreSuc = e.nombreSuc

FROM Sucursal JOIN Empleado USING (nombreSuc)  -- igualdad de columnas con el mismo nombre

FROM Sucursal NATURAL JOIN Empleado            -- igualdad de todas las columnas comunes
```

* `CROSS JOIN` equivale a la lista de tablas separadas por comas.
* `[INNER] JOIN … ON` es la reunión theta del álgebra. **Es la forma recomendada**, porque separa la condición de reunión (en `ON`) de los filtros (en `WHERE`).
* `JOIN … USING` y `NATURAL JOIN` evitan escribir la condición cuando las columnas se llaman igual. `NATURAL JOIN` es arriesgado: si mañana se añade a las dos tablas otra columna con el mismo nombre, por ejemplo `fechaAlta`, la consulta cambia de significado sin que nadie la toque.

### 2.3 Reunión externa

`INNER JOIN` pierde las filas que no tienen pareja. Las reuniones externas las conservan y completan con `NULL`:

* `LEFT [OUTER] JOIN`: conserva todas las filas de la tabla izquierda.
* `RIGHT [OUTER] JOIN`: conserva todas las filas de la tabla derecha.
* `FULL [OUTER] JOIN`: conserva todas las filas de las dos tablas.

Sucursales de Horseneck con sus empleados:

```sql
SELECT s.nombreSuc, e.nombreEmp
FROM Sucursal s
  LEFT JOIN Empleado e ON s.nombreSuc = e.nombreSuc
WHERE s.ciudadSuc = 'Horseneck';
```

| nombreSuc | nombreEmp |
|---|---|
| Mianus | Henson |
| Perrydge | Hansen |
| Perrydge | Dubitzky |
| Round Hill | NULL |

Con `INNER JOIN`, Round Hill, que no tiene empleados, desaparecería del resultado. MySQL no tiene `FULL OUTER JOIN`: se obtiene con la `UNION` de un `LEFT JOIN` y un `RIGHT JOIN`.

Cuidado al combinar una reunión externa con un `WHERE`: una condición sobre la tabla derecha, como `WHERE e.sueldo > 2000`, descarta las filas con `NULL` y convierte la reunión externa en interna. Si quieres filtrar la tabla derecha sin perder las filas de la izquierda, pon la condición en el `ON`.

### 2.4 Alias de tabla y autorreunión

Un **alias** da otro nombre a una tabla dentro de la consulta (`Empleado e` o `Empleado AS e`). Además de acortar los nombres, es imprescindible para usar la misma tabla dos veces: es el renombrado ρ del álgebra relacional. Cada empleado con el nombre de su jefe:

```sql
SELECT e.nombreEmp AS empleado, j.nombreEmp AS jefe
FROM Empleado e
  LEFT JOIN Empleado j ON e.jefe = j.dniEmp;
```

| empleado | jefe |
|---|---|
| Smith | NULL |
| Kortz | Smith |
| Hansen | Smith |
| Dubitzky | Hansen |
| Henson | Hansen |
| Kravitz | Smith |

`e` representa al empleado y `j` a su jefe. El `LEFT JOIN` hace falta para que aparezca Smith, que no tiene jefe. Una vez que se pone un alias, la tabla solo se puede nombrar por el alias dentro de esa consulta.

### 2.5 Operaciones de conjuntos

`UNION`, `INTERSECT` y `EXCEPT` combinan los resultados de dos consultas compatibles (mismo número de columnas y tipos compatibles). Al contrario que `SELECT`, **eliminan los duplicados**; con `ALL` (`UNION ALL`…) los conservan. MySQL admite `INTERSECT` y `EXCEPT` desde la versión 8.0.31; en Oracle, `EXCEPT` se llama `MINUS`.

```sql
SELECT nombreEmp FROM Empleado
UNION
SELECT nombreCli FROM Cliente;
```

Devuelve 12 nombres: Smith es empleado y cliente, pero aparece una sola vez. Con `UNION ALL` saldrían 13. Con `INTERSECT` el resultado es Smith, y con `EXCEPT`, los empleados que no son clientes: Kortz, Hansen, Dubitzky, Henson y Kravitz.

## 3. Subconsultas

### 3.1 Qué es una subconsulta

Una **subconsulta** es una consulta dentro de otra, cuyo resultado se usa para evaluar la consulta externa. Puede aparecer en tres sitios:

* en el `WHERE` (o el `HAVING`), para comparar con un valor, una lista o comprobar si existen filas;
* en el `FROM`, como si fuera una tabla;
* en el `SELECT`, para calcular un valor por cada fila.

Una subconsulta es **correlacionada** si usa columnas de la consulta externa. En ese caso, conceptualmente se evalúa una vez para cada fila externa.

### 3.2 Subconsultas con IN y de un solo valor

Empleados de las sucursales con un activo de más de 5 millones:

```sql
SELECT nombreEmp, nombreSuc
FROM Empleado
WHERE nombreSuc IN (SELECT nombreSuc
                    FROM Sucursal
                    WHERE activo > 5000000);
```

La subconsulta devuelve una lista (Downtown, Round Hill y Brighton) y el resultado es Smith, Kortz y Kravitz.

Si la subconsulta devuelve **un solo valor**, se puede comparar con `=`, `<`, `>`… Empleados que cobran más que la media:

```sql
SELECT nombreEmp, sueldo
FROM Empleado
WHERE sueldo > (SELECT AVG(sueldo) FROM Empleado);
```

La media es 2100, y el resultado es Smith (2800) y Hansen (2300). Si una subconsulta usada con `=` devuelve más de una fila, MySQL da un error. Cuando no estés seguro de que devuelve un único valor, usa `IN`.

### 3.3 Subconsultas que devuelven varias columnas

Se pueden comparar tuplas completas. El empleado mejor pagado de cada sucursal:

```sql
SELECT nombreEmp, nombreSuc, sueldo
FROM Empleado
WHERE (nombreSuc, sueldo) IN (SELECT nombreSuc, MAX(sueldo)
                              FROM Empleado
                              GROUP BY nombreSuc);
```

| nombreEmp | nombreSuc | sueldo |
|---|---|--:|
| Smith | Downtown | 2800 |
| Hansen | Perrydge | 2300 |
| Henson | Mianus | 1800 |
| Kravitz | Brighton | 2100 |

Cada par (sucursal, sueldo) del empleado se compara con los pares (sucursal, sueldo máximo) que devuelve la subconsulta.

### 3.4 Subconsultas en FROM y en SELECT

Una subconsulta en el `FROM` se usa como una tabla más. Tiene que llevar un alias:

```sql
SELECT e.nombreEmp, s5.ciudadSuc
FROM Empleado e,
     (SELECT nombreSuc, ciudadSuc
      FROM Sucursal
      WHERE activo > 5000000) AS s5
WHERE e.nombreSuc = s5.nombreSuc;
```

Una subconsulta en el `SELECT` debe devolver un único valor por fila. Normalmente es correlacionada:

```sql
SELECT nombreEmp,
       (SELECT ciudadSuc FROM Sucursal s
        WHERE s.nombreSuc = e.nombreSuc) AS ciudadSuc
FROM Empleado e;
```

Devuelve cada empleado con la ciudad en que trabaja. En este caso un `JOIN` es más claro, pero las subconsultas en `SELECT` y en `FROM` son muy útiles combinadas con la agregación.

### 3.5 Subconsultas correlacionadas

Empleados que cobran más que la media **de su sucursal**:

```sql
SELECT nombreEmp, nombreSuc, sueldo
FROM Empleado e
WHERE sueldo > (SELECT AVG(sueldo)
                FROM Empleado e2
                WHERE e2.nombreSuc = e.nombreSuc);
```

La subconsulta usa `e.nombreSuc`, de la consulta externa, así que para cada empleado se calcula la media de su sucursal. El resultado es Smith (media de Downtown 2350) y Hansen (media de Perrydge 2000). En las sucursales con un solo empleado nadie supera la media, porque la media es su propio sueldo.

### 3.6 EXISTS, ALL y ANY

`EXISTS (R)`
: Es verdadero si la subconsulta R devuelve alguna fila. `NOT EXISTS` es su negación.

`x > ALL (R)`
: Es verdadero si x es mayor que todos los valores de R.

`x > ANY (R)`
: Es verdadero si x es mayor que alguno de los valores de R. `SOME` es sinónimo de `ANY`.

Sucursales sin empleados:

```sql
SELECT nombreSuc FROM Sucursal s
WHERE NOT EXISTS (SELECT *
                  FROM Empleado e
                  WHERE e.nombreSuc = s.nombreSuc);
```

El resultado es Redwood, Pownal, North Town y Round Hill. `EXISTS` solo comprueba si hay filas, así que da igual escribir `SELECT *` o `SELECT 1` en la subconsulta.

Sucursales con un activo mayor que el de todas las de Horseneck:

```sql
SELECT nombreSuc, activo
FROM Sucursal
WHERE activo > ALL (SELECT activo
                    FROM Sucursal
                    WHERE ciudadSuc = 'Horseneck');
```

Solo Downtown supera los 8 millones de Round Hill. Con `ANY` saldrían las seis sucursales que superan al menos los 400 000 de Mianus. `> ALL` equivale a comparar con el `MAX` de la subconsulta y `> ANY`, con el `MIN`.

Hay una trampa con `NOT IN`: si la subconsulta devuelve algún `NULL`, `x NOT IN (…)` nunca es verdadero y la consulta no devuelve nada. `NOT EXISTS` no tiene ese problema.

### 3.7 Consultas con «todos»: la división

La división del álgebra relacional (Tema 3) no existe en SQL. Se expresa con una **doble negación**. Clientes con cuenta en todas las sucursales de Brooklyn se reformula como clientes para los que **no existe** ninguna sucursal de Brooklyn en la que **no** tengan cuenta:

```sql
SELECT c.nombreCli
FROM Cliente c
WHERE NOT EXISTS (
    SELECT * FROM Sucursal s
    WHERE s.ciudadSuc = 'Brooklyn'
      AND NOT EXISTS (
        SELECT * FROM CtaCli cc
          JOIN Cuenta k ON cc.numeroCta = k.numeroCta
        WHERE cc.dniCli = c.dniCli
          AND k.nombreSuc = s.nombreSuc));
```

El resultado es Johnson, con cuentas en Downtown y en Brighton. Una alternativa es contar: clientes cuyo número de sucursales de Brooklyn con cuenta es igual al número total de sucursales de Brooklyn.

### 3.8 Expresiones de tabla comunes (WITH)

Una **expresión de tabla común** (*Common Table Expression*, CTE) es una tabla temporal con nombre que se define con `WITH` antes de la consulta principal. Permite escribir las consultas complejas por pasos, como la asignación (←) del álgebra, y las hace más legibles. Puede haber varias, separadas por comas, y cada una puede usar las anteriores:

```sql
WITH SucBrooklyn AS (
    SELECT nombreSuc FROM Sucursal
    WHERE ciudadSuc = 'Brooklyn'),
EmpBrooklyn AS (
    SELECT e.* FROM Empleado e
    JOIN SucBrooklyn s ON e.nombreSuc = s.nombreSuc)
SELECT nombreEmp, sueldo
FROM EmpBrooklyn
ORDER BY sueldo DESC;
```

El resultado es Smith (2800), Kravitz (2100) y Kortz (1900). A diferencia de una vista, una CTE solo existe durante la consulta.

### 3.9 Consultas recursivas

`WITH RECURSIVE` permite recorrer jerarquías de cualquier profundidad, algo imposible con una consulta normal, porque cada `JOIN` solo avanza un nivel. Una consulta recursiva tiene dos partes unidas con `UNION ALL`:

* el **caso base**, que da las filas iniciales (el director, que no tiene jefe);
* el **paso recursivo**, que se une con la propia CTE para obtener el siguiente nivel (los empleados cuyo jefe ya está en el resultado).

La recursión termina cuando el paso recursivo no añade filas nuevas.

```sql
WITH RECURSIVE Jerarquia AS (
    SELECT dniEmp, nombreEmp, 0 AS nivel
    FROM Empleado WHERE jefe IS NULL
    UNION ALL
    SELECT e.dniEmp, e.nombreEmp, j.nivel + 1
    FROM Empleado e
      JOIN Jerarquia j ON e.jefe = j.dniEmp)
SELECT nombreEmp, nivel FROM Jerarquia
ORDER BY nivel, nombreEmp;
```

| nombreEmp | nivel |
|---|--:|
| Smith | 0 |
| Hansen | 1 |
| Kortz | 1 |
| Kravitz | 1 |
| Dubitzky | 2 |
| Henson | 2 |

## 4. Agregación y vistas

### 4.1 Funciones de agregación

Las **funciones de agregación** resumen un conjunto de filas en un único valor: `COUNT`, `SUM`, `AVG`, `MIN` y `MAX`. Sin `GROUP BY`, actúan sobre todas las filas que devuelve la consulta.

```sql
SELECT AVG(activo) AS activoMedio,
       COUNT(*) AS sucursales,
       COUNT(DISTINCT ciudadSuc) AS ciudades,
       MAX(activo) AS maximo
FROM Sucursal;
```

| activoMedio | sucursales | ciudades | maximo |
|--:|--:|--:|--:|
| 4037500 | 8 | 5 | 9000000 |

* `COUNT(*)` cuenta filas.
* `COUNT(columna)` cuenta los valores **no nulos** de la columna.
* `COUNT(DISTINCT columna)` cuenta los valores distintos no nulos.

**Las funciones de agregación ignoran los `NULL`**, y eso cambia los resultados. Sobre los complementos de los empleados, `COUNT(*)` da 6, `COUNT(complemento)` da 4 y `AVG(complemento)` da 162,5 (la media de 300, 150, 0 y 200), no 108,33, que sería la media contando como 0 a los dos empleados sin complemento. Si quieres esa segunda media, escribe `AVG(COALESCE(complemento, 0))`.

### 4.2 Agrupar filas: GROUP BY

`GROUP BY` forma un grupo por cada valor distinto de las columnas indicadas, y las funciones de agregación se calculan para cada grupo:

```sql
SELECT ciudadSuc, COUNT(*) AS sucursales, AVG(activo) AS activoMedio
FROM Sucursal
GROUP BY ciudadSuc;
```

| ciudadSuc | sucursales | activoMedio |
|---|--:|--:|
| Bennington | 1 | 300000 |
| Brooklyn | 2 | 8050000 |
| Horseneck | 3 | 3366666,67 |
| Palo Alto | 1 | 2100000 |
| Rye | 1 | 3700000 |

**En el `SELECT` solo puede haber columnas de agrupación y funciones de agregación.** No tendría sentido pedir `nombreSuc` en esta consulta: el grupo de Horseneck tiene tres sucursales, ¿cuál mostraría? MySQL 8.4 rechaza esa consulta (modo `ONLY_FULL_GROUP_BY`). Al agrupar, los `NULL` forman un grupo propio.

### 4.3 Condiciones sobre grupos: HAVING

`HAVING` filtra los grupos según el resultado de las funciones de agregación. Clientes con un saldo total de más de 55 000 €:

```sql
SELECT c.nombreCli, SUM(k.saldo) AS saldoTotal
FROM Cliente c
  JOIN CtaCli cc ON c.dniCli = cc.dniCli
  JOIN Cuenta k ON cc.numeroCta = k.numeroCta
GROUP BY c.dniCli, c.nombreCli
HAVING SUM(k.saldo) > 55000;
```

| nombreCli | saldoTotal |
|---|--:|
| Johnson | 90000 |
| Green | 60000 |

Johnson suma tres cuentas (10 000, 20 000 y 60 000). Se agrupa por `dniCli` y no solo por el nombre porque dos clientes distintos podrían llamarse igual y se sumarían sus cuentas.

Las subconsultas pueden usar `GROUP BY` y `HAVING`. Ciudades con alguna sucursal que tiene más de una cuenta:

```sql
SELECT DISTINCT ciudadSuc
FROM Sucursal
WHERE nombreSuc IN (SELECT nombreSuc
                    FROM Cuenta
                    GROUP BY nombreSuc
                    HAVING COUNT(*) > 1);
```

Devuelve Brooklyn (Downtown tiene dos cuentas) y Horseneck (Perrydge también).

### 4.4 WHERE frente a HAVING

No hay que confundirlos: `WHERE` filtra **filas antes** de agrupar y `HAVING` filtra **grupos después** de agrupar. Lo deja claro el orden lógico en que se evalúa una consulta:

```{figure} images/orden-evaluacion.png
:width: 40%
:alt: Orden lógico de evaluación: FROM/JOIN, WHERE, GROUP BY, HAVING, SELECT y ORDER BY/LIMIT.

Orden lógico de evaluación de una consulta.
```

Este orden explica también por qué un alias definido en el `SELECT` no se puede usar en el `WHERE`: cuando se evalúa el `WHERE`, el `SELECT` todavía no se ha calculado. MySQL sí permite usarlo en `ORDER BY` y, como extensión, en `HAVING`.

```sql
SELECT nombreSuc, COUNT(*) AS empleados, AVG(sueldo) AS sueldoMedio
FROM Empleado
WHERE sueldo >= 1800
GROUP BY nombreSuc
HAVING COUNT(*) > 1;
```

El resultado es solo Downtown, con 2 empleados y un sueldo medio de 2350. El `WHERE` quita a Dubitzky (1700) antes de agrupar; Perrydge se queda con un empleado y el `HAVING` la descarta, igual que a Mianus y Brighton.

### 4.5 Agregación con reunión externa

Para contar los empleados de cada sucursal, incluidas las que no tienen ninguno, hace falta una reunión externa:

```sql
SELECT s.nombreSuc, COUNT(e.dniEmp) AS empleados
FROM Sucursal s
  LEFT JOIN Empleado e ON s.nombreSuc = e.nombreSuc
GROUP BY s.nombreSuc;
```

Perrydge y Downtown tienen 2 empleados, Mianus y Brighton 1, y Redwood, Pownal, North Town y Round Hill, 0. Hay dos detalles importantes:

* Con `INNER JOIN`, las sucursales sin empleados desaparecerían y no saldrían con 0.
* Hay que contar `COUNT(e.dniEmp)` y no `COUNT(*)`. En las sucursales sin empleados la fila existe, con `dniEmp` a `NULL`: `COUNT(*)` la contaría y daría 1.

### 4.6 Vistas

Una **vista** es una tabla virtual definida por una consulta. No guarda datos: su contenido se calcula cada vez que se usa, a partir de las tablas (o de otras vistas). Es el nivel externo de la arquitectura ANSI/SPARC (Tema 1) y tiene tres usos:

* **personalizar** la información que ve cada usuario o aplicación;
* **seguridad**: se da permiso sobre la vista y no sobre las tablas, así que el usuario solo ve las columnas y filas de la vista;
* **simplificar** consultas complejas que se repiten.

```sql
CREATE VIEW EmpleCiudad AS
SELECT nombreEmp, telefono, ciudadSuc
FROM Empleado e
  JOIN Sucursal s ON e.nombreSuc = s.nombreSuc;

SELECT * FROM EmpleCiudad WHERE ciudadSuc = 'Horseneck';
```

Devuelve Hansen, Dubitzky y Henson con sus teléfonos. Se pueden indicar los nombres de las columnas de la vista detrás de su nombre:

```sql
CREATE VIEW ClienteSaldo (dniCli, nombreCli, saldoTotal) AS
SELECT c.dniCli, c.nombreCli, SUM(k.saldo)
FROM Cliente c
  JOIN CtaCli cc ON c.dniCli = cc.dniCli
  JOIN Cuenta k ON cc.numeroCta = k.numeroCta
GROUP BY c.dniCli, c.nombreCli;
```

`CREATE OR REPLACE VIEW` redefine una vista que ya existe y `DROP VIEW` la elimina.

**¿Se puede modificar una vista?** Solo si cada fila de la vista corresponde a una única fila de una tabla, de forma que el SGBD sepa qué fila cambiar. Las vistas con agregados, `GROUP BY`, `DISTINCT` o `UNION` no se pueden modificar. Si intentamos `UPDATE ClienteSaldo SET saldoTotal = 0 WHERE dniCli = 1`, MySQL responde:

```text
1288: The target table ClienteSaldo of the UPDATE is not updatable
```

No tendría sentido: ¿cómo se repartiría un saldo total de 0 entre las tres cuentas de Johnson?

## 5. Manipulación de datos

### 5.1 Insertar filas: INSERT

`INSERT` añade filas a una tabla. Si se dan todos los valores, en el orden de las columnas de la tabla:

```sql
INSERT INTO Empleado
VALUES (16, 'Harry', '161616', 'Brighton', 1600, NULL, '2026-09-01', 10);
```

Si solo se conocen algunos valores, se indican las columnas. Las demás reciben su valor por defecto (`DEFAULT`) o `NULL`; si alguna es `NOT NULL` y no tiene valor por defecto, la inserción falla:

```sql
INSERT INTO Empleado (dniEmp, nombreEmp, nombreSuc, sueldo, fechaEntrada)
VALUES (17, 'Mukos', 'Brighton', 1500, CURDATE());
```

| dniEmp | nombreEmp | telefono | sueldo | complemento | jefe |
|--:|---|---|--:|---|---|
| 16 | Harry | 161616 | 1600 | NULL | 10 |
| 17 | Mukos | NULL | 1500 | NULL | NULL |

Indicar las columnas es una buena práctica aunque se den todos los valores: la sentencia sigue funcionando si se añade una columna a la tabla. Con `VALUES (…), (…), …` se insertan varias filas en una sentencia, y también se puede insertar el resultado de una consulta:

```sql
INSERT INTO CuentaBrooklyn
SELECT k.numeroCta, k.saldo
FROM Cuenta k JOIN Sucursal s ON k.nombreSuc = s.nombreSuc
WHERE s.ciudadSuc = 'Brooklyn';
```

### 5.2 Modificar filas: UPDATE

`UPDATE` cambia los valores de las filas que cumplen la condición. Subir un 10 % el saldo de las cuentas de las sucursales de Horseneck:

```sql
UPDATE Cuenta
SET saldo = saldo * 1.1
WHERE nombreSuc IN (SELECT nombreSuc
                    FROM Sucursal
                    WHERE ciudadSuc = 'Horseneck');
```

Se modifican tres cuentas: la 3 pasa de 30 000 a 33 000, la 4 de 40 000 a 44 000 y la 5 de 50 000 a 55 000. `SET` puede cambiar varias columnas a la vez (`SET a = 1, b = b + 2`).

**Sin `WHERE`, `UPDATE` modifica todas las filas** de la tabla. Antes de ejecutar un `UPDATE` o un `DELETE` importante, es buena idea ejecutar un `SELECT` con el mismo `WHERE` para ver qué filas se van a ver afectadas.

### 5.3 Eliminar filas: DELETE

`DELETE` elimina las filas que cumplen la condición. Las restricciones de integridad se siguen comprobando. Si intentamos borrar la cuenta 1, que tiene titulares en `CtaCli`:

```sql
DELETE FROM Cuenta WHERE numeroCta = 1;
```

```text
1451: Cannot delete or update a parent row: a foreign key constraint fails
(`Banco`.`CtaCli`, CONSTRAINT `CtaCli_ibfk_2` FOREIGN KEY (`numeroCta`) REFERENCES `Cuenta` (`numeroCta`))
```

La clave ajena de `CtaCli` impide dejar titulares de una cuenta que ya no existe. Hay que borrar primero las filas que la referencian y después la cuenta, o declarar la clave ajena con `ON DELETE CASCADE` (Tema 3). Igual que con `UPDATE`, **`DELETE FROM Tabla` sin `WHERE` vacía la tabla**.

## 6. Restricciones

### 6.1 Restricciones con nombre

Además de `NOT NULL`, `PRIMARY KEY` y `FOREIGN KEY`, que vimos en el Tema 3, SQL ofrece `UNIQUE`, `DEFAULT` y `CHECK`. Las restricciones se pueden declarar junto a la columna o al final de la tabla, y es buena práctica **darles nombre** con `CONSTRAINT`:

```sql
CREATE TABLE Empleado (
  dniEmp INT,
  nombreEmp VARCHAR(30) NOT NULL,
  telefono CHAR(6),
  sueldo DECIMAL(8,2) NOT NULL,
  nombreSuc VARCHAR(20) NOT NULL,
  ...
  CONSTRAINT emp_pk PRIMARY KEY (dniEmp),
  CONSTRAINT emp_uq_tel UNIQUE (telefono),
  CONSTRAINT emp_chk_sueldo CHECK (sueldo > 0),
  CONSTRAINT emp_fk_suc FOREIGN KEY (nombreSuc) REFERENCES Sucursal (nombreSuc)
);
```

El nombre aparece en los mensajes de error, lo que ayuda a saber qué ha fallado, y permite eliminar o modificar la restricción después. Si no se da nombre, el SGBD genera uno (`Empleado_ibfk_1`, por ejemplo), y se puede consultar en `INFORMATION_SCHEMA.TABLE_CONSTRAINTS`.

### 6.2 Añadir, desactivar y eliminar restricciones

Las restricciones se añaden y eliminan con `ALTER TABLE`:

```sql
ALTER TABLE Empleado ADD CONSTRAINT emp_chk_sueldo CHECK (sueldo > 0);
UPDATE Empleado SET sueldo = -100 WHERE dniEmp = 11;
```

```text
3819: Check constraint 'emp_chk_sueldo' is violated.
```

```sql
ALTER TABLE Empleado ALTER CHECK emp_chk_sueldo NOT ENFORCED;  -- desactivarla
ALTER TABLE Empleado ALTER CHECK emp_chk_sueldo ENFORCED;      -- reactivarla
ALTER TABLE Empleado DROP CONSTRAINT emp_chk_sueldo;           -- eliminarla
```

Con la restricción desactivada, el mismo `UPDATE` funciona y deja a Kortz con un sueldo de −100: por eso hay que desactivar las restricciones con mucho cuidado. MySQL no permite desactivar una clave ajena concreta; la variable de sesión `FOREIGN_KEY_CHECKS = 0` desactiva todas, algo que se usa al cargar datos en bloque.

Estos son los errores que da MySQL al violar las demás restricciones:

| Restricción | Sentencia | Error |
|---|---|---|
| Clave primaria | `INSERT INTO Cliente VALUES (1, 'Harry', 'Mayor nº 2');` | `1062: Duplicate entry '1' for key 'Cliente.PRIMARY'` |
| Valor único | Empleado con el teléfono `'101010'`, que ya tiene Smith | `1062: Duplicate entry '101010' for key 'Empleado.emp_uq_telefono'` |
| Clave ajena | `INSERT INTO Cuenta VALUES (7, 100, 'Central');` | `1452: Cannot add or update a child row: a foreign key constraint fails …` |

### 6.3 Restricciones en distintos SGBD

La sintaxis de las restricciones es de las partes en que más difieren los SGBD:

| Operación | MySQL 8.4 | PostgreSQL | Oracle | SQLite |
|---|---|---|---|---|
| `CHECK` | Sí (desde 8.0.16) | Sí | Sí | Sí |
| `ADD` / `DROP CONSTRAINT` | Sí | Sí | Sí | No: hay que recrear la tabla |
| Desactivar una restricción | Solo `CHECK` (`NOT ENFORCED`) | No | `DISABLE CONSTRAINT` | No |
| `CHECK` con subconsultas | No | No | No | No |

En SQLite, para cambiar una restricción hay que crear una tabla nueva con la definición correcta, copiar los datos (`INSERT INTO Nueva SELECT * FROM Vieja`), borrar la tabla antigua y renombrar la nueva.

El estándar permite `CHECK` con subconsultas (`CHECK (hobby IN (SELECT hobby FROM Hobbies))`) y aserciones (`CREATE ASSERTION`), restricciones que afectan a varias tablas. Ningún SGBD habitual las implementa. Esas restricciones se programan con disparadores (apartado 8).

## 7. Procedimientos almacenados

### 7.1 Qué son

Un **procedimiento almacenado** es un bloque de código SQL guardado en el SGBD con un nombre, que pueden llamar las aplicaciones, otros procedimientos o los disparadores. Encapsula lógica que se reutiliza, y tiene varias ventajas:

* **Rendimiento:** una sola llamada ejecuta varias sentencias, sin idas y vueltas entre la aplicación y el servidor.
* **Seguridad:** se da a un usuario permiso para ejecutar el procedimiento (`GRANT EXECUTE`), no para modificar directamente las tablas.
* **Reutilización:** varias aplicaciones usan la misma lógica.
* **Mantenimiento:** un cambio de la lógica se hace en un solo sitio.

### 7.2 Sintaxis en MySQL

```sql
DELIMITER //

CREATE PROCEDURE nombre(IN p1 tipo, OUT p2 tipo, INOUT p3 tipo)
BEGIN
  DECLARE v tipo;
  -- sentencias
END //

DELIMITER ;

CALL nombre(valor, @variable, ...);
```

* **Parámetros:** `IN` (de entrada, el valor por defecto), `OUT` (de salida) e `INOUT` (de entrada y salida).
* **`DECLARE`** declara variables locales al principio del bloque.
* **Control de flujo:** `IF … THEN … ELSE … END IF`, `CASE`, `WHILE`, `REPEAT` y `LOOP`.
* **`SELECT … INTO`** guarda el resultado de una consulta en variables. La consulta debe devolver una sola fila.
* **`SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '…'`** lanza un error con un mensaje propio, que cancela la operación.
* **`CALL`** ejecuta el procedimiento; `DROP PROCEDURE` lo elimina.

**¿Para qué sirve `DELIMITER`?** El cuerpo del procedimiento contiene sentencias terminadas en `;`. Si el cliente (la consola de MySQL o Workbench) viera ese `;`, enviaría al servidor la definición cortada. `DELIMITER //` cambia temporalmente el fin de sentencia del cliente, y `DELIMITER ;` lo restaura. No es una sentencia SQL, sino una orden del cliente. En los cuadernos Jupyter con jupysql no hace falta: cada procedimiento va en su propia celda, como en el [Lab 03](../../Labs/Lab03/lab03.md).

### 7.3 Ejemplos

Un procedimiento que devuelve el saldo de una cuenta en un parámetro de salida:

```sql
CREATE PROCEDURE ObtenerSaldo(IN p_numeroCta INT, OUT p_saldo DECIMAL(12,2))
BEGIN
    SELECT saldo INTO p_saldo
    FROM Cuenta
    WHERE numeroCta = p_numeroCta;
END;

CALL ObtenerSaldo(3, @saldo);
SELECT @saldo AS saldo;   -- 30000
```

`@saldo` es una variable de sesión: existe mientras dura la conexión y recoge el valor del parámetro de salida.

Un procedimiento que crea una cuenta comprobando antes que la sucursal existe:

```sql
CREATE PROCEDURE CrearCuenta(IN p_numeroCta INT, IN p_saldo DECIMAL(12,2),
                             IN p_nombreSuc VARCHAR(20))
BEGIN
    DECLARE sucursalExiste INT;
    SELECT COUNT(*) INTO sucursalExiste
    FROM Sucursal WHERE nombreSuc = p_nombreSuc;
    IF sucursalExiste > 0 THEN
        INSERT INTO Cuenta VALUES (p_numeroCta, p_saldo, p_nombreSuc);
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La sucursal especificada no existe';
    END IF;
END;
```

`CALL CrearCuenta(100, 1000, 'Downtown')` crea la cuenta. `CALL CrearCuenta(101, 500, 'Central')` responde con el error `1644: La sucursal especificada no existe`. La clave ajena ya impediría esa inserción, pero el procedimiento da un mensaje comprensible para el usuario.

Un procedimiento también puede devolver directamente el resultado de una consulta. `ResumenSucursal('Perrydge')`, que ejecuta `SELECT COUNT(*), SUM(saldo) FROM Cuenta WHERE nombreSuc = p_nombreSuc`, devuelve 2 cuentas con un saldo total de 70 000.

## 8. Disparadores (triggers)

### 8.1 Bases de datos activas

Una **base de datos activa** reacciona automáticamente a eventos mediante reglas **Evento-Condición-Acción** (ECA):

```{figure} images/reglas-eca.png
:width: 50%
:alt: Evento, condición y acción, encadenados.

Componentes de una regla ECA.
```

Evento
: Lo que activa la regla: una modificación de la base de datos (`INSERT`, `UPDATE`, `DELETE`), un momento determinado, el inicio de una sesión…

Condición
: Decide si se ejecuta la acción. Si no hay condición, la acción se ejecuta siempre que ocurre el evento.

Acción
: Lo que se hace: sentencias SQL, una llamada a un procedimiento…

La mayoría de los SGBD implementan estas reglas como **disparadores** (*triggers*).

### 8.2 Qué es un disparador

Un disparador es código que se ejecuta automáticamente al modificar una tabla. Tiene estas características:

* No recibe parámetros ni se llama con `CALL`: se ejecuta solo.
* Forma parte de la operación que lo disparó. No puede hacer `COMMIT` ni `ROLLBACK`, y si falla, falla también esa operación.
* Se define por su **momento** (`BEFORE` o `AFTER` la modificación; algunos SGBD admiten `INSTEAD OF`), su **evento** (`INSERT`, `UPDATE` o `DELETE`) y su **granularidad**: `FOR EACH ROW` se ejecuta una vez por cada fila afectada y `FOR EACH STATEMENT`, una vez por sentencia.
* Dentro de un disparador por fila, `NEW` es la fila nueva y `OLD`, la anterior. `INSERT` solo tiene `NEW`, `DELETE` solo `OLD` y `UPDATE`, los dos.

```{figure} images/sintaxis-disparadores.png
:width: 100%
:alt: Sintaxis de CREATE TRIGGER en el estándar SQL:1999 y en MySQL.

Sintaxis de los disparadores en el estándar y en MySQL.
```

Los SGBD implementaron disparadores antes de que llegaran al estándar en SQL:1999, y ninguno lo sigue por completo. MySQL no admite `INSTEAD OF`, `UPDATE OF columnas` (reacciona a la modificación de cualquier columna), `FOR EACH STATEMENT` ni la cláusula `WHEN`: la condición se escribe con `IF` dentro del cuerpo.

### 8.3 Ejemplos

**Mantener un atributo calculado.** Cada vez que se registra un movimiento, el saldo de la cuenta se actualiza:

```sql
CREATE TRIGGER ActualizarSaldo
AFTER INSERT ON Movimiento
FOR EACH ROW
BEGIN
    UPDATE Cuenta
    SET saldo = saldo + NEW.importe
    WHERE numeroCta = NEW.numeroCta;
END;

INSERT INTO Movimiento (numeroCta, importe) VALUES (1, 2500), (1, -500);
```

El saldo de la cuenta 1 pasa de 10 000 a 12 000: el disparador se ha ejecutado una vez por cada fila insertada.

**Impedir operaciones no válidas.** Un disparador `BEFORE` comprueba el saldo antes de insertar un movimiento y lanza un error si quedaría negativo:

```sql
CREATE TRIGGER ComprobarSaldo
BEFORE INSERT ON Movimiento
FOR EACH ROW
BEGIN
    DECLARE saldoActual DECIMAL(12,2);
    SELECT saldo INTO saldoActual FROM Cuenta WHERE numeroCta = NEW.numeroCta;
    IF saldoActual + NEW.importe < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Saldo insuficiente';
    END IF;
END;
```

`INSERT INTO Movimiento (numeroCta, importe) VALUES (1, -50000)` responde con `1644: Saldo insuficiente`, y el saldo sigue en 12 000: el error anula el `INSERT` y, con él, el disparador `AFTER`.

**Borrado en cascada.** Antes de borrar una cuenta, se borran sus titulares y sus movimientos:

```sql
CREATE TRIGGER BorrarCuenta
BEFORE DELETE ON Cuenta
FOR EACH ROW
BEGIN
    DELETE FROM CtaCli WHERE numeroCta = OLD.numeroCta;
    DELETE FROM Movimiento WHERE numeroCta = OLD.numeroCta;
END;
```

Ahora `DELETE FROM Cuenta WHERE numeroCta = 1` funciona, y Johnson se queda con las cuentas 2 y 6. Lo mismo se consigue, de forma más sencilla, declarando las claves ajenas con `ON DELETE CASCADE`. Los disparadores son útiles cuando la lógica es más compleja que una propagación directa.

### 8.4 Disparadores en distintos SGBD

| | MySQL | PostgreSQL | Oracle | SQLite |
|---|---|---|---|---|
| `INSTEAD OF` | No | Sobre vistas | Sobre vistas | Sobre vistas |
| `UPDATE OF columnas` | No | Sí | Sí | Sí |
| `FOR EACH STATEMENT` | No | Sí | Sí | No |
| Referencia a la fila | `NEW.col` | `NEW.col` | `:NEW.col` | `NEW.col` |
| Desactivar | No | `ALTER TABLE … DISABLE TRIGGER` | `ALTER TRIGGER … DISABLE` | No |

En Oracle, por ejemplo, el disparador de borrado en cascada se escribiría con `:OLD.numeroCta`, y se puede escribir `AFTER UPDATE OF numeroCta ON Cuenta` para que solo reaccione a cambios de esa columna.

### 8.5 Usos y riesgos

Los disparadores sirven para:

* impedir operaciones no válidas;
* aplicar reglas de negocio: generar un pedido al bajar del stock mínimo, conceder un préstamo ante un descubierto;
* mantener atributos calculados (saldos, totales de facturas) y vistas materializadas;
* registrar cambios para auditoría: quién cambió qué y cuándo;
* comprobar restricciones de integridad que no se pueden declarar, como en el [Lab 03](../../Labs/Lab03/lab03.md).

Pero hay que usarlos con cuidado:

* **Consistencia:** un conjunto de reglas no debe contradecirse.
* **Terminación:** las reglas no deben activarse unas a otras indefinidamente. Si T1, al insertar en A, modifica B, y T2, al modificar B, inserta en A, cada uno activa al otro sin fin. MySQL impide que un disparador modifique la tabla que lo activó, lo que corta muchos de estos ciclos.
* **Visibilidad:** el código de los disparadores no se ve al leer una sentencia `INSERT` o `DELETE`, y su comportamiento puede sorprender. Conviene documentarlos y no abusar de ellos.

## 9. SQL para preparar datos

### 9.1 Preparar los datos antes de analizarlos

Antes de analizar datos o entrenar un modelo hay que prepararlos, y gran parte de ese trabajo se puede hacer con SQL, cerca de donde están los datos:

* **Limpieza:** detectar nulos, errores y duplicados.
* **Valores atípicos** (*outliers*): valores muy alejados del resto que pueden falsear un análisis.
* **Nuevas variables** (ingeniería de características): columnas calculadas a partir de otras, como la antigüedad o una categoría.
* **Datos ausentes:** decidir si se eliminan, se marcan o se sustituyen por un valor.

### 9.2 Limpieza

Empleados sin complemento o con complemento cero, para revisar si el 0 es un dato real o un dato ausente mal registrado:

```sql
SELECT nombreEmp, complemento
FROM Empleado
WHERE complemento IS NULL OR complemento = 0;
```

Devuelve Kortz y Dubitzky (`NULL`) y Henson (0). Para detectar posibles duplicados se agrupa por las columnas que deberían ser únicas y se buscan los grupos con más de una fila. Si se ha registrado dos veces a Hayes, en la misma dirección y con otro DNI:

```sql
SELECT nombreCli, domicilio, COUNT(*) AS veces
FROM Cliente
GROUP BY nombreCli, domicilio
HAVING COUNT(*) > 1;
```

El resultado es Hayes, Gibraltar Español nº 14, 2 veces. La clave primaria no lo impide porque los DNI son distintos.

### 9.3 Valores atípicos y nuevas variables

La **puntuación z** mide cuántas desviaciones típicas se aleja un valor de la media: $z = (x - \mu) / \sigma$. Un criterio habitual considera atípicos los valores con |z| > 2:

```sql
SELECT nombreEmp, sueldo,
       ROUND((sueldo - est.media) / est.desv, 2) AS z
FROM Empleado,
     (SELECT AVG(sueldo) AS media, STDDEV_POP(sueldo) AS desv FROM Empleado) est
ORDER BY z DESC;
```

Smith queda a 1,89 desviaciones de la media, cerca pero por debajo del umbral, y Dubitzky a −1,08. Fíjate en la subconsulta en el `FROM`, que calcula la media y la desviación una sola vez.

`CASE` crea categorías a partir de condiciones:

```sql
SELECT nombreEmp, sueldo,
       CASE WHEN sueldo >= 2500 THEN 'Alto'
            WHEN sueldo >= 2000 THEN 'Medio'
            ELSE 'Bajo' END AS nivel
FROM Empleado;
```

Smith sale como «Alto»; Hansen y Kravitz, «Medio»; Kortz, Dubitzky y Henson, «Bajo». Las condiciones se evalúan en orden y se aplica la primera que se cumple. Otras variables habituales son la antigüedad con `TIMESTAMPDIFF` (apartado 1.10) o el sueldo total con `COALESCE` (apartado 1.8).

### 9.4 Datos ausentes: imputación

Eliminar las filas con datos ausentes pierde información. La alternativa es la **imputación**: sustituir cada `NULL` por un valor razonable, como la media de los valores conocidos. Conviene marcar qué valores son imputados, para no confundirlos después con datos reales:

```sql
SELECT nombreEmp, complemento,
       COALESCE(complemento,
                (SELECT ROUND(AVG(complemento), 2) FROM Empleado)) AS complementoImputado,
       complemento IS NULL AS imputado
FROM Empleado;
```

Kortz y Dubitzky reciben un complemento de 162,5 (la media de los conocidos) con `imputado = 1`. Definir esta consulta como una vista permite trabajar con los datos imputados sin modificar los originales.

## Resumen

* Una consulta SQL combina **`SELECT`** (proyección), **`FROM`** (tablas) y **`WHERE`** (selección). SQL conserva los duplicados salvo con **`DISTINCT`**.
* Las condiciones usan `AND`, `OR`, `NOT`, `IN`, `BETWEEN` y `LIKE`. Los nulos se comprueban con **`IS NULL`** y se sustituyen con **`COALESCE`**. **`ORDER BY`** ordena y **`LIMIT`** limita.
* Las tablas se combinan con **`JOIN … ON`**; las **reuniones externas** (`LEFT`, `RIGHT`) conservan las filas sin pareja. Los **alias** permiten usar una tabla dos veces. `UNION`, `INTERSECT` y `EXCEPT` combinan resultados.
* Las **subconsultas** aparecen en `WHERE`, `FROM` y `SELECT`; las **correlacionadas** usan la consulta externa. `EXISTS`, `ALL` y `ANY` comparan con conjuntos, y la doble negación con `NOT EXISTS` resuelve las consultas con «todos». **`WITH`** escribe consultas por pasos y **`WITH RECURSIVE`** recorre jerarquías.
* Las **funciones de agregación** ignoran los nulos. **`GROUP BY`** forma grupos y **`HAVING`** los filtra después de agrupar, mientras que `WHERE` filtra filas antes.
* Las **vistas** son tablas virtuales para personalizar, proteger y simplificar.
* **`INSERT`**, **`UPDATE`** y **`DELETE`** modifican los datos respetando las restricciones. Sin `WHERE` afectan a todas las filas.
* Las **restricciones con nombre** se añaden, desactivan y eliminan con `ALTER TABLE`.
* Los **procedimientos almacenados** encapsulan lógica en el servidor; los **disparadores** la ejecutan automáticamente ante `INSERT`, `UPDATE` o `DELETE`, con acceso a `NEW` y `OLD`.
* SQL sirve también para **preparar datos**: limpieza, valores atípicos, nuevas variables e imputación.

## Ejercicios de autoevaluación

Usa la base de datos del banco. Todas las soluciones se han comprobado en MySQL 8.4.

**Ejercicio 1.** Nombres de los clientes cuyo domicilio tiene número (contiene «nº»), ordenados alfabéticamente.

:::{dropdown} Solución
```sql
SELECT nombreCli
FROM Cliente
WHERE domicilio LIKE '%nº%'
ORDER BY nombreCli;
```

Resultado: Green, Hayes, Johnson, Lindsay, Smith y Turner. Williams vive en «Diamante S/N», sin número.
:::

**Ejercicio 2.** Saldo total de las cuentas de cada ciudad, de mayor a menor. ¿Por qué no aparecen todas las ciudades?

:::{dropdown} Solución
```sql
SELECT s.ciudadSuc, SUM(k.saldo) AS saldoTotal
FROM Sucursal s JOIN Cuenta k ON s.nombreSuc = k.nombreSuc
GROUP BY s.ciudadSuc
ORDER BY saldoTotal DESC;
```

Resultado: Horseneck 120 000 y Brooklyn 90 000. Solo hay cuentas en sucursales de esas dos ciudades, y el `JOIN` interno descarta las sucursales sin cuentas. Con `LEFT JOIN` aparecerían Palo Alto, Rye y Bennington con `NULL`, que se convertiría en 0 con `COALESCE(SUM(k.saldo), 0)`.
:::

**Ejercicio 3.** Clientes que son titulares de más de una cuenta.

:::{dropdown} Solución
```sql
SELECT c.nombreCli
FROM Cliente c JOIN CtaCli cc ON c.dniCli = cc.dniCli
GROUP BY c.dniCli, c.nombreCli
HAVING COUNT(*) > 1;
```

Resultado: Johnson, titular de las cuentas 1, 2 y 6.
:::

**Ejercicio 4.** La sucursal con el mayor activo. Resuélvelo sin usar `LIMIT`.

:::{dropdown} Solución
```sql
SELECT nombreSuc, activo
FROM Sucursal
WHERE activo = (SELECT MAX(activo) FROM Sucursal);
```

Resultado: Downtown, con 9 000 000. También vale `WHERE activo >= ALL (SELECT activo FROM Sucursal)`. A diferencia de `ORDER BY activo DESC LIMIT 1`, estas soluciones devuelven todas las sucursales si hubiera un empate en el máximo.
:::

**Ejercicio 5.** Clientes que no tienen ninguna cuenta en sucursales de Horseneck.

:::{dropdown} Solución
```sql
SELECT c.nombreCli
FROM Cliente c
WHERE NOT EXISTS (
    SELECT * FROM CtaCli cc
      JOIN Cuenta k ON cc.numeroCta = k.numeroCta
      JOIN Sucursal s ON k.nombreSuc = s.nombreSuc
    WHERE cc.dniCli = c.dniCli AND s.ciudadSuc = 'Horseneck');
```

Resultado: Green y Johnson. Es una subconsulta correlacionada: para cada cliente se buscan sus cuentas en Horseneck, y se queda con los que no tienen ninguna.
:::

**Ejercicio 6.** Empleados que cobran más del 75 % del sueldo de su jefe, con el nombre y el sueldo del jefe.

:::{dropdown} Solución
```sql
SELECT e.nombreEmp, e.sueldo, j.nombreEmp AS jefe, j.sueldo AS sueldoJefe
FROM Empleado e JOIN Empleado j ON e.jefe = j.dniEmp
WHERE e.sueldo > 0.75 * j.sueldo;
```

Resultado: Hansen (2300, jefe Smith con 2800) y Henson (1800, jefe Hansen con 2300). Es una autorreunión: `e` es el empleado y `j` su jefe. Kravitz cobra exactamente el 75 % de Smith (2100), así que no cumple la condición estricta.
:::

**Ejercicio 7.** Escribe un disparador que impida que un empleado cobre más que su jefe al insertarlo.

:::{dropdown} Solución
```sql
CREATE TRIGGER ComprobarSueldoJefe
BEFORE INSERT ON Empleado
FOR EACH ROW
BEGIN
    DECLARE sueldoJefe DECIMAL(8,2);
    IF NEW.jefe IS NOT NULL THEN
        SELECT sueldo INTO sueldoJefe FROM Empleado WHERE dniEmp = NEW.jefe;
        IF NEW.sueldo > sueldoJefe THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Un empleado no puede cobrar más que su jefe';
        END IF;
    END IF;
END;
```

Es `BEFORE` porque hay que comprobarlo antes de insertar. Para que la regla se cumpla siempre, haría falta otro disparador `BEFORE UPDATE`, y pensar qué pasa cuando se baja el sueldo del jefe.
:::

## Bibliografía

* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulos 3, 4 y 5.
* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 6, 7 y 26.
* H. Garcia-Molina, J. D. Ullman, J. Widom. *Database Systems: The Complete Book*, 2.ª ed. Pearson, 2009. Capítulos 6, 7, 8 y 9.
* [Manual de referencia de MySQL 8.4](https://dev.mysql.com/doc/refman/8.4/en/): sentencias `SELECT`, `WITH`, procedimientos almacenados y disparadores.

## Recursos

* [Presentación del tema (PDF)](tema4-presentacion.pdf)
* [Script de la base de datos del banco](data/banco.sql)
* [Tutorial de SQL](sql-tutorial.ipynb): consultas ejecutables con jupysql.
* [Lab 03. SQL](../../Labs/Lab03/lab03.md): consultas, procedimientos y disparadores sobre la base de datos de una biblioteca.
* [Tutorial: Aprendiendo SQL con una base de datos bancaria](https://ualmtorres.github.io/BancoSQL/)
* [Consultas de ejemplo básicas para practicar SQL](https://ualmtorres.github.io/database-queries/)
* [SQL Murder Mystery](https://mystery.knightlab.com/): un juego para practicar SQL resolviendo un crimen.
