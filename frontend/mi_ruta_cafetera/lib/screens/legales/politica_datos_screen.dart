
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_colors.dart';

class PoliticaDatosScreen extends StatelessWidget {
  final VoidCallback onSiguiente;
  final bool modoConsulta;

  const PoliticaDatosScreen({
    super.key,
    required this.onSiguiente,
    this.modoConsulta = false,
  });

  static const List<Map<String, dynamic>> _apartados = [
    {
      'titulo': '1. Responsables',
      'parrafos': [
        'Mi Ruta Cafetera está a cargo de Ana María Ramos, Sofía Durán Medina y Elver Mauricio Fernández, responsables del tratamiento de tus datos conforme al artículo 15 de la Constitución, la Ley 1581 de 2012 y el Decreto 1074 de 2015.',
      ],
    },
    {
      'titulo': '2. Qué datos tratamos',
      'lista': [
        'Identificación y contacto, y datos de tu cuenta, incluida la foto de perfil.',
        'Tu actividad en la app: favoritos, visitas, rutas, reservas, reseñas y reportes.',
        'Tu ubicación, solo si das el permiso.',
        'Las imágenes o archivos que decidas subir.',
      ],
    },
    {
      'titulo': '3. Para qué los usamos',
      'lista': [
        'Crear y administrar tu cuenta, verificar tu correo y recuperar tu contraseña.',
        'Gestionar tu perfil, favoritos, visitas, rutas, reservas y reseñas.',
        'Atender tus solicitudes y reportes.',
        'Ofrecerte información y recomendaciones turísticas, mapas y funciones de ubicación.',
        'Proteger y mantener la aplicación.',
      ],
    },
    {
      'titulo': '4. Autorización y servicios externos',
      'parrafos': [
        'Tratamos tus datos con tu autorización previa, expresa e informada, salvo las excepciones legales. Algunas funciones usan proveedores externos (almacenamiento, imágenes, autenticación, correo, mapas, clima e inteligencia artificial), que también se rigen por sus propias políticas.',
      ],
    },
    {
      'titulo': '5. Ubicación e inteligencia artificial',
      'especiales': [
        {
          'subtitulo': 'Ubicación:',
          'contenido':
              'solo la usamos si la autorizas, para mostrar mapas, rutas y sitios cercanos. Puedes retirar el permiso cuando quieras desde tu dispositivo.',
        },
        {
          'subtitulo': 'Inteligencia artificial:',
          'contenido':
              'procesa tus mensajes y la información necesaria para responderte. No compartas datos personales innecesarios ni contraseñas.',
        },
      ],
    },
    {
      'titulo': '6. Tus derechos',
      'parrafos': [
        'Puedes conocer, actualizar y rectificar tus datos; pedir información sobre cómo los usamos; presentar consultas y reclamos; y solicitar su eliminación o revocar tu autorización cuando legalmente proceda. También puedes acudir a la Superintendencia de Industria y Comercio.',
        'Para ejercer tus derechos, escribe a mirutacafetera@gmail.com o llama al 3106875702, indicando tu nombre, el correo de tu cuenta y tu solicitud.',
      ],
    },
    {
      'titulo': '7. Seguridad, conservación y eliminación',
      'parrafos': [
        'Protegemos tus datos con controles de acceso y autenticación, y los conservamos el tiempo necesario o el que exija la ley. Puedes eliminar tu cuenta desde la aplicación; las cuentas de sitios turísticos se gestionan con el administrador. Algunos registros podrán conservarse por motivos legales.',
      ],
    },
    {
      'titulo': '8. Menores de edad y contenido publicado',
      'parrafos': [
        'Tratamos los datos de menores respetando sus derechos y, cuando corresponda, con autorización de su representante legal. Eres responsable de las fotografías, reseñas y demás contenido que publiques, y de contar con los permisos necesarios.',
      ],
    },
    {
      'titulo': '9. Cambios y contacto',
      'parrafos': [
        'Podremos actualizar esta política por cambios en la aplicación, en el tratamiento de datos o en la ley; la versión vigente estará siempre disponible en la app.',
        'Para consultas o solicitudes relacionadas con esta política, puedes contactar a los responsables de Mi Ruta Cafetera mediante el correo mirutacafetera@gmail.com o el teléfono 3106875702.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        // El fondo verde cubre también la zona superior del celular.
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: modoConsulta
                ? (details) {
                    if ((details.primaryVelocity ?? 0) > 250) {
                      Navigator.maybePop(context);
                    }
                  }
                : null,
            child: Column(
              children: [
                _encabezado(context),
                Expanded(
                  // El contenido conserva su fondo beige.
                  child: Container(
                    color: AppColors.background,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _presentacion(),
                          const SizedBox(height: 20),
                          ..._apartados.map(
                            (apartado) => Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: _tarjetaApartado(apartado),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _navegacionInferior(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 23),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          if (modoConsulta) ...[
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: Colors.white,
              ),
              tooltip: 'Volver a documentos',
            ),
            const SizedBox(width: 5),
          ],
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.privacy_tip_outlined,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MI RUTA CAFETERA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Información legal y privacidad',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _presentacion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.creamLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'DOCUMENTO 01 DE 03',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Política de tratamiento de datos personales',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Mi Ruta Cafetera',
            style: TextStyle(
              color: AppColors.coffee,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Garzón, Huila, Colombia',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Actualizada: 3 de diciembre de 2026',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaApartado(Map<String, dynamic> apartado) {
    final parrafos = apartado['parrafos'] as List<String>?;
    final lista = apartado['lista'] as List<String>?;
    final especiales =
        apartado['especiales'] as List<Map<String, String>>?;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 5,
                height: 23,
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  apartado['titulo'] as String,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (parrafos != null)
            ...parrafos.map(
              (parrafo) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _texto(parrafo),
              ),
            ),
          if (lista != null)
            ...lista.map(
              (elemento) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 7),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(child: _texto(elemento)),
                  ],
                ),
              ),
            ),
          if (especiales != null)
            ...especiales.map(
              (elemento) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RichText(
                  textAlign: TextAlign.justify,
                  text: TextSpan(
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      height: 1.65,
                    ),
                    children: [
                      TextSpan(
                        text: '${elemento['subtitulo']} ',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.coffee,
                        ),
                      ),
                      TextSpan(text: elemento['contenido']),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _texto(String contenido) {
    return Text(
      contenido,
      textAlign: TextAlign.justify,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13.5,
        height: 1.65,
      ),
    );
  }

  Widget _navegacionInferior() {
    if (modoConsulta) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 12,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Atrás'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                disabledForegroundColor: AppColors.textSecondary,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: onSiguiente,
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Siguiente'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
