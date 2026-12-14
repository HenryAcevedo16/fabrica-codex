import assert from 'node:assert/strict';
import test from 'node:test';
import * as THREE from '../src/tres.js';
import { revisarPlano } from '../src/encuadre.js';

function escena() {
  const cam = new THREE.PerspectiveCamera(55, 9 / 16, 0.1, 20);
  cam.position.z = 4;
  cam.lookAt(0, 0, 0);
  cam.updateMatrixWorld();
  const soporte = new THREE.Group();
  const consola = new THREE.Group();
  soporte.add(consola);
  const puntosPieza = { consola: [[-0.3, 0, 0], [0.3, 0, 0]] };
  const revisar = (extras = {}) => revisarPlano(cam, {}, [], { puntosPieza, ...extras }, { consola });
  return { cam, consola, soporte, revisar };
}

test('comprueba los puntos de la pieza en el encuadre tras aplicar sus transformaciones', () => {
  const { consola, soporte, revisar } = escena();
  assert.deepEqual(revisar(), []);
  soporte.position.x = 2;
  soporte.scale.setScalar(2);
  consola.rotation.z = Math.PI / 2;
  assert.deepEqual(revisar(), [{ tipo: 'pieza_recortada', pieza: 'consola' }]);
  soporte.position.x = 0;
  assert.deepEqual(revisar(), []);
});

test('avisa si un antecesor oculta la pieza o si falta el identificador', () => {
  const { soporte, revisar } = escena();
  soporte.visible = false;
  assert.deepEqual(revisar(), [{ tipo: 'pieza_oculta', pieza: 'consola' }]);
  assert.throws(() => revisar({ puntosPieza: { faltante: [[0, 0, 0]] } }), /faltante/);
});

test('detecta la oclusión de un detalle y evita que la pieza se tape a sí misma', () => {
  const { revisar } = escena();
  const caja = { min: [0.1, -0.2, 1], max: [0.4, 0.2, 1.4] };
  assert.deepEqual(revisar({ solidos: { mano: caja } }), [{ tipo: 'pieza_tapada', pieza: 'consola', solido: 'mano' }]);
  assert.deepEqual(revisar({ solidos: { bisel: { ...caja, pieza: 'consola' } } }), []);
});

test('conserva los avisos de rostro y de cámara dentro de un sólido', () => {
  const { cam } = escena();
  const grupo = new THREE.Group();
  const reparto = { ana: { grupo, ancla: () => grupo.position.clone() } };
  const muro = { min: [-1, -1, 1], max: [1, 1, 2] };
  const pared = { min: [-1, -1, 3.9], max: [1, 1, 4.1] };
  const avisos = revisarPlano(cam, reparto, ['ana'], { solidos: { muro, pared } }, {});
  assert.ok(avisos.some((aviso) => aviso.tipo === 'rostro_tapado' && aviso.solido === 'muro'));
  assert.ok(avisos.some((aviso) => aviso.tipo === 'camara_en_solido' && aviso.solido === 'pared'));
});
