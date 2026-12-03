# Tema 6. Transacciones y seguridad

Manuel Torres, Manuel Muñoz - Departamento de Informática - Universidad de Almería

Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

---

Una base de datos real la usan muchas personas a la vez: cajeros, aplicaciones web y procesos nocturnos leen y modifican los mismos datos al mismo tiempo. Este tema estudia dos mecanismos imprescindibles para que eso funcione. Las **transacciones** garantizan que las operaciones se ejecuten completas o no se ejecuten, que no se interfieran entre sí y que sus efectos no se pierdan. La **seguridad** controla qué puede ver o modificar cada usuario.

Todos los ejemplos de concurrencia y de permisos se han ejecutado en MySQL 8.4 con varias sesiones abiertas a la vez, y los resultados que se muestran son los que devolvió el servidor. Puedes reproducirlos abriendo dos conexiones al entorno del [Lab 00](../../Labs/Lab00/entorno.ipynb), por ejemplo dos pestañas de MySQL Workbench.

**Objetivos del tema.** Al terminar este tema deberías ser capaz de:

* Explicar qué es una transacción, sus estados y las propiedades ACID.
* Reconocer los problemas del acceso concurrente: actualización perdida, lectura sucia, lectura no repetible y fantasmas.
* Decidir si un plan es serializable con el grafo de precedencia.
* Usar transacciones en MySQL: `START TRANSACTION`, `COMMIT`, `ROLLBACK`, `SAVEPOINT`, niveles de aislamiento y bloqueos.
* Entender los bloqueos y los interbloqueos y cómo los gestiona InnoDB.
* Gestionar usuarios, privilegios y roles con `CREATE USER`, `GRANT` y `REVOKE`.

**Duración estimada:** 6 horas.

**Presentación del tema:** [Tema 6. Transacciones y seguridad (PDF)](tema6-presentacion.pdf)

## 1. Transacciones

### 1.1 Qué es una transacción

Una **transacción** es una secuencia de operaciones que forma una unidad lógica de trabajo: se ejecuta entera o no se ejecuta. El ejemplo clásico es una transferencia de N € de la cuenta X a la cuenta Y:

| Transacción 1 |
|---|
| leer(X) |
| X := X − N |
| escribir(X) |
| leer(Y) |
| Y := Y + N |
| escribir(Y) |

Si el sistema falla justo después de escribir X, el dinero ha salido de una cuenta sin llegar a la otra. El SGBD tiene que poder **deshacer** la escritura de X. Además, muchas transacciones se ejecutan **a la vez** sobre los mismos datos (concurrencia), y el SGBD debe evitar que se interfieran.

### 1.2 Modelo de transacción

Para estudiar las transacciones se usa un modelo sencillo. La base de datos es un conjunto de **elementos** con nombre (X, Y), que pueden ser filas, bloques de disco o tablas, y una transacción hace dos tipos de operaciones sobre ellos:

* **leer(X):** copia el valor de X de la base de datos a una variable del programa.
* **escribir(X):** copia el valor de la variable a la base de datos.

Los cálculos (X := X − N) se hacen en memoria. Lo que importa para la concurrencia y la recuperación son las lecturas y las escrituras. Además, el SGBD distingue estas operaciones de control:

* `BEGIN_TRANSACTION`: comienza la transacción.
* `READ` / `WRITE`: lecturas y escrituras.
* `END_TRANSACTION`: han terminado las operaciones de la transacción.
* `COMMIT`: confirma la transacción; sus cambios son definitivos.
* `ROLLBACK` (o `ABORT`): cancela la transacción; se deshacen todos sus cambios.

### 1.3 Estados de una transacción

```{figure} images/estados.png
:width: 90%
:alt: Diagrama de estados: activa, parcialmente confirmada, confirmada, fallida y terminada, con las transiciones End, Commit, Abort y Rollback.

Estados de una transacción.
```

Una transacción está **activa** mientras lee y escribe. Al terminar sus operaciones pasa a **parcialmente confirmada**. Todavía puede fallar en ese estado: por ejemplo, si el SGBD descubre que viola una restricción o no consigue escribir el registro en disco. Si todo va bien, se **confirma**. Si algo falla en cualquiera de los dos estados, pasa a **fallida** y se deshacen sus cambios. En los dos casos acaba **terminada**.

### 1.4 Registro del sistema (log)

El SGBD anota en el **registro** (*log*) cada operación que modifica la base de datos:

```text
[begin_transaction, T]
[write_item, T, X, valorAntiguo, valorNuevo]
[commit, T]
[rollback, T]
```

