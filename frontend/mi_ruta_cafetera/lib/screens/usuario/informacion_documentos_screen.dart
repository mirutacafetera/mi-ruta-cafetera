import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../theme/app_colors.dart';
import '../../l10n/textos.dart';
import '../../services/usuario/preferencias_service.dart';
import '../legales/politica_datos_screen.dart';
import '../legales/terminos_condiciones_screen.dart';

class InformacionDocumentosScreen extends StatelessWidget {
  const InformacionDocumentosScreen({super.key});

  void _abrirDocumento(BuildContext context, Widget pantalla) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => pantalla,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            onHorizontalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) > 250) {
                Navigator.maybePop(context);
              }
            },
            child: Column(
              children: [
                _encabezado(context),
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _presentacion(context),
                          const SizedBox(height: 25),
                          Text(
                            context.t('DOCUMENTOS DISPONIBLES'),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _tarjetaDocumento(
                            icono: Icons.privacy_tip_outlined,
                            titulo: context.t(
                              'Política de tratamiento de datos personales',
                            ),
                            descripcion: context.t(
                              'Conoce cómo recopilamos, utilizamos y protegemos tus datos personales.',
                            ),
                            numero: '01',
                            colorIcono: AppColors.primary,
                            onTap: () {
                              _abrirDocumento(
                                context,
                                const PoliticaDatosScreen(
                                  modoConsulta: true,
                                  onSiguiente: _accionVacia,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          _tarjetaDocumento(
                            icono: Icons.gavel_outlined,
                            titulo: context.t(
                              'Términos y condiciones de uso',
                            ),
                            descripcion: context.t(
                              'Consulta las condiciones y responsabilidades al utilizar la aplicación.',
                            ),
                            numero: '02',
                            colorIcono: AppColors.coffee,
                            onTap: () {
                              _abrirDocumento(
                                context,
                                const TerminosCondicionesScreen(
                                  modoConsulta: true,
                                  onAtras: _accionVacia,
                                  onSiguiente: _accionVacia,
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 14),
                          _tarjetaDocumento(
                            icono: Icons.menu_book_rounded,
                            titulo: context.t('Manual de usuario'),
                            descripcion: context.t(
                              'Aprende a utilizar las principales funciones de Mi Ruta Cafetera.',
                            ),
                            numero: '03',
                            colorIcono: AppColors.secondary,
                            onTap: () {
                              _abrirDocumento(
                                context,
                                const ManualUsuarioScreen(),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          _notaInformativa(context),
                        ],
                      ),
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

  static void _accionVacia() {}

  // ENCABEZADO
  Widget _encabezado(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 14, 22, 22),
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
            tooltip: context.t('Volver al perfil'),
          ),
          const SizedBox(width: 8),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.folder_open_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('Información y documentos'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Mi Ruta Cafetera',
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
  Widget _presentacion(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.creamLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.t('Todo lo que necesitas saber'),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  context.t(
                    'Aquí encontrarás la información legal y las guías de uso de Mi Ruta Cafetera.',
                  ),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TARJETA DE DOCUMENTO
  Widget _tarjetaDocumento({
    required IconData icono,
    required String titulo,
    required String descripcion,
    required String numero,
    required Color colorIcono,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(
                color: AppColors.cardShadow,
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(
                  color: colorIcono.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icono,
                  color: colorIcono,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Textos.t('DOCUMENTO')} $numero',
                      style: TextStyle(
                        color: colorIcono,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      descripcion,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 25,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // NOTA INFORMATIVA
  Widget _notaInformativa(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context.t(
                'Puedes consultar estos documentos cuando lo necesites desde tu perfil.',
              ),
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// MANUAL DE USUARIO EN PDF
class ManualUsuarioScreen extends StatelessWidget {
  const ManualUsuarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // La ruta cambia según el idioma elegido
    final rutaManual = IdiomaScope.of(context) == IdiomaApp.en
        ? 'assets/documentos/MANUAL_DE_USUARIO_ingles.pdf'
        : 'assets/documentos/MANUAL_DE_USUARIO.pdf';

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
            onHorizontalDragEnd: (details) {
              if ((details.primaryVelocity ?? 0) > 250) {
                Navigator.maybePop(context);
              }
            },
            child: Column(
              children: [
                // ENCABEZADO DEL MANUAL
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 14, 22, 22),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(25),
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                        tooltip: context.t('Volver a documentos'),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.t('Manual de usuario'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.t('Guía de Mi Ruta Cafetera'),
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
                ),

                // VISOR DEL PDF
                Expanded(
                  child: Container(
                    color: AppColors.background,
                    child: SfPdfViewer.asset(
                      rutaManual,
                      key: ValueKey(rutaManual),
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
}