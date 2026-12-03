-- =====================================================================
-- AGENCIA DE VIAJES WEB - Archivo 3: vistas y procedimientos almacenados
-- Cada procedimiento hace lo mismo que la función con nombre parecido de
-- api.js (mismas validaciones y mismos mensajes de error), así el día que
-- la web use un backend real solo hay que llamar a estos procedimientos.
-- Se corre después de los archivos 1 y 2. Se puede repetir (create or alter).
-- OJO: los procedimientos abren su propia transacción; llamarlos SIN una
-- transacción abierta por fuera.
-- =====================================================================

use AgenciaViajesWeb;
go

-- ---------------------------------------------------------------------
-- VISTA 1: vuelos con las plazas libres de cada clase (se calculan, no se guardan)
-- ---------------------------------------------------------------------
create or alter view vw_VuelosDisponibles
as
select F.Nro_Vuelo, F.Aerolinea, F.Fecha_Hora, F.Origen, F.Destino,
       F.Plazas_Totales, F.Plazas_Turista, F.Precio_Turista, F.Precio_Primera,
       F.Plazas_Turista
         - (select count(*) from Viaja V
            where V.Nro_Vuelo = F.Nro_Vuelo and V.Clase = 'Turista' and V.Estado = 'Confirmada')
         as Libres_Turista,
       (F.Plazas_Totales - F.Plazas_Turista)
         - (select count(*) from Viaja V
            where V.Nro_Vuelo = F.Nro_Vuelo and V.Clase = 'Primera' and V.Estado = 'Confirmada')
         as Libres_Primera
from Vuelo F;
go

-- ---------------------------------------------------------------------
-- VISTA 2: todas las reservas (vuelos y hoteles) en una sola lista, para "Mis reservas"
-- ---------------------------------------------------------------------
create or alter view vw_ReservasTurista
as
select V.Cod_Turista,
       cast('Vuelo' as varchar(10))                         as Tipo,
       cast(V.Nro_Vuelo as varchar(10))                     as Referencia,
       cast(F.Origen + N' - ' + F.Destino as nvarchar(80))  as Detalle,
       V.Fecha_Reserva,
       F.Fecha_Hora                                         as Fecha_Inicio,
       cast(null as datetime)                               as Fecha_Fin,
       cast(V.Clase as varchar(16))                         as Opcion,
       V.Monto,
       V.Estado
from Viaja V, Vuelo F
where V.Nro_Vuelo = F.Nro_Vuelo
union all
select H.Cod_Turista,
       cast('Hotel' as varchar(10)),
       cast(H.Cod_Hotel as varchar(10)),
       cast(Ht.Nombre as nvarchar(80)),
       H.Fecha_Reserva,
       cast(H.Fecha_Llegada as datetime),
       cast(H.Fecha_Partida as datetime),
       cast(H.Regimen as varchar(16)),
       H.Monto,
       H.Estado
from Hospedaje H, Hotel Ht
where H.Cod_Hotel = Ht.Cod_Hotel;
go

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO 1: registrar un turista nuevo (genera el código solo)
-- ---------------------------------------------------------------------
create or alter procedure sp_RegistrarTurista
    @Nombre       nvarchar(30),
    @Apellidos    nvarchar(40),
    @Direccion    nvarchar(60),
    @Telefono     varchar(15) = null,
    @Correo       varchar(100),
    @Cod_Sucursal char(4),
    @Cod_Turista  char(6) output
as
begin
    set nocount on;

    declare @numero int;

    if not exists (select 1 from Sucursal where Cod_Sucursal = @Cod_Sucursal)
        throw 50001, N'La sucursal indicada no existe.', 1;

    if exists (select 1 from Turista where Correo = @Correo)
        throw 50002, N'Ya existe un turista registrado con ese correo.', 1;

    set @numero = next value for Seq_Turista;
    set @Cod_Turista = 'T' + right('00000' + cast(@numero as varchar(5)), 5);

    insert into Turista (Cod_Turista, Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal)
    values (@Cod_Turista, @Nombre, @Apellidos, @Direccion, @Telefono, @Correo, @Cod_Sucursal);