El registro se escribe **antes** que los propios datos (*write-ahead log*). Así, tras un fallo, el SGBD puede **deshacer** (con los valores antiguos) las transacciones que no llegaron a confirmarse y **rehacer** (con los valores nuevos) las confirmadas cuyos cambios no habían llegado al disco. También se puede usar para auditoría. En MySQL, InnoDB mantiene un *redo log* y un *undo log*, y el servidor tiene además un *binary log* que se usa para la replicación y la recuperación a un momento concreto.

### 1.5 Propiedades ACID

Las garantías que ofrece un SGBD sobre las transacciones se resumen en cuatro propiedades, que ya presentamos en el Tema 1:

Atomicidad
: La transacción se ejecuta entera o no se ejecuta. La garantiza el subsistema de recuperación, con el registro.

Consistencia
: La transacción lleva la base de datos de un estado válido a otro válido. Es responsabilidad del programador de la transacción y de las restricciones de integridad.

Aislamiento (*Isolation*)
: El efecto de la transacción es el mismo que si se ejecutara sola, aunque haya otras a la vez. Lo garantiza el control de concurrencia.

Durabilidad
: Una vez confirmada, sus cambios no se pierden, aunque el sistema falle justo después. La garantiza también el registro.

## 2. Problemas del acceso concurrente

Ejecutar las transacciones una detrás de otra sería seguro pero muy lento. Los SGBD intercalan sus operaciones, y si lo hacen sin control aparecen problemas. Supongamos dos transacciones: T1 transfiere N € de X a Y, y T2 carga M € en X.

### 2.1 Actualización perdida

```{figure} images/actualizacion-perdida.png
:width: 50%
:alt: T1 y T2 leen X; T1 escribe X; después T2 escribe X a partir del valor que leyó.

Plan con actualización perdida.
```

T1 y T2 leen X antes de que la otra lo escriba. T2 escribe su resultado a partir del valor que leyó, que no incluye la resta de T1, así que **el cargo de T1 se pierde**. Es lo que pasaría si dos cajeros cargaran a la vez en la misma cuenta sin ningún control.

### 2.2 Lectura sucia

```{figure} images/lectura-sucia.png
:width: 50%
:alt: T1 escribe X y, antes de que confirme, T2 lee ese valor.

Plan con lectura sucia.
```

T2 lee el valor de X que ha escrito T1 **antes de que T1 confirme**. Si después T1 falla y se deshace, T2 ha trabajado con un valor que nunca existió. Además, T2 ya no se puede confirmar con seguridad, porque depende de T1.

### 2.3 Otros problemas

Lectura no repetible
: T lee dos veces el mismo elemento y otra transacción lo modifica y confirma entre las dos lecturas. T obtiene dos valores distintos dentro de la misma transacción.

Fantasmas
: Una variante de la anterior: entre dos consultas de T, otra transacción **inserta** filas que cumplen la condición de la consulta. La segunda vez aparecen filas nuevas.

Resumen incorrecto
: T calcula un agregado (por ejemplo, el saldo total del banco) mientras otras transacciones modifican los datos. Suma unos valores antiguos y otros nuevos, y el total no corresponde a ningún momento real.

## 3. Serializabilidad

### 3.1 Planes en serie y serializables

Un **plan** (*schedule*) es el orden en que se ejecutan las operaciones de varias transacciones.

* En un **plan en serie**, las transacciones se ejecutan una detrás de otra, sin intercalarse. Siempre es correcto, pero no aprovecha la concurrencia.
* Un **plan serializable** intercala las operaciones, pero su resultado es equivalente al de algún plan en serie.

El objetivo del control de concurrencia es admitir solo planes serializables, con la mayor concurrencia posible.

### 3.2 Operaciones en conflicto

Dos operaciones están **en conflicto** si pertenecen a transacciones distintas, acceden al mismo elemento y al menos una es una escritura. Por ejemplo, r1(X) y w2(X) están en conflicto; r1(X) y r2(X) no (son dos lecturas), ni r1(X) y w2(Y) (son elementos distintos).

El orden de dos operaciones en conflicto importa: cambiarlo cambia el resultado. Por eso dos planes son **equivalentes** (en conflictos) si ordenan igual todos los pares de operaciones en conflicto, y un plan es serializable si es equivalente a un plan en serie.

### 3.3 Grafo de precedencia

Para comprobarlo se construye el **grafo de precedencia** (o de serialización):

1. Un nodo por cada transacción Ti del plan.
2. Un arco Ti → Tj si una operación de Ti está en conflicto con una operación posterior de Tj, es decir, si Tj lee X después de que Ti lo escriba, escribe X después de que Ti lo lea o escribe X después de que Ti lo escriba.

**El plan es serializable si y solo si el grafo no tiene ciclos.** En ese caso, una ordenación topológica del grafo da el plan en serie equivalente: si T1 → T2 → T3, equivale a ejecutar T1, después T2 y después T3.

