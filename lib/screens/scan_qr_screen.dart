
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'pesanan_screen.dart';

class ScanQrScreen extends StatefulWidget {
  const ScanQrScreen({super.key});

  @override
  State<ScanQrScreen> createState() => _ScanQrScreenState();
}

class _ScanQrScreenState extends State<ScanQrScreen> {
  static const String kodeQrResmi =
      'REDSCAN-ORDER-ACCESS-2026';

  late final MobileScannerController scannerController;

  bool sedangMemproses = false;
  bool sedangMembukaKamera = false;

  @override
  void initState() {
    super.initState();

    scannerController = MobileScannerController(
      facing: CameraFacing.back,
      detectionSpeed: DetectionSpeed.normal,
      formats: const [
        BarcodeFormat.qrCode,
      ],
    );
  }

  // ==========================================
  // PROSES HASIL SCAN QR
  // ==========================================

  void prosesHasilScan(BarcodeCapture capture) {
    if (sedangMemproses) return;

    if (capture.barcodes.isEmpty) return;

    final String? hasilScan =
        capture.barcodes.first.rawValue;

    if (hasilScan == null) return;

    if (hasilScan.trim() == kodeQrResmi) {
      sedangMemproses = true;

      scannerController.stop();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const PesananScreen(),
        ),
      );
    } else {
      sedangMemproses = true;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'QR Code tidak valid. '
            'Silakan scan QR resmi REDScan.',
          ),
          backgroundColor: Colors.red,
        ),
      );

      Future.delayed(
        const Duration(seconds: 2),
        () {
          if (mounted) {
            sedangMemproses = false;
          }
        },
      );
    }
  }

  // ==========================================
  // COBA BUKA KAMERA KEMBALI
  // ==========================================

  Future<void> cobaLagiBukaKamera() async {
    if (sedangMembukaKamera) return;

    setState(() {
      sedangMembukaKamera = true;
    });

    try {
      await scannerController.stop();

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      if (!mounted) return;

      await scannerController.start();
    } catch (e) {
      debugPrint('Gagal membuka kamera: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kamera belum bisa dibuka. '
            'Periksa izin kamera HP kamu.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          sedangMembukaKamera = false;
        });
      }
    }
  }

  // ==========================================
  // DISPOSE
  // ==========================================

  @override
  void dispose() {
    scannerController.dispose();
    super.dispose();
  }

  // ==========================================
  // BUILD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F2),

      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 35),

            // ICON QR
            const Icon(
              Icons.qr_code_scanner,
              size: 55,
              color: Color(0xFF456F74),
            ),

            const SizedBox(height: 15),

            // JUDUL
            const Text(
              'Selamat Datang di REDScan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF402719),
              ),
            ),

            const SizedBox(height: 8),

            // DESKRIPSI
            const Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 35,
              ),
              child: Text(
                'Silakan scan QR Code REDScan yang tersedia '
                'di area pemesanan untuk mulai memilih menu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // AREA KAMERA
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),

                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // MOBILE SCANNER
                      MobileScanner(
                        controller: scannerController,
                        onDetect: prosesHasilScan,

                        // MOBILE_SCANNER 7.5.0
                        // errorBuilder menggunakan 2 parameter
                        errorBuilder: (
                          BuildContext context,
                          MobileScannerException error,
                        ) {
                          return Container(
                            color: Colors.black87,
                            padding: const EdgeInsets.all(20),

                            child: Center(
                              child: Column(
                                mainAxisSize:
                                    MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.camera_alt_outlined,
                                    color: Colors.white,
                                    size: 45,
                                  ),

                                  const SizedBox(
                                    height: 15,
                                  ),

                                  const Text(
                                    'KAMERA GAGAL DIBUKA',
                                    textAlign:
                                        TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight:
                                          FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 12,
                                  ),

                                  Text(
                                    'Kode error: '
                                    '${error.errorCode}',
                                    textAlign:
                                        TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 8,
                                  ),

                                  Text(
                                    error.errorDetails
                                            ?.message ??
                                        'Tidak ada '
                                            'keterangan '
                                            'tambahan.',
                                    textAlign:
                                        TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 18,
                                  ),

                                  // TOMBOL COBA LAGI
                                  FilledButton.icon(
                                    onPressed:
                                        sedangMembukaKamera
                                            ? null
                                            : cobaLagiBukaKamera,

                                    icon:
                                        sedangMembukaKamera
                                            ? const SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth:
                                                      2,
                                                  color:
                                                      Colors.white,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.refresh,
                                              ),

                                    label: Text(
                                      sedangMembukaKamera
                                          ? 'Membuka Kamera...'
                                          : 'Coba Lagi',
                                    ),

                                    style:
                                        FilledButton.styleFrom(
                                      backgroundColor:
                                          const Color(
                                        0xFF8D4A24,
                                      ),
                                      foregroundColor:
                                          Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // KERANGKA QR
                      IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 230,
                            height: 230,

                            decoration: BoxDecoration(
                              border: Border.all(
                                color: const Color(
                                  0xFF8ED1C7,
                                ),
                                width: 4,
                              ),
                              borderRadius:
                                  BorderRadius.circular(20),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // PETUNJUK SCAN
            const Text(
              'Arahkan kamera ke QR Code REDScan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
