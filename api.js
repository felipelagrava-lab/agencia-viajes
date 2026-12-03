// =====================================================================
// api.js - capa de datos de la Agencia de Viajes
// ---------------------------------------------------------------------
// Toda la web habla SOLO con este archivo. Por ahora los datos salen de
// la carpeta data/ (los .json) y los cambios se guardan en localStorage.
// Cuando exista el backend con SQL Server, se cambia el interior de cada
// función por un fetch() a la API y el HTML/CSS no se toca.
//
// Los nombres de campos son iguales a los de las tablas de SQL Server
// (Cod_Turista, Nro_Vuelo, Plazas_Disp...) y las reglas y mensajes de error
// son los mismos de los procedimientos almacenados (archivo 03 de la base).
//
// Todas las funciones devuelven una Promise (se usan con await) para que
// el cambio a fetch() no obligue a modificar el código que las llama.
// =====================================================================

const CARPETA_DATOS = './data/';
const CLAVE_ALMACEN = 'agenciaViajes.datos.v1';
const ARCHIVOS = ['sucursales', 'hoteles', 'vuelos', 'turistas', 'viajas', 'hospedajes'];
const CLASES = ['Turista', 'Primera'];
const REGIMENES = ['Media pension', 'Pension completa'];

let estado = null; // copia en memoria de todos los datos

// ---------------------------------------------------------------------
// Utilidades internas
// ---------------------------------------------------------------------
function copiar(valor) {
  return JSON.parse(JSON.stringify(valor));
}

function normalizar(texto) {
  // para comparar sin importar mayúsculas ni tildes ("Cochabamba" = "cochabamba")
  return String(texto ?? '')
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

function pad(numero, largo) {
  return String(numero).padStart(largo, '0');
}

function fechaHoy() {
  const ahora = new Date();
  return `${ahora.getFullYear()}-${pad(ahora.getMonth() + 1, 2)}-${pad(ahora.getDate(), 2)}`;
}

function ahoraIso() {
  const ahora = new Date();
  return `${fechaHoy()}T${pad(ahora.getHours(), 2)}:${pad(ahora.getMinutes(), 2)}:${pad(ahora.getSeconds(), 2)}`;
}

function nochesEntre(llegada, partida) {
  const [a1, m1, d1] = llegada.split('-').map(Number);
  const [a2, m2, d2] = partida.split('-').map(Number);
  const milisegundosPorDia = 24 * 60 * 60 * 1000;
  return Math.round((Date.UTC(a2, m2 - 1, d2) - Date.UTC(a1, m1 - 1, d1)) / milisegundosPorDia);
}

function esFechaValida(texto) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(texto ?? '')) return false;
  const [a, m, d] = texto.split('-').map(Number);
  const fecha = new Date(Date.UTC(a, m - 1, d));
  return fecha.getUTCFullYear() === a && fecha.getUTCMonth() === m - 1 && fecha.getUTCDate() === d;
}

function guardarEstado() {
  try {
    localStorage.setItem(CLAVE_ALMACEN, JSON.stringify(estado));
  } catch (error) {
    // si el navegador no deja guardar (modo privado, cupo lleno) la web sigue
    // funcionando con los datos en memoria, solo que no se conservan al recargar
    console.warn('No se pudo guardar en localStorage:', error.message);
  }
}

async function cargarEstado() {
  if (estado) return estado;

  try {
    const guardado = localStorage.getItem(CLAVE_ALMACEN);
    if (guardado) {
      estado = JSON.parse(guardado);
      return estado;
    }
  } catch (error) {
    // localStorage no disponible o con datos dañados: se vuelve a cargar desde los json
  }

  const nuevo = {};
  for (const nombre of ARCHIVOS) {
    const respuesta = await fetch(CARPETA_DATOS + nombre + '.json');
    if (!respuesta.ok) {
      throw new Error(`No se pudo cargar ${nombre}.json (revisa que la carpeta data/ esté publicada).`);
    }
    nuevo[nombre] = await respuesta.json();
  }
  const mayorCodigo = Math.max(...nuevo.turistas.map((t) => Number(t.Cod_Turista.slice(1))));
  nuevo.contadorTurista = mayorCodigo + 1; // equivale a la secuencia Seq_Turista de SQL Server
  estado = nuevo;
  guardarEstado();
  return estado;
}

function ocupadasVuelo(datos, nroVuelo, clase) {
  return datos.viajas.filter(
    (v) => v.Nro_Vuelo === nroVuelo && v.Clase === clase && v.Estado === 'Confirmada'
  ).length;
}

