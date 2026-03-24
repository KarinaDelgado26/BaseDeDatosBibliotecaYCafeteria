DROP database biblioteca_escolar;
CREATE DATABASE biblioteca_escolar;
USE biblioteca_escolar;

CREATE TABLE ALUMNO (
  id_alumno INT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  grupo VARCHAR(50) NOT NULL,
  correo VARCHAR(100) NOT NULL
);

CREATE TABLE LIBRO (
  id_libro INT PRIMARY KEY,
  titulo VARCHAR(150) NOT NULL,
  autor VARCHAR(100) NOT NULL,
  disponibilidad VARCHAR(20) NOT NULL
);


CREATE TABLE BIBLIOTECARIO (
  id_bibliotecario INT PRIMARY KEY,
  nombre VARCHAR(100) NOT NULL,
  turno VARCHAR(50) NOT NULL,
  correo VARCHAR(100) NOT NULL
);

CREATE TABLE PRESTAMO (
  id_prestamo INT PRIMARY KEY,
  fecha_prestamo DATE NOT NULL,
  fecha_limite DATE NOT NULL,
  fecha_devolucion DATE,
  estado VARCHAR(30) NOT NULL,
  id_alumno INT NOT NULL,
  id_libro INT NOT NULL,
  id_bibliotecario INT NOT NULL,
  FOREIGN KEY (id_alumno) REFERENCES ALUMNO(id_alumno),
  FOREIGN KEY (id_libro) REFERENCES LIBRO(id_libro),
  FOREIGN KEY (id_bibliotecario) REFERENCES BIBLIOTECARIO(id_bibliotecario)
);
CREATE INDEX idx_disponibilidad ON LIBRO(disponibilidad);
CREATE INDEX idx_prestamo_alumno ON PRESTAMO(id_alumno);

INSERT INTO ALUMNO VALUES (1,'María López','3A','maria@gmail.com');
INSERT INTO ALUMNO VALUES (2,'Carlos Pérez','2B','carlos@gmail.com');
INSERT INTO ALUMNO VALUES (3,'Ana Torres','1C','ana@gmail.com');
INSERT INTO ALUMNO VALUES (4,'Ana Morales','3A','anaM@gmail.com');

INSERT INTO LIBRO VALUES (1,'Cien Años de Soledad','Gabriel García Márquez','Disponible');
INSERT INTO LIBRO VALUES (2,'El Principito','Antoine de Saint-Exupéry','Disponible');
INSERT INTO LIBRO VALUES (3,'Don Quijote de la Mancha','Miguel de Cervantes','Disponible');
INSERT INTO LIBRO VALUES (4,'Boulevard','Flor M.','Disponible');


INSERT INTO BIBLIOTECARIO VALUES (1,'Laura Méndez','Matutino','laura@gmail.com');
INSERT INTO BIBLIOTECARIO VALUES (2,'José Ramírez','Vespertino','jose@gmail.com');

INSERT INTO PRESTAMO VALUES (1,'2026-02-01','2026-02-08',NULL,'Activo',1,1,1);

INSERT INTO PRESTAMO VALUES (2,'2026-02-02','2026-02-09','2026-02-07','Devuelto',2,2,2);

-- ----------------------------------------------------------------------------------------------------------------------------------------
#Creación de usuarios y Roles

-- Crear usuarios
CREATE USER 'admin_biblioteca'@'localhost' IDENTIFIED BY 'admin123';
CREATE USER 'bibliotecario_user'@'localhost' IDENTIFIED BY 'biblio123';
CREATE USER 'alumno_user'@'localhost' IDENTIFIED BY 'alumno123';

-- Crear roles
CREATE ROLE 'rol_admin';
CREATE ROLE 'rol_bibliotecario';
CREATE ROLE 'rol_alumno';

-- Asignar privilegios a los roles
GRANT ALL PRIVILEGES ON biblioteca_escolar.* TO 'rol_admin';

GRANT SELECT, INSERT, UPDATE ON biblioteca_escolar.* TO 'rol_bibliotecario';

GRANT SELECT ON biblioteca_escolar.* TO 'rol_alumno';

-- Asignar roles a los usuarios
GRANT 'rol_admin' TO 'admin_biblioteca'@'localhost';
GRANT 'rol_bibliotecario' TO 'bibliotecario_user'@'localhost';
GRANT 'rol_alumno' TO 'alumno_user'@'localhost';
-- ---------------------------------------------------------------------------------------------------------------------------------------
#Vistass
-- Vista 1
CREATE VIEW vista_libros_disponibles AS SELECT id_libro,
titulo,autor FROM LIBRO WHERE disponibilidad = 'Disponible';

SELECT * FROM vista_libros_disponibles;

-- Vista 2
CREATE VIEW vista_prestamos_alumnos AS SELECT p.id_prestamo,a.nombre AS alumno,
l.titulo AS libro,p.fecha_prestamo,p.fecha_limite,p.estado FROM PRESTAMO p
JOIN ALUMNO a ON p.id_alumno = a.id_alumno JOIN LIBRO l ON p.id_libro = l.id_libro;

SELECT * FROM vista_prestamos_alumnos;
-- Vista 3
CREATE VIEW vista_historial_prestamos AS SELECT a.nombre AS alumno,
l.titulo AS libro,p.fecha_prestamo,p.fecha_devolucion,p.estado
FROM PRESTAMO p JOIN ALUMNO a ON p.id_alumno = a.id_alumno
JOIN LIBRO l ON p.id_libro = l.id_libro;

SELECT * FROM vista_historial_prestamos;
-- ____________________________________________________________________________________________________________________________________
DROP TABLE BITACORA;

CREATE TABLE BITACORA ( id_bitacora INT AUTO_INCREMENT PRIMARY KEY,
 fecha_evento DATETIME NOT NULL, usuario VARCHAR(50), tipo_evento VARCHAR(50),
 descripcion VARCHAR(200));

INSERT INTO BITACORA (fecha_evento, usuario, tipo_evento, descripcion) VALUES
(NOW(), 'bibliotecario', 'Prestamo', 'Se registro un prestamo de libro'),
(NOW(), 'bibliotecario', 'Devolucion', 'Se registro la devolucion de un libro'),
(NOW(), 'admin', 'Alta libro', 'Se agrego un nuevo libro al sistema'),
(NOW(), 'admin', 'Eliminacion', 'Se elimino un registro incorrecto'),
(NOW(), 'bibliotecario', 'Consulta', 'Se consulto el reporte de prestamos');

USE biblioteca_escolar;
SELECT * FROM Bitacora;

START TRANSACTION;

INSERT INTO biblioteca_escolar.PRESTAMO
VALUES (3, '2026-03-10', '2026-03-17', NULL, 'Activo', 1, 1, 1);

UPDATE LIBRO SET disponibilidad = 'Prestado'
WHERE id_libro = 1;

COMMIT;

START TRANSACTION;

INSERT INTO PRESTAMO
VALUES (3, '2026-03-10', '2026-03-17', NULL, 'Activo', 99, 1, 1);

ROLLBACK;


