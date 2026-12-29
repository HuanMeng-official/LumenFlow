import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cupertino_ui/cupertino_ui.dart';

import '../design_system/design_system.dart';
import '../l10n/app_localizations.dart';
import '../models/preset_import_result.dart';
import '../models/prompt_preset.dart';
import '../screens/character_studio/character_studio_screen.dart';
import '../screens/preset_import_screen.dart';
import '../utils/file_save_utils.dart';
import '../utils/import_file_picker.dart';
import '../utils/lumenflow_error_messages.dart';
import '../utils/platform_utils.dart';
import 'preset_repository.dart';
import 'prompt_service.dart';

/// 预设浏览/管理/桌面工作室共用的 UI 操作集合（导入、创作、编辑、复制、导出、删除）。
class PresetUiActions {
  PresetUiActions._();

  static final PromptService _promptService = PromptService();
  static final PresetRepository _repository = PresetRepository.instance;

  static Future<void> showMessage(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final rootNav = Navigator.of(context, rootNavigator: true);
    await showAppAlertDialog<void>(
      context: context,
      title: title,
      message: message,
      actions: [
        AppDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => rootNav.pop(),
        ),
      ],
    );
  }

  static String _validationErrorText(
    PresetValidationError error,
    AppLocalizations l10n,
  ) {
    return switch (error) {
      PresetValidationError.emptyFile => l10n.presetImportErrorEmpty,
      PresetValidationError.fileTooLarge => l10n.presetImportErrorTooLarge,
      PresetValidationError.invalidUtf8 => l10n.presetImportErrorInvalidUtf8,
      PresetValidationError.invalidXml => l10n.presetImportErrorInvalidXml,
      PresetValidationError.invalidRoot => l10n.presetImportErrorInvalidRoot,
    };
  }

  static Future<void> showValidationErrors(
    BuildContext context,
    PresetValidationResult validation,
  ) async {
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    await showMessage(
      context,
      title: l10n.presetImportErrorTitle,
      message: validation.errors
          .map((error) => _validationErrorText(error, l10n))
          .join('\n'),
    );
  }

  static Future<PromptPreset?> pickAndImportPreset(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await pickImportFile(
        allowedExtensions: const ['xml', 'txt', 'lumenflow'],
      );
      if (result == null || !context.mounted) return null;

      final filePath = result.path;
      if (filePath == null) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.filePathError,
        );
        return null;
      }

      if (!hasAllowedImportExtension(
        filePath,
        const ['xml', 'txt', 'lumenflow'],
      )) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.unsupportedFileType,
        );
        return null;
      }

      final sourceFile = File(filePath);
      final lowerPath = filePath.toLowerCase();
      final isLumenflow = lowerPath.endsWith('.lumenflow');
      final isText = lowerPath.endsWith('.txt');

      Uint8List? characterArchiveBytes;
      CharacterCardArchivePreview? archivePreview;
      late final PresetValidationResult validation;

      if (isLumenflow) {
        const maxCharacterArchiveBytes = 64 * 1024 * 1024;
        final archiveSize = await sourceFile.length();
        if (archiveSize > maxCharacterArchiveBytes) {
          if (context.mounted) {
            await showMessage(
              context,
              title: l10n.error,
              message: l10n.importFailedError(
                lumenflowErrorMessage(
                  const FormatException('Lumenflow archive is too large'),
                  l10n,
                ),
              ),
            );
          }
          return null;
        }
        characterArchiveBytes = await sourceFile.readAsBytes();
        try {
          archivePreview = await _promptService.inspectCharacterCardArchive(
            characterArchiveBytes,
          );
          validation = archivePreview.validation;
          if (!validation.isValid) {
            if (context.mounted) {
              await showValidationErrors(context, validation);
            }
            return null;
          }
        } on PresetValidationException catch (error) {
          if (context.mounted) {
            await showValidationErrors(context, error.validation);
          }
          return null;
        } catch (error) {
          if (context.mounted) {
            await showMessage(
              context,
              title: l10n.error,
              message: l10n.importFailedError(
                lumenflowErrorMessage(error, l10n),
              ),
            );
          }
          return null;
        }
      } else {
        validation = isText
            ? await _promptService.validateTextFile(sourceFile)
            : await _promptService.validatePresetFile(sourceFile);
        if (!validation.isValid) {
          if (context.mounted) {
            await showValidationErrors(context, validation);
          }
          return null;
        }
      }

      if (!context.mounted) return null;
      if (useWideLayout(MediaQuery.sizeOf(context))) {
        return await showAppModalWindow<PromptPreset?>(
          context: context,
          maxWidth: 720,
          maxHeight: 620,
          showCloseButton: true,
          builder: (_) => PresetImportScreen(
            sourceFile: sourceFile,
            validation: validation,
            isText: isText,
            characterArchiveBytes: characterArchiveBytes,
            archivePreview: archivePreview,
            onValidationError: (v) => showValidationErrors(context, v),
            embedded: true,
          ),
        );
      }
      return await Navigator.of(
        context,
        rootNavigator: true,
      ).push<PromptPreset?>(
        CupertinoPageRoute(
          builder: (_) => PresetImportScreen(
            sourceFile: sourceFile,
            validation: validation,
            isText: isText,
            characterArchiveBytes: characterArchiveBytes,
            archivePreview: archivePreview,
            onValidationError: (v) => showValidationErrors(context, v),
          ),
        ),
      );
    } catch (error) {
      if (context.mounted) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.importFailedError(lumenflowErrorMessage(error, l10n)),
        );
      }
      return null;
    }
  }

  static Future<PromptPreset?> openCharacterStudio(
    BuildContext context, {
    PromptPreset? preset,
  }) async {
    if (useWideLayout(MediaQuery.sizeOf(context))) {
      return showAppModalWindow<PromptPreset>(
        context: context,
        maxWidth: 940,
        maxHeight: 680,
        showCloseButton: true,
        builder: (_) => CharacterStudioScreen(preset: preset, embedded: true),
      );
    }
    return Navigator.of(context, rootNavigator: true).push<PromptPreset>(
      CupertinoPageRoute(
        builder: (_) => CharacterStudioScreen(preset: preset),
      ),
    );
  }

  static Future<bool> editPreset(
    BuildContext context,
    PromptPreset preset,
  ) async {
    final saved = await openCharacterStudio(context, preset: preset);
    return saved != null;
  }

  static Future<PromptPreset?> duplicatePreset(
    BuildContext context,
    PromptPreset preset,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    try {
      return await _repository.duplicatePreset(
        preset,
        name: '${preset.name}${l10n.presetDuplicateSuffix}',
      );
    } catch (error) {
      if (context.mounted) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.importFailedError(error.toString()),
        );
      }
      return null;
    }
  }

  static Future<void> exportPreset(
    BuildContext context,
    PromptPreset preset,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final safeName = preset.name
        .replaceAll(RegExp(r'[^\w一-鿿-]'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    final safeId = preset.id
        .replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_')
        .trim();
    final fallbackBase = safeId.isEmpty ? 'preset' : safeId;

    try {
      final isText =
          preset.promptFile?.toLowerCase().endsWith('.txt') ??
          !preset.systemPrompt.trimLeft().startsWith('<system_instruction');
      if (!isText) {
        final bytes = await _promptService.exportCharacterCardArchive(preset);
        final fileName = '${safeName.isEmpty ? fallbackBase : safeName}.lumenflow';
        final result = await saveExportBytes(fileName: fileName, bytes: bytes);
        if (result.isCancelled) return;
        if (context.mounted) {
          await showMessage(
            context,
            title: l10n.presetExportSuccess,
            message: result.formatSavedMessage(l10n),
          );
        }
        return;
      }

      final content = preset.systemPrompt;
      if (content.trim().isEmpty) {
        if (context.mounted) {
          await showMessage(
            context,
            title: l10n.error,
            message: l10n.presetExportFailed,
          );
        }
        return;
      }
      final fileName =
          '${safeName.isEmpty ? fallbackBase : safeName}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final result = await saveExportBytes(
        fileName: fileName,
        bytes: utf8.encode(content),
      );
      if (result.isCancelled) return;
      if (context.mounted) {
        await showMessage(
          context,
          title: l10n.presetExportSuccess,
          message: result.formatSavedMessage(l10n),
        );
      }
    } catch (error) {
      if (context.mounted) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.importFailedError(error.toString()),
        );
      }
    }
  }

  static Future<bool> confirmAndDeletePreset(
    BuildContext context,
    PromptPreset preset,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final rootNav = Navigator.of(context, rootNavigator: true);
    final confirmed = await showAppAlertDialog<bool>(
      context: context,
      title: l10n.deletePresetDialogTitle,
      message: l10n.deletePresetConfirm(preset.name),
      actions: [
        AppDialogAction(
          label: l10n.cancel,
          onPressed: () => rootNav.pop(false),
        ),
        AppDialogAction(
          label: l10n.delete,
          isDestructive: true,
          onPressed: () => rootNav.pop(true),
        ),
      ],
    );
    if (confirmed != true) return false;
    try {
      await _repository.deletePreset(preset.id);
      return true;
    } catch (error) {
      if (context.mounted) {
        await showMessage(
          context,
          title: l10n.error,
          message: l10n.deleteFailedError(error.toString()),
        );
      }
      return false;
    }
  }
}