function conDisponibilidad(datos, vuelo) {
  // equivale a la vista vw_VuelosDisponibles
  const plazasPrimera = vuelo.Plazas_Totales - vuelo.Plazas_Turista;
  return {
    ...vuelo,
    Libres_Turista: vuelo.Plazas_Turista - ocupadasVuelo(datos, vuelo.Nro_Vuelo, 'Turista'),
    Libres_Primera: plazasPrimera - ocupadasVuelo(datos, vuelo.Nro_Vuelo, 'Primera'),
  };
}

// ---------------------------------------------------------------------
// Consultas
// ---------------------------------------------------------------------
export async function getSucursales() {
  const datos = await cargarEstado();
  return copiar(datos.sucursales);
}

// filtros opcionales: { origen, destino, fecha: 'AAAA-MM-DD', clase, soloDisponibles }
export async function getVuelos(filtros = {}) {
  const datos = await cargarEstado();
  let lista = datos.vuelos.map((vuelo) => conDisponibilidad(datos, vuelo));

  if (filtros.origen) {
    lista = lista.filter((v) => normalizar(v.Origen) === normalizar(filtros.origen));
  }
  if (filtros.destino) {
    lista = lista.filter((v) => normalizar(v.Destino) === normalizar(filtros.destino));
  }
  if (filtros.fecha) {
    lista = lista.filter((v) => v.Fecha_Hora.slice(0, 10) === filtros.fecha);
  }
  if (filtros.soloDisponibles) {
    const clase = filtros.clase;
    lista = lista.filter((v) => {
      if (clase === 'Turista') return v.Libres_Turista > 0;
      if (clase === 'Primera') return v.Libres_Primera > 0;
      return v.Libres_Turista > 0 || v.Libres_Primera > 0;
    });
  }
  lista.sort((a, b) => a.Fecha_Hora.localeCompare(b.Fecha_Hora));
  return copiar(lista);
}

// filtros opcionales: { ciudad, estrellasMin, soloDisponibles }
export async function getHoteles(filtros = {}) {
  const datos = await cargarEstado();
  let lista = [...datos.hoteles];

  if (filtros.ciudad) {
    lista = lista.filter((h) => normalizar(h.Ciudad) === normalizar(filtros.ciudad));
  }
  if (filtros.estrellasMin) {
    lista = lista.filter((h) => h.Estrellas >= Number(filtros.estrellasMin));
  }
  if (filtros.soloDisponibles) {
    lista = lista.filter((h) => h.Plazas_Disp > 0);
  }
  lista.sort((a, b) => a.Cod_Hotel.localeCompare(b.Cod_Hotel));
  return copiar(lista);
}

// equivale a la vista vw_ReservasTurista (vuelos y hoteles en una sola lista)
export async function getReservas(codTurista) {
  const datos = await cargarEstado();
  const reservas = [];

  for (const viaje of datos.viajas.filter((v) => v.Cod_Turista === codTurista)) {
    const vuelo = datos.vuelos.find((f) => f.Nro_Vuelo === viaje.Nro_Vuelo);
    reservas.push({
      Cod_Turista: viaje.Cod_Turista,
      Tipo: 'Vuelo',
      Referencia: viaje.Nro_Vuelo,
      Detalle: `${vuelo.Origen} - ${vuelo.Destino}`,
      Fecha_Reserva: viaje.Fecha_Reserva,
      Fecha_Inicio: vuelo.Fecha_Hora,
      Fecha_Fin: null,
      Opcion: viaje.Clase,
      Monto: viaje.Monto,
      Estado: viaje.Estado,
    });
  }

  for (const estadia of datos.hospedajes.filter((h) => h.Cod_Turista === codTurista)) {
    const hotel = datos.hoteles.find((h) => h.Cod_Hotel === estadia.Cod_Hotel);
    reservas.push({
      Cod_Turista: estadia.Cod_Turista,
      Tipo: 'Hotel',
      Referencia: estadia.Cod_Hotel,
      Detalle: hotel.Nombre,
      Fecha_Reserva: estadia.Fecha_Reserva,
      Fecha_Inicio: estadia.Fecha_Llegada,
      Fecha_Fin: estadia.Fecha_Partida,
      Opcion: estadia.Regimen,
      Monto: estadia.Monto,
      Estado: estadia.Estado,
    });
  }

  reservas.sort((a, b) => a.Fecha_Inicio.localeCompare(b.Fecha_Inicio));
  return copiar(reservas);
}

