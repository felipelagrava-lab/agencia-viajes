import {getVuelos,getTuristas,crearReserva} from "../api.js";
import {mostrarMensaje,dinero,fecha,llenarSelect,llenarTuristas} from "./comun.js";
const $=s=>document.querySelector(s), msg=$("#mensaje"), lista=$("#listaVuelos");
const modal=new bootstrap.Modal($("#modalReservaVuelo"));
let vuelos=[], turistas=[];
const params=new URLSearchParams(location.search);
["origen","destino","fecha"].forEach(k=>{if(params.has(k))$("#"+k).value=params.get(k)});
function tarjeta(v){
 const card=document.createElement("div");card.className="col-12";
 const row=document.createElement("div");row.className="card p-3";
 const top=document.createElement("div");top.className="d-flex flex-column flex-md-row justify-content-between gap-3";
 const info=document.createElement("div");
 const h=document.createElement("h5");h.className="fw-bold mb-1";h.textContent=`${v.Origen} → ${v.Destino}`;
 const sub=document.createElement("div");sub.className="text-secondary small";sub.textContent=`${v.Nro_Vuelo} · ${v.Aerolinea} · ${fecha(v.Fecha_Hora)}`;
 info.append(h,sub);
 const prices=document.createElement("div");prices.className="text-md-end";
 prices.innerHTML=`<div><b>Turista:</b> ${dinero(v.Precio_Turista)} · ${v.Libres_Turista} libres</div><div><b>Primera:</b> ${dinero(v.Precio_Primera)} · ${v.Libres_Primera} libres</div>`;
 const btn=document.createElement("button");btn.className="btn btn-danger align-self-md-center";btn.textContent="Reservar";
 btn.addEventListener("click",()=>abrirReserva(v));
 top.append(info,prices,btn);row.append(top);card.append(row);return card;
}
function abrirReserva(v){
 $("#nroVuelo").value=v.Nro_Vuelo;$("#detalleVuelo").textContent=`${v.Nro_Vuelo}: ${v.Origen} → ${v.Destino}`;
 $("#claseVuelo").value="Turista";modal.show();
}
async function cargar(){
 try{
  const f={origen:$("#origen").value,destino:$("#destino").value,fecha:$("#fecha").value,soloDisponibles:$("#soloDisponibles").checked};
  vuelos=await getVuelos(f);lista.replaceChildren();
  if(!vuelos.length){lista.innerHTML='<div class="col-12"><div class="empty-state">No se encontraron vuelos con esos filtros.</div></div>';return}
  vuelos.forEach(v=>lista.append(tarjeta(v)));
 }catch(e){mostrarMensaje(msg,e.message,"danger")}
}
$("#filtrosVuelos").addEventListener("submit",e=>{e.preventDefault();cargar()});
$("#soloDisponibles").addEventListener("change",cargar);
try{
 turistas=await getTuristas();llenarTuristas($("#turistaVuelo"),turistas);
 const todos=await getVuelos();llenarSelect($("#origen"),todos.map(v=>v.Origen),"Todos");llenarSelect($("#destino"),todos.map(v=>v.Destino),"Todos");
 // Reaplicar parámetros de la búsqueda inicial después de poblar los selectores.
 ["origen","destino","fecha"].forEach(k=>{if(params.has(k))$("#"+k).value=params.get(k)});
 await cargar();
}catch(e){mostrarMensaje(msg,e.message,"danger")}
$("#formReservaVuelo").addEventListener("submit",async e=>{
 e.preventDefault();
 try{
  await crearReserva("vuelo",{Cod_Turista:$("#turistaVuelo").value,Nro_Vuelo:$("#nroVuelo").value,Clase:$("#claseVuelo").value});
  modal.hide();mostrarMensaje(msg,"Reserva de vuelo confirmada.","success");await cargar();
 }catch(err){mostrarMensaje(msg,err.message,"danger")}
});
