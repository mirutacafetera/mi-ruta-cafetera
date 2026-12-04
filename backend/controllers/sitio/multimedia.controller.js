const mongoose = require('mongoose');

const SitioTuristico = require('../../models/admin/sitio');
const Actividad = require('../../models/sitio/actividad');
const Contenido = require('../../models/sitio/contenido');
const Producto = require('../../models/sitio/producto');
const Multimedia = require('../../models/sitio/multimedia');

// ======================================================
// OBTENER TODAS LAS IMÁGENES DEL SITIO
// ======================================================

const obtenerMultimedia = async (req, res) => {
  try {
    const sitioId = String(req.params.id || '');
    const sitioSesion = String(req.usuario?.sitioId || '');

    if (!mongoose.Types.ObjectId.isValid(sitioId)) {
      return res.status(400).json({
        mensaje: 'El ID del sitio no es válido.',
      });
    }

    if (!sitioSesion || sitioSesion !== sitioId) {
      return res.status(403).json({
        mensaje: 'No tienes permiso para consultar esta galería.',
      });
    }

    const sitio = await SitioTuristico.findById(sitioId)
      .select('_id nombre imagen imagenes')
      .lean();

    if (!sitio) {
      return res.status(404).json({
        mensaje: 'El sitio turístico no existe.',
      });
    }

    const [actividades, contenidos, productos, multimedia] =
      await Promise.all([
        Actividad.find({ sitio: sitioId })
          .select('_id nombre imagenPrincipal imagenes')
          .lean(),

        Contenido.find({ sitio: sitioId })
          .lean(),

        Producto.find({ sitio: sitioId })
          .select('_id nombre imagenPrincipal imagenes')
          .lean(),

        Multimedia.find({ sitio: sitioId, activo: true })
          .lean(),
      ]);

    const imagenes = [];
    const urlsRegistradas = new Set();

    const agregarImagen = ({
      url,
      titulo,
      descripcion = '',
      origen,
      origenId,
    }) => {
      if (typeof url !== 'string') return;

      const urlLimpia = url.trim();

      if (
        !urlLimpia ||
        urlsRegistradas.has(urlLimpia) ||
        !/^https?:\/\//i.test(urlLimpia)
      ) {
        return;
      }

      urlsRegistradas.add(urlLimpia);

      imagenes.push({
        id: `${origenId || sitioId}_${imagenes.length}`,
        tipo: 'imagen',
        titulo: titulo || 'Fotografía',
        descripcion: descripcion || '',
        url: urlLimpia,
        idioma: 'es',
        activo: true,
        origen,
        origenId: String(origenId || sitioId),
      });
    };

    // SITIO
    agregarImagen({
      url: sitio.imagen,
      titulo: `${sitio.nombre} · Imagen principal`,
      origen: 'Sitio turístico',
      origenId: sitio._id,
    });

    for (const url of sitio.imagenes || []) {
      agregarImagen({
        url,
        titulo: `${sitio.nombre} · Galería del sitio`,
        origen: 'Sitio turístico',
        origenId: sitio._id,
      });
    }

    // ACTIVIDADES
    for (const actividad of actividades) {
      agregarImagen({
        url: actividad.imagenPrincipal,
        titulo: `${actividad.nombre} · Imagen principal`,
        origen: 'Actividad',
        origenId: actividad._id,
      });

      for (const url of actividad.imagenes || []) {
        agregarImagen({
          url,
          titulo: actividad.nombre,
          origen: 'Actividad',
          origenId: actividad._id,
        });
      }
    }

    // CONTENIDOS
    for (const contenido of contenidos) {
      agregarImagen({
        url: contenido.imagenPrincipal,
        titulo: contenido.titulo,
        descripcion: contenido.descripcion,
        origen: 'Historia y contenido',
        origenId: contenido._id,
      });

      for (const url of contenido.imagenes || []) {
        agregarImagen({
          url,
          titulo: contenido.titulo,
          descripcion: contenido.descripcion,
          origen: 'Historia y contenido',
          origenId: contenido._id,
        });
      }
    }

    // PRODUCTOS
    for (const producto of productos) {
      agregarImagen({
        url: producto.imagenPrincipal,
        titulo: `${producto.nombre} · Imagen principal`,
        origen: 'Producto',
        origenId: producto._id,
      });

      for (const url of producto.imagenes || []) {
        agregarImagen({
          url,
          titulo: producto.nombre,
          origen: 'Producto',
          origenId: producto._id,
        });
      }
    }

    // MULTIMEDIA INDEPENDIENTE
    for (const item of multimedia) {
      agregarImagen({
        url: item.url,
        titulo: item.titulo,
        descripcion: item.descripcion,
        origen: 'Multimedia',
        origenId: item._id,
      });
    }

    return res.status(200).json(imagenes);
  } catch (error) {
    console.error('Error al obtener la galería:', error);

    return res.status(500).json({
      mensaje: 'No fue posible obtener la galería.',
    });
  }
};

