export function mostrarMensaje(elemento, texto, tipo="success"){
  elemento.innerHTML = `<div class="alert alert-${tipo} alert-dismissible fade show" role="alert"></div>`;
  elemento.firstElementChild.textContent = texto;
  const boton = document.createElement("button");
  boton.type="button"; boton.className="btn-close"; boton.dataset.bsDismiss="alert"; boton.setAttribute("aria-label","Cerrar");
  elemento.firstElementChild.append(boton);
}
export const dinero = valor => new Intl.NumberFormat("es-BO",{style:"currency",currency:"BOB",maximumFractionDigits:0}).format(Number(valor||0));
export const fecha = valor => valor ? new Date(valor.length===10 ? `${valor}T12:00:00` : valor).toLocaleString("es-BO",{dateStyle:"medium",timeStyle: valor.length>10 ? "short":undefined}) : "—";
export function llenarSelect(select, valores, textoInicial){
  select.innerHTML="";
  const inicial=document.createElement("option"); inicial.value=""; inicial.textContent=textoInicial; select.append(inicial);
  [...new Set(valores.filter(Boolean))].sort().forEach(v=>{const o=document.createElement("option");o.value=v;o.textContent=v;select.append(o)});
}
export function llenarTuristas(select, turistas){
  select.innerHTML='<option value="">Selecciona un turista</option>';
  turistas.forEach(t=>{const o=document.createElement("option");o.value=t.Cod_Turista;o.textContent=`${t.Cod_Turista} — ${t.Nombre} ${t.Apellidos}`;select.append(o)});
}
