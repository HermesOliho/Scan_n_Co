import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/scan_history.dart';
import '../providers/scan_history_provider.dart';

class QRGeneratorScreen extends StatefulWidget {
  const QRGeneratorScreen({super.key});

  @override
  State<QRGeneratorScreen> createState() => _QRGeneratorScreenState();
}

class _QRGeneratorScreenState extends State<QRGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dataController = TextEditingController();
  final _ssidController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedType = 'Texte';
  String _securityType = 'WPA';
  Color _qrColor = Colors.black;
  Color _bgColor = Colors.white;
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _isSaved = false;

  String get _qrData {
    switch (_selectedType) {
      case 'URL':
        final text = _dataController.text.trim();
        if (text.isEmpty) return '';
        if (!text.startsWith('http://') && !text.startsWith('https://')) {
          return 'https://$text';
        }
        return text;
      case 'WiFi':
        final ssid = _ssidController.text.trim();
        final password = _passwordController.text.trim();
        if (ssid.isEmpty) return '';
        if (password.isEmpty) {
          return 'WIFI:S:$ssid;T:nopass;;';
        }
        return 'WIFI:S:$ssid;T:$_securityType;P:$password;;';
      default:
        return _dataController.text.trim();
    }
  }

  bool get _isDataValid {
    switch (_selectedType) {
      case 'URL':
        return _dataController.text.trim().isNotEmpty;
      case 'WiFi':
        return _ssidController.text.trim().isNotEmpty;
      default:
        return _dataController.text.trim().isNotEmpty;
    }
  }

  Future<void> _saveQR() async {
    if (!_isDataValid) return;

    try {
      final Uint8List? imageData = await _screenshotController.capture(
        delay: const Duration(milliseconds: 100),
        pixelRatio: 3.0,
      );

      if (imageData == null) return;

      final directory = await getApplicationDocumentsDirectory();
      final fileName =
          'qr_code_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(imageData);

      if (!mounted) return;
      final entry = ScanHistory(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: 'Généré',
        value: _qrData,
        createdAt: DateTime.now(),
      );
      context.read<ScanHistoryProvider>().addEntry(entry);

      setState(() => _isSaved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('QR Code sauvegardé : $fileName'),
          behavior: SnackBarBehavior.floating,
        ),
      );

      await Future.delayed(const Duration(seconds: 2));
      if (mounted) setState(() => _isSaved = false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la sauvegarde : $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    _dataController.dispose();
    _ssidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Générer un QR Code'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Type de données',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Texte', label: Text('Texte')),
                ButtonSegment(value: 'URL', label: Text('URL')),
                ButtonSegment(value: 'WiFi', label: Text('WiFi')),
              ],
              selected: {_selectedType},
              onSelectionChanged: (selected) {
                setState(() => _selectedType = selected.first);
              },
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: _buildForm(),
            ),
            const SizedBox(height: 24),
            if (_isDataValid) ...[
              Text(
                'Aperçu du QR Code',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Screenshot(
                  controller: _screenshotController,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _bgColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: QrImageView(
                      data: _qrData,
                      version: QrVersions.auto,
                      size: 250,
                      eyeStyle: QrEyeStyle(color: _qrColor),
                      dataModuleStyle: QrDataModuleStyle(color: _qrColor),
                      backgroundColor: _bgColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Personnalisation',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ColorPickerButton(
                      label: 'Couleur QR',
                      color: _qrColor,
                      onColorChanged: (color) =>
                          setState(() => _qrColor = color),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ColorPickerButton(
                      label: 'Couleur fond',
                      color: _bgColor,
                      onColorChanged: (color) =>
                          setState(() => _bgColor = color),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaved ? null : _saveQR,
                  icon: Icon(_isSaved ? Icons.check : Icons.save),
                  label: Text(
                      _isSaved ? 'Sauvegardé !' : 'Sauvegarder en image'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    switch (_selectedType) {
      case 'URL':
        return TextFormField(
          controller: _dataController,
          decoration: const InputDecoration(
            labelText: 'URL',
            hintText: 'https://exemple.com',
            prefixIcon: Icon(Icons.link),
          ),
          keyboardType: TextInputType.url,
          onChanged: (_) => setState(() {}),
        );
      case 'WiFi':
        return Column(
          children: [
            TextFormField(
              controller: _ssidController,
              decoration: const InputDecoration(
                labelText: 'SSID (Nom du réseau)',
                hintText: 'Nom du WiFi',
                prefixIcon: Icon(Icons.wifi),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Mot de passe (optionnel)',
                hintText: 'Mot de passe WiFi',
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _securityType,
              decoration: const InputDecoration(
                labelText: 'Type de sécurité',
                prefixIcon: Icon(Icons.security),
              ),
              items: const [
                DropdownMenuItem(value: 'WPA', child: Text('WPA/WPA2')),
                DropdownMenuItem(value: 'WEP', child: Text('WEP')),
                DropdownMenuItem(value: 'nopass', child: Text('Aucun')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _securityType = value);
                }
              },
            ),
          ],
        );
      default:
        return TextFormField(
          controller: _dataController,
          decoration: const InputDecoration(
            labelText: 'Texte',
            hintText: 'Entrez votre texte ici...',
            prefixIcon: Icon(Icons.text_fields),
          ),
          maxLines: 3,
          onChanged: (_) => setState(() {}),
        );
    }
  }
}

class _ColorPickerButton extends StatelessWidget {
  final String label;
  final Color color;
  final ValueChanged<Color> onColorChanged;

  const _ColorPickerButton({
    required this.label,
    required this.color,
    required this.onColorChanged,
  });

  static const List<Color> _presetColors = [
    Colors.black,
    Colors.white,
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lime,
    Colors.yellow,
    Colors.orange,
    Colors.brown,
    Colors.grey,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _showColorPicker(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color == Colors.white
                    ? theme.colorScheme.outlineVariant
                    : Colors.transparent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showColorPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(label),
          content: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _presetColors.map((c) {
              final isSelected = c.toARGB32() == color.toARGB32();
              return GestureDetector(
                onTap: () {
                  onColorChanged(c);
                  Navigator.of(ctx).pop();
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(ctx).colorScheme.primary
                          : c == Colors.white
                              ? Theme.of(ctx).colorScheme.outlineVariant
                              : Colors.transparent,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
