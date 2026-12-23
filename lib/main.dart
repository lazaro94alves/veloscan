import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;

const MethodChannel saverChannel = MethodChannel('com.lazaro.veloscan/saver');
final ValueNotifier<String> appLang = ValueNotifier<String>('en');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );
  final sysLang = ui.PlatformDispatcher.instance.locale.languageCode;
  const supported = ['pt', 'en', 'es'];
  appLang.value = supported.contains(sysLang) ? sysLang : 'en';
  _initConsentAndAds();
  runApp(const VeloScanApp());
}

void _initConsentAndAds() {
  ConsentInformation.instance.requestConsentInfoUpdate(
    ConsentRequestParameters(),
    () async {
      if (await ConsentInformation.instance.isConsentFormAvailable()) {
        ConsentForm.loadAndShowConsentFormIfRequired((_) => MobileAds.instance.initialize());
      } else {
        MobileAds.instance.initialize();
      }
    },
    (_) => MobileAds.instance.initialize(),
  );
}

Future<bool> hasActiveInternet() async {
  try {
    final host = 'clients3' '.google.com';
    final res = await http.get(Uri.https(host, '/generate_204')).timeout(const Duration(seconds: 4));
    return res.statusCode == 204 || res.statusCode == 200;
  } catch (_) {
    return false;
  }
}

BoxDecoration soft3DCard({double radius = 28, Color color = Colors.white}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: Colors.white, width: 2),
    boxShadow: [
      BoxShadow(color: const Color(0xFF1E3A8A).withValues(alpha: 0.09), blurRadius: 24, offset: const Offset(0, 12)),
      BoxShadow(color: Colors.white.withValues(alpha: 0.9), blurRadius: 8, offset: const Offset(0, -3)),
    ],
  );
}

Widget soft3DButton({required String label, required IconData icon, required List<Color> colors, required VoidCallback? onTap}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity,
      height: 58,
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(color: colors.last.withValues(alpha: 0.38), blurRadius: 16, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
        ],
      ),
    ),
  );
}
class S {
  static String t(String key) {
    const data = {
      'pt': {
        'subtitle': 'Scanner Rápido de Documentos & Fotos em PDF',
        'start': 'COMEÇAR AGORA',
        'creator': 'Criado por Lázaro Alves',
        'version': 'VeloScan 3D Pro • Versão 1.0',
        'no_net': 'Conecte-se à internet para usar o VeloScan.',
        'choose_title': 'Escolha a Origem',
        'choose_sub': 'Digitalize com a câmera ou importe fotos da galeria',
        'open_cam': 'ABRIR CÂMERA',
        'open_cam_sub': 'Resolução Máxima + Recorte',
        'open_gal': 'BUSCAR NA GALERIA',
        'open_gal_sub': 'Múltiplas fotos',
        'crop_title': 'Ajustar Cantos e Girar',
        'crop_btn': 'Recortar / Girar',
        'review_title': 'Revisar Documento',
        'discard': 'DESCARTAR',
        'use_btn': 'USAR',
        'building': 'Gerando PDF em Alta Definição...',
        'loading_ad': 'Carregando PDF...',
        'ad_wait': 'Assista ao vídeo completo para continuar.',
        'ready_title': 'PDF Pronto!',
        'ready_sub': 'Documento PDF gerado com sucesso',
        'save_phone': 'SALVAR NO CELULAR',
        'saved_ok': 'Salvo em Downloads / VeloScan!',
        'share_title': 'Compartilhar PDF via:',
        'whatsapp': 'WhatsApp',
        'email': 'E-mail',
        'others': 'Outros Apps',
        'new_scan': 'NOVO DOCUMENTO',
      },
      'en': {
        'subtitle': 'Fast Document & Photo to PDF Scanner',
        'start': 'START NOW',
        'creator': 'Created by Lázaro Alves',
        'version': 'VeloScan 3D Pro • Version 1.0',
        'no_net': 'Connect to the internet to use VeloScan.',
        'choose_title': 'Choose Source',
        'choose_sub': 'Scan with camera or import photos from gallery',
        'open_cam': 'OPEN CAMERA',
        'open_cam_sub': 'Max Resolution + Crop',
        'open_gal': 'PICK FROM GALLERY',
        'open_gal_sub': 'Multiple photos',
        'crop_title': 'Adjust Corners & Rotate',
        'crop_btn': 'Crop / Rotate',
        'review_title': 'Review Document',
        'discard': 'DISCARD',
        'use_btn': 'USE',
        'building': 'Creating High-Definition PDF...',
        'loading_ad': 'Loading PDF...',
        'ad_wait': 'Watch the full video to continue.',
        'ready_title': 'PDF Ready!',
        'ready_sub': 'PDF document created successfully',
        'save_phone': 'SAVE TO PHONE',
        'saved_ok': 'Saved in Downloads / VeloScan!',
        'share_title': 'Share PDF via:',
        'whatsapp': 'WhatsApp',
        'email': 'E-mail',
        'others': 'Other Apps',
        'new_scan': 'NEW DOCUMENT',
      },
      'es': {
        'subtitle': 'Escáner Rápido de Documentos y Fotos a PDF',
        'start': 'EMPEZAR AHORA',
        'creator': 'Creado por Lázaro Alves',
        'version': 'VeloScan 3D Pro • Versión 1.0',
        'no_net': 'Conéctate a internet para usar VeloScan.',
        'choose_title': 'Elige el Origen',
        'choose_sub': 'Escanea con la cámara o importa fotos de galería',
        'open_cam': 'ABRIR CÁMARA',
        'open_cam_sub': 'Resolución Máxima + Recorte',
        'open_gal': 'BUSCAR EN GALERÍA',
        'open_gal_sub': 'Múltiples fotos',
        'crop_title': 'Ajustar Esquinas y Girar',
        'crop_btn': 'Recortar / Girar',
        'review_title': 'Revisar Documento',
        'discard': 'DESCARTAR',
        'use_btn': 'USAR',
        'building': 'Generando PDF en Alta Definición...',
        'loading_ad': 'Cargando PDF...',
        'ad_wait': 'Mira el video completo para continuar.',
        'ready_title': '¡PDF Listo!',
        'ready_sub': 'Documento PDF creado con éxito',
        'save_phone': 'GUARDAR EN EL TELÉFONO',
        'saved_ok': '¡Guardado en Descargas / VeloScan!',
        'share_title': 'Compartir PDF por:',
        'whatsapp': 'WhatsApp',
        'email': 'Correo',
        'others': 'Otras Apps',
        'new_scan': 'NUEVO DOCUMENTO',
      },
    };
    return data[appLang.value]?[key] ?? data['en']![key]!;
  }
}