end;
go

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO 2: reservar un vuelo
-- UPDLOCK bloquea la fila del vuelo hasta el commit, así dos personas
-- no pueden quedarse con la última plaza al mismo tiempo.
-- ---------------------------------------------------------------------
create or alter procedure sp_ReservarVuelo
    @Cod_Turista char(6),
    @Nro_Vuelo   char(6),
    @Clase       varchar(7)
as
begin
    set nocount on;
    set xact_abort on;

    declare @precio       money;
    declare @capacidad    int;
    declare @ocupadas     int;
    declare @fechaVuelo   datetime;
    declare @estadoPrevio varchar(10);

    begin try
        if not exists (select 1 from Turista where Cod_Turista = @Cod_Turista)
            throw 50010, N'El turista indicado no existe.', 1;

        if @Clase not in ('Turista', 'Primera')
            throw 50011, N'La clase debe ser Turista o Primera.', 1;

        begin transaction;

        select @precio     = case @Clase when 'Turista' then Precio_Turista else Precio_Primera end,
               @capacidad  = case @Clase when 'Turista' then Plazas_Turista else Plazas_Totales - Plazas_Turista end,
               @fechaVuelo = Fecha_Hora
        from Vuelo with (updlock)
        where Nro_Vuelo = @Nro_Vuelo;

        if @precio is null
            throw 50012, N'El vuelo indicado no existe.', 1;

        if @fechaVuelo < getdate()
            throw 50013, N'El vuelo ya salió.', 1;

        select @estadoPrevio = Estado
        from Viaja
        where Cod_Turista = @Cod_Turista and Nro_Vuelo = @Nro_Vuelo;

        if @estadoPrevio = 'Confirmada'
            throw 50014, N'El turista ya tiene una reserva confirmada en ese vuelo.', 1;

        select @ocupadas = count(*)
        from Viaja
        where Nro_Vuelo = @Nro_Vuelo and Clase = @Clase and Estado = 'Confirmada';

        if @ocupadas >= @capacidad
            throw 50015, N'No quedan plazas disponibles en esa clase.', 1;

        if @estadoPrevio = 'Cancelada'
        begin
            -- ya existía una reserva cancelada: se reactiva (la llave primaria no deja duplicarla)
            update Viaja
            set Clase = @Clase, Monto = @precio, Estado = 'Confirmada', Fecha_Reserva = getdate()
            where Cod_Turista = @Cod_Turista and Nro_Vuelo = @Nro_Vuelo;
        end
        else
        begin
            insert into Viaja (Cod_Turista, Nro_Vuelo, Clase, Monto)
            values (@Cod_Turista, @Nro_Vuelo, @Clase, @precio);
        end;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;
        throw;
    end catch;

    select @Cod_Turista as Cod_Turista, @Nro_Vuelo as Nro_Vuelo, @Clase as Clase,
           @precio as Monto, 'Confirmada' as Estado;
end;
go

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO 3: reservar un hotel (descuenta una plaza)
-- ---------------------------------------------------------------------
create or alter procedure sp_ReservarHotel
    @Cod_Turista   char(6),
    @Cod_Hotel     char(4),
    @Fecha_Llegada date,
    @Fecha_Partida date,
    @Regimen       varchar(16)
