import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/glass_card.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _manualController = TextEditingController();
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  
  bool _isCameraActive = false;
  bool _isProcessing = false;
  String? _errorMsg;
  String? _successMsg;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        _stopScanner();
        setState(() {
          _errorMsg = null;
          _successMsg = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _manualController.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  void _processQrResult(String decodedText) {
    if (_isProcessing) return;
    
    // Parse token from decodedText
    // Standard formats: 
    // - http://localhost:5173/emergency/5e9b882ac3f381c810c9c27b
    // - medsecure/emergency/5e9b882ac3f381c810c9c27b
    // - 5e9b882ac3f381c810c9c27b
    String token = decodedText.trim();
    if (token.contains('/emergency/')) {
      final parts = token.split('/emergency/');
      token = parts.last;
    }

    if (token.isEmpty) {
      setState(() {
        _errorMsg = 'Invalid QR code layout. Code contains no emergency token.';
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _successMsg = 'QR Code decoded successfully!';
      _errorMsg = null;
    });

    _stopScanner();

    // Navigate after a brief success animation delay
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        context.go('/emergency/$token');
      }
    });
  }

  void _startScanner() async {
    setState(() {
      _isCameraActive = true;
      _errorMsg = null;
      _successMsg = null;
    });
    try {
      await _scannerController.start();
    } catch (e) {
      setState(() {
        _isCameraActive = false;
        _errorMsg = 'Camera access denied or hardware not available.';
      });
    }
  }

  void _stopScanner() async {
    if (_isCameraActive) {
      await _scannerController.stop();
      if (mounted) {
        setState(() {
          _isCameraActive = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Scan Patient Identity'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Branding header
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.colorPrimary.withOpacity(0.1),
                  border: Border.all(color: AppColors.colorPrimary.withOpacity(0.2)),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 14, color: AppColors.colorPrimary),
                    SizedBox(width: 6),
                    Text(
                      'SECURE DECRYPTION PORTAL',
                      style: TextStyle(
                        color: AppColors.colorPrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Scan Patient Identity',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            const Text(
              "Scan another patient's QR code to view their critical health details instantly. Your identity will be logged for security audit tracing.",
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Main Scanner Card
            GlassCard(
              borderColor: AppColors.glassBorder,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Custom Tabs
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          color: AppColors.colorPrimary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: AppColors.textSecondary,
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                        tabs: const [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt_outlined, size: 14),
                                SizedBox(width: 4),
                                Text('Camera'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.file_upload_outlined, size: 14),
                                SizedBox(width: 4),
                                Text('Upload'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.link, size: 14),
                                SizedBox(width: 4),
                                Text('Simulator'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Alerts
                    if (_errorMsg != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.colorDanger.withOpacity(0.1),
                          border: Border.all(color: AppColors.colorDanger.withOpacity(0.25)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.colorDanger, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _errorMsg!,
                                style: const TextStyle(color: AppColors.colorDanger, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                    if (_successMsg != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.colorSuccess.withOpacity(0.1),
                          border: Border.all(color: AppColors.colorSuccess.withOpacity(0.25)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_outline, color: AppColors.colorSuccess, size: 18),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _successMsg!,
                                style: const TextStyle(color: AppColors.colorSuccess, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Tab contents
                    SizedBox(
                      height: 260,
                      child: TabBarView(
                        controller: _tabController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          // Tab 1: Camera
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: 240,
                                    color: Colors.black.withOpacity(0.3),
                                    child: _isCameraActive
                                        ? MobileScanner(
                                            controller: _scannerController,
                                            onDetect: (capture) {
                                              final barcodes = capture.barcodes;
                                              for (final bc in barcodes) {
                                                if (bc.rawValue != null) {
                                                  _processQrResult(bc.rawValue!);
                                                  break;
                                                }
                                              }
                                            },
                                          )
                                        : const Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.videocam_off_outlined,
                                                    color: AppColors.textMuted, size: 40),
                                                SizedBox(height: 8),
                                                Text(
                                                  'Scanner is offline',
                                                  style: TextStyle(
                                                      color: AppColors.textSecondary,
                                                      fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _isCameraActive ? _stopScanner : _startScanner,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isCameraActive ? AppColors.bgTertiary : AppColors.colorPrimary,
                                  minimumSize: const Size(200, 44),
                                ),
                                child: Text(_isCameraActive ? 'Stop Camera' : 'Start Camera'),
                              ),
                            ],
                          ),

                          // Tab 2: Upload File
                          Center(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.15),
                                border: Border.all(
                                  color: AppColors.colorPrimary.withOpacity(0.2),
                                  style: BorderStyle.solid,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.cloud_upload_outlined,
                                      color: AppColors.colorPrimary, size: 40),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Upload QR Image',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'For mobile simulation, please use the Camera scanner or copy the token into the Simulator tab.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton(
                                    onPressed: () {
                                      _tabController.animateTo(2);
                                    },
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(180, 36),
                                    ),
                                    child: const Text('Use Simulator Instead', style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // Tab 3: Simulator
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Emergency QR URL or Token',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                controller: _manualController,
                                decoration: const InputDecoration(
                                  hintText: 'e.g. 5e9b882ac3f381c810c9c27b or copy link...',
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Input any patient emergency ID token or URL to simulate scanning. Paramedic auditing will be registered.',
                                style: TextStyle(color: AppColors.textMuted, fontSize: 11, height: 1.4),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  final val = _manualController.text.trim();
                                  if (val.isEmpty) {
                                    setState(() {
                                      _errorMsg = 'Please input a valid emergency link or token.';
                                    });
                                    return;
                                  }
                                  _processQrResult(val);
                                },
                                child: const Text('Simulate Secure Scan'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
