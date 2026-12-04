
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  static const List<Map<String, dynamic>> _apartados = [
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

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        // Fondo verde hasta la parte superior del celular.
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
                  // El contenido conserva el fondo beige.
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

  // ENCABEZADO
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
              Icons.gavel_outlined,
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
                  'Términos y condiciones de uso',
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

  // PRESENTACIÓN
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
              'DOCUMENTO 02 DE 03',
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
            'Términos y condiciones de uso',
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
            'Actualizados: 3 de diciembre de 2026',
            style: TextStyle(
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
              onPressed: onAtras,
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
              ),
              label: const Text('Atrás'),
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
