import 'package:cupertino_ui/cupertino_ui.dart';

import '../../design_system/design_system.dart';
import '../../l10n/app_localizations.dart';
import '../../models/conversation.dart';
import '../../services/conversation_service.dart';
import '../../utils/file_save_utils.dart';

/// 弹出导出格式选择表单，并在用户选择后执行导出与保存提示。
void showChatExportFormatSheet({
  required BuildContext context,
  required Conversation? conversation,
  required ConversationService conversationService,
}) {
  final l10n = AppLocalizations.of(context)!;
  var includePresetCard = false;

  void export(String format) {
    Navigator.pop(context);
    exportChatConversation(
      context: context,
      conversation: conversation,
      conversationService: conversationService,
      format: format,
      includePresetSnapshot:
          includePresetCard && (format == 'json' || format == 'lumenflow'),
    );
  }

  showAppActionSheet<void>(
    context: context,
    title: l10n.exportFormat,
    message: l10n.includePresetCardHint,
    header: StatefulBuilder(
      builder: (headerContext, setSheetState) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.includePresetCard,
                style: AppTypography.subheadline(headerContext),
              ),
            ),
            AppToggle(
              value: includePresetCard,
              onChanged: (value) =>
                  setSheetState(() => includePresetCard = value),
            ),
          ],
        ),
      ),
    ),
    actions: [
      AppActionSheetAction(
        label: l10n.exportFormatTxt,
        onPressed: () => export('txt'),
      ),
      AppActionSheetAction(
        label: l10n.exportFormatJson,
        onPressed: () => export('json'),
      ),
      AppActionSheetAction(
        label: l10n.exportFormatLumenflow,
        onPressed: () => export('lumenflow'),
      ),
      AppActionSheetAction(
        label: l10n.exportFormatPdf,
        onPressed: () => export('pdf'),
      ),
    ],
    cancelLabel: l10n.cancel,
  );
}

/// 将指定对话导出为 TXT / JSON / PDF / `.lumenflow` 并提示保存位置或错误。
Future<void> exportChatConversation({
  required BuildContext context,
  required Conversation? conversation,
  required ConversationService conversationService,
  required String format,
  bool includePresetSnapshot = false,
}) async {
  final l10n = AppLocalizations.of(context)!;
  if (conversation == null) {
    await showAppAlertDialog<void>(
      context: context,
      title: l10n.exportConversationFailed,
      message: l10n.exportNoConversationAvailable,
      actions: [
        AppDialogAction(
          label: l10n.ok,
          isDefault: true,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
    return;
  }

  try {
    List<int> bytes;
    String fileName;

    final sanitizedTitle = conversation.title
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s_-]', unicode: true), '')
        .trim()
        .replaceAll(RegExp(r'\s+'), '_');
    final safeTitle = sanitizedTitle.isEmpty
        ? 'conversation'
        : (sanitizedTitle.characters.length > 60
              ? sanitizedTitle.characters.take(60).toString()
              : sanitizedTitle);
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    if (format == 'lumenflow') {
      bytes = await conversationService.exportConversationArchive(
        conversation.id,
        l10n,
        includeCharacter: includePresetSnapshot,
      );
      fileName = '${safeTitle}_$timestamp.lumenflow';
    } else {
      bytes = await conversationService.exportConversationWithAttachments(
        conversation.id,
        format,
        l10n,
        includePresetSnapshot: includePresetSnapshot,
      );
      if (format == 'pdf') {
        fileName = '${safeTitle}_$timestamp.pdf';
      } else {
        fileName = '${safeTitle}_$timestamp.$format.zip';
      }
    }

    final result = await conversationService.saveExportFile(fileName, bytes);
    final filePath = result['filePath']!;
    final locationType = result['locationType']!;

    if (locationType == 'cancelled') {
      return;
    }

    if (context.mounted) {
      final String content;
      if (locationType == 'saved') {
        content = SaveExportResult(
          filePath: filePath,
          locationType: locationType,
        ).formatSavedMessage(l10n);
      } else {
        String locationName;
        switch (locationType) {
          case 'external':
            locationName = l10n.externalStorageDirectory;
            break;
          case 'app':
            locationName = l10n.appDocumentsDirectory;
            break;
          default:
            locationName = l10n.downloadDirectory;
        }
        content = l10n.exportLocation(locationName, filePath);
      }

      await showAppAlertDialog<void>(
        context: context,
        title: l10n.exportConversationSuccess,
        message: content,
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  } catch (e) {
    if (context.mounted) {
      await showAppAlertDialog<void>(
        context: context,
        title: l10n.exportConversationFailed,
        message: l10n.exportConversationError(e.toString()),
        actions: [
          AppDialogAction(
            label: l10n.ok,
            isDefault: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    }
  }
}
