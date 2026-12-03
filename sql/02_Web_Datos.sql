-- =====================================================================
-- AGENCIA DE VIAJES WEB - Archivo 2: datos de ejemplo (DML)
-- Se corre después del archivo 1. Estos mismos datos están en la carpeta data/
-- (archivos .json) que usa api.js, así la web y la base muestran lo mismo.
-- Precios en bolivianos (Bs). Fechas en formato AAAAMMDD para que funcionen
-- sin importar el idioma de SQL Server.
-- =====================================================================

use AgenciaViajesWeb;
go

--insertando datos a Sucursal
insert into Sucursal (Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono) values ('S001', N'Sucursal Centro', N'Av. Cañoto #350', N'Santa Cruz', '33354120');
insert into Sucursal (Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono) values ('S002', N'Sucursal Prado', N'Av. 16 de Julio #1520', N'La Paz', '22418830');
insert into Sucursal (Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono) values ('S003', N'Sucursal Heroínas', N'Av. Heroínas #410', N'Cochabamba', '44251190');
insert into Sucursal (Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono) values ('S004', N'Sucursal Capital', N'Calle Bolívar #215', N'Sucre', '64602245');
insert into Sucursal (Cod_Sucursal, Nombre, Direccion, Ciudad, Telefono) values ('S005', N'Sucursal Chaco', N'Av. Camacho #780', N'Tarija', null);

--insertando datos a Hotel
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H001', N'Hotel Sol Andino', N'Av. Monseñor Rivero #120', N'Santa Cruz', '33370011', 4, N'Habitaciones amplias, piscina y desayuno buffet cerca del centro.', 'img/hoteles/H001.jpg', 450, 620, 80);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H002', N'Hotel Torre del Lago', N'Av. Arce #2340', N'La Paz', '22431234', 5, N'Torre con vista panorámica a la ciudad, spa y restaurante.', 'img/hoteles/H002.jpg', 720, 950, 120);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H003', N'Hotel Valle Verde', N'Calle Jordán #560', N'Cochabamba', '44228899', 3, N'Hotel tranquilo con jardín interior, ideal para estadías cortas.', 'img/hoteles/H003.jpg', 380, 520, 60);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H004', N'Hotel Casa Blanca', N'Calle Audiencia #85', N'Sucre', '64607788', 4, N'Casona colonial restaurada a pocas cuadras de la plaza principal.', 'img/hoteles/H004.jpg', 480, 650, 45);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H005', N'Hotel Salar Real', N'Av. Costanera #12', N'Uyuni', null, 3, N'Construido con sal, a minutos del salar y de los tours de un día.', 'img/hoteles/H005.jpg', 400, 540, 30);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H006', N'Hotel Plaza Mayor', N'Calle Libertad #230', N'Santa Cruz', '33351122', 5, N'Hotel de lujo frente a la plaza, con gimnasio y salones para eventos.', 'img/hoteles/H006.jpg', 810, 1050, 100);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H007', N'Hotel Altiplano Suites', N'Calle Sagárnaga #340', N'La Paz', '22457788', 3, N'Suites económicas a pasos de los principales mercados y museos.', 'img/hoteles/H007.jpg', 330, 460, 50);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H008', N'Hotel Chaco Real', N'Calle Colón #410', N'Tarija', '46645566', 4, N'Cerca de la ruta del vino, con terraza y bodega propia.', 'img/hoteles/H008.jpg', 420, 590, 40);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H009', N'Hotel Parque Central', N'Plaza 14 de Septiembre #67', N'Cochabamba', '44231100', 4, N'Frente a la plaza principal, con restaurante de comida típica.', 'img/hoteles/H009.jpg', 460, 640, 70);
insert into Hotel (Cod_Hotel, Nombre, Direccion, Ciudad, Telefono, Estrellas, Descripcion, Imagen_URL, Tarifa_Media_Pension, Tarifa_Pension_Completa, Plazas_Disp) values ('H010', N'Hotel Patrimonio', N'Calle Bolívar #420', N'Sucre', '64612233', 5, N'Hotel boutique en edificio histórico con patio y biblioteca.', 'img/hoteles/H010.jpg', 650, 880, 35);

--insertando datos a Vuelo
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0101', N'AeroAndes', '20270315 08:30:00', N'Santa Cruz', N'La Paz', 150, 120, 780, 1650);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0102', N'AeroAndes', '20270316 14:45:00', N'La Paz', N'Santa Cruz', 150, 120, 780, 1650);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0201', N'Condor Air', '20270320 09:15:00', N'Santa Cruz', N'Cochabamba', 100, 80, 520, 1100);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0202', N'Condor Air', '20270322 17:00:00', N'Cochabamba', N'Sucre', 90, 75, 610, 1250);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0301', N'AeroAndes', '20270328 06:50:00', N'La Paz', N'Uyuni', 70, 55, 690, 1400);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0302', N'Sol del Oriente', '20270405 11:20:00', N'Santa Cruz', N'Sucre', 100, 80, 640, 1300);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0401', N'Condor Air', '20270318 07:10:00', N'Cochabamba', N'Santa Cruz', 100, 80, 520, 1100);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0402', N'AeroAndes', '20270323 10:00:00', N'Santa Cruz', N'La Paz', 150, 120, 760, 1600);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0501', N'Sol del Oriente', '20270410 13:30:00', N'Sucre', N'Santa Cruz', 100, 80, 640, 1300);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0502', N'AeroAndes', '20270412 16:20:00', N'La Paz', N'Cochabamba', 90, 70, 560, 1180);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0601', N'Condor Air', '20270415 08:05:00', N'Santa Cruz', N'Tarija', 80, 65, 700, 1450);
insert into Vuelo (Nro_Vuelo, Aerolinea, Fecha_Hora, Origen, Destino, Plazas_Totales, Plazas_Turista, Precio_Turista, Precio_Primera) values ('VU0602', N'Condor Air', '20270420 18:40:00', N'Tarija', N'Santa Cruz', 80, 65, 700, 1450);

