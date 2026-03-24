DROP DATABASE Cafeteria;
CREATE DATABASE Cafeteria;
USE Cafeteria;

CREATE TABLE Alumno (
  id_alumno INT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  grupo VARCHAR(50) NOT NULL
);

CREATE TABLE Empleado (
  id_empleado INT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL
);

CREATE TABLE Producto (
  id_producto INT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  precio DECIMAL(8,2) NOT NULL CHECK (precio > 0)
);

CREATE TABLE Pedido (
  id_pedido INT PRIMARY KEY,
  fecha DATE NOT NULL,
  total DECIMAL(8,2) NOT NULL CHECK (total >= 0),
  id_alumno INT NOT NULL,
  id_empleado INT NOT NULL,
  FOREIGN KEY (id_alumno) REFERENCES Alumno(id_alumno),
  FOREIGN KEY (id_empleado) REFERENCES Empleado(id_empleado)
);

CREATE TABLE Detalle_Pedido (
  id_pedido INT NOT NULL,
  id_producto INT NOT NULL,
  cantidad INT NOT NULL CHECK (cantidad > 0),
  PRIMARY KEY (id_pedido, id_producto),
  FOREIGN KEY (id_pedido) REFERENCES Pedido(id_pedido),
  FOREIGN KEY (id_producto) REFERENCES Producto(id_producto)
);

CREATE INDEX idx_producto_nombre ON Producto(nombre);
CREATE INDEX idx_pedido_fecha ON Pedido(fecha);

INSERT INTO Alumno VALUES (1, 'Ana López', '3A');
INSERT INTO Alumno VALUES (2, 'Carlos Pérez', '2B');
INSERT INTO Alumno VALUES (3, 'María Gómez', '1C');

INSERT INTO Empleado VALUES (1, 'Luis Martínez');
INSERT INTO Empleado VALUES (2, 'Sofía Hernández');

INSERT INTO Producto VALUES (1, 'Torta', 25.00);
INSERT INTO Producto VALUES (2, 'Refresco', 18.50);
INSERT INTO Producto VALUES (3, 'Sandwich', 30.00);

INSERT INTO Pedido VALUES (1, '2026-02-20', 43.50, 1, 1);
INSERT INTO Pedido VALUES (2, '2026-02-20', 30.00, 2, 2);

INSERT INTO Detalle_Pedido VALUES (1, 1, 1);
INSERT INTO Detalle_Pedido VALUES (1, 2, 1);
INSERT INTO Detalle_Pedido VALUES (2, 3, 1);


-- ----------------------------------------------------------------------------------------------------------------------------------------
#Creación de usuarios y Roles
#Creación de usuarios y Roles

-- Crear usuarios
CREATE USER 'admin_cafeteria'@'localhost' IDENTIFIED BY 'admin123';
CREATE USER 'cajero_cafeteria'@'localhost' IDENTIFIED BY 'cajero123';
CREATE USER 'consulta_cafeteria'@'localhost' IDENTIFIED BY 'consulta123';

-- Crear roles
CREATE ROLE rol_administrador;
CREATE ROLE rol_cajero;
CREATE ROLE rol_consulta;

-- Asignar privilegios a los roles
GRANT ALL PRIVILEGES ON Cafeteria.* TO rol_administrador;
GRANT SELECT ON Cafeteria.Producto TO rol_cajero;
GRANT SELECT, INSERT, UPDATE ON Cafeteria.Pedido TO rol_cajero;
GRANT SELECT, INSERT ON Cafeteria.Detalle_Pedido TO rol_cajero;
GRANT SELECT ON Cafeteria.* TO rol_consulta;

-- Asignar roles a los usuarios
GRANT rol_administrador TO 'admin_cafeteria'@'localhost';
GRANT rol_cajero TO 'cajero_cafeteria'@'localhost';
GRANT rol_consulta TO 'consulta_cafeteria'@'localhost';
-- ---------------------------------------------------------------------------------------------------------------------------------------
#Vistass
-- Vista 1
CREATE VIEW vista_pedidos_alumnos AS
SELECT P.id_pedido, A.nombre AS alumno, P.fecha, P.total
FROM Pedido P JOIN Alumno A ON P.id_alumno = A.id_alumno;

SELECT * FROM vista_pedidos_alumnos;

-- Vista 2
CREATE VIEW vista_detalle_ventas AS SELECT P.id_pedido, PR.nombre AS producto, D.cantidad
FROM Detalle_Pedido D JOIN Pedido P ON D.id_pedido = P.id_pedido
JOIN Producto PR ON D.id_producto = PR.id_producto;

SELECT * FROM vista_detalle_ventas;

-- Vista 3
CREATE VIEW vista_productos AS SELECT nombre, precio
FROM Producto;

SELECT * FROM vista_productos;
-- ___________________________________________________________________________________________________________________________________________
CREATE TABLE Bitacora (id_evento INT AUTO_INCREMENT PRIMARY KEY,fecha DATETIME,
usuario VARCHAR(50),accion VARCHAR(100),descripcion TEXT);
-- Registros de eventos
INSERT INTO Bitacora (fecha, usuario, accion, descripcion)
VALUES (NOW(), 'cajero', 'INSERT', 'Registro de nuevo pedido');

INSERT INTO Bitacora (fecha, usuario, accion, descripcion)
VALUES (NOW(), 'admin', 'UPDATE', 'Actualización de precio de producto');

INSERT INTO Bitacora (fecha, usuario, accion, descripcion)
VALUES (NOW(), 'consulta', 'SELECT', 'Consulta de ventas');

INSERT INTO Bitacora (fecha, usuario, accion, descripcion)
VALUES (NOW(), 'admin', 'DELETE', 'Eliminación de pedido incorrecto');

-- Muestra de la bitácora
SELECT * FROM Bitacora;

START TRANSACTION; INSERT INTO Pedido VALUES (20, '2026-03-20', 30.00, 1, 1);
INSERT INTO Detalle_Pedido VALUES (20, 1, 1); COMMIT;

START TRANSACTION; INSERT INTO Pedido VALUES (21, '2026-03-20', 50.00, 1, 1);
INSERT INTO Detalle_Pedido VALUES (21, 99, 1); 
ROLLBACK;

SELECT * FROM Pedido WHERE id_pedido = 21;

