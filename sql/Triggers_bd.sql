-- =====================================================================
-- CoWorkSpot | UNIDAD II | Parte ORACLE (historial de reservaciones)
-- Ejecutar como ADMIN, DESPUES del script de la Unidad I. Una sola vez.
-- (La parte de MongoDB vive en la VM Ubuntu y no se ve afectada.)
-- =====================================================================

-- 1) Tabla de historial de transiciones de estado
CREATE TABLE historial_reservaciones (
  id_historial      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  id_reservacion    NUMBER NOT NULL,
  id_estado_anterior NUMBER,                       -- NULL = primera observacion
  id_estado_nuevo   NUMBER NOT NULL,
  fecha_transicion  TIMESTAMP WITH TIME ZONE DEFAULT SYSTIMESTAMP NOT NULL,
  origen            VARCHAR2(20) NOT NULL
                    CHECK (origen IN ('CAPTURA_INICIAL','TRIGGER')),
  CONSTRAINT fk_hist_reservacion FOREIGN KEY (id_reservacion)    REFERENCES reservaciones(id_reservacion),
  CONSTRAINT fk_hist_est_ant     FOREIGN KEY (id_estado_anterior) REFERENCES estados_reservacion(id_estado_reservacion),
  CONSTRAINT fk_hist_est_nue     FOREIGN KEY (id_estado_nuevo)    REFERENCES estados_reservacion(id_estado_reservacion)
);

CREATE INDEX ix_hist_reservacion ON historial_reservaciones (id_reservacion, fecha_transicion);

-- 2) Captura inicial: estado actual de las 12 reservaciones existentes
--    (no se inventan fechas historicas: queda como observacion inicial)
INSERT INTO historial_reservaciones (id_reservacion, id_estado_anterior, id_estado_nuevo, origen)
SELECT id_reservacion, NULL, id_estado_reservacion, 'CAPTURA_INICIAL'
FROM   reservaciones;

COMMIT;

-- 3) Disparador: registra altas y cambios reales de estado
--    (actualizar al mismo estado NO genera fila)
CREATE OR REPLACE TRIGGER trg_historial_reservaciones
AFTER INSERT OR UPDATE OF id_estado_reservacion ON reservaciones
FOR EACH ROW
BEGIN
  IF INSERTING THEN
    INSERT INTO historial_reservaciones (id_reservacion, id_estado_anterior, id_estado_nuevo, origen)
    VALUES (:NEW.id_reservacion, NULL, :NEW.id_estado_reservacion, 'TRIGGER');
  ELSIF UPDATING AND :OLD.id_estado_reservacion <> :NEW.id_estado_reservacion THEN
    INSERT INTO historial_reservaciones (id_reservacion, id_estado_anterior, id_estado_nuevo, origen)
    VALUES (:NEW.id_reservacion, :OLD.id_estado_reservacion, :NEW.id_estado_reservacion, 'TRIGGER');
  END IF;
END;
/

-- 4) Vista de recorrido
CREATE OR REPLACE VIEW v_recorrido_reservaciones AS
SELECT h.id_historial,
       h.id_reservacion,
       ea.nombre AS estado_anterior,
       en.nombre AS estado_nuevo,
       h.fecha_transicion,
       h.origen
FROM   historial_reservaciones h
LEFT JOIN estados_reservacion ea ON ea.id_estado_reservacion = h.id_estado_anterior
JOIN      estados_reservacion en ON en.id_estado_reservacion = h.id_estado_nuevo;

-- 5) Verificacion: objetos VALID y 12 filas iniciales
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_name IN ('HISTORIAL_RESERVACIONES','TRG_HISTORIAL_RESERVACIONES','V_RECORRIDO_RESERVACIONES');

SELECT COUNT(*) AS filas_historial_inicial FROM historial_reservaciones;

-- =====================================================================
-- PRUEBA REVERSIBLE (reservacion 10): SOLICITADA -> CONFIRMADA -> CHECKIN
-- Ejecutar como ADMIN en la misma sesion, sin hacer COMMIT antes del ROLLBACK
-- =====================================================================
UPDATE reservaciones SET id_estado_reservacion = 2 WHERE id_reservacion = 10;  -- CONFIRMADA
UPDATE reservaciones SET id_estado_reservacion = 2 WHERE id_reservacion = 10;  -- repetida: no duplica
UPDATE reservaciones SET id_estado_reservacion = 3 WHERE id_reservacion = 10;  -- CHECKIN

SELECT * FROM v_recorrido_reservaciones
WHERE  id_reservacion = 10
ORDER  BY fecha_transicion, id_historial;      -- debe mostrar 3 filas

ROLLBACK;

SELECT * FROM v_recorrido_reservaciones
WHERE  id_reservacion = 10
ORDER  BY fecha_transicion, id_historial;      -- vuelve a 1 fila (SOLICITADA)