```{figure} images/serializacion-1.png
:width: 100%
:alt: Plan de la actualización perdida con su grafo: arcos T1 → T2 y T2 → T1 sobre X.

El plan de la actualización perdida no es serializable.
```

En el plan de la actualización perdida, T1 lee X antes de que T2 lo escriba (arco T1 → T2), y T2 lee X antes de que T1 lo escriba (arco T2 → T1). El grafo tiene un ciclo: el plan no es serializable, y efectivamente su resultado no coincide con ningún orden en serie.

```{figure} images/serializacion-2.png
:width: 100%
:alt: Plan de la lectura sucia con su grafo: solo el arco T1 → T2.

Este plan sí es serializable.
```

En el segundo plan, todas las operaciones de T1 sobre X van antes que las de T2: solo hay arcos T1 → T2. No hay ciclo, así que es serializable y equivale al plan en serie T1, T2. Ojo: que sea serializable no lo libra de la lectura sucia si T1 falla después. Para eso, además, T2 no debería confirmar antes que T1 (planes **recuperables**).

### 3.4 Cómo garantizan los SGBD la serializabilidad

Los SGBD no construyen el grafo de cada plan: usan protocolos que solo producen planes serializables.

Bloqueos
: Antes de leer un elemento, la transacción obtiene un bloqueo compartido; antes de escribirlo, uno exclusivo. Con el **protocolo de bloqueo en dos fases** (2PL), una transacción no adquiere bloqueos nuevos después de liberar alguno, y todos los planes resultantes son serializables. En la práctica, los bloqueos se mantienen hasta el `COMMIT` o el `ROLLBACK`.

Multiversión (MVCC)
: El SGBD guarda versiones anteriores de las filas. Las lecturas ven una **instantánea** (*snapshot*) coherente y no bloquean a las escrituras, ni las escrituras a las lecturas. Es lo que hacen InnoDB, PostgreSQL y Oracle.

MySQL combina las dos técnicas: MVCC para las lecturas normales y bloqueos de fila para las escrituras y las lecturas con `FOR UPDATE`.

## 4. Transacciones en SQL

### 4.1 Transacciones en MySQL

En el estándar SQL no hay una sentencia para comenzar una transacción: empieza sola con la primera sentencia, tras el `COMMIT` o el `ROLLBACK` de la anterior. MySQL, en cambio, trabaja por defecto en modo **autocommit**: cada sentencia es una transacción que se confirma sola. Para agrupar varias sentencias en una transacción se usa `START TRANSACTION` (o `BEGIN`), que la mantiene abierta hasta `COMMIT` o `ROLLBACK`.

```sql
SELECT @@autocommit, @@transaction_isolation;
```

En MySQL 8.4 devuelve `1` y `REPEATABLE-READ`: autocommit activado y el nivel de aislamiento por defecto. Ten en cuenta que las sentencias DDL (`CREATE`, `ALTER`, `DROP`) confirman implícitamente la transacción en curso y no se pueden deshacer.

### 4.2 Confirmar y deshacer

La transferencia de 100 € de la cuenta 1 a la 2, en la sesión A:

```sql
START TRANSACTION;
UPDATE Cuenta SET saldo = saldo - 100 WHERE numeroCta = 1;
UPDATE Cuenta SET saldo = saldo + 100 WHERE numeroCta = 2;
COMMIT;
```

Tras el `COMMIT`, otra sesión B ve los nuevos saldos: 9900 en la cuenta 1 y 20100 en la 2. Antes del `COMMIT` habría visto los antiguos.

Con `ROLLBACK` se deshacen todos los cambios de la transacción:

| Sentencia (sesión A) | Resultado |
|---|---|
| `START TRANSACTION` | |
| `UPDATE Cuenta SET saldo = saldo - 100 WHERE numeroCta = 1` | 1 fila |
| `SELECT numeroCta, saldo FROM Cuenta WHERE numeroCta = 1` | 1, 9900 |
| `ROLLBACK` | |
| `SELECT numeroCta, saldo FROM Cuenta WHERE numeroCta = 1` | 1, 10000 |

Dentro de la transacción, la propia sesión ve sus cambios. Tras el `ROLLBACK`, el saldo vuelve a ser 10 000.

### 4.3 Puntos de salvaguarda

`SAVEPOINT nombre` marca un punto dentro de la transacción, y `ROLLBACK TO SAVEPOINT nombre` deshace solo lo que se hizo después de él. La transacción sigue abierta:

```sql
START TRANSACTION;
UPDATE Cuenta SET saldo = 0 WHERE numeroCta = 1;
SAVEPOINT antes;
UPDATE Cuenta SET saldo = 0 WHERE numeroCta = 2;
ROLLBACK TO SAVEPOINT antes;
COMMIT;
```

