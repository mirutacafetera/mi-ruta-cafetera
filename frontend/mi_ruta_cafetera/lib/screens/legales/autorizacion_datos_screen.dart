
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/textos.dart';
import '../../services/usuario/preferencias_service.dart';
import '../../theme/app_colors.dart';

class AutorizacionDatosScreen extends StatefulWidget {
  final VoidCallback onAtras;
  final VoidCallback onAceptar;

  const AutorizacionDatosScreen({
    super.key,
    required this.onAtras,
    required this.onAceptar,
  });

  @override
  State<AutorizacionDatosScreen> createState() =>
      _AutorizacionDatosScreenState();
}

class _AutorizacionDatosScreenState
    extends State<AutorizacionDatosScreen> {
  bool _aceptaAutorizacion = false;

  String _textoIdioma(bool ingles, String espanol, String english) {
    return ingles ? english : espanol;
  }

  @override
  Widget build(BuildContext context) {
    final ingles = IdiomaScope.of(context) == IdiomaApp.en;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: SafeArea(
          child: Column(
            children: [
              _encabezado(ingles),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: AppColors.background,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _presentacion(ingles),
                        const SizedBox(height: 20),
                        _textoAutorizacion(ingles),
                        const SizedBox(height: 18),
                        _derechosUsuario(ingles),
                        const SizedBox(height: 20),
                        _casillaAutorizacion(ingles),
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
    );
  }

  // ENCABEZADO
  Widget _encabezado(bool ingles) {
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.verified_user_outlined,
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
                    'Autorización y protección de datos',
                    'Data Authorization and Protection',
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
                'DOCUMENTO 03 DE 03',
                'DOCUMENT 03 OF 03',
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
              'Autorización de tratamiento de datos personales',
              'Authorization for the Processing of Personal Data',
            ),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            _textoIdioma(
              ingles,
              'Aplicación Mi Ruta Cafetera',
              'Mi Ruta Cafetera Application',
            ),
            style: const TextStyle(
              color: AppColors.coffee,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // AUTORIZACIÓN EXPRESA
  Widget _textoAutorizacion(bool ingles) {
    return _tarjeta(
      icono: Icons.description_outlined,
      titulo: _textoIdioma(
        ingles,
        'Autorización expresa',
        'Express Authorization',
      ),
      contenido: _textoIdioma(
        ingles,
        'Al marcar la casilla de aceptación, autorizo de manera previa, '
            'expresa e informada a Ana María Ramos, Sofía Durán Medina y '
            'Elver Mauricio Fernández, responsables de Mi Ruta Cafetera, '
            'para realizar el tratamiento de mis datos personales conforme '
            'a la Política de Tratamiento de Datos Personales y a la '
            'legislación colombiana aplicable.',
        'By checking the acceptance box, I hereby give my prior, '
            'express and informed authorization to Ana María Ramos, '
            'Sofía Durán Medina and Elver Mauricio Fernández, the persons '
            'responsible for Mi Ruta Cafetera, to process my personal data '
            'in accordance with the Personal Data Processing Policy and '
            'applicable Colombian legislation.',
      ),
    );
  }

  // FINALIDADES DEL TRATAMIENTO
  Widget _derechosUsuario(bool ingles) {
    return _tarjeta(
      icono: Icons.shield_outlined,
      titulo: _textoIdioma(
        ingles,
        '¿Para qué se utilizarán mis datos?',
        'How Will My Data Be Used?',
      ),
      contenido: _textoIdioma(
        ingles,
        'Mis datos podrán utilizarse para crear y administrar mi cuenta, '
            'verificar mi correo, gestionar mi perfil, favoritos, visitas, '
            'rutas, reservas y reseñas, atender solicitudes y ofrecer las '
            'funcionalidades turísticas de la aplicación.\n\n'
            'También autorizo el tratamiento de mi ubicación cuando conceda '
            'el permiso correspondiente y el uso de la información necesaria '
            'para las funciones de mapas, rutas y recomendaciones.',
        'My data may be used to create and manage my account, verify my '
            'email address, manage my profile, favorites, visits, routes, '
            'reservations and reviews, handle requests and provide the '
            'application’s tourism features.\n\n'
            'I also authorize the processing of my location when I grant '
            'the corresponding permission and the use of the information '
            'necessary for maps, routes and recommendation features.',
      ),
    );
  }

  // TARJETAS DE INFORMACIÓN
  Widget _tarjeta({
    required IconData icono,
    required String titulo,
    required String contenido,
  }) {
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
            children: [
              Icon(
                icono,
                color: AppColors.primary,
                size: 23,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            contenido,
            textAlign: TextAlign.justify,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }

  // CASILLA DE ACEPTACIÓN
  Widget _casillaAutorizacion(bool ingles) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.creamLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _aceptaAutorizacion
              ? AppColors.primary
              : AppColors.border,
          width: 1.2,
        ),
      ),
      child: CheckboxListTile(
        value: _aceptaAutorizacion,
        onChanged: (valor) {
          setState(() {
            _aceptaAutorizacion = valor ?? false;
          });
        },
        activeColor: AppColors.primary,
        checkColor: Colors.white,
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          _textoIdioma(
            ingles,
            'He leído y autorizo el tratamiento de mis datos personales '
                'en los términos aquí descritos y en la política de privacidad.',
            'I have read and authorize the processing of my personal data '
                'under the terms described here and in the privacy policy.',
          ),
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 13,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // BOTONES INFERIORES
  Widget _navegacionInferior(bool ingles) {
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
              onPressed: widget.onAtras,
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 18,
              ),
              label: Text(
                _textoIdioma(
                  ingles,
                  'Atrás',
                  'Back',
                ),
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
              onPressed: _aceptaAutorizacion
                  ? widget.onAceptar
                  : null,
              icon: const Icon(
                Icons.check_circle_outline,
                size: 18,
              ),
              label: Text(
                _textoIdioma(
                  ingles,
                  'Aceptar y continuar',
                  'Accept and Continue',
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: AppColors.border,
                disabledForegroundColor: AppColors.textSecondary,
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
