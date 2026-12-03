-- =====================================================================
-- AGENCIA DE VIAJES WEB - Archivo 1: creación de la base y las tablas
-- SQL Server 2022. Base nueva e independiente: AgenciaViajesWeb
-- Correr con un usuario administrador. Se puede repetir las veces que haga falta.
-- =====================================================================

use master;
go

if db_id('AgenciaViajesWeb') is not null
begin
    alter database AgenciaViajesWeb set single_user with rollback immediate;
    drop database AgenciaViajesWeb;
end
go

create database AgenciaViajesWeb;
go

use AgenciaViajesWeb;
go

-- Secuencia para los códigos de turista nuevos (T00013, T00014, ...).
-- Arranca en 13 porque los datos de ejemplo llegan hasta T00012.
create sequence Seq_Turista
    as int
    start with 13
    increment by 1
    minvalue 1
    no cycle
    no cache;
go

-- ---------------------------------------------------------------------
-- Tablas base
-- ---------------------------------------------------------------------
create table Sucursal
(
    Cod_Sucursal char(4)      not null,
    Nombre       nvarchar(40) not null,
    Direccion    nvarchar(60) not null,
    Ciudad       nvarchar(30) not null,
    Telefono     varchar(15)  null,
    primary key (Cod_Sucursal)
);

create table Hotel
(
    Cod_Hotel               char(4)       not null,
    Nombre                  nvarchar(50)  not null,
    Direccion               nvarchar(60)  not null,
    Ciudad                  nvarchar(30)  not null,
    Telefono                varchar(15)   null,
    Estrellas               tinyint       not null,
    Descripcion             nvarchar(200) null,
    Imagen_URL              varchar(300)  null,
    Tarifa_Media_Pension    money         not null,   -- precio por noche en Bs
    Tarifa_Pension_Completa money         not null,   -- precio por noche en Bs
    Plazas_Disp             int           not null,
    primary key (Cod_Hotel),
    constraint ck_Hotel_Estrellas check (Estrellas between 1 and 5),
    constraint ck_Hotel_Tarifas   check (Tarifa_Media_Pension > 0 and Tarifa_Pension_Completa > 0),
    constraint ck_Hotel_Plazas    check (Plazas_Disp >= 0)
);

create table Vuelo
(
    Nro_Vuelo      char(6)      not null,
    Aerolinea      nvarchar(30) not null,
    Fecha_Hora     datetime     not null,
    Origen         nvarchar(30) not null,
    Destino        nvarchar(30) not null,
    Plazas_Totales int          not null,
    Plazas_Turista int          not null,    -- las de primera son Plazas_Totales - Plazas_Turista
    Precio_Turista money        not null,    -- en Bs
    Precio_Primera money        not null,    -- en Bs
    primary key (Nro_Vuelo),
    constraint ck_Vuelo_Plazas  check (Plazas_Totales > 0
                                       and Plazas_Turista >= 0
                                       and Plazas_Turista <= Plazas_Totales),
    constraint ck_Vuelo_Precios check (Precio_Turista > 0 and Precio_Primera > 0),
    constraint ck_Vuelo_Ruta    check (Origen <> Destino)
);

-- ---------------------------------------------------------------------
-- Turista (relación 1:N con Sucursal)
-- ---------------------------------------------------------------------
create table Turista
(
    Cod_Turista  char(6)       not null,
    Nombre       nvarchar(30)  not null,
    Apellidos    nvarchar(40)  not null,
    Direccion    nvarchar(60)  not null,
    Telefono     varchar(15)   null,
    Correo       varchar(100)  not null,
    Cod_Sucursal char(4)       not null,
    primary key (Cod_Turista),
    constraint uq_Turista_Correo unique (Correo),
    -- sin borrado en cascada: no se puede borrar una sucursal que todavía tiene turistas
    foreign key (Cod_Sucursal) references Sucursal (Cod_Sucursal)
    on update cascade
);

-- ---------------------------------------------------------------------
-- Reservas (tablas intermedias de las relaciones N:M)
-- ---------------------------------------------------------------------
create table Viaja
(
    Cod_Turista   char(6)     not null,
    Nro_Vuelo     char(6)     not null,
    Clase         varchar(7)  not null,
    Monto         money       not null,                      -- precio cobrado al reservar
    Estado        varchar(10) not null default 'Confirmada',
    Fecha_Reserva datetime    not null default getdate(),
    primary key (Cod_Turista, Nro_Vuelo),
    -- si se borra el turista se borran sus reservas; un vuelo con reservas no se puede borrar
    foreign key (Cod_Turista) references Turista (Cod_Turista)
    on delete cascade
    on update cascade,
    foreign key (Nro_Vuelo) references Vuelo (Nro_Vuelo)
    on update cascade,
    constraint ck_Viaja_Clase  check (Clase in ('Turista', 'Primera')),
    constraint ck_Viaja_Estado check (Estado in ('Confirmada', 'Cancelada')),
    constraint ck_Viaja_Monto  check (Monto >= 0)
);

create table Hospedaje
(
    Cod_Turista   char(6)     not null,
    Cod_Hotel     char(4)     not null,
    Fecha_Llegada date        not null,
    Regimen       varchar(16) not null,
    Fecha_Partida date        not null,
    Monto         money       not null,                      -- noches x tarifa al reservar
    Estado        varchar(10) not null default 'Confirmada',
    Fecha_Reserva datetime    not null default getdate(),
    primary key (Cod_Turista, Cod_Hotel, Fecha_Llegada),
    foreign key (Cod_Turista) references Turista (Cod_Turista)
    on delete cascade
    on update cascade,
    foreign key (Cod_Hotel) references Hotel (Cod_Hotel)
    on update cascade,
    constraint ck_Hospedaje_Regimen check (Regimen in ('Media pension', 'Pension completa')),
    constraint ck_Hospedaje_Estado  check (Estado in ('Confirmada', 'Cancelada')),
    constraint ck_Hospedaje_Fechas  check (Fecha_Partida > Fecha_Llegada),
    constraint ck_Hospedaje_Monto   check (Monto >= 0)
);
go

-- verificación: deben aparecer las 6 tablas
select name as Tabla from sys.tables order by name;