La cuenta 1 queda con saldo 0 y la 2 conserva sus 20 000.

### 4.4 Modo de acceso y nivel de aislamiento

```sql
SET TRANSACTION READ ONLY | READ WRITE;
SET TRANSACTION ISOLATION LEVEL
    SERIALIZABLE | REPEATABLE READ | READ COMMITTED | READ UNCOMMITTED;
START TRANSACTION READ ONLY;
```

Sin `SESSION` ni `GLOBAL`, `SET TRANSACTION` afecta solo a la siguiente transacción; `SET SESSION TRANSACTION …` lo cambia para toda la sesión. Por defecto, las transacciones son `READ WRITE` y `REPEATABLE READ`.

### 4.5 Transacciones READ ONLY

Una transacción `READ ONLY` no puede modificar datos: ni `INSERT`, ni `UPDATE`, ni `DELETE`, ni `SELECT … FOR UPDATE`.

```sql
START TRANSACTION READ ONLY;
UPDATE Personas SET profesion = 'Profesor' WHERE dni = '1';
```

```text
1792: Cannot execute statement in a READ ONLY transaction.
```

Además, ve una **instantánea tomada al empezar**: durante toda la transacción no ve los cambios que confirmen otras. Es la **lectura consistente a nivel de transacción**, útil para generar informes sobre tablas que otros están modificando, porque todas las consultas del informe ven los mismos datos.

| Sesión | Sentencia | Resultado |
|---|---|---|
| A | `START TRANSACTION READ ONLY` | |
| A | `SELECT * FROM Personas` | 1, Manolo, NULL; 2, Juan, NULL |
| B | `UPDATE Personas SET profesion = 'Profesor' WHERE dni = '1'` | 1 fila |
| A | `SELECT * FROM Personas` | 1, Manolo, NULL; 2, Juan, NULL |
| A | `COMMIT` | |
| A | `SELECT * FROM Personas` | 1, Manolo, Profesor; 2, Juan, NULL |

Con `READ COMMITTED`, en cambio, la instantánea se toma al comienzo de **cada sentencia**: la segunda consulta de A ya vería «Profesor». Es la **lectura consistente a nivel de sentencia**.

### 4.6 Niveles de aislamiento y anomalías

Con un nivel de aislamiento inferior a `SERIALIZABLE` pueden aparecer anomalías:

| Nivel | Lectura sucia | Lectura no repetible | Fantasmas |
|---|---|---|---|
| `READ UNCOMMITTED` | Posible | Posible | Posible |
| `READ COMMITTED` | No | Posible | Posible |
| `REPEATABLE READ` | No | No | Posible en el estándar; en InnoDB, no en las lecturas |
| `SERIALIZABLE` | No | No | No |

Más aislamiento significa más bloqueos y menos concurrencia. El DBA y los programadores eligen el nivel según lo que pueda tolerar cada proceso: un informe estadístico puede aceptar pequeñas imprecisiones; un proceso de facturación, no.

Veamos cada anomalía en MySQL.

**Lectura sucia.** B resta 100 € de la cuenta 1 sin confirmar, y A la consulta:

| Sesión | Sentencia | Resultado |
|---|---|---|
| B | `START TRANSACTION` | |
| B | `UPDATE Cuenta SET saldo = saldo - 100 WHERE numeroCta = 1` | 1 fila |
| A | `SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED` | |
| A | `START TRANSACTION` | |
| A | `SELECT saldo FROM Cuenta WHERE numeroCta = 1` | 9900 |
| B | `ROLLBACK` | |
| A | `SELECT saldo FROM Cuenta WHERE numeroCta = 1` | 10000 |

Con `READ UNCOMMITTED`, A lee 9900, un saldo que nunca llegó a confirmarse. En la misma situación con `READ COMMITTED`, A lee 10 000, el último valor confirmado.

**Lectura no repetible y fantasmas.** A lee dos veces dentro de la misma transacción mientras B modifica (resta 100 € de la cuenta 1) o inserta (una cuenta nueva en Downtown) y confirma entre las dos lecturas:

| Nivel de A | Saldo de la cuenta 1 (1.ª / 2.ª lectura) | Cuentas de Downtown (1.ª / 2.ª lectura) |
|---|---|---|
| `READ COMMITTED` | 10000 / 9900 | 2 / 3 |
| `REPEATABLE READ` | 10000 / 10000 | 2 / 2 |

En `REPEATABLE READ`, InnoDB lee siempre la instantánea tomada en la primera lectura de la transacción, así que tampoco aparecen fantasmas en los `SELECT` normales. Las escrituras y las lecturas con `FOR UPDATE` sí trabajan con los datos actuales, y para ellas InnoDB usa bloqueos de rango (*next-key locks*) que impiden insertar en el rango leído.

### 4.7 Bloqueos