as
begin
    set nocount on;
    set xact_abort on;

    declare @tarifa       money;
    declare @plazas       int;
    declare @noches       int;
    declare @monto        money;
    declare @estadoPrevio varchar(10);

    begin try
        if not exists (select 1 from Turista where Cod_Turista = @Cod_Turista)
            throw 50020, N'El turista indicado no existe.', 1;

        if @Regimen not in ('Media pension', 'Pension completa')
            throw 50021, N'El régimen debe ser Media pension o Pension completa.', 1;

        if @Fecha_Partida <= @Fecha_Llegada
            throw 50022, N'La fecha de partida debe ser posterior a la de llegada.', 1;

        if @Fecha_Llegada < cast(getdate() as date)
            throw 50023, N'La fecha de llegada no puede ser anterior a hoy.', 1;

        begin transaction;

        select @tarifa = case @Regimen when 'Media pension' then Tarifa_Media_Pension else Tarifa_Pension_Completa end,
               @plazas = Plazas_Disp
        from Hotel with (updlock)
        where Cod_Hotel = @Cod_Hotel;

        if @tarifa is null
            throw 50024, N'El hotel indicado no existe.', 1;

        select @estadoPrevio = Estado
        from Hospedaje
        where Cod_Turista = @Cod_Turista and Cod_Hotel = @Cod_Hotel and Fecha_Llegada = @Fecha_Llegada;

        if @estadoPrevio = 'Confirmada'
            throw 50025, N'El turista ya tiene una reserva confirmada en ese hotel para esa fecha de llegada.', 1;

        if @plazas <= 0
            throw 50026, N'No quedan plazas disponibles en el hotel.', 1;

        set @noches = datediff(day, @Fecha_Llegada, @Fecha_Partida);
        set @monto  = @noches * @tarifa;

        if @estadoPrevio = 'Cancelada'
        begin
            update Hospedaje
            set Regimen = @Regimen, Fecha_Partida = @Fecha_Partida, Monto = @monto,
                Estado = 'Confirmada', Fecha_Reserva = getdate()
            where Cod_Turista = @Cod_Turista and Cod_Hotel = @Cod_Hotel and Fecha_Llegada = @Fecha_Llegada;
        end
        else
        begin
            insert into Hospedaje (Cod_Turista, Cod_Hotel, Fecha_Llegada, Regimen, Fecha_Partida, Monto)
            values (@Cod_Turista, @Cod_Hotel, @Fecha_Llegada, @Regimen, @Fecha_Partida, @monto);
        end;

        update Hotel
        set Plazas_Disp = Plazas_Disp - 1
        where Cod_Hotel = @Cod_Hotel;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;
        throw;
    end catch;

    select @Cod_Turista as Cod_Turista, @Cod_Hotel as Cod_Hotel, @Fecha_Llegada as Fecha_Llegada,
           @Fecha_Partida as Fecha_Partida, @Regimen as Regimen, @noches as Noches,
           @monto as Monto, 'Confirmada' as Estado;
end;
go

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO 4: cancelar la reserva de un vuelo
-- ---------------------------------------------------------------------
create or alter procedure sp_CancelarReservaVuelo
    @Cod_Turista char(6),
    @Nro_Vuelo   char(6)
as
begin
    set nocount on;

    update Viaja
    set Estado = 'Cancelada'
    where Cod_Turista = @Cod_Turista and Nro_Vuelo = @Nro_Vuelo and Estado = 'Confirmada';

    if @@rowcount = 0
        throw 50030, N'No existe una reserva confirmada para cancelar.', 1;

    select @Cod_Turista as Cod_Turista, @Nro_Vuelo as Nro_Vuelo, 'Cancelada' as Estado;
end;
go

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO 5: cancelar la reserva de un hotel (devuelve la plaza)
-- ---------------------------------------------------------------------
create or alter procedure sp_CancelarReservaHotel
    @Cod_Turista   char(6),
    @Cod_Hotel     char(4),
    @Fecha_Llegada date
as
begin
    set nocount on;
    set xact_abort on;

    declare @plazas int;

    begin try
        begin transaction;

        -- se bloquea primero el hotel (igual que al reservar) para evitar interbloqueos
        select @plazas = Plazas_Disp
        from Hotel with (updlock)
        where Cod_Hotel = @Cod_Hotel;

        update Hospedaje
        set Estado = 'Cancelada'
        where Cod_Turista = @Cod_Turista and Cod_Hotel = @Cod_Hotel
          and Fecha_Llegada = @Fecha_Llegada and Estado = 'Confirmada';

        if @@rowcount = 0
            throw 50040, N'No existe una reserva confirmada para cancelar.', 1;

        update Hotel
        set Plazas_Disp = Plazas_Disp + 1
        where Cod_Hotel = @Cod_Hotel;

        commit transaction;
    end try
    begin catch
        if @@trancount > 0
            rollback transaction;
        throw;
    end catch;

    select @Cod_Turista as Cod_Turista, @Cod_Hotel as Cod_Hotel,
           @Fecha_Llegada as Fecha_Llegada, 'Cancelada' as Estado;
end;
go

-- verificación: deben aparecer 2 vistas y 5 procedimientos
select name as Objeto, type_desc as Tipo
from sys.objects
where type in ('V', 'P') and (name like 'vw[_]%' or name like 'sp[_]%')
order by type_desc, name;