--insertando datos a Turista
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00001', N'Marcelo', N'Rojas Quispe', N'Av. Banzer 3er anillo #410', '77112233', 'marcelo.rojas@ejemplo.com', 'S001');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00002', N'Lucía', N'Flores Mamani', N'Calle Sucre #128', '70655432', 'lucia.flores@ejemplo.com', 'S001');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00003', N'Andrés', N'Vaca Justiniano', N'Av. Irala #560', null, 'andres.vaca@ejemplo.com', 'S002');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00004', N'Carla', N'Choque Limachi', N'Sopocachi, Calle Aspiazu #90', '72244556', 'carla.choque@ejemplo.com', 'S002');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00005', N'Diego', N'Salvatierra Paz', N'Av. América #780', '69887711', 'diego.salvatierra@ejemplo.com', 'S003');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00006', N'Valeria', N'Cuéllar Roca', N'Calle Ayacucho #301', '76543210', 'valeria.cuellar@ejemplo.com', 'S003');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00007', N'Fernando', N'Gutiérrez Soliz', N'Calle Ravelo #45', '71234987', 'fernando.gutierrez@ejemplo.com', 'S004');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00008', N'Mariana', N'Eguez Barba', N'Av. Las Américas #99', null, 'mariana.eguez@ejemplo.com', 'S001');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00009', N'Sebastián', N'Montaño Arce', N'Calle Bolívar #77', '68899001', 'sebastian.montano@ejemplo.com', 'S005');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00010', N'Camila', N'Terrazas Núñez', N'Calle Dalence #52', '73344556', 'camila.terrazas@ejemplo.com', 'S004');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00011', N'Rodrigo', N'Pinto Áñez', N'Av. Villazón #1020', '71122090', 'rodrigo.pinto@ejemplo.com', 'S002');
insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal) values ('T00012', N'Daniela', N'Suárez Ribera', N'Av. Alemana #305', '77889900', 'daniela.suarez@ejemplo.com', 'S001');

--insertando datos a Viaja
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00001', 'VU0101', 'Primera', 1650, 'Confirmada', '20261120 10:15:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00001', 'VU0102', 'Primera', 1650, 'Confirmada', '20261120 10:15:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00002', 'VU0101', 'Turista', 780, 'Confirmada', '20261122 16:40:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00002', 'VU0102', 'Turista', 780, 'Confirmada', '20261122 16:40:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00003', 'VU0201', 'Turista', 520, 'Confirmada', '20261125 09:05:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00004', 'VU0202', 'Primera', 1250, 'Confirmada', '20261126 11:30:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00005', 'VU0201', 'Turista', 520, 'Confirmada', '20261127 15:20:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00006', 'VU0301', 'Turista', 690, 'Confirmada', '20261128 13:10:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00007', 'VU0302', 'Turista', 640, 'Confirmada', '20261129 18:45:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00009', 'VU0601', 'Turista', 700, 'Confirmada', '20261130 08:55:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00010', 'VU0302', 'Turista', 640, 'Cancelada', '20261130 12:00:00');
insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto, Estado, Fecha_Reserva) values ('T00011', 'VU0402', 'Primera', 1600, 'Confirmada', '20261201 09:30:00');

--insertando datos a Hospedaje
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00001', 'H002', '20270315', 'Pension completa', '20270316', 950, 'Confirmada', '20261120 10:20:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00001', 'H002', '20270410', 'Media pension', '20270413', 2160, 'Confirmada', '20261120 10:25:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00002', 'H002', '20270315', 'Media pension', '20270316', 720, 'Confirmada', '20261122 16:45:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00003', 'H003', '20270320', 'Media pension', '20270323', 1140, 'Confirmada', '20261125 09:10:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00004', 'H004', '20270322', 'Pension completa', '20270326', 2600, 'Confirmada', '20261126 11:35:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00005', 'H003', '20270320', 'Pension completa', '20270324', 2080, 'Confirmada', '20261127 15:25:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00006', 'H005', '20270328', 'Media pension', '20270330', 800, 'Confirmada', '20261128 13:15:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00007', 'H004', '20270405', 'Media pension', '20270408', 1440, 'Confirmada', '20261129 18:50:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00009', 'H008', '20270415', 'Pension completa', '20270418', 1770, 'Confirmada', '20261130 09:00:00');
insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto, Estado, Fecha_Reserva) values ('T00010', 'H010', '20270405', 'Media pension', '20270408', 1950, 'Cancelada', '20261130 12:05:00');
go

-- verificación: cantidad de filas por tabla
-- esperado: Sucursal 5, Hotel 10, Vuelo 12, Turista 12, Viaja 12, Hospedaje 10
select 'Sucursal'  as Tabla, count(*) as Filas from Sucursal
union all select 'Hotel',     count(*) from Hotel
union all select 'Vuelo',     count(*) from Vuelo
union all select 'Turista',   count(*) from Turista
union all select 'Viaja',     count(*) from Viaja
union all select 'Hospedaje', count(*) from Hospedaje;
