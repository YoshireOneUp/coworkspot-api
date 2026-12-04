-- =====================================================================
-- CoWorkSpot | UNIDAD I | Oracle Autonomous Database (ATP)
-- Ejecutar conectado como ADMIN, como SCRIPT completo (Alt+Shift+Enter
-- en DataGrip / F5 en SQL Developer). Ejecutar UNA sola vez en BD vacia.
-- =====================================================================

-- ---------------------------------------------------------------------
-- PARTE 1: ESQUEMA
-- ---------------------------------------------------------------------

CREATE TABLE tipos_usuario (
  id_tipo_usuario NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre          VARCHAR2(20) NOT NULL UNIQUE,
  descripcion     VARCHAR2(150)
);

CREATE TABLE direcciones (
  id_direccion     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  tipo_vialidad    VARCHAR2(15) NOT NULL
                   CHECK (tipo_vialidad IN ('CALLE','AVENIDA','BOULEVARD','CALZADA','PRIVADA','CARRETERA')),
  calle            VARCHAR2(100) NOT NULL,
  numero_exterior  VARCHAR2(10)  NOT NULL,
  numero_interior  VARCHAR2(10),
  colonia          VARCHAR2(80)  NOT NULL,
  codigo_postal    CHAR(5)       NOT NULL,
  municipio        VARCHAR2(80)  NOT NULL,
  estado_republica VARCHAR2(50)  NOT NULL,
  pais             VARCHAR2(50)  DEFAULT 'Mexico' NOT NULL,
  referencias      VARCHAR2(150)
);

CREATE TABLE sedes (
  id_sede      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_direccion NUMBER NOT NULL,
  nombre       VARCHAR2(60) NOT NULL UNIQUE,
  telefono     VARCHAR2(20),
  estado       VARCHAR2(10) DEFAULT 'ACTIVA' NOT NULL
               CHECK (estado IN ('ACTIVA','INACTIVA')),
  CONSTRAINT fk_sede_direccion FOREIGN KEY (id_direccion) REFERENCES direcciones(id_direccion)
);

CREATE TABLE usuarios (
  id_usuario         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_tipo_usuario    NUMBER NOT NULL,
  nombre             VARCHAR2(60)  NOT NULL,
  apellido_paterno   VARCHAR2(60)  NOT NULL,
  apellido_materno   VARCHAR2(60),
  correo             VARCHAR2(100) NOT NULL UNIQUE,
  telefono           VARCHAR2(20),
  estado             VARCHAR2(10) DEFAULT 'ACTIVO' NOT NULL
                     CHECK (estado IN ('ACTIVO','INACTIVO')),
  fecha_registro     DATE,   -- solo MIEMBRO
  id_sede            NUMBER, -- solo RECEPCIONISTA
  fecha_contratacion DATE,   -- solo RECEPCIONISTA / ADMINISTRADOR
  CONSTRAINT fk_usuario_tipo FOREIGN KEY (id_tipo_usuario) REFERENCES tipos_usuario(id_tipo_usuario),
  CONSTRAINT fk_usuario_sede FOREIGN KEY (id_sede) REFERENCES sedes(id_sede),
  CONSTRAINT ck_usuario_campos_por_tipo CHECK (
       (id_tipo_usuario = 1 AND fecha_registro IS NOT NULL AND id_sede IS NULL
                            AND fecha_contratacion IS NULL)
    OR (id_tipo_usuario = 2 AND fecha_contratacion IS NOT NULL AND id_sede IS NOT NULL
                            AND fecha_registro IS NULL)
    OR (id_tipo_usuario = 3 AND fecha_contratacion IS NOT NULL AND id_sede IS NULL
                            AND fecha_registro IS NULL)
  )
);

CREATE TABLE tipos_espacio (
  id_tipo_espacio NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre          VARCHAR2(50) NOT NULL UNIQUE,
  descripcion     VARCHAR2(200),
  capacidad       NUMBER(4) NOT NULL CHECK (capacidad > 0)
);

CREATE TABLE espacios (
  id_espacio      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_sede         NUMBER NOT NULL,
  id_tipo_espacio NUMBER NOT NULL,
  nombre          VARCHAR2(60) NOT NULL,
  ubicacion       VARCHAR2(100),
  estado          VARCHAR2(15) DEFAULT 'DISPONIBLE' NOT NULL
                  CHECK (estado IN ('DISPONIBLE','MANTENIMIENTO','INACTIVO')),
  CONSTRAINT fk_espacio_sede FOREIGN KEY (id_sede) REFERENCES sedes(id_sede),
  CONSTRAINT fk_espacio_tipo FOREIGN KEY (id_tipo_espacio) REFERENCES tipos_espacio(id_tipo_espacio),
  CONSTRAINT uq_espacio_sede UNIQUE (id_sede, nombre)
);

