import { getVuelos } from "../api.js";
import { llenarSelect } from "./comun.js";

const form = document.querySelector("#buscadorInicio");

try {
  const vuelos = await getVuelos();
  llenarSelect(
    document.querySelector("#origen"),
    vuelos.map(v => v.Origen),
    "Cualquier origen"
  );
  llenarSelect(
    document.querySelector("#destino"),
    vuelos.map(v => v.Destino),
    "Cualquier destino"
  );
} catch (e) {
  console.error(e);
  alert(e.message);
}

form.addEventListener("submit", e => {
  e.preventDefault();
  const p = new URLSearchParams();
  ["origen", "destino", "fecha"].forEach(id => {
    const v = document.getElementById(id).value;
    if (v) p.set(id, v);
  });
  location.href = `vuelos.html?${p.toString()}`;
});