// ---------------------------------------------------------------------
// Operaciones (equivalen a los procedimientos sp_... de SQL Server)
// ---------------------------------------------------------------------

// datos: { Nombre, Apellidos, Direccion, Telefono (opcional), Correo, Cod_Sucursal }
export async function registrarTurista(datosTurista) {
  const datos = await cargarEstado();
  const { Nombre, Apellidos, Direccion, Telefono, Correo, Cod_Sucursal } = datosTurista ?? {};

  for (const [campo, valor] of [['Nombre', Nombre], ['Apellidos', Apellidos], ['Direccion', Direccion], ['Correo', Correo]]) {
    if (!String(valor ?? '').trim()) throw new Error(`El campo ${campo} es obligatorio.`);
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(Correo.trim())) {
    throw new Error('El correo no tiene un formato válido.');
  }
  if (!datos.sucursales.some((s) => s.Cod_Sucursal === Cod_Sucursal)) {
    throw new Error('La sucursal indicada no existe.');
  }
  if (datos.turistas.some((t) => normalizar(t.Correo) === normalizar(Correo))) {
    throw new Error('Ya existe un turista registrado con ese correo.');
  }

  const codigo = 'T' + pad(datos.contadorTurista, 5);
  datos.contadorTurista += 1;
  const turista = {
    Cod_Turista: codigo,
    Nombre: Nombre.trim(),
    Apellidos: Apellidos.trim(),
    Direccion: Direccion.trim(),
    Telefono: String(Telefono ?? '').trim() || null,
    Correo: Correo.trim(),
    Cod_Sucursal,
  };
  datos.turistas.push(turista);
  guardarEstado();
  return copiar(turista);
}

export async function crearReservaVuelo(codTurista, nroVuelo, clase) {
  const datos = await cargarEstado();

  if (!datos.turistas.some((t) => t.Cod_Turista === codTurista)) {
    throw new Error('El turista indicado no existe.');
  }
  if (!CLASES.includes(clase)) {
    throw new Error('La clase debe ser Turista o Primera.');
  }
  const vuelo = datos.vuelos.find((v) => v.Nro_Vuelo === nroVuelo);
  if (!vuelo) {
    throw new Error('El vuelo indicado no existe.');
  }
  if (new Date(vuelo.Fecha_Hora) < new Date()) {
    throw new Error('El vuelo ya salió.');
  }

  const previa = datos.viajas.find((v) => v.Cod_Turista === codTurista && v.Nro_Vuelo === nroVuelo);
  if (previa && previa.Estado === 'Confirmada') {
    throw new Error('El turista ya tiene una reserva confirmada en ese vuelo.');
  }

  const capacidad = clase === 'Turista' ? vuelo.Plazas_Turista : vuelo.Plazas_Totales - vuelo.Plazas_Turista;
  if (ocupadasVuelo(datos, nroVuelo, clase) >= capacidad) {
    throw new Error('No quedan plazas disponibles en esa clase.');
  }

  const precio = clase === 'Turista' ? vuelo.Precio_Turista : vuelo.Precio_Primera;
  if (previa) {
    // estaba cancelada: se reactiva, igual que en el procedimiento de SQL Server
    previa.Clase = clase;
    previa.Monto = precio;
    previa.Estado = 'Confirmada';
    previa.Fecha_Reserva = ahoraIso();
  } else {
    datos.viajas.push({
      Cod_Turista: codTurista,
      Nro_Vuelo: nroVuelo,
      Clase: clase,
      Monto: precio,
      Estado: 'Confirmada',
      Fecha_Reserva: ahoraIso(),
    });
  }
  guardarEstado();
  return { Cod_Turista: codTurista, Nro_Vuelo: nroVuelo, Clase: clase, Monto: precio, Estado: 'Confirmada' };
}

