import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/scan_history.dart';
import '../providers/scan_history_provider.dart';
import 'product_details_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isTorchOn = false;
  bool _hasScanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    _hasScanned = true;
    HapticFeedback.heavyImpact();

    final value = barcode!.rawValue!;
    final type = barcode.format.name.contains('QR')
        ? 'QR Code'
        : 'Code-barres';

    _saveToHistory(type, value);
    _handleResult(type, value);
  }

  Future<void> _saveToHistory(String type, String value) async {
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    final lastScan = prefs.getString('last_scan_value');

    if (lastScan == value) return;

    await prefs.setString('last_scan_value', value);

    if (!mounted) return;
    final entry = ScanHistory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      value: value,
      createdAt: DateTime.now(),
    );
    context.read<ScanHistoryProvider>().addEntry(entry);
  }

  void _handleResult(String type, String value) {
    if (type == 'Code-barres') {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ProductDetailsScreen(barcode: value),
        ),
      );
    } else {
      _showQRResult(value);
    }
  }

  void _showQRResult(String value) {
    final isUrl = value.startsWith('http://') || value.startsWith('https://');

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.qr_code, color: Theme.of(ctx).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'QR Code détecté',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: SelectableText(
                  value,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: 24),
              if (isUrl)
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Ouvrir le lien'),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      setState(() => _hasScanned = false);
                    },
                    child: const Text('Scanner à nouveau'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner'),
        actions: [
          IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on : Icons.flash_off,
            ),
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _isTorchOn = !_isTorchOn);
            },
            tooltip: 'Lampe torche',
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          _ScanOverlay(theme: theme),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Placez le code dans le cadre',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  final ThemeData theme;

  const _ScanOverlay({required this.theme});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.colorScheme.primary,
              width: 3,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
    );
  }
}
