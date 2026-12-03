const express = require('express');

const router = express.Router();

const {
  crearLimitador
} = require(
  '../../middlewares/ratelimitmiddleware'
);

// ======================================================
// LÍMITES DE SOLICITUDES
// ======================================================

// Edición del perfil: 30 solicitudes cada 10 minutos.
const limitarEdicion = crearLimitador({
  ventanaMs: 10 * 60 * 1000,
  maximo: 30,
  mensaje:
    'Has hecho muchos cambios seguidos. Intenta de nuevo en unos minutos.'
});

// Eliminación de cuenta: 5 intentos cada 10 minutos.
const limitarEliminacion = crearLimitador({
  ventanaMs: 10 * 60 * 1000,
  maximo: 5,
  mensaje:
    'Demasiados intentos. Intenta de nuevo en unos minutos.'
});

// Recuperación de contraseña.
const claveCorreo = (req) =>
  `correo:${String(req.body?.correo ?? '').trim().toLowerCase().slice(0, 254)}`;

const limitarSolicitudIp = crearLimitador({
  ventanaMs: 15 * 60 * 1000,
  maximo: 10,
  mensaje:
    'Demasiadas solicitudes de recuperación. Intenta de nuevo en unos minutos.',
  clave: (req) => `recuperar-ip:${req.ip}`
});

const limitarSolicitudCorreo = crearLimitador({
  ventanaMs: 15 * 60 * 1000,
  maximo: 3,
  mensaje:
    'Ya solicitaste varios códigos. Espera unos minutos antes de pedir otro.',
  clave: (req) => `recuperar-${claveCorreo(req)}`
});

const limitarVerificacionIp = crearLimitador({
  ventanaMs: 10 * 60 * 1000,
  maximo: 20,
  mensaje:
    'Demasiados intentos. Intenta de nuevo en unos minutos.',
  clave: (req) => `verificar-ip:${req.ip}`
});

const limitarVerificacionCorreo = crearLimitador({
  ventanaMs: 10 * 60 * 1000,
  maximo: 5,
  mensaje:
    'Demasiados intentos con este código. Solicita uno nuevo e inténtalo más tarde.',
  clave: (req) => `verificar-${claveCorreo(req)}`
});

const limitarRestablecer = crearLimitador({
  ventanaMs: 10 * 60 * 1000,
  maximo: 10,
  mensaje:
    'Demasiados intentos. Intenta de nuevo en unos minutos.',
  clave: (req) => `restablecer-ip:${req.ip}`
});

// ======================================================
// AUTENTICACIÓN CON GOOGLE
// ======================================================

const {
  loginWithGoogle
} = require(
  '../../controllers/usuario/google.controller'
);

// ======================================================
// MIDDLEWARES
// ======================================================

const {
  verificarToken
} = require(
  '../../middlewares/authmiddleware'
);

// Middleware para subir fotografías de perfil a Cloudinary.
const {
  uploadFotoUsuario
} = require(
  '../../middlewares/uploadmiddleware'
);

// ======================================================
// CONTROLADORES DE USUARIO
// ======================================================

const {
  registrarUsuario,
  verificarCorreo,
  iniciarSesionUsuario,
  obtenerMiPerfil,
  actualizarUsuario,
  eliminarUsuario,
  subirFotoPerfilUsuario,
  eliminarFotoPerfilUsuario
} = require(
  '../../controllers/usuario/usuario.controller'
);

// ======================================================
// RECUPERACIÓN DE CONTRASEÑA
// ======================================================

const {
  recuperarPassword,
  verificarCodigoRecuperacion,
  restablecerPassword
} = require(
  '../../controllers/usuario/recuperacion.controller'
);

// ======================================================
// AUTENTICACIÓN DE USUARIOS
// ======================================================

// Registrar usuario.
router.post(
  '/registrar',
  registrarUsuario
);

// Verificar correo.
router.post(
  '/verificar-correo',
  verificarCorreo
);

// Iniciar sesión.
router.post(
  '/login',
  iniciarSesionUsuario
);

// Iniciar sesión con Google.
router.post(
  '/login-google',
  loginWithGoogle
);

// Recuperar contraseña.
router.post(
  '/recuperar-password',
  limitarSolicitudIp,
  limitarSolicitudCorreo,
  recuperarPassword
);

// Verificar código de recuperación.
router.post(
  '/verificar-codigo-recuperacion',
  limitarVerificacionIp,
  limitarVerificacionCorreo,
  verificarCodigoRecuperacion
);

// Restablecer contraseña.
router.post(
  '/restablecer-password',
  limitarRestablecer,
  restablecerPassword
);

// ======================================================
// USUARIO
// ======================================================

// Obtener mi perfil.
router.get(
  '/perfil',
  verificarToken,
  obtenerMiPerfil
);

// ======================================================
// FOTOGRAFÍA DE PERFIL PERSONALIZADA
// ======================================================

// Subir o actualizar fotografía desde la galería del teléfono.
router.post(
  '/foto-perfil',
  verificarToken,
  uploadFotoUsuario.single('foto'),
  subirFotoPerfilUsuario
);

// Eliminar fotografía personalizada de Cloudinary y MongoDB.
router.delete(
  '/foto-perfil',
  verificarToken,
  eliminarFotoPerfilUsuario
);

// ======================================================
// ACTUALIZAR PERFIL
// ======================================================

// Actualizar datos del perfil, foto de Google y avatar cafetero.
router.put(
  '/:id',
  verificarToken,
  limitarEdicion,
  actualizarUsuario
);

// ======================================================
// ELIMINAR CUENTA
// ======================================================

router.delete(
  '/:id',
  verificarToken,
  limitarEliminacion,
  eliminarUsuario
);

module.exports = router;