-- Base de datos bancaria de ejemplo para los temas 3 y 4
-- Bases de datos. Grado en Ingeniería Informática. Universidad de Almería

DROP DATABASE IF EXISTS Banco;
CREATE DATABASE Banco DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE Banco;

CREATE TABLE Sucursal (
  nombreSuc VARCHAR(20) PRIMARY KEY,
  ciudadSuc VARCHAR(30) NOT NULL,
  activo DECIMAL(12,2) NOT NULL
);

CREATE TABLE Empleado (
  dniEmp INT PRIMARY KEY,
  nombreEmp VARCHAR(30) NOT NULL,
  telefono CHAR(6),
  nombreSuc VARCHAR(20) NOT NULL,
  sueldo DECIMAL(8,2) NOT NULL,
  complemento DECIMAL(8,2),
  fechaEntrada DATE NOT NULL,
  jefe INT,
  FOREIGN KEY (nombreSuc) REFERENCES Sucursal (nombreSuc),
  FOREIGN KEY (jefe) REFERENCES Empleado (dniEmp)
);

CREATE TABLE Cuenta (
  numeroCta INT PRIMARY KEY,
  saldo DECIMAL(12,2) NOT NULL,
  nombreSuc VARCHAR(20) NOT NULL,
  FOREIGN KEY (nombreSuc) REFERENCES Sucursal (nombreSuc)
);

CREATE TABLE Cliente (
  dniCli INT PRIMARY KEY,
  nombreCli VARCHAR(30) NOT NULL,
  domicilio VARCHAR(60)
);

CREATE TABLE CtaCli (
  dniCli INT,
  numeroCta INT,
  PRIMARY KEY (dniCli, numeroCta),
  FOREIGN KEY (dniCli) REFERENCES Cliente (dniCli),
  FOREIGN KEY (numeroCta) REFERENCES Cuenta (numeroCta)
);

CREATE TABLE Movimiento (
  idMovimiento INT AUTO_INCREMENT PRIMARY KEY,
  numeroCta INT NOT NULL,
  fecha DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  importe DECIMAL(12,2) NOT NULL,
  FOREIGN KEY (numeroCta) REFERENCES Cuenta (numeroCta)
);

INSERT INTO Sucursal VALUES
  ('Downtown', 'Brooklyn', 9000000), ('Redwood', 'Palo Alto', 2100000), ('Perrydge', 'Horseneck', 1700000),
  ('Mianus', 'Horseneck', 400000), ('Round Hill', 'Horseneck', 8000000), ('Pownal', 'Bennington', 300000),
  ('North Town', 'Rye', 3700000), ('Brighton', 'Brooklyn', 7100000);

INSERT INTO Empleado VALUES
  (10, 'Smith', '101010', 'Downtown', 2800, 300, '2015-03-02', NULL),
  (11, 'Kortz', '111111', 'Downtown', 1900, NULL, '2018-09-17', 10),
  (12, 'Hansen', '121212', 'Perrydge', 2300, 150, '2016-01-11', 10),
  (13, 'Dubitzky', '131313', 'Perrydge', 1700, NULL, '2021-06-01', 12),
  (14, 'Henson', '141414', 'Mianus', 1800, 0, '2019-11-04', 12),
  (15, 'Kravitz', '151515', 'Brighton', 2100, 200, '2020-02-24', 10);

INSERT INTO Cuenta VALUES
  (1, 10000, 'Downtown'), (2, 20000, 'Downtown'), (3, 30000, 'Perrydge'),
  (4, 40000, 'Perrydge'), (5, 50000, 'Mianus'), (6, 60000, 'Brighton');

INSERT INTO Cliente VALUES
  (1, 'Johnson', 'La Reina nº 7'), (2, 'Smith', 'Fragata Azul nº 8'), (3, 'Hayes', 'Gibraltar Español nº 14'),
  (4, 'Turner', 'Gibraltar Español nº 17'), (5, 'Williams', 'Diamante S/N'), (6, 'Lindsay', 'Gato negro nº 13'),
  (7, 'Green', 'Perro nº 1');

INSERT INTO CtaCli VALUES
  (1, 1), (1, 2), (1, 6), (2, 3), (3, 4), (4, 5), (5, 5), (6, 5), (7, 6);
