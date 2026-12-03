import {getTuristas,getReservas,cancelarReservaVuelo,cancelarReservaHotel,reiniciarDatos} from "../api.js";
import {mostrarMensaje,dinero,fecha,llenarTuristas} from "./comun.js";
const $=s=>document.querySelector(s),msg=$("#mensaje"),lista=$("#listaReservas"),select=$("#codTurista");
let turistas=[];
function crearTarjeta(r){
 const col=document.createElement("div");col.className="col-12";
 const card=document.createElement("div");card.className="card p-3";
 const top=document.createElement("div");top.className="d-flex flex-column flex-md-row justify-content-between gap-3";
 const info=document.createElement("div"),h=document.createElement("h5");h.className="fw-bold";h.textContent=`${r.Tipo}: ${r.Detalle}`;
 const detail=document.createElement("div");detail.className="small text-secondary";detail.textContent=`Referencia: ${r.Referencia} · Reserva: ${fecha(r.Fecha_Reserva)} · Inicio: ${fecha(r.Fecha_Inicio)}${r.Fecha_Fin?` · Fin: ${fecha(r.Fecha_Fin)}`:""}`;
 const option=document.createElement("div");option.className="small";option.textContent=`Opción: ${r.Opcion} · Monto: ${dinero(r.Monto)}`;
 const state=document.createElement("span");state.className=`badge ${r.Estado==="Confirmada"?"text-bg-success":"text-bg-secondary"}`;state.textContent=r.Estado;
 info.append(h,detail,option,state);
 const btn=document.createElement("button");btn.className="btn btn-outline-danger align-self-start";btn.textContent="Cancelar reserva";btn.disabled=r.Estado!=="Confirmada";
 btn.addEventListener("click",async()=>{
  if(!confirm("¿Seguro que deseas cancelar esta reserva?"))return;
  try{
   if(r.Tipo==="Vuelo")await cancelarReservaVuelo(r.Cod_Turista,r.Referencia);
   else await cancelarReservaHotel(r.Cod_Turista,r.Referencia,r.Fecha_Inicio);
   mostrarMensaje(msg,"Reserva cancelada correctamente.","success");await cargar();
  }catch(e){mostrarMensaje(msg,e.message,"danger")}
 });
 top.append(info,btn);card.append(top);col.append(card);return col;
}
async function cargar(){
 lista.replaceChildren();
 if(!select.value){lista.innerHTML='<div class="empty-state">Selecciona un turista para consultar sus reservas.</div>';return}
 try{
  const reservas=await getReservas(select.value);
  if(!reservas.length){lista.innerHTML='<div class="empty-state">Este turista todavía no tiene reservas.</div>';return}
  reservas.forEach(r=>lista.append(crearTarjeta(r)));
 }catch(e){mostrarMensaje(msg,e.message,"danger")}
}
try{turistas=await getTuristas();llenarTuristas(select,turistas);select.addEventListener("change",cargar);await cargar()}
catch(e){mostrarMensaje(msg,e.message,"danger")}
$("#btnReiniciar").addEventListener("click",async()=>{
 if(!confirm("Esto borrará los cambios guardados en este navegador y recuperará los datos iniciales. ¿Continuar?"))return;
 try{await reiniciarDatos();mostrarMensaje(msg,"Datos iniciales restaurados.","success");turistas=await getTuristas();llenarTuristas(select,turistas);await cargar()}
 catch(e){mostrarMensaje(msg,e.message,"danger")}
});
