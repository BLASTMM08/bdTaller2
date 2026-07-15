-- Taller 2 - Esquema servicios_digitales (Parcial #1)
-- DDL + DML + Vistas

DROP DATABASE IF EXISTS servicios_digitales;
CREATE DATABASE servicios_digitales CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE servicios_digitales;

CREATE TABLE rol (
  id_rol      INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(50)  NOT NULL UNIQUE,
  descripcion VARCHAR(150),
  activo      BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE usuario (
  id_usuario     INT AUTO_INCREMENT PRIMARY KEY,
  nombre         VARCHAR(60)  NOT NULL,
  apellido       VARCHAR(60)  NOT NULL,
  email          VARCHAR(120) NOT NULL UNIQUE,
  telefono       VARCHAR(20),
  id_rol         INT          NOT NULL,
  activo         BOOLEAN      NOT NULL DEFAULT TRUE,
  fecha_registro DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuario_rol FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
);

CREATE TABLE autenticacion (
  id_auth        INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario     INT          NOT NULL,
  username       VARCHAR(60)  NOT NULL UNIQUE,
  password_hash  VARCHAR(255) NOT NULL,
  token          VARCHAR(255) NOT NULL,
  agente_usuario VARCHAR(150) NOT NULL,
  fecha_inicio   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  activa         BOOLEAN      NOT NULL DEFAULT TRUE,
  CONSTRAINT fk_auth_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

CREATE TABLE servicio (
  id_servicio INT AUTO_INCREMENT PRIMARY KEY,
  nombre      VARCHAR(80)   NOT NULL UNIQUE,
  descripcion VARCHAR(200),
  precio      DECIMAL(10,2) NOT NULL CHECK (precio >= 0),
  tipo        ENUM('SUSCRIPCION','UNICO','SOPORTE','CONSULTORIA') NOT NULL,
  activo      BOOLEAN       NOT NULL DEFAULT TRUE
);

CREATE TABLE contratacion (
  id_contratacion INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario      INT      NOT NULL,
  id_servicio     INT      NOT NULL,
  fecha_inicio    DATE     NOT NULL,
  fecha_fin       DATE,
  estado          ENUM('ACTIVA','SUSPENDIDA','CANCELADA','FINALIZADA') NOT NULL DEFAULT 'ACTIVA',
  CONSTRAINT fk_cont_usuario  FOREIGN KEY (id_usuario)  REFERENCES usuario(id_usuario),
  CONSTRAINT fk_cont_servicio FOREIGN KEY (id_servicio) REFERENCES servicio(id_servicio),
  CONSTRAINT uq_usuario_servicio UNIQUE (id_usuario, id_servicio, fecha_inicio)
);

CREATE TABLE pago (
  id_pago         INT AUTO_INCREMENT PRIMARY KEY,
  id_contratacion INT           NOT NULL,
  monto           DECIMAL(10,2) NOT NULL CHECK (monto > 0),
  metodo          ENUM('TARJETA','TRANSFERENCIA','PAYPAL','EFECTIVO') NOT NULL,
  referencia      VARCHAR(40)   NOT NULL UNIQUE,
  fecha_pago      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  confirmado      BOOLEAN       NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_pago_contratacion FOREIGN KEY (id_contratacion) REFERENCES contratacion(id_contratacion)
);

CREATE TABLE auditoria_acceso (
  id_auditoria   INT AUTO_INCREMENT PRIMARY KEY,
  id_usuario     INT          NOT NULL,
  accion         ENUM('LOGIN','LOGOUT','FALLO_LOGIN','CAMBIO_PASSWORD','BLOQUEO') NOT NULL,
  ip             VARCHAR(45)  NOT NULL,
  agente_usuario VARCHAR(150) NOT NULL,
  fecha_evento   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  exitoso        BOOLEAN      NOT NULL DEFAULT TRUE,
  hash_evento    VARCHAR(64)  NOT NULL UNIQUE,
  CONSTRAINT fk_audit_usuario FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
);

-- Datos de prueba
INSERT INTO rol (nombre, descripcion, activo) VALUES
('Cliente','Usuario que contrata servicios',TRUE),
('Administrador','Gestiona la plataforma',TRUE),
('Vendedor','Gestiona ventas y clientes',TRUE),
('Ejecutivo','Atiende cuentas clave',TRUE),
('Otro','Rol genérico',TRUE);

INSERT INTO usuario (nombre, apellido, email, telefono, id_rol, activo) VALUES
('Miguel','Mes','miguel.mes@empresa.com','6000-0001',2,TRUE),
('Ana','Gómez','ana.gomez@empresa.com','6000-0002',1,TRUE),
('Luis','Pérez','luis.perez@empresa.com','6000-0003',1,TRUE),
('Carla','Díaz','carla.diaz@empresa.com','6000-0004',3,TRUE),
('Jorge','Rivera','jorge.rivera@empresa.com','6000-0005',1,TRUE),
('María','López','maria.lopez@empresa.com','6000-0006',4,TRUE),
('Pedro','Sánchez','pedro.sanchez@empresa.com','6000-0007',1,FALSE),
('Lucía','Torres','lucia.torres@empresa.com','6000-0008',1,TRUE),
('Andrés','Castro','andres.castro@empresa.com','6000-0009',3,TRUE),
('Sofía','Ramírez','sofia.ramirez@empresa.com','6000-0010',1,TRUE),
('Diego','Morales','diego.morales@empresa.com','6000-0011',1,TRUE),
('Elena','Vega','elena.vega@empresa.com','6000-0012',4,TRUE),
('Raúl','Núñez','raul.nunez@empresa.com','6000-0013',1,TRUE),
('Paula','Cruz','paula.cruz@empresa.com','6000-0014',1,TRUE),
('Tomás','Flores','tomas.flores@empresa.com','6000-0015',3,FALSE),
('Valeria','Ortega','valeria.ortega@empresa.com','6000-0016',1,TRUE),
('Hugo','Mendoza','hugo.mendoza@empresa.com','6000-0017',1,TRUE),
('Isabel','Guerra','isabel.guerra@empresa.com','6000-0018',5,TRUE),
('Mario','Reyes','mario.reyes@empresa.com','6000-0019',1,TRUE),
('Nadia','Salas','nadia.salas@empresa.com','6000-0020',1,TRUE);

INSERT INTO servicio (nombre, descripcion, precio, tipo, activo) VALUES
('Hosting Web','Alojamiento mensual',25.00,'SUSCRIPCION',TRUE),
('Dominio .com','Registro anual',15.00,'UNICO',TRUE),
('Correo Corporativo','Buzones empresariales',10.00,'SUSCRIPCION',TRUE),
('Soporte Premium','Atención 24/7',50.00,'SOPORTE',TRUE),
('Consultoría Cloud','Asesoría especializada',120.00,'CONSULTORIA',TRUE),
('Certificado SSL','Seguridad HTTPS',30.00,'UNICO',TRUE),
('Backup Diario','Respaldo automático',18.00,'SUSCRIPCION',TRUE),
('CDN Global','Distribución de contenido',40.00,'SUSCRIPCION',TRUE),
('VPN Empresarial','Acceso remoto seguro',22.00,'SUSCRIPCION',TRUE),
('Auditoría Seguridad','Revisión integral',200.00,'CONSULTORIA',TRUE);

INSERT INTO autenticacion (id_usuario, username, password_hash, token, agente_usuario, activa) VALUES
(1,'mmes','$2y$10$abc1','tok-001','Chrome/Windows',TRUE),
(2,'agomez','$2y$10$abc2','tok-002','Safari/iPhone',TRUE),
(3,'lperez','$2y$10$abc3','tok-003','Edge/Windows',TRUE),
(4,'cdiaz','$2y$10$abc4','tok-004','Firefox/Linux',TRUE),
(5,'jrivera','$2y$10$abc5','tok-005','Chrome/Android',TRUE),
(6,'mlopez','$2y$10$abc6','tok-006','Chrome/macOS',TRUE),
(7,'psanchez','$2y$10$abc7','tok-007','Edge/Windows',FALSE),
(8,'ltorres','$2y$10$abc8','tok-008','Safari/iPad',TRUE),
(9,'acastro','$2y$10$abc9','tok-009','Chrome/Windows',TRUE),
(10,'sramirez','$2y$10$ab10','tok-010','Firefox/Windows',TRUE),
(11,'dmorales','$2y$10$ab11','tok-011','Chrome/Android',TRUE),
(12,'evega','$2y$10$ab12','tok-012','Safari/iPhone',TRUE),
(13,'rnunez','$2y$10$ab13','tok-013','Edge/Windows',TRUE),
(14,'pcruz','$2y$10$ab14','tok-014','Chrome/Linux',TRUE),
(15,'tflores','$2y$10$ab15','tok-015','Chrome/Windows',FALSE),
(16,'vortega','$2y$10$ab16','tok-016','Safari/macOS',TRUE),
(17,'hmendoza','$2y$10$ab17','tok-017','Chrome/Android',TRUE),
(18,'iguerra','$2y$10$ab18','tok-018','Edge/Windows',TRUE),
(19,'mreyes','$2y$10$ab19','tok-019','Firefox/Linux',TRUE),
(20,'nsalas','$2y$10$ab20','tok-020','Chrome/Windows',TRUE);

INSERT INTO contratacion (id_usuario, id_servicio, fecha_inicio, fecha_fin, estado) VALUES
(2,1,'2025-01-10',NULL,'ACTIVA'),(2,2,'2025-01-10','2026-01-10','ACTIVA'),
(3,1,'2025-02-01',NULL,'ACTIVA'),(3,4,'2025-02-01',NULL,'ACTIVA'),
(5,3,'2025-02-15',NULL,'ACTIVA'),(8,5,'2025-03-01',NULL,'FINALIZADA'),
(10,6,'2025-03-05','2026-03-05','ACTIVA'),(11,7,'2025-03-10',NULL,'ACTIVA'),
(13,8,'2025-03-12',NULL,'SUSPENDIDA'),(14,9,'2025-03-15',NULL,'ACTIVA'),
(16,10,'2025-03-20',NULL,'ACTIVA'),(17,1,'2025-03-22',NULL,'ACTIVA'),
(19,3,'2025-03-25',NULL,'ACTIVA'),(20,4,'2025-03-25',NULL,'ACTIVA'),
(2,6,'2025-04-01','2026-04-01','ACTIVA'),(3,9,'2025-04-02',NULL,'CANCELADA'),
(5,7,'2025-04-05',NULL,'ACTIVA'),(8,2,'2025-04-08','2026-04-08','ACTIVA'),
(10,3,'2025-04-10',NULL,'ACTIVA'),(11,5,'2025-04-12',NULL,'ACTIVA');

INSERT INTO pago (id_contratacion, monto, metodo, referencia, confirmado) VALUES
(1,25.00,'TARJETA','REF-0001',TRUE),(2,15.00,'PAYPAL','REF-0002',TRUE),
(3,25.00,'TARJETA','REF-0003',TRUE),(4,50.00,'TRANSFERENCIA','REF-0004',TRUE),
(5,10.00,'TARJETA','REF-0005',TRUE),(6,120.00,'TRANSFERENCIA','REF-0006',TRUE),
(7,30.00,'TARJETA','REF-0007',FALSE),(8,18.00,'PAYPAL','REF-0008',TRUE),
(9,40.00,'TARJETA','REF-0009',FALSE),(10,22.00,'EFECTIVO','REF-0010',TRUE),
(11,200.00,'TRANSFERENCIA','REF-0011',TRUE),(12,25.00,'TARJETA','REF-0012',TRUE),
(13,10.00,'PAYPAL','REF-0013',TRUE),(14,50.00,'TARJETA','REF-0014',TRUE),
(15,30.00,'TARJETA','REF-0015',TRUE),(16,22.00,'TRANSFERENCIA','REF-0016',FALSE),
(17,18.00,'TARJETA','REF-0017',TRUE),(18,15.00,'PAYPAL','REF-0018',TRUE),
(19,10.00,'EFECTIVO','REF-0019',TRUE),(20,120.00,'TRANSFERENCIA','REF-0020',TRUE);

INSERT INTO auditoria_acceso (id_usuario, accion, ip, agente_usuario, exitoso, hash_evento) VALUES
(1,'LOGIN','190.140.1.1','Chrome/Windows',TRUE,'h001'),
(2,'LOGIN','190.140.1.2','Safari/iPhone',TRUE,'h002'),
(3,'FALLO_LOGIN','190.140.1.3','Edge/Windows',FALSE,'h003'),
(3,'LOGIN','190.140.1.3','Edge/Windows',TRUE,'h004'),
(4,'LOGIN','190.140.1.4','Firefox/Linux',TRUE,'h005'),
(5,'CAMBIO_PASSWORD','190.140.1.5','Chrome/Android',TRUE,'h006'),
(6,'LOGIN','190.140.1.6','Chrome/macOS',TRUE,'h007'),
(7,'BLOQUEO','190.140.1.7','Edge/Windows',FALSE,'h008'),
(8,'LOGIN','190.140.1.8','Safari/iPad',TRUE,'h009'),
(9,'LOGOUT','190.140.1.9','Chrome/Windows',TRUE,'h010'),
(10,'LOGIN','190.140.1.10','Firefox/Windows',TRUE,'h011'),
(11,'FALLO_LOGIN','190.140.1.11','Chrome/Android',FALSE,'h012'),
(12,'LOGIN','190.140.1.12','Safari/iPhone',TRUE,'h013'),
(13,'LOGIN','190.140.1.13','Edge/Windows',TRUE,'h014'),
(14,'LOGOUT','190.140.1.14','Chrome/Linux',TRUE,'h015'),
(15,'BLOQUEO','190.140.1.15','Chrome/Windows',FALSE,'h016'),
(16,'LOGIN','190.140.1.16','Safari/macOS',TRUE,'h017'),
(17,'LOGIN','190.140.1.17','Chrome/Android',TRUE,'h018'),
(18,'CAMBIO_PASSWORD','190.140.1.18','Edge/Windows',TRUE,'h019'),
(19,'LOGIN','190.140.1.19','Firefox/Linux',TRUE,'h020');

CREATE OR REPLACE VIEW v_negocio_contrataciones AS
SELECT u.id_usuario,
       CONCAT(u.nombre,' ',u.apellido) AS cliente,
       s.nombre        AS servicio,
       s.tipo          AS tipo_servicio,
       c.estado        AS estado_contrato,
       p.monto,
       p.metodo,
       p.confirmado,
       p.fecha_pago
FROM contratacion c
JOIN usuario  u ON u.id_usuario  = c.id_usuario
JOIN servicio s ON s.id_servicio = c.id_servicio
LEFT JOIN pago p ON p.id_contratacion = c.id_contratacion;
