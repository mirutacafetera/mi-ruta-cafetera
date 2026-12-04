
const mongoose = require('mongoose');

const SitioTuristico = require('../../models/admin/sitio');
const Actividad = require('../../models/sitio/actividad');
const Contenido = require('../../models/sitio/contenido');
const Producto = require('../../models/sitio/producto');
const Multimedia = require('../../models/sitio/multimedia');
const cloudinary = require('../../config/cloudinary');

// ======================================================
// OBTENER PUBLIC ID DE UNA URL DE CLOUDINARY
// ======================================================

const obtenerPublicIdCloudinary = (url) => {
  try {
    const urlLimpia = new URL(url);
    const partes = urlLimpia.pathname.split('/');

    const indiceUpload = partes.indexOf('upload');

    if (indiceUpload === -1) {
      return null;
    }

    const partesArchivo = partes.slice(indiceUpload + 1);

    // Eliminar versión de Cloudinary, por ejemplo v123456789.
    if (/^v\d+$/.test(partesArchivo[0] || '')) {
      partesArchivo.shift();
    }

    const archivo = partesArchivo.join('/');
    const publicId = archivo.replace(/\.[^/.]+$/, '');

    // Solo permitir archivos de la carpeta de sitios.
    if (!publicId.startsWith('mi-ruta-cafetera/sitios/')) {
      return null;
    }

    return publicId;
  } catch (error) {
    console.error('Error al obtener Public ID:', error);
    return null;
  }
};

// ======================================================
// AGREGAR IMAGEN SIN DUPLICAR URL
// ======================================================

