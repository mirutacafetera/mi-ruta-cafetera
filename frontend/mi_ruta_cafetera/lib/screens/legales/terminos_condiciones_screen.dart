
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/textos.dart';
import '../../services/usuario/preferencias_service.dart';
import '../../theme/app_colors.dart';

class TerminosCondicionesScreen extends StatelessWidget {
  final VoidCallback onAtras;
  final VoidCallback onSiguiente;
  final bool modoConsulta;

  const TerminosCondicionesScreen({
    super.key,
    required this.onAtras,
    required this.onSiguiente,
    this.modoConsulta = false,
  });

  String _textoIdioma(bool ingles, String espanol, String english) {
    return ingles ? english : espanol;
  }

  List<Map<String, dynamic>> _obtenerApartados(bool ingles) {
    if (ingles) {
      return [
        {
          'titulo': '1. Acceptance',
          'parrafos': [
            'By registering, logging in or using Mi Ruta Cafetera, you declare that you have read and accept these terms. If you do not agree, you will not be able to use the application.',
          ],
        },
        {
          'titulo': '2. What is Mi Ruta Cafetera?',
          'parrafos': [
            'A mobile application that promotes tourism along the Ruta Mágica del Café in Huila, especially in Garzón and Gigante. It allows you to explore tourist sites, activities and routes, make reservations, save favorites and record visits.',
          ],
        },
        {
          'titulo': '3. Your Account',
          'parrafos': [
            'For some features, you must create an account using truthful and up-to-date information, with an email address or Google sign-in. You are responsible for:',
          ],
          'lista': [
            'Keeping your login credentials confidential and not sharing your account.',
            'Notifying us of any unauthorized use.',
          ],
        },
        {
          'titulo': '4. Proper Use',
          'parrafos': [
            'Use the application respectfully and lawfully. The following activities are not permitted:',
          ],
          'lista': [
            'Providing false or misleading information.',
            'Publishing offensive or illegal content, or content that violates the rights of third parties.',
            'Accessing other people’s accounts or data without authorization, or interfering with the operation of the app.',
            'Using the platform for fraud or other activities contrary to the law.',
          ],
        },
        {
          'titulo': '5. Information, Reservations and Payments',
          'parrafos': [
            'Opening hours, prices, availability and conditions of tourist sites are provided for guidance and may change. Please confirm them directly with the establishment.',
            'Reservations are requests subject to availability and confirmation by the establishment. Payments are made directly at the tourist site; Mi Ruta Cafetera does not receive or process payments through the app.',
          ],
        },
        {
          'titulo': '6. Location, Maps and Artificial Intelligence',
          'especiales': [
            {
              'subtitulo': 'Location:',
              'contenido':
                  'it is only used if you grant permission, and you can withdraw that permission through your device. Maps and routes may have variations or limitations.',
            },
            {
              'subtitulo': 'Artificial Intelligence:',
              'contenido':
                  'its responses are for guidance and may contain errors or be incomplete. Verify information with the establishments before making decisions.',
            },
          ],
        },
        {
          'titulo': '7. Content You Publish',
          'parrafos': [
            'By sharing reviews, comments or photographs, you declare that you have the right to do so and that you are not violating copyright, privacy or image rights of other people. We may review and remove content that does not comply with these terms.',
          ],
        },
        {
          'titulo': '8. Third-Party Services and Availability',
          'parrafos': [
            'The app uses external services (authentication, images, email, maps, weather and artificial intelligence), whose operation depends on their providers. We strive to keep the application working at all times, but we do not guarantee uninterrupted service due to maintenance, technical failures or causes beyond our control.',
          ],
        },
        {
          'titulo': '9. Account Suspension and Deletion',
          'parrafos': [
            'We may restrict or suspend an account in cases of misuse, fraud or violation of these terms. You may request the deletion of your account through the application or by contacting us at our email address.',
          ],
        },
        {
          'titulo': '10. Personal Data',
          'parrafos': [
            'We process your data in accordance with our Personal Data Processing Policy and Colombian Law 1581 of 2012. We recommend reading it before accepting these terms.',
          ],
        },
        {
          'titulo': '11. Changes, Applicable Law and Contact',
          'parrafos': [
            'We may update these terms and will publish the current version in the application. They are governed by the laws of Colombia.',
            'Mi Ruta Cafetera is developed and managed by Ana María Ramos, Sofía Durán Medina and Elver Mauricio Fernández, who jointly assume responsibility for the project.',
          ],
          'contacto': 'mirutacafetera@gmail.com',
        },
      ];
    }

    return [
      {
        'titulo': '1. Aceptación',
        'parrafos': [
          'Al registrarte, ingresar o usar Mi Ruta Cafetera declaras que leíste y aceptas estos términos. Si no estás de acuerdo, no podrás usar la aplicación.',
        ],
      },
      {
        'titulo': '2. Qué es Mi Ruta Cafetera',
        'parrafos': [
          'Una aplicación móvil que promueve el turismo en la Ruta Mágica del Café del Huila, especialmente en Garzón y Gigante. Te permite consultar sitios turísticos, actividades y rutas, hacer reservas, guardar favoritos y registrar visitas.',
        ],
      },
      {
        'titulo': '3. Tu cuenta',
        'parrafos': [
          'Para algunas funciones debes crear una cuenta con información verdadera y actualizada, usando correo o inicio de sesión con Google. Eres responsable de:',
        ],
        'lista': [
          'Mantener la confidencialidad de tus credenciales y no compartir tu cuenta.',
          'Avisarnos de cualquier uso no autorizado.',
        ],
      },
      {
        'titulo': '4. Uso adecuado',
        'parrafos': [
          'Usa la aplicación de forma respetuosa y legal. No está permitido:',
        ],
        'lista': [
          'Dar información falsa o engañosa.',
          'Publicar contenido ofensivo, ilegal o que vulnere derechos de terceros.',
          'Acceder sin autorización a cuentas o datos de otros, o interferir con el funcionamiento de la app.',
          'Usar la plataforma para fraudes u otras actividades contrarias a la ley.',
        ],
      },
      {
        'titulo': '5. Información, reservas y pagos',
        'parrafos': [
          'Los horarios, precios, disponibilidad y condiciones de los sitios son orientativos y pueden cambiar: confírmalos directamente con el establecimiento.',
          'Las reservas son solicitudes sujetas a disponibilidad y confirmación del establecimiento. Los pagos se hacen directamente en el sitio turístico; Mi Ruta Cafetera no recibe ni procesa pagos a través de la app.',
        ],
      },
      {
        'titulo': '6. Ubicación, mapas e inteligencia artificial',
        'especiales': [
          {
            'subtitulo': 'Ubicación:',
            'contenido':
                'solo se usa si das el permiso y puedes retirarlo desde tu dispositivo. Los mapas y rutas pueden tener variaciones o limitaciones.',
          },
          {
            'subtitulo': 'Inteligencia artificial:',
            'contenido':
                'sus respuestas son orientativas y pueden contener errores o estar incompletas. Verifica con los establecimientos antes de tomar decisiones.',
          },
        ],
      },
      {
        'titulo': '7. Contenido que publicas',
        'parrafos': [
          'Al compartir reseñas, comentarios o fotografías declaras que tienes derecho a hacerlo y que no vulneras derechos de autor, privacidad o imagen de otras personas. Podemos revisar y retirar el contenido que incumpla estos términos.',
        ],
      },
      {
        'titulo': '8. Servicios de terceros y disponibilidad',
        'parrafos': [
          'La app usa servicios externos (autenticación, imágenes, correo, mapas, clima e inteligencia artificial), cuyo funcionamiento depende de sus proveedores. Procuramos que la aplicación funcione siempre, pero no garantizamos un servicio sin interrupciones por mantenimiento, fallas técnicas o causas ajenas a nosotros.',
        ],
      },
      {
        'titulo': '9. Suspensión y eliminación de la cuenta',
        'parrafos': [
          'Podemos restringir o suspender una cuenta si hay uso indebido, fraude o incumplimiento de estos términos. Tú puedes solicitar la eliminación de tu cuenta desde la aplicación o por nuestro correo de contacto.',
        ],
      },
      {
        'titulo': '10. Datos personales',
        'parrafos': [
          'Tratamos tus datos según nuestra Política de Tratamiento de Datos Personales y la Ley 1581 de 2012. Te recomendamos leerla antes de aceptar.',
        ],
      },
      {
        'titulo': '11. Cambios, ley aplicable y contacto',
        'parrafos': [
          'Podemos actualizar estos términos y publicaremos la versión vigente en la aplicación. Se rigen por las leyes de Colombia.',
          'Mi Ruta Cafetera es desarrollada y administrada por Ana María Ramos, Sofía Durán Medina y Elver Mauricio Fernández, quienes asumen conjuntamente las responsabilidades del proyecto.',
        ],
        'contacto': 'mirutacafetera@gmail.com',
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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _presentacion(ingles),
                          const SizedBox(height: 20),
                          ...apartados.map(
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
                _navegacionInferior(ingles),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ENCABEZADO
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
              Icons.gavel_outlined,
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
                    'Términos y condiciones de uso',
                    'Terms and Conditions of Use',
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

  // PRESENTACIÓN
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
                'DOCUMENTO 02 DE 03',
                'DOCUMENT 02 OF 03',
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
              'Términos y condiciones de uso',
              'Terms and Conditions of Use',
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
              'Actualizados: 3 de diciembre de 2026',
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

  // TARJETAS DE LOS APARTADOS
  Widget _tarjetaApartado(Map<String, dynamic> apartado) {
    final parrafos = apartado['parrafos'] as List<String>?;
    final lista = apartado['lista'] as List<String>?;
    final especiales =
        apartado['especiales'] as List<Map<String, String>>?;
    final contacto = apartado['contacto'] as String?;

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
          if (contacto != null)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: SelectableText(
                    contacto,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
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

  // BOTONES INFERIORES
  Widget _navegacionInferior(bool ingles) {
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
              onPressed: onAtras,
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
              ),
              label: Text(
                _textoIdioma(ingles, 'Atrás', 'Back'),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(
                  color: AppColors.border,
                ),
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
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: 18,
              ),
              label: Text(
                _textoIdioma(ingles, 'Siguiente', 'Next'),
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