CREATE TABLE tarifas (
  id_tarifa    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_espacio   NUMBER NOT NULL,
  precio_hora  NUMBER(10,2) NOT NULL CHECK (precio_hora >= 0),
  precio_dia   NUMBER(10,2) NOT NULL CHECK (precio_dia >= 0),
  fecha_inicio DATE NOT NULL,
  fecha_fin    DATE,
  CONSTRAINT fk_tarifa_espacio FOREIGN KEY (id_espacio) REFERENCES espacios(id_espacio),
  CONSTRAINT ck_tarifa_fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio)
);

CREATE TABLE membresias (
  id_membresia  NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre        VARCHAR2(50) NOT NULL UNIQUE,
  descripcion   VARCHAR2(200),
  costo         NUMBER(10,2) NOT NULL CHECK (costo >= 0),
  duracion_dias NUMBER(4)    NOT NULL CHECK (duracion_dias > 0),
  estado        VARCHAR2(10) DEFAULT 'ACTIVA' NOT NULL
                CHECK (estado IN ('ACTIVA','INACTIVA'))
);

CREATE TABLE beneficios (
  id_beneficio NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre       VARCHAR2(60) NOT NULL UNIQUE,
  descripcion  VARCHAR2(200),
  estado       VARCHAR2(10) DEFAULT 'ACTIVO' NOT NULL
               CHECK (estado IN ('ACTIVO','INACTIVO'))
);

CREATE TABLE membresia_beneficio (
  id_membresia NUMBER NOT NULL,
  id_beneficio NUMBER NOT NULL,
  CONSTRAINT pk_membresia_beneficio PRIMARY KEY (id_membresia, id_beneficio),
  CONSTRAINT fk_mb_membresia FOREIGN KEY (id_membresia) REFERENCES membresias(id_membresia),
  CONSTRAINT fk_mb_beneficio FOREIGN KEY (id_beneficio) REFERENCES beneficios(id_beneficio)
);