class VeloScanApp extends StatelessWidget {
  const VeloScanApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VeloScan',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFEEF4FC),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E60F2)),
      ),
      home: const WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _onStart(BuildContext context) async {
    if (!await hasActiveInternet()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('no_net')), backgroundColor: const Color(0xFFEF4444)),
      );
      return;
    }
    if (!context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SourceSelectScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (_, __, ___) {
        return Scaffold(
          backgroundColor: const Color(0xFFEEF4FC),
          body: Stack(
            children: [
              Container(
                height: 250,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0D254C), Color(0xFF1E60F2), Color(0xFF60A5FA)],
                  ),
                  borderRadius: BorderRadius.vertical(bottom: Radius.elliptical(260, 70)),
                ),
              ),
              SafeArea(
                minimum: const EdgeInsets.only(top: 12, bottom: 20),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
                        decoration: soft3DCard(radius: 30),
                        child: Column(
                          children: [
                            Container(
                              width: 134,
                              height: 134,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(34),
                                boxShadow: [BoxShadow(color: const Color(0xFF1E60F2).withValues(alpha: 0.32), blurRadius: 24, offset: const Offset(0, 12))],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(34),
                                child: Image.asset('assets/logo.png', fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text('VeloScan', style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), letterSpacing: 0.6)),
                            const SizedBox(height: 6),
                            Text(S.t('subtitle'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, color: Color(0xFF475569), height: 1.35)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: soft3DCard(radius: 30),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [_langBtn('pt', 'Português'), _langBtn('en', 'English'), _langBtn('es', 'Español')],
                        ),
                      ),
                      Column(
                        children: [
                          soft3DButton(
                            label: S.t('start'),
                            icon: Icons.document_scanner_rounded,
                            colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                            onTap: () => _onStart(context),
                          ),
                          const SizedBox(height: 14),
                          Text(S.t('version'), style: const TextStyle(fontSize: 11.5, color: Color(0xFF94A3B8))),
                          const SizedBox(height: 2),
                          Text(S.t('creator'), style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _langBtn(String code, String label) {
    final active = appLang.value == code;
    return GestureDetector(
      onTap: () => appLang.value = code,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          gradient: active ? const LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)]) : null,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.white : const Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}

Future<String?> openCropper(String path) async {
  final cropped = await ImageCropper().cropImage(
    sourcePath: path,
    compressQuality: 100,
    uiSettings: [
      AndroidUiSettings(
        toolbarTitle: S.t('crop_title'),
        toolbarColor: const Color(0xFF1E60F2),
        toolbarWidgetColor: Colors.white,
        activeControlsWidgetColor: const Color(0xFF1E60F2),
        initAspectRatio: CropAspectRatioPreset.original,
        lockAspectRatio: false,
      ),
    ],
  );
  return cropped?.path;
}

class SourceSelectScreen extends StatefulWidget {
  const SourceSelectScreen({super.key});
  @override
  State<SourceSelectScreen> createState() => _SourceSelectScreenState();
}

class _SourceSelectScreenState extends State<SourceSelectScreen> {
  Future<void> _openNativeCamera() async {
    if (!await hasActiveInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: const Color(0xFFEF4444)));
      return;
    }
    final photo = await ImagePicker().pickImage(source: ImageSource.camera);
    if (photo == null || !mounted) return;
    final croppedPath = await openCropper(photo.path);
    if (!mounted) return;
    final finalPath = croppedPath ?? photo.path;
    final rePick = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ReviewScreen(imagePaths: [finalPath], fromCamera: true)),
    );
    if (rePick == true && mounted) _openNativeCamera();
  }

  Future<void> _pickFromGallery() async {
    if (!await hasActiveInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: const Color(0xFFEF4444)));
      return;
    }
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isEmpty || !mounted) return;
    final paths = picked.map((e) => e.path).toList();
    if (paths.length == 1) {
      final cropped = await openCropper(paths.first);
      if (cropped != null) paths[0] = cropped;
    }
    if (!mounted) return;
    final rePick = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ReviewScreen(imagePaths: paths, fromCamera: false)),
    );
    if (rePick == true && mounted) _pickFromGallery();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0F172A),
        title: const Text('VeloScan', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 20),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(S.t('choose_title'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
              const SizedBox(height: 6),
              Text(S.t('choose_sub'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 14.5, color: Color(0xFF64748B))),
              const SizedBox(height: 30),
              _sourceCard3D(
                title: S.t('open_cam'),
                subtitle: S.t('open_cam_sub'),
                icon: Icons.camera_alt_rounded,
                colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                onTap: _openNativeCamera,
              ),
              const SizedBox(height: 18),
              _sourceCard3D(
                title: S.t('open_gal'),
                subtitle: S.t('open_gal_sub'),
                icon: Icons.photo_library_rounded,
                colors: const [Color(0xFF22C55E), Color(0xFF15803D)],
                onTap: _pickFromGallery,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sourceCard3D({required String title, required String subtitle, required IconData icon, required List<Color> colors, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: soft3DCard(radius: 26),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: colors.last.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 6))],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(color: colors.first.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                    child: Text(subtitle, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: colors.last)),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: colors.last, size: 18),
          ],
        ),
      ),
    );
  }
}


