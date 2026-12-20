import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/ai_platform/ai_consent_gate.dart';
import '../../../core/services/nvidia/cloud_ocr_service.dart';
import '../../../core/services/ocr_service.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/rivox_alert.dart';
import '../../../shared/design_system/rivox_button.dart';
import '../../../shared/widgets/primary_button.dart';
import 'scan_to_quiz_contract.dart';

/// B34 - Camera-to-Quiz. Live camera preview, capture one or more pages,
/// then a mandatory review step (OCR is never perfect) before the extracted
/// text is handed back to the caller for Library ingestion or instant quiz
/// generation. Pops with the final, learner-edited text (`String`), a
/// `quiz:`-prefixed string for instant quiz mode, `image:` for photo mode,
/// or `null` if cancelled.
class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({
    super.key,
    this.returnImage = false,
    this.instantQuizMode = false,
    this.initialReviewText,
  });

  /// When true, pops with `imageResultPrefix + path` of the first photo
  /// (no OCR), for "ask the tutor about this photo".
  final bool returnImage;

  /// When true, prioritises "Generate quiz now" in the review step so a
  /// learner can scan a page, whiteboard, or worksheet straight into a quiz
  /// without multi-page Library ingestion first.
  final bool instantQuizMode;

  /// Optional pre-filled OCR text for testing the review step directly
  /// without opening hardware cameras.
  @visibleForTesting
  final String? initialReviewText;

  static const String imageResultPrefix = 'image:';
  static const String quizResultPrefix = ScanToQuizContract.quizResultPrefix;

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

enum _CameraInitError { permissionDenied, noCamera, initFailed }

class _CameraScanScreenState extends State<CameraScanScreen> {
  CameraController? _controller;
  final List<String> _capturedPaths = [];
  bool _initializing = true;
  _CameraInitError? _error;
  bool _reviewing = false;

