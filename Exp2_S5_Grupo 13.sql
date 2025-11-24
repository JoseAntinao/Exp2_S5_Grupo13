SELECT
    -- Rut
    TO_CHAR(c.numrun) || '-' || c.dvrun AS "RUT Cliente",
    -- Nombre Cliente 
    INITCAP(c.pnombre) || ' ' || INITCAP(c.appaterno) AS "Nombre Cliente",
    -- Profesión Cliente
    UPPER(po.nombre_prof_ofic) AS "Profesión Cliente",
    -- Fecha de Inscripcion
    TO_CHAR(c.fecha_inscripcion, 'DD-MM-YYYY') AS "Fecha de Inscripción",
    -- Direccion Cliente
    INITCAP(c.direccion) AS "Dirección Cliente"
FROM
    cliente c
JOIN
    profesion_oficio po ON c.cod_prof_ofic = po.cod_prof_ofic
WHERE
    UPPER(po.nombre_prof_ofic) IN ('CONTADOR', 'VENDEDOR')
    AND EXTRACT(YEAR FROM c.fecha_inscripcion) > (
        SELECT
            ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
        FROM
            cliente
    )
ORDER BY
    "RUT Cliente" ASC;
    
-- 2

-- 1. ELIMINAR la tabla anterior para que se cree una nueva con formato distinto
DROP TABLE clientes_cupos_compra;

-- 2. CREAR la tabla con el formato de cupo amplio
CREATE TABLE clientes_cupos_compra AS
SELECT
    TO_CHAR(c.numrun) || '-' || c.dvrun AS "RUT_CLIENTE",
    TRUNC(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS "EDAD",
    -- El fotmato se utiliza amplio para asegurar que quepa el $1.418.500 y no de asteriscos
    TO_CHAR(ROUND(tc.cupo_disp_compra), '$999G999G999') AS "CUPO_DISPONIBLE_COMPRA",
    UPPER(tcl.nombre_tipo_cliente) AS "TIPO_CLIENTE"
FROM
    cliente c
JOIN
    tarjeta_cliente tc ON c.numrun = tc.numrun 
JOIN
    tipo_cliente tcl ON c.cod_tipo_cliente = tcl.cod_tipo_cliente
WHERE
    tc.cupo_disp_compra >= (
        SELECT
            MAX(tc_sub.cupo_disp_compra)
        FROM
            tarjeta_cliente tc_sub
        WHERE
            EXTRACT(YEAR FROM tc_sub.fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
    )
ORDER BY
    "EDAD" ASC;

-- Consulta
SELECT * FROM clientes_cupos_compra;