CREATE TABLE suscripciones (
  id_suscripcion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_usuario     NUMBER NOT NULL,
  id_membresia   NUMBER NOT NULL,
  fecha_inicio   DATE NOT NULL,
  fecha_fin      DATE NOT NULL,
  CONSTRAINT fk_susc_usuario   FOREIGN KEY (id_usuario)   REFERENCES usuarios(id_usuario),
  CONSTRAINT fk_susc_membresia FOREIGN KEY (id_membresia) REFERENCES membresias(id_membresia),
  CONSTRAINT ck_susc_fechas CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE estados_reservacion (
  id_estado_reservacion NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  nombre                VARCHAR2(15) NOT NULL UNIQUE,
  descripcion           VARCHAR2(150),
  orden                 NUMBER(2) NOT NULL UNIQUE
);

CREATE TABLE reservaciones (
  id_reservacion        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_usuario            NUMBER NOT NULL,
  id_espacio            NUMBER NOT NULL,
  id_estado_reservacion NUMBER NOT NULL,
  fecha_hora_inicio     TIMESTAMP NOT NULL,
  duracion_horas        NUMBER(4,1) NOT NULL CHECK (duracion_horas > 0),
  fecha_solicitud       DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT fk_res_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
  CONSTRAINT fk_res_espacio FOREIGN KEY (id_espacio) REFERENCES espacios(id_espacio),
  CONSTRAINT fk_res_estado  FOREIGN KEY (id_estado_reservacion)
                            REFERENCES estados_reservacion(id_estado_reservacion),
  CONSTRAINT uq_res_espacio_hora UNIQUE (id_espacio, fecha_hora_inicio)
);

CREATE TABLE accesos (
  id_acceso      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_reservacion NUMBER NOT NULL,
  id_usuario     NUMBER NOT NULL,  -- recepcionista que registra la llegada
  fecha_checkin  TIMESTAMP NOT NULL,
  fecha_checkout TIMESTAMP,
  CONSTRAINT fk_acc_reservacion FOREIGN KEY (id_reservacion) REFERENCES reservaciones(id_reservacion),
  CONSTRAINT fk_acc_usuario     FOREIGN KEY (id_usuario)     REFERENCES usuarios(id_usuario),
  CONSTRAINT uq_acc_reservacion UNIQUE (id_reservacion),
  CONSTRAINT ck_acc_checkout CHECK (fecha_checkout IS NULL OR fecha_checkout >= fecha_checkin)
);

CREATE TABLE datos_fiscales (
  id_dato_fiscal NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_usuario     NUMBER NOT NULL,
  id_direccion   NUMBER NOT NULL,
  rfc            VARCHAR2(13)  NOT NULL,
  razon_social   VARCHAR2(150) NOT NULL,
  regimen_fiscal VARCHAR2(80)  NOT NULL,
  estado         VARCHAR2(10) DEFAULT 'ACTIVO' NOT NULL
                 CHECK (estado IN ('ACTIVO','INACTIVO')),
  CONSTRAINT fk_df_usuario   FOREIGN KEY (id_usuario)   REFERENCES usuarios(id_usuario),
  CONSTRAINT fk_df_direccion FOREIGN KEY (id_direccion) REFERENCES direcciones(id_direccion),
  CONSTRAINT uq_df_usuario_rfc UNIQUE (id_usuario, rfc)
);

CREATE TABLE facturas (
  id_factura     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_dato_fiscal NUMBER NOT NULL,
  folio          VARCHAR2(20) NOT NULL UNIQUE,
  fecha_emision  DATE DEFAULT SYSDATE NOT NULL,
  metodo_pago    VARCHAR2(20) NOT NULL
                 CHECK (metodo_pago IN ('EFECTIVO','TARJETA','TRANSFERENCIA')),
  subtotal       NUMBER(12,2) NOT NULL CHECK (subtotal >= 0),
  iva            NUMBER(12,2) NOT NULL CHECK (iva >= 0),
  total          NUMBER(12,2) NOT NULL CHECK (total >= 0),
  estado         VARCHAR2(10) DEFAULT 'EMITIDA' NOT NULL
                 CHECK (estado IN ('EMITIDA','PAGADA','CANCELADA')),
  CONSTRAINT fk_fac_dato_fiscal FOREIGN KEY (id_dato_fiscal) REFERENCES datos_fiscales(id_dato_fiscal)
);

CREATE TABLE detalle_factura (
  id_detalle      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_factura      NUMBER NOT NULL,
  id_reservacion  NUMBER UNIQUE,
  id_suscripcion  NUMBER UNIQUE,
  descripcion     VARCHAR2(150) NOT NULL,
  cantidad        NUMBER(6,2)   NOT NULL CHECK (cantidad > 0),
  precio_unitario NUMBER(10,2)  NOT NULL CHECK (precio_unitario >= 0),
  CONSTRAINT fk_det_factura     FOREIGN KEY (id_factura)     REFERENCES facturas(id_factura),
  CONSTRAINT fk_det_reservacion FOREIGN KEY (id_reservacion) REFERENCES reservaciones(id_reservacion),
  CONSTRAINT fk_det_suscripcion FOREIGN KEY (id_suscripcion) REFERENCES suscripciones(id_suscripcion),
  CONSTRAINT ck_det_un_concepto CHECK (
       (id_reservacion IS NOT NULL AND id_suscripcion IS NULL)
    OR (id_reservacion IS NULL AND id_suscripcion IS NOT NULL))
);

-- ---------------------------------------------------------------------
-- PARTE 2: DATOS
-- (el orden importa: los IDs identity deben quedar iguales a los del reporte)
-- ---------------------------------------------------------------------

-- Catalogos
INSERT INTO tipos_usuario (nombre, descripcion) VALUES ('MIEMBRO', 'Persona que reserva espacios y tiene membresia');
INSERT INTO tipos_usuario (nombre, descripcion) VALUES ('RECEPCIONISTA', 'Registra llegadas y gestiona las reservaciones del dia');
INSERT INTO tipos_usuario (nombre, descripcion) VALUES ('ADMINISTRADOR', 'Gestiona sedes, espacios, membresias y tarifas');

INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('SOLICITADA', 'El miembro solicito el espacio', 1);
INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('CONFIRMADA', 'Se verifico disponibilidad y se confirmo', 2);
INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('CHECKIN', 'El miembro llego y esta usando el espacio', 3);
INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('CHECKOUT', 'El miembro salio y se libero el espacio', 4);
INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('CERRADA', 'Uso registrado para facturacion y ocupacion', 5);
INSERT INTO estados_reservacion (nombre, descripcion, orden) VALUES ('CANCELADA', 'La reservacion fue cancelada', 6);

INSERT INTO tipos_espacio (nombre, descripcion, capacidad) VALUES ('Escritorio flexible', 'Escritorio compartido sin lugar fijo', 1);
INSERT INTO tipos_espacio (nombre, descripcion, capacidad) VALUES ('Oficina privada', 'Oficina cerrada para equipos pequenos', 4);
INSERT INTO tipos_espacio (nombre, descripcion, capacidad) VALUES ('Sala de juntas', 'Sala equipada con pantalla y pizarron', 10);
INSERT INTO tipos_espacio (nombre, descripcion, capacidad) VALUES ('Sala de eventos', 'Salon para talleres y conferencias', 50);

INSERT INTO membresias (nombre, descripcion, costo, duracion_dias) VALUES ('Basica', 'Acceso a escritorios flexibles', 800, 30);
INSERT INTO membresias (nombre, descripcion, costo, duracion_dias) VALUES ('Profesional', 'Escritorio y horas de sala de juntas', 1800, 30);
INSERT INTO membresias (nombre, descripcion, costo, duracion_dias) VALUES ('Empresarial', 'Todos los beneficios y prioridad', 3500, 30);

INSERT INTO beneficios (nombre, descripcion) VALUES ('Internet de alta velocidad', 'Fibra optica en todas las sedes');
INSERT INTO beneficios (nombre, descripcion) VALUES ('Cafe y snacks', 'Cafeteria de cortesia');
INSERT INTO beneficios (nombre, descripcion) VALUES ('Horas de sala de juntas', '10 horas mensuales incluidas');
INSERT INTO beneficios (nombre, descripcion) VALUES ('Estacionamiento', 'Cajon asignado');

INSERT INTO membresia_beneficio VALUES (1, 1);
INSERT INTO membresia_beneficio VALUES (1, 2);
INSERT INTO membresia_beneficio VALUES (2, 1);
INSERT INTO membresia_beneficio VALUES (2, 2);
INSERT INTO membresia_beneficio VALUES (2, 3);
INSERT INTO membresia_beneficio VALUES (3, 1);
INSERT INTO membresia_beneficio VALUES (3, 2);
INSERT INTO membresia_beneficio VALUES (3, 3);
INSERT INTO membresia_beneficio VALUES (3, 4);

-- Direcciones: 1-3 sedes, 4-6 domicilios fiscales
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('AVENIDA', 'Corregidora', '100', NULL, 'Centro', '76000', 'Queretaro', 'Queretaro');
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('BOULEVARD', 'Juriquilla', '250', NULL, 'Juriquilla', '76230', 'Queretaro', 'Queretaro');
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('CALLE', 'Durango', '45', '3', 'Roma Norte', '06700', 'Cuauhtemoc', 'Ciudad de Mexico');
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('CALLE', 'Hidalgo', '12', NULL, 'Centro', '76000', 'Queretaro', 'Queretaro');
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('AVENIDA', 'Universidad', '300', '5', 'Cerrito Colorado', '76116', 'Queretaro', 'Queretaro');
INSERT INTO direcciones (tipo_vialidad, calle, numero_exterior, numero_interior, colonia, codigo_postal, municipio, estado_republica)
VALUES ('PRIVADA', 'Los Olivos', '8', NULL, 'El Pueblito', '76900', 'Corregidora', 'Queretaro');

INSERT INTO sedes (id_direccion, nombre, telefono) VALUES (1, 'CoWork Centro', '4422000001');
INSERT INTO sedes (id_direccion, nombre, telefono) VALUES (2, 'CoWork Juriquilla', '4422000002');
INSERT INTO sedes (id_direccion, nombre, telefono) VALUES (3, 'CoWork Roma', '5522000003');

-- Usuarios: 1-6 miembros, 7-8 recepcionistas, 9 administradora
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Ana', 'Lopez', 'Garcia', 'ana.lopez@mail.com', '4421000001', DATE '2026-08-10');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Carlos', 'Ruiz', 'Mendez', 'carlos.ruiz@mail.com', '4421000002', DATE '2026-08-20');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Maria', 'Fernandez', 'Soto', 'maria.fernandez@mail.com', '4421000003', DATE '2026-09-01');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Luis', 'Ortega', 'Rivas', 'luis.ortega@mail.com', '4421000004', DATE '2026-09-25');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Sofia', 'Herrera', 'Diaz', 'sofia.herrera@mail.com', '4421000005', DATE '2026-10-01');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, telefono, fecha_registro)
VALUES (1, 'Diego', 'Castillo', 'Nava', 'diego.castillo@mail.com', '4421000006', DATE '2026-10-05');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, id_sede, fecha_contratacion)
VALUES (2, 'Laura', 'Mendoza', 'Pineda', 'laura.mendoza@coworkspot.com', 1, DATE '2026-03-01');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, id_sede, fecha_contratacion)
VALUES (2, 'Jorge', 'Salinas', 'Torres', 'jorge.salinas@coworkspot.com', 2, DATE '2026-04-15');
INSERT INTO usuarios (id_tipo_usuario, nombre, apellido_paterno, apellido_materno, correo, fecha_contratacion)
VALUES (3, 'Patricia', 'Vega', 'Luna', 'patricia.vega@coworkspot.com', DATE '2026-01-10');