  /// The review text came from cloud OCR (shown so the learner knows).
  bool _usedCloudOcr = false;
  bool _processingOcr = false;
  String? _ocrError;
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialReviewText;
    _textController = TextEditingController(text: initial ?? '');
    if (initial != null) {
      _reviewing = true;
      _initializing = false;
    } else {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) setState(() => _error = _CameraInitError.permissionDenied);
      return;
    }
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        if (mounted) setState(() => _error = _CameraInitError.noCamera);
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(camera, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _error = _CameraInitError.initFailed);
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || controller.value.isTakingPicture) {
      return;
    }
    try {
      final file = await controller.takePicture();
      if (mounted) setState(() => _capturedPaths.add(file.path));
    } catch (_) {
      // Best-effort; a single failed capture shouldn't crash the session.
    }
  }

  void _removePage(int index) {
    setState(() => _capturedPaths.removeAt(index));
  }

  Future<void> _finishScanning() async {
    if (_capturedPaths.isEmpty || _processingOcr) return;
    setState(() {
      _processingOcr = true;
      _ocrError = null;
    });
    if (widget.returnImage) {
      // Photo-for-the-tutor mode: hand back the image itself; the caller
      // reads it with the vision model instead of plain OCR.
      Navigator.of(context).pop('${CameraScanScreen.imageResultPrefix}${_capturedPaths.first}');
      return;
    }
    final ocr = OcrService();
    try {
      final pages = List.of(_capturedPaths);
      var text = '';
      try {
        text = await ocr.recognizePages(pages);
      } catch (_) {
        text = '';
      }
      // Self-healing OCR: on-device ML Kit first (private, offline). When it
      // reads too little (handwriting, a table, a blurry page), retry with
      // NVIDIA Nemotron Parse, only if the learner allowed sending study
      // material to an AI provider.
      var usedCloud = false;
      if (CloudOcrService.onDeviceLooksWeak(text, pages: pages.length) && CloudOcrService.isAvailable) {
        await AiConsentGate.instance.load();
        if (AiConsentGate.instance.canSendChunksToProvider()) {
          final cloud = await CloudOcrService().recognizePages(pages);
          if (cloud.trim().length > text.trim().length) {
            text = cloud;
            usedCloud = true;
          }
        }
      }
      if (!mounted) return;
      if (text.trim().isEmpty) throw const FormatException('no text');
      _textController.text = text;
      setState(() {
        _reviewing = true;
        _processingOcr = false;
        _usedCloudOcr = usedCloud;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _processingOcr = false;
          _ocrError = context.l10n.cameraScanOcrFailed;
        });
      }
    } finally {
      await ocr.dispose();
    }
  }

  void _confirmImport() {
    Navigator.of(context).pop(_textController.text.trim());
  }

  void _confirmInstantQuiz() {
    Navigator.of(context).pop(
      ScanToQuizContract.encodeQuizResult(_textController.text),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _textController.dispose();
    super.dispose();
  }

  String _errorMessage(AppLocalizations l10n, _CameraInitError error) => switch (error) {
        _CameraInitError.permissionDenied => l10n.cameraScanPermissionDenied,
        _CameraInitError.noCamera => l10n.cameraScanNoCamera,
        _CameraInitError.initFailed => l10n.cameraScanInitFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (_reviewing) {
      final isEmptyText = _textController.text.trim().isEmpty;
      final reviewHint = isEmptyText
          ? l10n.cameraScanEmptyText
          : (widget.instantQuizMode
              ? 'Check or edit the scanned text, then generate your quiz.'
              : l10n.cameraScanReviewHint);
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cameraScanReviewTitle)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(RivoxSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  reviewHint,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (_usedCloudOcr) ...[
                  const SizedBox(height: RivoxSpace.sm),
                  RivoxAlert(
                    variant: RivoxAlertVariant.info,
                    icon: Icons.auto_fix_high_rounded,
                    title: 'AI OCR fallback used',
                    description:
                        'The on-device scan was unclear, so this was read with AI OCR. Check it before continuing.',
                  ),
                ],
                const SizedBox(height: RivoxSpace.md),
                Expanded(
                  child: TextField(
                    controller: _textController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(height: RivoxSpace.md),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _textController,
                  builder: (context, value, _) {
                    final disabled = value.text.trim().isEmpty;
                    if (widget.instantQuizMode) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PrimaryButton(
                            label: 'Generate quiz now',
                            icon: Icons.auto_awesome_rounded,
                            onPressed: disabled ? null : _confirmInstantQuiz,
                          ),
                          const SizedBox(height: RivoxSpace.sm),
                          RivoxButton(
                            label: l10n.cameraScanConfirmButton,
                            variant: RivoxButtonVariant.outlined,
                            icon: Icons.library_add_rounded,
                            expand: true,
                            onPressed: disabled ? null : _confirmImport,
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PrimaryButton(
                          label: l10n.cameraScanConfirmButton,
                          onPressed: disabled ? null : _confirmImport,
                        ),
                        const SizedBox(height: RivoxSpace.sm),
                        RivoxButton(
                          label: 'Generate quiz now',
                          variant: RivoxButtonVariant.tonal,
                          icon: Icons.auto_awesome_rounded,
                          expand: true,
                          onPressed: disabled ? null : _confirmInstantQuiz,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_initializing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final error = _error;
    if (error != null || _controller == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cameraScanTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              error != null ? _errorMessage(l10n, error) : l10n.cameraScanInitFailed,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.instantQuizMode ? 'Scan to Quiz' : l10n.cameraScanTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (widget.instantQuizMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  RivoxSpace.lg,
                  RivoxSpace.sm,
                  RivoxSpace.lg,
                  RivoxSpace.sm,
                ),
                child: RivoxAlert(
                  variant: RivoxAlertVariant.info,
                  icon: Icons.document_scanner_rounded,
                  title: 'Scan a page, whiteboard, or worksheet',
                  description:
                      'Capture one or more pages, check the text, and generate a quiz right away.',
                ),
              ),
            Expanded(child: CameraPreview(_controller!)),
            if (_ocrError != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(_ocrError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            if (_capturedPaths.isNotEmpty)
              SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: _capturedPaths.length,
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_capturedPaths[index]),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: -8,
                          top: -8,
                          child: IconButton(
                            tooltip: context.l10n.commonDelete,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: RivoxSize.minTapTarget,
                              minHeight: RivoxSize.minTapTarget,
                            ),
                            icon: const Icon(Icons.cancel_rounded, size: 20),
                            onPressed: () => _removePage(index),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _capture,
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: Text(l10n.cameraScanCaptureButton),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _capturedPaths.isEmpty || _processingOcr ? null : _finishScanning,
                      icon: _processingOcr
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check_rounded),
                      label: Text(l10n.cameraScanDoneButton(_capturedPaths.length)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
