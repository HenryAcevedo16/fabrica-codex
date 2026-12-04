// Un plató = un fichero que exporta su declaración. Se prueba solo, sin tocar historia.js:
//   node banco.mjs platos/ejemplo.js            (fotos en fotos-banco/ejemplo/)
//   node banco.mjs platos/ejemplo.js --luz noche
// Convenios: metros, Y arriba, el fondo en −Z y la cámara mirando desde +Z; x a la derecha del plano.
export default {
  luz: { base: 'dia', sol: { az: -40, el: 34 }, niebla: { cerca: 18, lejos: 135, color: '#bddce1' } },
  cielo: { nubes: 7, semilla: 21 },
  suelo: { textura: { tipo: 'hierba', color: '#669553', metros: 5 } },
  fondos: [{ tipo: 'montanas', distancia: 450, alto: 135, base: -8 }, { tipo: 'colinas', distancia: 220, alto: 52, base: -3 }],
  marcas: { centro: [0, 0, 0], puerta: [0, 0, -6] },   // sitios con nombre: valen como `en:` en piezas, actores y efectos
  piezas: [
    ['camino', { en: [0, 0, -4], largo: 26, ancho: 4.3, gira: -7,
      textura: { tipo: 'adoquin', color: '#a99d8a', junta: '#857e77', metros: 1.7 } }],
    ['casa', { en: [-4.25, 0, -7], gira: 11, color: '#ebd2ab', madera: '#654638', tejado: '#a95a47' }],
    ['casa', { en: [4.9, 0, -9.3], gira: -13, pisos: 2, semilla: 4, color: '#e6d8b6', madera: '#52473f', tejado: '#5b7581' }],
    ['casa', { en: [-0.7, 0, -20], gira: 6, pisos: 2, semilla: 9, color: '#d8d6c0', tejado: '#7a8c87' }],
    ['pozo', { en: [3.4, 0, -3.9], tejado: '#77816c' }],
    ['puesto', { en: [-3.9, 0, -3.5], gira: 15, genero: 'fruta', color: '#ba7058', color2: '#f7e6bc' }],
    ['fardo', { en: [-3.2, 0, -2.7], n: 2, color: '#bb9f71' }],
    ['arbol', { en: [5.3, 0, -4.5], alto: 6.5, semilla: 6, color: '#638d59' }],
    ['arbol', { color: '#6b9868', dispersa: { n: 11, zona: [-28, -44, 32, -12], semilla: 3, libre: [[0, -14, 7]], separa: 5 } }],
    ['arbusto', { en: [2.5, 0, 1.5], alto: 0.58, color: '#619265', flores: '#efcf8a' }],
    ['roca', { en: [-2.65, 0, 2.4], tam: 0.42, musgo: true }],
    ['flores', { en: [-2.4, 0, 2.6], ancho: 0.85, colores: ['#ffd482', '#fff0d1', '#d993a2'] }],
    ['hierba', { alto: 0.24, color: '#749c64', dispersa: { n: 12, zona: [-5, -5, 5, 4], semilla: 11, libre: [[0, 0, 2.6], [0.5, -4, 2.5]], separa: 0.55 } }],
  ],
  banco: { centro: [0, 0, -2], amplitud: 13 },  // cómo lo fotografía el banco de pruebas (opcional)
};