// ======================================================
// SUBIR IMAGEN A CLOUDINARY Y GUARDAR EN MONGODB
// ======================================================

const subirImagen = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        mensaje: 'Debes seleccionar una imagen.',
      });
    }

    const sitioId = req.usuario?.sitioId;

    if (!sitioId) {
      return res.status(403).json({
        mensaje: 'La cuenta no tiene un sitio turístico asociado.',
      });
    }

    if (!req.file.path) {
      return res.status(500).json({
        mensaje: 'Cloudinary no devolvió la URL de la imagen.',
      });
    }

    const sitioExiste = await SitioTuristico.exists({
      _id: sitioId,
    });

    if (!sitioExiste) {
      return res.status(404).json({
        mensaje: 'El sitio turístico no existe.',
      });
    }

    const multimedia = await Multimedia.create({
      sitio: sitioId,
      tipo: 'imagen',
      titulo:
      req.body.titulo?.trim() ||
      req.file.originalname ||
      'Fotografía',
      descripcion: req.body.descripcion?.trim() || '',
      url: req.file.path,
      idioma: req.body.idioma?.trim() || 'es',
      activo: true,
    });

    return res.status(201).json({
      mensaje: 'Imagen subida correctamente.',
      multimedia,
    });
  } catch (error) {
    console.error('Error al subir imagen:', error);

    return res.status(500).json({
      mensaje: 'Error al subir la imagen.',
      error: error.message,
    });
  }
};

// ======================================================
// ACTUALIZAR MULTIMEDIA
// ======================================================

const actualizarMultimedia = async (req, res) => {
  try {
    const multimedia = await Multimedia.findOne({
      _id: req.params.id,
      sitio: req.usuario.sitioId,
    });

    if (!multimedia) {
      return res.status(404).json({
        mensaje: 'Multimedia no encontrada o no pertenece a este sitio.',
      });
    }

    if (req.body.titulo !== undefined) {
      multimedia.titulo = req.body.titulo;
    }

    if (req.body.descripcion !== undefined) {
      multimedia.descripcion = req.body.descripcion;
    }

    if (req.body.idioma !== undefined) {
      multimedia.idioma = req.body.idioma;
    }

    if (req.body.activo !== undefined) {
      multimedia.activo = req.body.activo;
    }

    await multimedia.save();

    return res.status(200).json({
      mensaje: 'Multimedia actualizada correctamente.',
      multimedia,
    });
  } catch (error) {
    console.error('Error al actualizar multimedia:', error);

    return res.status(500).json({
      mensaje: 'Error al actualizar multimedia.',
      error: error.message,
    });
  }
};

const obtenerMultimediaPublica = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        mensaje: 'ID de sitio no válido.',
      });
    }

    const sitioExiste = await SitioTuristico.exists({ _id: id });

    if (!sitioExiste) {
      return res.status(404).json({
        mensaje: 'Sitio turístico no encontrado.',
      });
    }

    const imagenes = await Multimedia.find({
      sitio: id,
      tipo: 'imagen',
      activo: true,
    })
      .select('_id tipo titulo descripcion url idioma activo')
      .sort({ createdAt: -1 })
      .lean();

    return res.status(200).json(
      imagenes.map((imagen) => ({
        id: imagen._id.toString(),
        tipo: imagen.tipo,
        titulo: imagen.titulo,
        descripcion: imagen.descripcion,
        url: imagen.url,
        idioma: imagen.idioma,
        activo: imagen.activo,
      }))
    );
  } catch (error) {
    console.error('Error al obtener multimedia pública:', error);

    return res.status(500).json({
      mensaje: 'Error al obtener las fotografías del sitio.',
    });
  }
};

module.exports = {
  obtenerMultimedia,
  subirImagen,
  actualizarMultimedia,
  obtenerMultimediaPublica,
};