¿Qué impide la actualización perdida en MySQL? Un `UPDATE` bloquea las filas que modifica hasta el final de la transacción. Si otra transacción intenta modificar la misma fila, **espera**:

```{figure} images/bloqueo.png
:width: 100%
:alt: A modifica la fila 1; B intenta modificarla y espera; cuando A confirma, la modificación de B se completa.

B espera a que A libere el bloqueo.
```

B queda esperando hasta que A confirma y libera el bloqueo; entonces su `UPDATE` se completa. El resultado final contiene los dos cambios: Manuel, Profesor. Si la espera dura más de `innodb_lock_wait_timeout` segundos (50 por defecto), B recibe un error y debe reintentar:

```text
1205: Lock wait timeout exceeded; try restarting transaction
```

Un `SELECT` normal no bloquea: lee la instantánea. Si se va a modificar lo leído, por ejemplo cuando el nuevo saldo se calcula en la aplicación, hay que bloquear las filas al leerlas con `SELECT … FOR UPDATE`:

```sql
START TRANSACTION;
SELECT saldo FROM Cuenta WHERE numeroCta = 1 FOR UPDATE;
-- la aplicación calcula el nuevo saldo
UPDATE Cuenta SET saldo = ... WHERE numeroCta = 1;
COMMIT;
```

Mientras A tiene la fila bloqueada, cualquier otra transacción que intente modificarla espera. `FOR SHARE` pone un bloqueo compartido: otras transacciones pueden leer la fila, pero no modificarla.

### 4.8 Interbloqueos

Un **interbloqueo** (*deadlock*) se produce cuando dos transacciones se esperan mutuamente:

```{figure} images/interbloqueo.png
:width: 100%
:alt: A bloquea la fila 1 y B la fila 2; B espera la fila 1 y A pide la fila 2; A recibe el error 1213 y B continúa.

Interbloqueo entre dos transacciones.
```

A ha bloqueado la fila 1 y B la fila 2. Después B pide la fila 1 (y espera a A) y A pide la fila 2 (y esperaría a B). Ninguna puede seguir. InnoDB detecta el ciclo en el grafo de esperas, elige una **víctima** (aquí A), la deshace entera y devuelve un error:

```text
1213: Deadlock found when trying to get lock; try restarting transaction
```

B continúa y confirma. En el resultado final está el cambio de B en la fila 2 (Juan, Profesor) y el de B en la fila 1 (Manuel), pero no los de A, que se deshicieron. La aplicación debe capturar el error 1213 y **repetir la transacción**. Para reducir los interbloqueos conviene que las transacciones sean cortas y que accedan a las filas siempre en el mismo orden.

## 5. Seguridad

### 5.1 Mecanismos de seguridad

El DBA debe restringir qué partes de la base de datos puede ver o modificar cada usuario (Tema 1). Hay varios tipos de mecanismos:

Discrecional
: El DBA o el propietario de cada objeto concede y retira **privilegios** a los usuarios. Es el que ofrece SQL.

Obligatorio
: Objetos y usuarios tienen **niveles de seguridad** (público, confidencial, secreto…), y un usuario solo accede a objetos de su nivel o inferior. Se usa en entornos militares o gubernamentales.

Basado en roles
: Los privilegios se asignan a **roles**, que representan funciones en la organización (cajero, auditor), y los roles se asignan a los usuarios.

### 5.2 Control de acceso basado en privilegios

Los privilegios permiten hacer operaciones concretas: crear tablas, consultar, insertar, modificar, borrar… sobre objetos de distinta granularidad: toda la base de datos, una tabla o una columna. El conjunto de privilegios se puede ver como una **matriz de usuarios × objetos**:

| | Cuenta | Cliente | Sucursal |
|---|---|---|---|
| dba | Todos | Todos | Todos |
| cajero | SELECT, UPDATE | SELECT | SELECT |
| auditor | SELECT | SELECT | SELECT |
| web | SELECT (saldo) | — | SELECT |

### 5.3 Usuarios en MySQL

En MySQL un usuario es un nombre más el equipo desde el que se conecta: `'ana'@'%'` puede conectarse desde cualquier equipo y `'ana'@'localhost'`, solo desde el propio servidor.

```sql
CREATE USER 'ana'@'%' IDENTIFIED BY 'Secreta1!' PASSWORD EXPIRE;
ALTER USER 'ana'@'%' IDENTIFIED BY 'Nueva2!';   -- cambiar la contraseña
ALTER USER 'ana'@'%' ACCOUNT LOCK;              -- bloquear la cuenta
ALTER USER 'ana'@'%' ACCOUNT UNLOCK;            -- desbloquearla
DROP USER 'ana'@'%';
```