-- Espacios (9). El espacio 9 queda sin reservaciones a proposito
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (1, 1, 'Escritorio A1', 'Piso 1');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (1, 1, 'Escritorio A2', 'Piso 1');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (1, 2, 'Oficina 101', 'Piso 1');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (1, 3, 'Sala Aurora', 'Piso 2');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (2, 1, 'Escritorio B1', 'Planta baja');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (2, 3, 'Sala Cantera', 'Piso 1');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (2, 4, 'Salon Eventos Norte', 'Planta baja');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (3, 2, 'Oficina 201', 'Piso 2');
INSERT INTO espacios (id_sede, id_tipo_espacio, nombre, ubicacion) VALUES (3, 1, 'Escritorio C1', 'Piso 1');

-- Tarifas: una vigente por espacio y una historica (Sala Aurora subio de precio)
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio, fecha_fin) VALUES (4, 220, 1300, DATE '2026-01-01', DATE '2026-06-30');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (1, 50, 300, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (2, 50, 300, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (3, 120, 800, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (4, 250, 1500, DATE '2026-07-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (5, 50, 300, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (6, 250, 1500, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (7, 600, 4000, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (8, 120, 800, DATE '2026-01-01');
INSERT INTO tarifas (id_espacio, precio_hora, precio_dia, fecha_inicio) VALUES (9, 50, 300, DATE '2026-01-01');

-- Suscripciones (la 7 es el periodo anterior de Carlos: historial)
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (1, 2, DATE '2026-09-15', DATE '2026-10-15');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (2, 1, DATE '2026-09-20', DATE '2026-10-20');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (3, 3, DATE '2026-09-01', DATE '2026-10-31');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (4, 1, DATE '2026-09-25', DATE '2026-10-25');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (5, 2, DATE '2026-10-01', DATE '2026-10-31');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (6, 1, DATE '2026-10-05', DATE '2026-11-04');
INSERT INTO suscripciones (id_usuario, id_membresia, fecha_inicio, fecha_fin) VALUES (2, 1, DATE '2026-08-20', DATE '2026-09-19');

-- Reservaciones (12). Estados: 1 SOLICITADA, 2 CONFIRMADA, 3 CHECKIN, 4 CHECKOUT, 5 CERRADA, 6 CANCELADA
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (1, 1, 5, TIMESTAMP '2026-10-01 09:00:00', 4);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (1, 4, 5, TIMESTAMP '2026-10-02 10:00:00', 2);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (2, 2, 5, TIMESTAMP '2026-10-02 08:00:00', 6);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (3, 3, 5, TIMESTAMP '2026-10-03 09:00:00', 6);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (3, 6, 5, TIMESTAMP '2026-10-05 15:00:00', 3);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (4, 5, 4, TIMESTAMP '2026-10-05 09:00:00', 5);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (5, 4, 3, TIMESTAMP '2026-10-06 11:00:00', 2);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (2, 1, 2, TIMESTAMP '2026-10-08 09:00:00', 4);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (3, 7, 2, TIMESTAMP '2026-10-12 18:00:00', 4);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (5, 3, 1, TIMESTAMP '2026-10-09 10:00:00', 3);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (1, 2, 6, TIMESTAMP '2026-10-10 09:00:00', 2);
INSERT INTO reservaciones (id_usuario, id_espacio, id_estado_reservacion, fecha_hora_inicio, duracion_horas) VALUES (4, 8, 1, TIMESTAMP '2026-10-14 09:00:00', 4);

-- Accesos (reservaciones 1 a 7), registrados por 7 u 8
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (1, 7, TIMESTAMP '2026-10-01 08:55:00', TIMESTAMP '2026-10-01 13:00:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (2, 7, TIMESTAMP '2026-10-02 09:58:00', TIMESTAMP '2026-10-02 12:05:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (3, 7, TIMESTAMP '2026-10-02 08:02:00', TIMESTAMP '2026-10-02 14:00:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (4, 7, TIMESTAMP '2026-10-03 09:05:00', TIMESTAMP '2026-10-03 15:00:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (5, 8, TIMESTAMP '2026-10-05 14:57:00', TIMESTAMP '2026-10-05 18:00:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (6, 8, TIMESTAMP '2026-10-05 09:00:00', TIMESTAMP '2026-10-05 14:00:00');
INSERT INTO accesos (id_reservacion, id_usuario, fecha_checkin, fecha_checkout) VALUES (7, 7, TIMESTAMP '2026-10-06 11:03:00', NULL);

-- Facturacion: datos fiscales de Ana (1), Maria (3) y Sofia (5)
INSERT INTO datos_fiscales (id_usuario, id_direccion, rfc, razon_social, regimen_fiscal)
VALUES (1, 4, 'LOGA900315K12', 'Ana Lopez Garcia', '612 - Actividad empresarial y profesional');
INSERT INTO datos_fiscales (id_usuario, id_direccion, rfc, razon_social, regimen_fiscal)
VALUES (3, 5, 'FSA150620AB3', 'Fernandez Soto Asesores SA de CV', '601 - General de Ley Personas Morales');
INSERT INTO datos_fiscales (id_usuario, id_direccion, rfc, razon_social, regimen_fiscal)
VALUES (5, 6, 'HEDS950822MN8', 'Sofia Herrera Diaz', '626 - Regimen Simplificado de Confianza');

INSERT INTO facturas (id_dato_fiscal, folio, fecha_emision, metodo_pago, subtotal, iva, total, estado)
VALUES (1, 'CWS-2026-0001', DATE '2026-10-03', 'TARJETA', 2500.00, 400.00, 2900.00, 'PAGADA');
INSERT INTO facturas (id_dato_fiscal, folio, fecha_emision, metodo_pago, subtotal, iva, total, estado)
VALUES (2, 'CWS-2026-0002', DATE '2026-10-06', 'TRANSFERENCIA', 4970.00, 795.20, 5765.20, 'PAGADA');
INSERT INTO facturas (id_dato_fiscal, folio, fecha_emision, metodo_pago, subtotal, iva, total, estado)
VALUES (3, 'CWS-2026-0003', DATE '2026-10-06', 'TARJETA', 1800.00, 288.00, 2088.00, 'EMITIDA');

INSERT INTO detalle_factura (id_factura, id_reservacion, descripcion, cantidad, precio_unitario) VALUES (1, 1, 'Reservacion Escritorio A1 (horas)', 4, 50);
INSERT INTO detalle_factura (id_factura, id_reservacion, descripcion, cantidad, precio_unitario) VALUES (1, 2, 'Reservacion Sala Aurora (horas)', 2, 250);
INSERT INTO detalle_factura (id_factura, id_suscripcion, descripcion, cantidad, precio_unitario) VALUES (1, 1, 'Membresia Profesional', 1, 1800);
INSERT INTO detalle_factura (id_factura, id_reservacion, descripcion, cantidad, precio_unitario) VALUES (2, 4, 'Reservacion Oficina 101 (horas)', 6, 120);
INSERT INTO detalle_factura (id_factura, id_reservacion, descripcion, cantidad, precio_unitario) VALUES (2, 5, 'Reservacion Sala Cantera (horas)', 3, 250);
INSERT INTO detalle_factura (id_factura, id_suscripcion, descripcion, cantidad, precio_unitario) VALUES (2, 3, 'Membresia Empresarial', 1, 3500);
INSERT INTO detalle_factura (id_factura, id_suscripcion, descripcion, cantidad, precio_unitario) VALUES (3, 5, 'Membresia Profesional', 1, 1800);

COMMIT;

-- ---------------------------------------------------------------------
-- CONSULTAS (ejecutar una por una para capturar cada resultado)
-- ---------------------------------------------------------------------

-- Consulta 1 | Subconsulta en WHERE: facturas cuyo total supera el promedio
select f.folio, f.total
from   facturas f
where  f.total > (select avg(total) from facturas)
order  by f.total desc;

-- Consulta 2 | Subconsulta en WHERE (NOT EXISTS): espacios nunca reservados
select e.id_espacio, e.nombre, e.ubicacion
from   espacios e
where  not exists (select 1
                   from   reservaciones r
                   where  r.id_espacio = e.id_espacio);

-- Consulta 3 | Subconsulta en FROM: los 3 miembros con mas reservaciones
select u.nombre || ' ' || u.apellido_paterno as miembro,
       t.total_reservaciones
from  (select id_usuario, count(*) as total_reservaciones
       from   reservaciones
       group  by id_usuario) t
join   usuarios u on u.id_usuario = t.id_usuario
order  by t.total_reservaciones desc, u.id_usuario
fetch  first 3 rows only;

-- Consulta 4 | Subconsulta en FROM: promedio de horas por tipo de espacio
select te.nombre as tipo_espacio,
       p.promedio_horas
from  (select e.id_tipo_espacio,
              round(avg(r.duracion_horas), 2) as promedio_horas
       from   reservaciones r
       join   espacios e on e.id_espacio = r.id_espacio
       group  by e.id_tipo_espacio) p
join   tipos_espacio te on te.id_tipo_espacio = p.id_tipo_espacio
order  by p.promedio_horas desc;

-- Consulta 5 | Subconsulta en SELECT: reservaciones por espacio
select e.id_espacio,
       e.nombre,
       (select count(*)
        from   reservaciones r
        where  r.id_espacio = e.id_espacio) as total_reservaciones
from   espacios e
order  by total_reservaciones desc, e.id_espacio;

-- Consulta 6 | Subconsulta en SELECT: ultima reservacion por miembro
select u.id_usuario,
       u.nombre || ' ' || u.apellido_paterno as miembro,
       (select max(r.fecha_hora_inicio)
        from   reservaciones r
        where  r.id_usuario = u.id_usuario) as ultima_reservacion
from   usuarios u
where  u.id_tipo_usuario = 1
order  by u.id_usuario;

-- Consulta 7 | GROUP BY + COUNT: reservaciones cerradas por miembro
select u.nombre || ' ' || u.apellido_paterno as miembro,
       count(*) as reservaciones_cerradas
from   usuarios u
join   reservaciones r        on r.id_usuario = u.id_usuario
join   estados_reservacion es on es.id_estado_reservacion = r.id_estado_reservacion
where  es.nombre = 'CERRADA'
group  by u.id_usuario, u.nombre, u.apellido_paterno
order  by reservaciones_cerradas desc, u.id_usuario;

-- Consulta 8 | GROUP BY + SUM: total facturado por tipo de espacio
select te.nombre as tipo_espacio,
       sum(d.cantidad * d.precio_unitario) as total_facturado
from   detalle_factura d
join   facturas f       on f.id_factura = d.id_factura
join   reservaciones r  on r.id_reservacion = d.id_reservacion
join   espacios e       on e.id_espacio = r.id_espacio
join   tipos_espacio te on te.id_tipo_espacio = e.id_tipo_espacio
where  f.estado <> 'CANCELADA'
group  by te.nombre
order  by total_facturado desc;

-- Consulta 9 | JOIN: reservaciones con miembro, espacio, sede, tipo y etapa
select r.id_reservacion,
       u.nombre || ' ' || u.apellido_paterno as miembro,
       e.nombre   as espacio,
       te.nombre  as tipo_espacio,
       s.nombre   as sede,
       r.fecha_hora_inicio,
       es.nombre  as etapa
from   reservaciones r
join   usuarios u             on u.id_usuario = r.id_usuario
join   espacios e             on e.id_espacio = r.id_espacio
join   tipos_espacio te       on te.id_tipo_espacio = e.id_tipo_espacio
join   sedes s                on s.id_sede = e.id_sede
join   estados_reservacion es on es.id_estado_reservacion = r.id_estado_reservacion
order  by r.fecha_hora_inicio;

-- Consulta 10 | NVL + CASE WHEN: etapa legible por miembro
select u.nombre || ' ' || u.apellido_paterno as miembro,
       nvl(es.nombre, 'SIN RESERVACIONES')   as etapa,
       case es.nombre
            when 'SOLICITADA' then 'Pendiente de confirmar'
            when 'CONFIRMADA' then 'Lista para llegar'
            when 'CHECKIN'    then 'Usando el espacio'
            when 'CHECKOUT'   then 'Espacio liberado'
            when 'CERRADA'    then 'Lista para facturacion'
            when 'CANCELADA'  then 'Cancelada'
            else 'Sin actividad'
       end as significado
from   usuarios u
left join reservaciones r        on r.id_usuario = u.id_usuario
left join estados_reservacion es on es.id_estado_reservacion = r.id_estado_reservacion
where  u.id_tipo_usuario = 1
order  by u.id_usuario, r.fecha_hora_inicio;

-- ---------------------------------------------------------------------
-- VISTA: resumen por miembro (total facturado y nivel)
-- ORO >= 5000 | PLATA >= 2000 | BRONCE en otro caso
-- ---------------------------------------------------------------------
create or replace view v_resumen_miembros as
select t.id_usuario,
       t.miembro,
       t.membresia_actual,
       t.reservaciones_activas,
       t.horas_totales,
       t.total_facturado,
       case
         when t.total_facturado >= 5000 then 'ORO'
         when t.total_facturado >= 2000 then 'PLATA'
         else 'BRONCE'
       end as nivel
from (
  select u.id_usuario,
         u.nombre || ' ' || u.apellido_paterno as miembro,
         (select m.nombre
          from   suscripciones s
          join   membresias m on m.id_membresia = s.id_membresia
          where  s.id_usuario = u.id_usuario
            and  s.fecha_fin = (select max(s2.fecha_fin)
                                from   suscripciones s2
                                where  s2.id_usuario = u.id_usuario)) as membresia_actual,
         (select count(*)
          from   reservaciones r
          join   estados_reservacion es on es.id_estado_reservacion = r.id_estado_reservacion
          where  r.id_usuario = u.id_usuario
            and  es.nombre <> 'CANCELADA') as reservaciones_activas,
         (select nvl(sum(r.duracion_horas), 0)
          from   reservaciones r
          join   estados_reservacion es on es.id_estado_reservacion = r.id_estado_reservacion
          where  r.id_usuario = u.id_usuario
            and  es.nombre <> 'CANCELADA') as horas_totales,
         (select nvl(sum(f.total), 0)
          from   facturas f
          join   datos_fiscales df on df.id_dato_fiscal = f.id_dato_fiscal
          where  df.id_usuario = u.id_usuario
            and  f.estado <> 'CANCELADA') as total_facturado
  from   usuarios u
  where  u.id_tipo_usuario = 1
) t;

select * from v_resumen_miembros order by total_facturado desc, id_usuario;

-- ---------------------------------------------------------------------
-- PARTE 3: ROLES, USUARIOS Y PERMISOS
-- ---------------------------------------------------------------------

-- Paso 1: roles
create role rol_recepcion;
create role rol_administrador;
create role rol_consulta;

-- Paso 2: permisos
grant create session to rol_recepcion;
grant select, update         on admin.reservaciones        to rol_recepcion;
grant select, insert, update on admin.accesos              to rol_recepcion;
grant select                 on admin.espacios             to rol_recepcion;
grant select                 on admin.estados_reservacion  to rol_recepcion;

grant create session to rol_administrador;
grant select, insert, update on admin.sedes        to rol_administrador;
grant select, insert, update on admin.espacios     to rol_administrador;
grant select, insert, update on admin.tarifas      to rol_administrador;
grant select, insert, update on admin.membresias   to rol_administrador;
grant select                 on admin.reservaciones to rol_administrador;

grant create session to rol_consulta;
grant select on admin.espacios      to rol_consulta;
grant select on admin.tipos_espacio to rol_consulta;
grant select on admin.sedes         to rol_consulta;

-- Paso 3: un usuario por rol
create user usr_recepcion     identified by "Cowork#Recep2026";
create user usr_administrador identified by "Cowork#Admin2026";
create user usr_consulta      identified by "Cowork#Consu2026";

-- Paso 4: asignar rol a cada usuario
grant rol_recepcion     to usr_recepcion;
grant rol_administrador to usr_administrador;
grant rol_consulta      to usr_consulta;

-- Paso 5: pruebas (conectarse como cada usuario, NO como ADMIN)
-- usr_recepcion (SI puede):
--   select * from admin.reservaciones;
--   update admin.reservaciones set id_estado_reservacion = 2 where id_reservacion = 10;
--   rollback;
-- usr_recepcion (NO puede):
--   delete from admin.reservaciones where id_reservacion = 10;          -- ORA-41900
--   update admin.espacios set estado = 'INACTIVO' where id_espacio = 1; -- ORA-41900
--   select * from admin.facturas;                                       -- ORA-00942
-- usr_administrador (SI puede):
--   update admin.tarifas set fecha_fin = date '2026-10-31' where id_tarifa = 5;
--   rollback;
-- usr_administrador (NO puede):
--   delete from admin.reservaciones where id_reservacion = 10;          -- ORA-41900
--   select * from admin.facturas;                                       -- ORA-00942