class ReviewScreen extends StatefulWidget {
  final List<String> imagePaths;
  final bool fromCamera;
  const ReviewScreen({super.key, required this.imagePaths, required this.fromCamera});
  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late List<String> _paths;
  int _currentIndex = 0;
  bool _isBuilding = false;
  bool _isWaitingAd = false;
  RewardedAd? _rewardedAd;
  final String _rewardedId = 'ca-app-pub-1196327630205654/1578494212';

  @override
  void initState() {
    super.initState();
    _paths = List<String>.from(widget.imagePaths);
    _loadAd();
  }

  void _loadAd() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rewardedAd = ad, onAdFailedToLoad: (_) => _rewardedAd = null),
    );
  }

  Future<void> _cropCurrentPage() async {
    if (_isBuilding || _isWaitingAd) return;
    final cropped = await openCropper(_paths[_currentIndex]);
    if (cropped != null && mounted) {
      setState(() => _paths[_currentIndex] = cropped);
    }
  }

  Future<void> _generatePdfAndAdvance() async {
    setState(() => _isBuilding = true);
    try {
      final pdf = pw.Document();
      for (final path in _paths) {
        final bytes = await File(path).readAsBytes();
        final image = pw.MemoryImage(bytes);
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(14),
            build: (_) => pw.Center(child: pw.Image(image, fit: pw.BoxFit.contain)),
          ),
        );
      }
      final dir = await getTemporaryDirectory();
      final name = 'VeloScan_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final pdfFile = File('${dir.path}/$name');
      await pdfFile.writeAsBytes(await pdf.save());
      if (!mounted) return;
      setState(() => _isBuilding = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => PdfResultScreen(pdfPath: pdfFile.path, pdfName: name, pageCount: _paths.length)),
      );
    } catch (_) {
      if (mounted) setState(() => _isBuilding = false);
    }
  }

  Future<void> _onUseTap() async {
    if (_isBuilding || _isWaitingAd) return;
    if (!await hasActiveInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: const Color(0xFFEF4444)));
      return;
    }
    if (_rewardedAd == null) {
      setState(() => _isWaitingAd = true);
      _loadAd();
      for (int i = 0; i < 8; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_rewardedAd != null) break;
      }
      if (mounted) setState(() => _isWaitingAd = false);
    }
    if (_rewardedAd != null) {
      bool earned = false;
      final ad = _rewardedAd!;
      _rewardedAd = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) async {
          a.dispose();
          _loadAd();
          await Future.delayed(const Duration(milliseconds: 400));
          if (earned) {
            _generatePdfAndAdvance();
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('ad_wait'))));
          }
        },
        onAdFailedToShowFullScreenContent: (a, _) {
          a.dispose();
          _loadAd();
          _generatePdfAndAdvance();
        },
      );
      ad.show(onUserEarnedReward: (_, __) => earned = true);
    } else {
      _generatePdfAndAdvance();
    }
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        title: Text('${S.t('review_title')} (${_paths.length})', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        actions: [
          TextButton.icon(
            onPressed: (_isBuilding || _isWaitingAd) ? null : _cropCurrentPage,
            icon: const Icon(Icons.crop_rotate_rounded, color: Color(0xFF1E60F2), size: 20),
            label: Text(S.t('crop_btn'), style: const TextStyle(color: Color(0xFF1E60F2), fontWeight: FontWeight.w800, fontSize: 13)),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  itemCount: _paths.length,
                  onPageChanged: (idx) => setState(() => _currentIndex = idx),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.all(18),
                    child: Container(
                      decoration: soft3DCard(radius: 24),
                      padding: const EdgeInsets.all(10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.file(File(_paths[i]), fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFEF4444), side: const BorderSide(color: Color(0xFFEF4444), width: 1.8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                              onPressed: (_isBuilding || _isWaitingAd) ? null : () => Navigator.pop(context, true),
                              icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                              label: Text(S.t('discard'), style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF16A34A), foregroundColor: Colors.white, elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                              onPressed: _onUseTap,
                              icon: const Icon(Icons.picture_as_pdf_rounded, color: Colors.white),
                              label: Text(S.t('use_btn'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isBuilding || _isWaitingAd)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: soft3DCard(radius: 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Color(0xFF1E60F2)),
                      const SizedBox(height: 16),
                      Text(_isWaitingAd ? S.t('loading_ad') : S.t('building'), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class PdfResultScreen extends StatefulWidget {
  final String pdfPath;
  final String pdfName;
  final int pageCount;
  const PdfResultScreen({super.key, required this.pdfPath, required this.pdfName, required this.pageCount});
  @override
  State<PdfResultScreen> createState() => _PdfResultScreenState();
}

class _PdfResultScreenState extends State<PdfResultScreen> {
  bool _isSaved = false;
  bool _adBusy = false;
  RewardedAd? _rewardedAd;
  final String _rewardedId = 'ca-app-pub-1196327630205654/1578494212';

  @override
  void initState() {
    super.initState();
    _loadRewarded();
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: (ad) => _rewardedAd = ad, onAdFailedToLoad: (_) => _rewardedAd = null),
    );
  }

  Future<void> _showAdThenRun(Future<void> Function() action) async {
    if (_adBusy) return;
    if (!await hasActiveInternet()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('no_net')), backgroundColor: const Color(0xFFEF4444)));
      return;
    }
    setState(() => _adBusy = true);
    if (_rewardedAd == null) {
      _loadRewarded();
      for (int i = 0; i < 8; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_rewardedAd != null) break;
      }
    }
    if (_rewardedAd != null) {
      bool earned = false;
      final ad = _rewardedAd!;
      _rewardedAd = null;
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (a) async {
          a.dispose();
          _loadRewarded();
          await Future.delayed(const Duration(milliseconds: 450));
          if (mounted) setState(() => _adBusy = false);
          if (earned) {
            await action();
          } else if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.t('ad_wait'))));
          }
        },
        onAdFailedToShowFullScreenContent: (a, _) async {
          a.dispose();
          _loadRewarded();
          if (mounted) setState(() => _adBusy = false);
          await action();
        },
      );
      ad.show(onUserEarnedReward: (_, __) => earned = true);
    } else {
      if (mounted) setState(() => _adBusy = false);
      await action();
    }
  }

  Future<void> _saveToPhoneAction() async {
    if (_isSaved) return;
    final ok = await saverChannel.invokeMethod<bool>('savePdfToDownloads', {'path': widget.pdfPath, 'name': widget.pdfName});
    if (!mounted) return;
    if (ok == true) {
      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${S.t('saved_ok')} (${widget.pdfName})'), backgroundColor: const Color(0xFF16A34A)));
    }
  }

  Future<void> _shareAction(String channel) async {
    final subject = channel == 'email' ? widget.pdfName : null;
    await Share.shareXFiles([XFile(widget.pdfPath)], subject: subject);
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF4FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF0F172A),
        automaticallyImplyLeading: false,
        title: const Text('VeloScan PDF', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Stack(
        children: [
          SafeArea(
            top: false,
            minimum: const EdgeInsets.only(bottom: 24),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(26),
                    decoration: soft3DCard(radius: 28),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFFF87171), Color(0xFFDC2626)]),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [BoxShadow(color: const Color(0xFFDC2626).withValues(alpha: 0.35), blurRadius: 16, offset: const Offset(0, 8))],
                          ),
                          child: const Icon(Icons.picture_as_pdf_rounded, size: 48, color: Colors.white),
                        ),
                        const SizedBox(height: 18),
                        Text(S.t('ready_title'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                        const SizedBox(height: 6),
                        Text('${S.t('ready_sub')} (${widget.pageCount} p.)', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xFF475569))),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      soft3DButton(
                        label: S.t('save_phone'),
                        icon: _isSaved ? Icons.check_circle_rounded : Icons.download_rounded,
                        colors: _isSaved ? const [Color(0xFF475569), Color(0xFF1E293B)] : const [Color(0xFF22C55E), Color(0xFF15803D)],
                        onTap: _isSaved ? null : () => _showAdThenRun(_saveToPhoneAction),
                      ),
                      const SizedBox(height: 22),
                      Text(S.t('share_title'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _shareBtn3D('whatsapp', S.t('whatsapp'), Icons.chat_rounded, const [Color(0xFF4ADE80), Color(0xFF16A34A)]),
                          const SizedBox(width: 10),
                          _shareBtn3D('email', S.t('email'), Icons.email_rounded, const [Color(0xFF60A5FA), Color(0xFF1D4ED8)]),
                          const SizedBox(width: 10),
                          _shareBtn3D('others', S.t('others'), Icons.share_rounded, const [Color(0xFFF87171), Color(0xFFDC2626)]),
                        ],
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: TextButton.icon(
                      onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                      icon: const Icon(Icons.home_rounded, color: Color(0xFF1E60F2)),
                      label: Text(S.t('new_scan'), style: const TextStyle(color: Color(0xFF1E60F2), fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_adBusy)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: soft3DCard(radius: 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(color: Color(0xFF1E60F2)),
                      const SizedBox(height: 16),
                      Text(S.t('loading_ad'), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _shareBtn3D(String id, String label, IconData icon, List<Color> colors) {
    return Expanded(
      child: InkWell(
        onTap: () => _showAdThenRun(() => _shareAction(id)),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: soft3DCard(radius: 20),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            ],
          ),
        ),
      ),
    );
  }
}