`PASSWORD EXPIRE` obliga al usuario a cambiar la contraseña en su primera conexión. Si la cuenta está bloqueada, al conectarse recibe `3118: Access denied for user 'ana'… Account is locked.` Los usuarios se guardan en la tabla `mysql.user`. En Oracle la sintaxis es parecida (`CREATE USER u IDENTIFIED BY p`) y los usuarios se consultan en la vista `ALL_USERS`.

### 5.4 Privilegios en MySQL

| Nivel | Se escribe | Ejemplos de privilegios |
|---|---|---|
| Global | `ON *.*` | `CREATE USER`, `RELOAD`, `SHUTDOWN` y todos los demás |
| Base de datos | `ON Banco.*` | `CREATE`, `DROP`, `CREATE VIEW`, `CREATE ROUTINE` |
| Tabla o vista | `ON Banco.Cuenta` | `SELECT`, `INSERT`, `UPDATE`, `DELETE`, `REFERENCES`, `INDEX`, `TRIGGER` |
| Columna | `SELECT (saldo) ON …` | `SELECT`, `INSERT`, `UPDATE`, `REFERENCES` |
| Rutina | `ON PROCEDURE Banco.p` | `EXECUTE`, `ALTER ROUTINE` |

`REFERENCES` permite crear claves ajenas que apunten a la tabla. `ALL PRIVILEGES` concede todos los privilegios del nivel. En el estándar y en Oracle, el creador de un objeto tiene todos los privilegios sobre él; en MySQL los privilegios no dependen de quién creó el objeto.

### 5.5 Conceder privilegios: GRANT

```sql
GRANT privilegios ON objeto TO usuarios [WITH GRANT OPTION];

GRANT SELECT ON Transacciones.Cuenta TO 'ana'@'%';
```

`SHOW GRANTS FOR 'ana'@'%'` muestra lo que tiene concedido:

```text
GRANT USAGE ON *.* TO `ana`@`%`
GRANT SELECT ON `Transacciones`.`Cuenta` TO `ana`@`%`
```

`USAGE` significa «ningún privilegio»: es la línea que tiene todo usuario. Con estos permisos, ana puede consultar las cuentas, pero no modificarlas ni consultar otras tablas:

```text
UPDATE Cuenta SET saldo = 0 WHERE numeroCta = 1;
1142: UPDATE command denied to user 'ana'@'…' for table 'Cuenta'

SELECT * FROM Personas;
1142: SELECT command denied to user 'ana'@'…' for table 'Personas'
```

### 5.6 Privilegios de columna y vistas

Los privilegios se pueden conceder solo sobre algunas columnas:

```sql
GRANT SELECT (numeroCta, nombreSuc), UPDATE (nombreSuc)
ON Transacciones.Cuenta TO 'ana'@'%';
```

ana puede consultar el número y la sucursal de las cuentas, pero no el saldo: `SELECT saldo FROM Cuenta` da el error `1143: SELECT command denied to user 'ana'@'…' for column 'saldo' in table 'Cuenta'`.

Para restringir también las **filas** se usan las **vistas**: se da permiso sobre la vista y no sobre la tabla. Es el nivel externo de la arquitectura ANSI/SPARC (Tema 1) usado como mecanismo de seguridad:

```sql
CREATE VIEW CuentasDowntown AS
SELECT numeroCta, saldo FROM Cuenta WHERE nombreSuc = 'Downtown';

GRANT SELECT ON CuentasDowntown TO 'ana'@'%';
```

ana ve las cuentas 1 y 2 a través de la vista, pero no puede consultar la tabla `Cuenta`.

### 5.7 Delegar y retirar privilegios

`WITH GRANT OPTION` permite al usuario conceder ese mismo privilegio a otros. `REVOKE` lo retira:

```sql
REVOKE privilegios ON objeto FROM usuarios;
```

En el estándar, `REVOKE … CASCADE` retira también los privilegios que el usuario concedió a otros a partir del suyo. Para eso el SGBD necesita un **grafo de concesión** que recuerde quién concedió cada privilegio. **MySQL no lo hace**: los privilegios no recuerdan quién los concedió.

| Usuario | Sentencia | Resultado |
|---|---|---|
| root | `GRANT SELECT ON Transacciones.Cuenta TO 'ana'@'%' WITH GRANT OPTION` | |
| ana | `GRANT SELECT ON Transacciones.Cuenta TO 'luis'@'%'` | |
| luis | `SELECT COUNT(*) AS cuentas FROM Transacciones.Cuenta` | 3 |
| root | `REVOKE SELECT ON Transacciones.Cuenta FROM 'ana'@'%'` | |
| luis | `SELECT COUNT(*) AS cuentas FROM Transacciones.Cuenta` | 3 |

Tras retirar el privilegio a ana, luis lo conserva. Hay que retirárselo expresamente. Por eso conviene usar `WITH GRANT OPTION` con prudencia.

