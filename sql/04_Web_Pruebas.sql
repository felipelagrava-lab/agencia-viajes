-- =====================================================================
-- AGENCIA DE VIAJES WEB - Archivo 4: pruebas de vistas y procedimientos
-- Correr TODO el archivo de una vez (F5) después del archivo 3.
-- Deja la base como estaba: al final borra al turista de prueba.
-- Cada paso indica el resultado esperado.
-- =====================================================================

use AgenciaViajesWeb;
go

declare @cod         char(6);
declare @plazasAntes int;
declare @plazasDesp  int;

print '=== 1. Vista de vuelos disponibles (VU0101: 120 turista y 30 primera, con 1 reserva de primera y 1 de turista) ===';
select Nro_Vuelo, Plazas_Turista, Libres_Turista, Plazas_Totales - Plazas_Turista as Plazas_Primera, Libres_Primera
from vw_VuelosDisponibles
where Nro_Vuelo = 'VU0101';
-- esperado: Libres_Turista 119, Libres_Primera 29

print '=== 2. Registrar turista (esperado: T00013) ===';
exec sp_RegistrarTurista
     @Nombre = N'Prueba', @Apellidos = N'Temporal', @Direccion = N'Calle Prueba #1',
     @Telefono = '70000000', @Correo = 'prueba.temporal@ejemplo.com',
     @Cod_Sucursal = 'S001', @Cod_Turista = @cod output;
select @cod as Cod_Turista_Nuevo;

print '=== 3. Reservar vuelo VU0401 en clase Turista (esperado: Monto 520) ===';
exec sp_ReservarVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0401', @Clase = 'Turista';

print '=== 4. Reservar hotel H001, 3 noches en media pension (esperado: Noches 3, Monto 1350) ===';
select @plazasAntes = Plazas_Disp from Hotel where Cod_Hotel = 'H001';
exec sp_ReservarHotel @Cod_Turista = @cod, @Cod_Hotel = 'H001',
     @Fecha_Llegada = '20270330', @Fecha_Partida = '20270402', @Regimen = 'Media pension';
select @plazasAntes as Plazas_Antes, Plazas_Disp as Plazas_Despues from Hotel where Cod_Hotel = 'H001';
-- esperado: Plazas_Antes 80, Plazas_Despues 79

print '=== 5. Mis reservas (esperado: 2 filas, un Vuelo y un Hotel, ambas Confirmada) ===';
select Tipo, Referencia, Detalle, Fecha_Inicio, Fecha_Fin, Opcion, Monto, Estado
from vw_ReservasTurista
where Cod_Turista = @cod
order by Tipo;

print '=== 6. Errores que deben ocurrir (cada uno imprime su mensaje) ===';
begin try
    exec sp_ReservarVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0401', @Clase = 'Turista';
    print 'ERROR: debió fallar (reserva duplicada)';
end try
begin catch
    print 'Esperado -> ' + error_message();
end catch;

begin try
    exec sp_ReservarVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0101', @Clase = 'Business';
    print 'ERROR: debió fallar (clase inválida)';
end try
begin catch
    print 'Esperado -> ' + error_message();
end catch;

begin try
    exec sp_ReservarHotel @Cod_Turista = @cod, @Cod_Hotel = 'H002',
         @Fecha_Llegada = '20270410', @Fecha_Partida = '20270410', @Regimen = 'Media pension';
    print 'ERROR: debió fallar (partida igual a llegada)';
end try
begin catch
    print 'Esperado -> ' + error_message();
end catch;

begin try
    exec sp_RegistrarTurista
         @Nombre = N'Otro', @Apellidos = N'Repetido', @Direccion = N'Calle Falsa #2',
         @Correo = 'prueba.temporal@ejemplo.com', @Cod_Sucursal = 'S001', @Cod_Turista = @cod output;
    print 'ERROR: debió fallar (correo repetido)';
end try
begin catch
    print 'Esperado -> ' + error_message();
end catch;

-- sin plazas: se deja el vuelo VU0402 sin plazas de turista y se restaura al final
update Vuelo set Plazas_Turista = 0 where Nro_Vuelo = 'VU0402';
begin try
    exec sp_ReservarVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0402', @Clase = 'Turista';
    print 'ERROR: debió fallar (sin plazas)';
end try
begin catch
    print 'Esperado -> ' + error_message();
end catch;
update Vuelo set Plazas_Turista = 120 where Nro_Vuelo = 'VU0402';

print '=== 7. Cancelar vuelo y hotel (esperado: el hotel vuelve a 80 plazas) ===';
exec sp_CancelarReservaVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0401';
exec sp_CancelarReservaHotel @Cod_Turista = @cod, @Cod_Hotel = 'H001', @Fecha_Llegada = '20270330';
select @plazasDesp = Plazas_Disp from Hotel where Cod_Hotel = 'H001';
select @plazasDesp as Plazas_H001_Final;
select Tipo, Referencia, Estado from vw_ReservasTurista where Cod_Turista = @cod order by Tipo;
-- esperado: las dos reservas en estado Cancelada

print '=== 8. Reactivar la reserva cancelada del vuelo (esperado: Confirmada otra vez) ===';
exec sp_ReservarVuelo @Cod_Turista = @cod, @Nro_Vuelo = 'VU0401', @Clase = 'Primera';
-- esperado: Clase Primera, Monto 1100

print '=== 9. Limpieza: se borra al turista de prueba (sus reservas se borran en cascada) ===';
delete from Turista where Cod_Turista = @cod;
select (select count(*) from Turista)   as Turistas,
       (select count(*) from Viaja)     as Viajes,
       (select count(*) from Hospedaje) as Hospedajes;
-- esperado: Turistas 12, Viajes 12, Hospedajes 10
go
