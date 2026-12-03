-- =====================================================================
-- AGENCIA DE VIAJES WEB - Archivo 5: exportar las tablas a JSON
-- Cada consulta devuelve UNA celda con el JSON de la tabla. Para guardarlo:
--   opción A: clic derecho en la celda > Copy, pegar en el archivo .json
--   opción B: Query > Results To > Results to File, y correr una consulta a la vez
-- Los .json que ya vienen en la carpeta data/ son equivalentes a este resultado
-- (esta consulta sirve cuando cambies los datos de la base y quieras regenerarlos).
-- =====================================================================

use AgenciaViajesWeb;
go

-- sucursales.json
select (select Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono
        from Sucursal order by Cod_Sucursal
        for json path, include_null_values) as sucursales_json;

-- hoteles.json
select (select Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL,
               Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp
        from Hotel order by Cod_Hotel
        for json path, include_null_values) as hoteles_json;

-- vuelos.json
select (select Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista,
               Precio_Turista, Precio_Primera
        from Vuelo order by Nro_Vuelo
        for json path, include_null_values) as vuelos_json;

-- turistas.json
select (select Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal
        from Turista order by Cod_Turista
        for json path, include_null_values) as turistas_json;

-- viajas.json
select (select Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva
        from Viaja order by Cod_Turista, Nro_Vuelo
        for json path, include_null_values) as viajas_json;

-- hospedajes.json
select (select Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva
        from Hospedaje order by Cod_Turista, Cod_Hotel, Fecha_Llegada
        for json path, include_null_values) as hospedajes_json;