### 5.8 Roles

Un **rol** es un grupo de privilegios (y de otros roles) con nombre. Se concede a los usuarios como si fuera un privilegio, y simplifica mucho la gestión: cuando cambian las funciones de un puesto, se cambia el rol y no cada usuario. MySQL admite roles desde la versión 8.0; Oracle trae roles predefinidos como `CONNECT`, `RESOURCE` y `DBA`.

```sql
CREATE ROLE 'consulta', 'gestion';
GRANT SELECT ON Transacciones.* TO 'consulta';
GRANT INSERT, UPDATE, DELETE ON Transacciones.* TO 'gestion';
GRANT 'consulta' TO 'gestion';       -- un rol puede incluir otro

CREATE USER 'ana'@'%' IDENTIFIED BY 'Secreta1!' DEFAULT ROLE 'gestion';
```

ana se conecta con el rol `gestion` activo (`SELECT CURRENT_ROLE()` devuelve `gestion`) y, como incluye `consulta`, puede consultar y modificar. En MySQL, los roles concedidos con `GRANT rol TO usuario` no están activos hasta que el usuario ejecuta `SET ROLE` o se fijan como roles por defecto con `DEFAULT ROLE` o `SET DEFAULT ROLE`.

### 5.9 Consultar usuarios y privilegios

| Qué | MySQL | Oracle |
|---|---|---|
| Privilegios de un usuario | `SHOW GRANTS FOR usuario` | `DBA_SYS_PRIVS`, `USER_SYS_PRIVS` |
| Privilegios propios | `SHOW GRANTS` | `USER_SYS_PRIVS`, `USER_TAB_PRIVS` |
| Usuarios | `mysql.user` | `ALL_USERS`, `DBA_USERS` |
| Roles de un usuario | `mysql.role_edges`, `CURRENT_ROLE()` | `DBA_ROLE_PRIVS`, `USER_ROLE_PRIVS` |
| Privilegios por tabla | `INFORMATION_SCHEMA.TABLE_PRIVILEGES` | `DBA_TAB_PRIVS` |

## Resumen

* Una **transacción** es una unidad lógica de trabajo que pasa por los estados activa, parcialmente confirmada, confirmada o fallida, y terminada. El **registro** permite deshacer y rehacer tras un fallo.
* Las propiedades **ACID** (atomicidad, consistencia, aislamiento y durabilidad) son las garantías del SGBD.
* Intercalar transacciones sin control produce **actualizaciones perdidas**, **lecturas sucias**, **lecturas no repetibles**, **fantasmas** y **resúmenes incorrectos**.
* Un plan es **serializable** si equivale a un plan en serie; lo es si su **grafo de precedencia** no tiene ciclos. Los SGBD lo garantizan con **bloqueos** (2PL) y **multiversión** (MVCC).
* En MySQL: **autocommit** por defecto; `START TRANSACTION`, `COMMIT`, `ROLLBACK` y `SAVEPOINT`; nivel por defecto **`REPEATABLE READ`**; `READ ONLY` da una instantánea de toda la transacción.
* Las escrituras **bloquean** filas; `SELECT … FOR UPDATE` bloquea al leer. InnoDB detecta los **interbloqueos** y deshace una transacción víctima (error 1213).
* La seguridad **discrecional** se basa en **privilegios** que se conceden con `GRANT` y se retiran con `REVOKE`, a nivel global, de base de datos, de tabla o de columna. Las **vistas** restringen filas y los **roles** agrupan privilegios.

## Ejercicios de autoevaluación

**Ejercicio 1.** Dibuja el grafo de precedencia del plan r1(X), r2(Y), w1(Y), w2(X), c1, c2 y di si es serializable.

:::{dropdown} Solución
Conflictos: r1(X) antes de w2(X) da T1 → T2; r2(Y) antes de w1(Y) da T2 → T1. El grafo tiene un ciclo, así que el plan **no es serializable**. Es el mismo patrón que la actualización perdida: cada transacción lee algo que la otra va a escribir.
:::

**Ejercicio 2.** Y del plan r1(X), w1(X), r2(X), r1(Y), w1(Y), w2(X)?

:::{dropdown} Solución
Conflictos sobre X: w1(X) antes de r2(X) y de w2(X), y r1(X) antes de w2(X): todos dan T1 → T2. Sobre Y solo actúa T1. Solo hay arcos T1 → T2, así que es **serializable** y equivale al plan en serie T1, T2.
:::

**Ejercicio 3.** Un proceso calcula el saldo total del banco con `SELECT SUM(saldo) FROM Cuenta` y, en la misma transacción, lista las cuentas con más de 50 000 €. Mientras tanto se hacen transferencias. ¿Qué nivel de aislamiento elegirías en MySQL para que el total y el listado sean coherentes?

