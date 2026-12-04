const express = require('express');

const router = express.Router();

const {
  obtenerSitios,
  obtenerSitio,
  buscarSitios,
  filtrarPorCategoria
} = require('../../controllers/usuario/sitios.controller');

const {
  obtenerMultimediaPublica
} = require('../../controllers/sitio/multimedia.controller');

router.get('/', obtenerSitios);

router.get('/buscar', buscarSitios);

router.get('/categoria/:categoriaId', filtrarPorCategoria);

// Fotografías adicionales públicas de un sitio
router.get('/multimedia/:id', obtenerMultimediaPublica);

router.get('/:id', obtenerSitio);

module.exports = router;