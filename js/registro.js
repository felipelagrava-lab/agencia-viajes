import {getSucursales,registrarTurista} from "../api.js";
import {mostrarMensaje} from "./comun.js";
const $=s=>document.querySelector(s),form=$("#formRegistro"),msg=$("#mensaje"),select=$("#Cod_Sucursal");
try{
 const sucursales=await getSucursales();
 select.innerHTML='<option value="">Selecciona una sucursal</option>';
 sucursales.forEach(s=>{const o=document.createElement("option");o.value=s.Cod_Sucursal;o.textContent=`${s.Cod_Sucursal} — ${s.Nombre} (${s.Ciudad})`;select.append(o)});
}catch(e){mostrarMensaje(msg,e.message,"danger")}
form.addEventListener("submit",async e=>{
 e.preventDefault();
 const datos={Nombre:$("#Nombre").value,Apellidos:$("#Apellidos").value,Direccion:$("#Direccion").value,Telefono:$("#Telefono").value,Correo:$("#Correo").value,Cod_Sucursal:select.value};
 try{
  const nuevo=await registrarTurista(datos);
  mostrarMensaje(msg,`Registro exitoso. Tu código de turista es ${nuevo.Cod_Turista}.`,"success");form.reset();
 }catch(err){mostrarMensaje(msg,err.message,"danger")}
});