const agregarImagenAGaleria = (
  imagenes,
  urlsRegistradas,
  {
    url,
    titulo,
    descripcion = '',
    origen,
    origenId,
  },
  sitioId,
) => {
  if (typeof url !== 'string') {
    return;
  }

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

// ======================================================
// OBTENER TODAS LAS IMÁGENES DEL SITIO
// GALERÍA PRIVADA DEL PANEL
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

        Multimedia.find({
          sitio: sitioId,
          activo: true,
          tipo: 'imagen',
        }).lean(),
      ]);

    const imagenes = [];
    const urlsRegistradas = new Set();

    // --------------------------------------------------
    // GALERÍA DEL SITIO
    // No se agrega sitio.imagen porque es la portada.
    // --------------------------------------------------

    for (const url of sitio.imagenes || []) {
      agregarImagenAGaleria(
        imagenes,
        urlsRegistradas,
        {
          url,
          titulo: `${sitio.nombre} · Galería del sitio`,
          origen: 'Sitio turístico',
          origenId: sitio._id,
        },
        sitioId,
      );
    }

    // --------------------------------------------------
    // ACTIVIDADES
    // --------------------------------------------------

    for (const actividad of actividades) {
      agregarImagenAGaleria(
        imagenes,
        urlsRegistradas,
        {
          url: actividad.imagenPrincipal,
          titulo: `${actividad.nombre} · Imagen principal`,
          origen: 'Actividad',
          origenId: actividad._id,
        },
        sitioId,
      );

      for (const url of actividad.imagenes || []) {
        agregarImagenAGaleria(
          imagenes,
          urlsRegistradas,
          {
            url,
            titulo: actividad.nombre,
            origen: 'Actividad',
            origenId: actividad._id,
          },
          sitioId,
        );
      }
    }

    // --------------------------------------------------
    // CONTENIDOS
    // --------------------------------------------------

    for (const contenido of contenidos) {
      agregarImagenAGaleria(
        imagenes,
        urlsRegistradas,
        {
          url: contenido.imagenPrincipal,
          titulo: contenido.titulo,
          descripcion: contenido.descripcion,
          origen: 'Historia y contenido',
          origenId: contenido._id,
        },
        sitioId,
      );

      for (const url of contenido.imagenes || []) {
        agregarImagenAGaleria(
          imagenes,
          urlsRegistradas,
          {
            url,
            titulo: contenido.titulo,
            descripcion: contenido.descripcion,
            origen: 'Historia y contenido',
            origenId: contenido._id,
          },
          sitioId,
        );
      }
    }

    // --------------------------------------------------
    // PRODUCTOS
    // --------------------------------------------------

    for (const producto of productos) {
      agregarImagenAGaleria(
        imagenes,
        urlsRegistradas,
        {
          url: producto.imagenPrincipal,
          titulo: `${producto.nombre} · Imagen principal`,
          origen: 'Producto',
          origenId: producto._id,
        },
        sitioId,
      );

      for (const url of producto.imagenes || []) {
        agregarImagenAGaleria(
          imagenes,
          urlsRegistradas,
          {
            url,
            titulo: producto.nombre,
            origen: 'Producto',
            origenId: producto._id,
          },
          sitioId,
        );
      }
    }

    // --------------------------------------------------
    // MULTIMEDIA INDEPENDIENTE
    // --------------------------------------------------

    for (const item of multimedia) {
      agregarImagenAGaleria(
        imagenes,
        urlsRegistradas,
        {
          url: item.url,
          titulo: item.titulo,
          descripcion: item.descripcion,
          origen: 'Multimedia',
          origenId: item._id,
        },
        sitioId,
      );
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

    const sitioId = String(req.usuario?.sitioId || '');

    if (!mongoose.Types.ObjectId.isValid(sitioId)) {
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
    const sitioId = String(req.usuario?.sitioId || '');

    if (!mongoose.Types.ObjectId.isValid(sitioId)) {
      return res.status(403).json({
        mensaje: 'No tienes un sitio turístico asociado.',
      });
    }

    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).json({
        mensaje: 'El identificador de multimedia no es válido.',
      });
    }

    const multimedia = await Multimedia.findOne({
      _id: req.params.id,
      sitio: sitioId,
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

// ======================================================
// ELIMINAR FOTOGRAFÍA DEL ESPACIO MULTIMEDIA
// ======================================================

const eliminarMultimedia = async (req, res) => {
  try {
    const sitioId = String(req.usuario?.sitioId || '');
    const multimediaId = String(req.params.id || '');

    if (!mongoose.Types.ObjectId.isValid(sitioId)) {
      return res.status(403).json({
        mensaje: 'No tienes un sitio turístico asociado.',
      });
    }

    if (!mongoose.Types.ObjectId.isValid(multimediaId)) {
      return res.status(400).json({
        mensaje: 'El identificador de la fotografía no es válido.',
      });
    }

    // Buscar únicamente una fotografía de este sitio.
    const multimedia = await Multimedia.findOne({
      _id: multimediaId,
      sitio: sitioId,
      tipo: 'imagen',
    });

    if (!multimedia) {
      return res.status(404).json({
        mensaje: 'La fotografía no existe o no pertenece a este sitio.',
      });
    }

    const publicId = obtenerPublicIdCloudinary(multimedia.url);

    if (!publicId) {
      return res.status(400).json({
        mensaje: 'No se pudo validar la ubicación de la imagen en Cloudinary.',
      });
    }

    // Eliminar archivo de Cloudinary.
    const resultado = await cloudinary.uploader.destroy(publicId, {
      resource_type: 'image',
      invalidate: true,
    });

    if (
      resultado.result !== 'ok' &&
      resultado.result !== 'not found'
    ) {
      return res.status(500).json({
        mensaje: 'No fue posible eliminar la imagen de Cloudinary.',
      });
    }

    // Eliminar registro de MongoDB después de Cloudinary.
    await Multimedia.deleteOne({
      _id: multimediaId,
      sitio: sitioId,
    });

    return res.status(200).json({
      mensaje: 'Fotografía eliminada correctamente.',
      id: multimediaId,
    });
  } catch (error) {
    console.error('Error al eliminar multimedia:', error);

    return res.status(500).json({
      mensaje: 'No fue posible eliminar la fotografía.',
    });
  }
};

// ======================================================
// OBTENER MULTIMEDIA PÚBLICA PARA EL USUARIO
// ======================================================

const obtenerMultimediaPublica = async (req, res) => {
  try {
    const { id } = req.params;

    if (!mongoose.Types.ObjectId.isValid(id)) {
      return res.status(400).json({
        mensaje: 'ID de sitio no válido.',
      });
    }

    const sitioExiste = await SitioTuristico.exists({
      _id: id,
    });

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
      imagenes
        .filter((imagen) =>
          typeof imagen.url === 'string' &&
          imagen.url.trim().length > 0
        )
        .map((imagen) => ({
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

// ======================================================
// EXPORTACIONES
// ======================================================

module.exports = {
  obtenerMultimedia,
  subirImagen,
  actualizarMultimedia,
  eliminarMultimedia,
  obtenerMultimediaPublica,
};
