
const mongoose = require('mongoose');

// ======================================================
// MODELO DE MULTIMEDIA DEL SITIO TURÍSTICO
// ======================================================

const multimediaSchema = new mongoose.Schema(
  {
    // Sitio turístico propietario de la fotografía.
    sitio: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'SitioTuristico',
      required: true,
      index: true,
    },

    // Tipo de archivo multimedia.
    tipo: {
      type: String,
      enum: ['imagen'],
      default: 'imagen',
      required: true,
    },

    // Título de la fotografía.
    titulo: {
      type: String,
      required: true,
      trim: true,
      default: 'Fotografía',
    },

    // Descripción de la fotografía.
    descripcion: {
      type: String,
      default: '',
      trim: true,
    },

    // URL de la imagen almacenada en Cloudinary.
    url: {
      type: String,
      required: true,
      trim: true,
    },

    // Idioma del registro.
    idioma: {
      type: String,
      default: 'es',
      trim: true,
    },

    // Estado de la fotografía.
    activo: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
    collection: 'multimedia',
  }
);

// ======================================================
// EVITAR SOBRESCRIBIR EL MODELO
// ======================================================

const Multimedia =
  mongoose.models.Multimedia ||
  mongoose.model('Multimedia', multimediaSchema);

module.exports = Multimedia;
