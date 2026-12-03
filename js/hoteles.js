import {getHoteles,getTuristas,crearReserva} from "../api.js";
import {mostrarMensaje,dinero,llenarSelect,llenarTuristas} from "./comun.js";
const $=s=>document.querySelector(s),msg=$("#mensaje"),lista=$("#listaHoteles");
const modal=new bootstrap.Modal($("#modalReservaHotel"));
let hoteles=[];
function tarjeta(h){
 const col=document.createElement("div");col.className="col-md-6 col-xl-4";
 const card=document.createElement("article");card.className="card h-100 overflow-hidden";
 const img=document.createElement("img");img.className="card-img-top";img.alt=h.Nombre;
 img.src=h.Imagen_URL||"";img.onerror=()=>{const ph=document.createElement("div");ph.className="hotel-placeholder";ph.textContent="RED BULL enterprise · Hotel";img.replaceWith(ph)};
 const body=document.createElement("div");body.className="card-body d-flex flex-column";
 const title=document.createElement("h5");title.className="fw-bold";title.textContent=h.Nombre;
 const city=document.createElement("p");city.className="text-secondary mb-2";city.textContent=`${h.Ciudad} · ${"★".repeat(h.Estrellas)}`;
 const desc=document.createElement("p");desc.textContent=h.Descripcion||"Hotel disponible para tu viaje.";desc.className="small";
 const prices=document.createElement("div");prices.className="small mb-3";prices.innerHTML=`<div>Media pensión: <b>${dinero(h.Tarifa_Media_Pension)}</b> / noche</div><div>Pensión completa: <b>${dinero(h.Tarifa_Pension_Completa)}</b> / noche</div><div class="mt-2">Plazas disponibles: <b>${h.Plazas_Disp}</b></div>`;
 const btn=document.createElement("button");btn.className="btn btn-danger mt-auto";btn.textContent="Reservar hospedaje";btn.disabled=h.Plazas_Disp<=0;
 btn.addEventListener("click",()=>{ $("#codHotel").value=h.Cod_Hotel;$("#detalleHotel").textContent=`${h.Cod_Hotel} · ${h.Nombre}`;modal.show()});
 body.append(title,city,desc,prices,btn);card.append(img,body);col.append(card);return col;
}
async function cargar(){
 try{
  hoteles=await getHoteles({ciudad:$("#ciudad").value,estrellasMin:$("#estrellasMin").value,soloDisponibles:$("#soloDisponibles").checked});
  lista.replaceChildren();
  if(!hoteles.length){lista.innerHTML='<div class="col-12"><div class="empty-state">No se encontraron hoteles.</div></div>';return}
  hoteles.forEach(h=>lista.append(tarjeta(h)));
 }catch(e){mostrarMensaje(msg,e.message,"danger")}
}
try{
 const todos=await getHoteles();llenarSelect($("#ciudad"),todos.map(h=>h.Ciudad),"Todas las ciudades");
 const turistas=await getTuristas();llenarTuristas($("#turistaHotel"),turistas);await cargar();
}catch(e){mostrarMensaje(msg,e.message,"danger")}
$("#filtrosHoteles").addEventListener("submit",e=>{e.preventDefault();cargar()});
$("#soloDisponibles").addEventListener("change",cargar);
$("#formReservaHotel").addEventListener("submit",async e=>{
 e.preventDefault();
 try{
  await crearReserva("hotel",{Cod_Turista:$("#turistaHotel").value,Cod_Hotel:$("#codHotel").value,Fecha_Llegada:$("#llegada").value,Fecha_Partida:$("#partida").value,Regimen:$("#regimen").value});
  modal.hide();mostrarMensaje(msg,"Hospedaje reservado correctamente.","success");await cargar();
 }catch(err){mostrarMensaje(msg,err.message,"danger")}
});