// fechas en formato 'AAAA-MM-DD'
export async function crearReservaHotel(codTurista, codHotel, fechaLlegada, fechaPartida, regimen) {
  const datos = await cargarEstado();

  if (!datos.turistas.some((t) => t.Cod_Turista === codTurista)) {
    throw new Error('El turista indicado no existe.');
  }
  if (!REGIMENES.includes(regimen)) {
    throw new Error('El régimen debe ser Media pension o Pension completa.');
  }
  if (!esFechaValida(fechaLlegada) || !esFechaValida(fechaPartida)) {
    throw new Error('Las fechas deben tener el formato AAAA-MM-DD.');
  }
  if (fechaPartida <= fechaLlegada) {
    throw new Error('La fecha de partida debe ser posterior a la de llegada.');
  }
  if (fechaLlegada < fechaHoy()) {
    throw new Error('La fecha de llegada no puede ser anterior a hoy.');
  }
  const hotel = datos.hoteles.find((h) => h.Cod_Hotel === codHotel);
  if (!hotel) {
    throw new Error('El hotel indicado no existe.');
  }

  const previa = datos.hospedajes.find(
    (h) => h.Cod_Turista === codTurista && h.Cod_Hotel === codHotel && h.Fecha_Llegada === fechaLlegada
  );
  if (previa && previa.Estado === 'Confirmada') {
    throw new Error('El turista ya tiene una reserva confirmada en ese hotel para esa fecha de llegada.');
  }
  if (hotel.Plazas_Disp <= 0) {
    throw new Error('No quedan plazas disponibles en el hotel.');
  }

  const noches = nochesEntre(fechaLlegada, fechaPartida);
  const tarifa = regimen === 'Media pension' ? hotel.Tarifa_Media_Pension : hotel.Tarifa_Pension_Completa;
  const monto = noches * tarifa;

  if (previa) {
    previa.Regimen = regimen;
    previa.Fecha_Partida = fechaPartida;
    previa.Monto = monto;
    previa.Estado = 'Confirmada';
    previa.Fecha_Reserva = ahoraIso();
  } else {
    datos.hospedajes.push({
      Cod_Turista: codTurista,
      Cod_Hotel: codHotel,
      Fecha_Llegada: fechaLlegada,
      Regimen: regimen,
      Fecha_Partida: fechaPartida,
      Monto: monto,
      Estado: 'Confirmada',
      Fecha_Reserva: ahoraIso(),
    });
  }
  hotel.Plazas_Disp -= 1;
  guardarEstado();
  return {
    Cod_Turista: codTurista,
    Cod_Hotel: codHotel,
    Fecha_Llegada: fechaLlegada,
    Fecha_Partida: fechaPartida,
    Regimen: regimen,
    Noches: noches,
    Monto: monto,
    Estado: 'Confirmada',
  };
}

// atajo para la web: tipo = 'vuelo' o 'hotel'
//   crearReserva('vuelo', { Cod_Turista, Nro_Vuelo, Clase })
//   crearReserva('hotel', { Cod_Turista, Cod_Hotel, Fecha_Llegada, Fecha_Partida, Regimen })
export async function crearReserva(tipo, d) {
  if (tipo === 'vuelo') {
    return crearReservaVuelo(d.Cod_Turista, d.Nro_Vuelo, d.Clase);
  }
  if (tipo === 'hotel') {
    return crearReservaHotel(d.Cod_Turista, d.Cod_Hotel, d.Fecha_Llegada, d.Fecha_Partida, d.Regimen);
  }
  throw new Error("El tipo de reserva debe ser 'vuelo' o 'hotel'.");
}

export async function cancelarReservaVuelo(codTurista, nroVuelo) {
  const datos = await cargarEstado();
  const viaje = datos.viajas.find(
    (v) => v.Cod_Turista === codTurista && v.Nro_Vuelo === nroVuelo && v.Estado === 'Confirmada'
  );
  if (!viaje) {
    throw new Error('No existe una reserva confirmada para cancelar.');
  }
  viaje.Estado = 'Cancelada';
  guardarEstado();
  return { Cod_Turista: codTurista, Nro_Vuelo: nroVuelo, Estado: 'Cancelada' };
}

export async function cancelarReservaHotel(codTurista, codHotel, fechaLlegada) {
  const datos = await cargarEstado();
  const estadia = datos.hospedajes.find(
    (h) =>
      h.Cod_Turista === codTurista &&
      h.Cod_Hotel === codHotel &&
      h.Fecha_Llegada === fechaLlegada &&
      h.Estado === 'Confirmada'
  );
  if (!estadia) {
    throw new Error('No existe una reserva confirmada para cancelar.');
  }
  estadia.Estado = 'Cancelada';
  const hotel = datos.hoteles.find((h) => h.Cod_Hotel === codHotel);
  hotel.Plazas_Disp += 1; // la plaza vuelve a quedar libre
  guardarEstado();
  return { Cod_Turista: codTurista, Cod_Hotel: codHotel, Fecha_Llegada: fechaLlegada, Estado: 'Cancelada' };
}

// borra lo guardado en el navegador y vuelve a los datos originales de data/
export async function reiniciarDatos() {
  try {
    localStorage.removeItem(CLAVE_ALMACEN);
  } catch (error) {
    // nada que borrar si localStorage no está disponible
  }
  estado = null;
  await cargarEstado();
}