:::{dropdown} Solución
Basta con `REPEATABLE READ` (el valor por defecto) o, mejor aún, `START TRANSACTION READ ONLY`: las dos consultas ven la misma instantánea, tomada en la primera lectura, así que el total y el listado corresponden al mismo momento. Con `READ COMMITTED` cada consulta tomaría su propia instantánea y podría haber transferencias confirmadas entre ellas. No hace falta `SERIALIZABLE`, que además bloquearía las filas leídas.
:::

**Ejercicio 4.** Una aplicación de reservas lee las plazas libres de un vuelo, comprueba que queda alguna y, en ese caso, resta una. ¿Qué problema puede aparecer con dos reservas simultáneas y cómo lo evitarías en MySQL?

:::{dropdown} Solución
Una **actualización perdida**: las dos transacciones leen, por ejemplo, 1 plaza libre, las dos comprueban que hay plaza y las dos reservan, así que se vende una plaza de más. Se evita leyendo con bloqueo: `SELECT plazasLibres FROM Vuelo WHERE id = ? FOR UPDATE`. La segunda transacción espera a que la primera confirme y entonces lee 0. Otra opción es hacerlo en una sola sentencia: `UPDATE Vuelo SET plazasLibres = plazasLibres - 1 WHERE id = ? AND plazasLibres > 0` y comprobar el número de filas afectadas.
:::

**Ejercicio 5.** Dos transacciones transfieren dinero: T1 de la cuenta 1 a la 2 y T2 de la cuenta 2 a la 1. Cada una modifica primero la cuenta de origen. ¿Qué puede ocurrir? ¿Cómo se evita?

:::{dropdown} Solución
Un **interbloqueo**: T1 bloquea la cuenta 1 y T2 la 2; después T1 pide la 2 y T2 la 1, y se esperan mutuamente. InnoDB lo detecta y deshace una de las dos con el error 1213; la aplicación debe repetirla. Se evita en gran medida accediendo a las filas siempre en el mismo orden, por ejemplo modificando primero la cuenta de número menor.
:::

**Ejercicio 6.** Escribe las sentencias para que el usuario `auditor` pueda consultar todas las tablas de la base de datos Banco pero no modificarlas, y para que el usuario `web` solo pueda consultar el número y el saldo de las cuentas de la sucursal Downtown.

:::{dropdown} Solución
```sql
CREATE USER 'auditor'@'%' IDENTIFIED BY '...';
GRANT SELECT ON Banco.* TO 'auditor'@'%';

CREATE VIEW Banco.CuentasDowntown AS
SELECT numeroCta, saldo FROM Banco.Cuenta WHERE nombreSuc = 'Downtown';
CREATE USER 'web'@'%' IDENTIFIED BY '...';
GRANT SELECT ON Banco.CuentasDowntown TO 'web'@'%';
```

Para `web` hace falta una vista, porque los privilegios de columna restringen columnas pero no filas.
:::

**Ejercicio 7.** El DBA concede `SELECT` sobre `Cuenta` a ana con `WITH GRANT OPTION`, ana se lo concede a luis y el DBA lo retira a ana. ¿Puede luis seguir consultando? ¿Y en un SGBD que siga el estándar con `REVOKE … CASCADE`?

:::{dropdown} Solución
En MySQL **sí**: los privilegios no recuerdan quién los concedió, así que el de luis no depende del de ana (lo hemos comprobado en el apartado 5.7). Con `REVOKE … CASCADE` del estándar, el SGBD seguiría el grafo de concesión y retiraría también el privilegio de luis, porque solo lo tenía gracias a ana.
:::

## Bibliografía

* R. Elmasri, S. B. Navathe. *Fundamentals of Database Systems*, 7.ª ed. Pearson, 2016. Capítulos 20, 21 y 30.
* A. Silberschatz, H. F. Korth, S. Sudarshan. *Database System Concepts*, 7.ª ed. McGraw-Hill, 2020. Capítulos 17 y 18.
* [Manual de MySQL 8.4: InnoDB Locking and Transaction Model](https://dev.mysql.com/doc/refman/8.4/en/innodb-locking-transaction-model.html).
* [Manual de MySQL 8.4: Access Control and Account Management](https://dev.mysql.com/doc/refman/8.4/en/access-control.html).

## Recursos

* [Presentación del tema (PDF)](tema6-presentacion.pdf)
* [Tema 4. Lenguajes de consulta: SQL](../Tema4/tema4.md): procedimientos almacenados y disparadores, que se ejecutan dentro de las transacciones.
* [Lab 00. Entorno de trabajo](../../Labs/Lab00/entorno.ipynb): MySQL para probar los ejemplos con dos sesiones.
