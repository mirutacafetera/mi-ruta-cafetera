
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/textos.dart';
import '../../services/usuario/preferencias_service.dart';
import '../../theme/app_colors.dart';

class PoliticaDatosScreen extends StatelessWidget {
  final VoidCallback onSiguiente;
  final VoidCallback? onAtras;
  final bool modoConsulta;

  const PoliticaDatosScreen({
    super.key,
    required this.onSiguiente,
    this.onAtras,
    this.modoConsulta = false,
  });

  String _textoIdioma(bool ingles, String espanol, String english) {
    return ingles ? english : espanol;
  }

  List<Map<String, dynamic>> _obtenerApartados(bool ingles) {
    if (ingles) {
      return [
        {
          'titulo': '1. Data Controllers',
          'parrafos': [
            'Mi Ruta Cafetera is managed by Ana María Ramos, Sofía Durán Medina and Elver Mauricio Fernández, who are responsible for processing your personal data in accordance with Article 15 of the Colombian Constitution, Law 1581 of 2012 and Decree 1074 of 2015.',
          ],
        },
        {
          'titulo': '2. Data We Process',
          'lista': [
            'Identification and contact information, as well as your account details, including your profile photo.',
            'Your activity in the app: favorites, visits, routes, reservations, reviews and reports.',
            'Your location, only if you grant permission.',
            'Images or files that you choose to upload.',
          ],
        },
        {
          'titulo': '3. How We Use Your Data',
          'lista': [
            'To create and manage your account, verify your email address and recover your password.',
            'To manage your profile, favorites, visits, routes, reservations and reviews.',
            'To handle your requests and reports.',
            'To provide tourism information and recommendations, maps and location-based features.',
            'To protect and maintain the application.',
          ],
        },
        {
          'titulo': '4. Authorization and External Services',
          'parrafos': [
            'We process your data with your prior, explicit and informed authorization, except where legal exceptions apply. Some features use external providers (storage, images, authentication, email, maps, weather and artificial intelligence), which are also governed by their own privacy policies.',
          ],
        },
        {
          'titulo': '5. Location and Artificial Intelligence',
          'especiales': [
            {
              'subtitulo': 'Location:',
              'contenido':
                  'we only use it if you authorize us to do so, in order to show maps, routes and nearby places. You can withdraw this permission at any time through your device settings.',
            },
            {
              'subtitulo': 'Artificial Intelligence:',
              'contenido':
                  'it processes your messages and the information needed to respond to you. Do not share unnecessary personal information or passwords.',
            },
          ],
        },
        {
          'titulo': '6. Your Rights',
          'parrafos': [
            'You may access, update and correct your data; request information about how we use it; submit inquiries and complaints; and request its deletion or withdraw your authorization whenever legally applicable. You may also contact the Superintendence of Industry and Commerce of Colombia.',
            'To exercise your rights, email mirutacafetera@gmail.com or call 3106875702, providing your name, the email address associated with your account and your request.',
          ],
        },
        {
          'titulo': '7. Security, Retention and Deletion',
          'parrafos': [
            'We protect your data through access controls and authentication, and retain it for as long as necessary or as required by law. You can delete your account through the application; tourist site accounts are managed by the administrator. Some records may be retained for legal reasons.',
          ],
        },
        {
          'titulo': '8. Minors and Published Content',
          'parrafos': [
            'We process minors’ data while respecting their rights and, where applicable, with the authorization of their legal representative. You are responsible for the photographs, reviews and other content you publish, and for obtaining the necessary permissions.',
          ],
        },
        {
          'titulo': '9. Changes and Contact',
          'parrafos': [
            'We may update this policy due to changes in the application, data processing practices or applicable laws. The current version will always be available in the app.',
            'For inquiries or requests related to this policy, you may contact the persons responsible for Mi Ruta Cafetera by email at mirutacafetera@gmail.com or by phone at 3106875702.',
          ],
        },
      ];
    }

    return [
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
  }

  @override
  Widget build(BuildContext context) {
    final ingles = IdiomaScope.of(context) == IdiomaApp.en;
    final apartados = _obtenerApartados(ingles);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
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
                _encabezado(context, ingles),

                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(
                              20,
                              22,
                              20,
                              24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _presentacion(ingles),
                                const SizedBox(height: 20),
                                ...apartados.map(
                                  (apartado) => Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 14,
                                    ),
                                    child: _tarjetaApartado(apartado),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        _navegacionInferior(ingles),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _encabezado(BuildContext context, bool ingles) {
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
              tooltip: _textoIdioma(
                ingles,
                'Volver a documentos',
                'Back to documents',
              ),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MI RUTA CAFETERA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _textoIdioma(
                    ingles,
                    'Información legal y privacidad',
                    'Legal information and privacy',
                  ),
                  style: const TextStyle(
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

  Widget _presentacion(bool ingles) {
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
            child: Text(
              _textoIdioma(
                ingles,
                'DOCUMENTO 01 DE 03',
                'DOCUMENT 01 OF 03',
              ),
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 10,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            _textoIdioma(
              ingles,
              'Política de tratamiento de datos personales',
              'Personal Data Processing Policy',
            ),
            style: const TextStyle(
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
          Text(
            _textoIdioma(
              ingles,
              'Actualizada: 3 de diciembre de 2026',
              'Updated: December 3, 2026',
            ),
            style: const TextStyle(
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
                    Expanded(
                      child: _texto(elemento),
                    ),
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
                      TextSpan(
                        text: elemento['contenido'],
                      ),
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

  Widget _navegacionInferior(bool ingles) {
    if (modoConsulta) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            width: 160,
            child: ElevatedButton.icon(
              onPressed: onSiguiente,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
              ),
              label: Text(
                _textoIdioma(
                  ingles,
                  'Siguiente',
                  'Next',
                ),
              ),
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
