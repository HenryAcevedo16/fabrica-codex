import * as THREE from './tres.js';

function visible(objeto) {
  for (let nodo = objeto; nodo; nodo = nodo.parent) if (!nodo.visible) return false;
  return true;
}

/** Revisa la cámara, las cabezas y los puntos clave de las piezas. */
export function revisarPlano(cam, reparto, nombres, conf, piezas) {
  const avisos = [];
  const cajas = Object.entries(conf.solidos || {}).flatMap(([id, { min, max, pieza }]) => {
    const caja = new THREE.Box3(new THREE.Vector3().fromArray(min), new THREE.Vector3().fromArray(max));
    if (!pieza) return [{ id, caja, inversa: null }];
    const objeto = piezas[pieza];
    if (!objeto) throw new Error(`revisión de encuadre: no existe la pieza «${pieza}»`);
    if (!visible(objeto)) return [];
    objeto.updateWorldMatrix(true, false);
    return [{ id, caja, pieza, inversa: objeto.matrixWorld.clone().invert() }];
  });
  const local = (v, inversa) => inversa ? v.clone().applyMatrix4(inversa) : v;
  const margen = conf.margen ?? 0.02;
  const fuera = (punto) => {
    const v = punto.clone().project(cam);
    return Math.abs(v.x) > 1 - margen || Math.abs(v.y) > 1 - margen || v.z < -1 || v.z > 1;
  };
  const tapa = (punto, { caja, inversa }) => {
    const origen = local(cam.position, inversa);
    const direccion = local(punto, inversa).clone().sub(origen);
    const distancia = direccion.length();
    if (!distancia) return false;
    const cruce = new THREE.Ray(origen, direccion.normalize()).intersectBox(caja, new THREE.Vector3());
    return cruce !== null && cruce.distanceTo(origen) < distancia;
  };
  for (const { id, caja, inversa } of cajas) {
    if (caja.containsPoint(local(cam.position, inversa))) avisos.push({ tipo: 'camara_en_solido', solido: id });
  }
  for (const nombre of conf.actores ?? nombres) {
    const actor = reparto[nombre];
    if (!actor?.grupo.visible || !nombres.includes(nombre)) continue;
    const ojos = actor.ancla('ojos');
    if (!conf.permitirRecorte?.includes(nombre)
        && (fuera(ojos) || ['tope', 'sienIzq', 'sienDer'].some((punto) => fuera(actor.ancla(punto))))) {
      avisos.push({ tipo: 'cabeza_recortada', actor: nombre });
    }
    if (fuera(ojos)) continue;
    for (const solido of cajas) {
      if (tapa(ojos, solido)) avisos.push({ tipo: 'rostro_tapado', actor: nombre, solido: solido.id });
    }
  }
  for (const [pieza, coordenadas] of Object.entries(conf.puntosPieza ?? {})) {
    const objeto = piezas[pieza];
    if (!objeto) throw new Error(`revisión de encuadre: no existe la pieza «${pieza}»`);
    if (!visible(objeto)) {
      avisos.push({ tipo: 'pieza_oculta', pieza });
      continue;
    }
    objeto.updateWorldMatrix(true, false);
    const puntos = coordenadas.map((punto) => new THREE.Vector3().fromArray(punto).applyMatrix4(objeto.matrixWorld));
    const encuadrados = puntos.filter((punto) => !fuera(punto));
    if (encuadrados.length !== puntos.length) avisos.push({ tipo: 'pieza_recortada', pieza });
    for (const solido of cajas) {
      if (solido.pieza !== pieza && encuadrados.some((punto) => tapa(punto, solido))) {
        avisos.push({ tipo: 'pieza_tapada', pieza, solido: solido.id });
      }
    }
  }
  return avisos;
}
