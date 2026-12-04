// La historia de un corto. La referencia completa está en motor/API.md.
// Fotos:   npx hyperframes@<versión> snapshot . --at 0.5,2.8 --no-end --timeout 90000      (la versión, en version-hyperframes.txt)
// Puerta:  npx hyperframes@<versión> check .
// OJO: la duración del vídeo es el `data-duration` de index.html (HyperFrames la lee del HTML): cámbiala allí.
import { crearCorto } from './motor/src/motor.js';
import ejemplo from './platos/ejemplo.js';

crearCorto({
  duracion: 4,                       // la misma que data-duration
  palabras: './palabras.json',       // [{ i, texto, ini, fin }]: los tiempos de la historia se atan al índice i ('p3', 'p3f', 'p3+0.2')
  platos: { ejemplo },
  reparto: {
    ana: { ropa: { color: '#176ba1', patron: 'chaleco', color2: '#4699b4', cuello: '#f2dfaf', cinturon: '#59413b' }, pelo: 'coleta', colorPelo: '#75452f' },
    luis: { cuerpo: 'tunica', ropa: { color: '#a64542', patron: 'delantal', color2: '#e6b96e', cinturon: '#66413d' }, sombrero: 'gorro', colorSombrero: '#aa4948', colorSombrero2: '#f1d6a0', cejas: 'gruesas' },
  },
  planos: [
    { plato: 'ejemplo', de: 0,
      camara: [
        { a: ['ana', 'luis'], plano: 'entero', lado: -8 },            // la primera clave es la pose inicial
        { t: 'p1', a: 'ana', plano: 'americano', lado: 8, sigue: true, mov: 'suave', dur: 0.65 },
        { t: 'p3', a: ['ana', 'luis'], plano: 'americano', lado: 14, sigue: true, mov: 'suave', dur: 0.65 },
      ],
      actores: {
        ana: { en: [-0.95, 0, 0], mira: 'der', miraA: 'luis', expresion: 'contento', habla: ['p0', 'p4f'],
          acciones: [
            { t: 'p0', agacha: true, pose: 'saludar', durPose: 0.28 },
            { t: 'p1', agacha: false, anda: [-0.65, 0, 0.32], dur: 0.6, pose: 'abajo', durPose: 0.28 },
            { t: 'p3', anda: [0.12, 0, 0.22], dur: 0.72, pose: 'senalar', durPose: 0.31 },
            { t: 'p4f', pose: 'abajo', durPose: 0.3 },
          ] },
        luis: { en: [0.9, 0, 0.2], mira: 'izq', expresion: 'pensativo',
          acciones: [
            { t: 'p4', expresion: 'sorpresa', pose: 'arriba', durPose: 0.22, salta: 0.2, dur: 0.44 },
            { t: 'p4f', pose: 'pensar', durPose: 0.32 },
          ] },
      } },
    { plato: 'ejemplo', de: 'p5', transicion: 'destello',
      camara: [{ a: 'luis', plano: 'primer', lado: -10 }],
      actores: { luis: { en: [0.9, 0, 0.2], mira: 'izq', expresion: 'pillo', pose: 'pensar', habla: true } },
      efectos: [{ tipo: 'interrogacion', sobre: 'luis', t: 'p5' }] },
  ],
});
