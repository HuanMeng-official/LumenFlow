import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../services/phone_link/phone_link_models.dart';

/// 手机端摄像头扫码页（识别电脑端 LumenFlow 配对二维码）。
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: const [BarcodeFormat.qrCode],
  );
  bool _handled = false;
  bool _torchOn = false;
  String? _hintError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null || raw.trim().isEmpty) continue;
      final parsed = PhoneLinkPairingPayload.tryParse(raw);
      if (parsed != null) {
        _handled = true;
        SwiftHaptics.selection();
        if (mounted) {
          Navigator.of(context).pop<String>(raw);
        }
        return;
      }
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(() => _hintError = l10n.phoneLinkInvalidQr);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.black,
      navigationBar: CupertinoNavigationBar(
        backgroundColor: CupertinoColors.black.withValues(alpha: 0.55),
        border: null,
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l10n.cancel,
            style: const TextStyle(color: CupertinoColors.white),
          ),
        ),
        middle: Text(
          l10n.phoneLinkScanQr,
          style: const TextStyle(color: CupertinoColors.white),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () async {
            await _controller.toggleTorch();
            if (!mounted) return;
            setState(() => _torchOn = !_torchOn);
          },
          child: Icon(
            _torchOn ? CupertinoIcons.bolt_fill : CupertinoIcons.bolt_slash,
            color: CupertinoColors.white,
            size: 20,
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 248,
                height: 248,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: CupertinoColors.white.withValues(alpha: 0.9),
                    width: 2.5,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: MediaQuery.paddingOf(context).bottom + 36,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: CupertinoColors.black.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  _hintError ?? l10n.phoneLinkScanHint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _hintError != null
                        ? const Color(0xFFFF6961)
                        : CupertinoColors.white,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
