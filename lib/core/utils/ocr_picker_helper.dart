import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/lab_ocr_service.dart';

/// Prompts the user to choose Camera or Gallery, runs offline OCR, and handles empty/error states.
Future<String?> showOcrSourcePickerAndScan(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = context.l10n;
  final source = await showCupertinoModalPopup<ImageSource>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: Text(l10n.ocrChooseSourceTitle),
      actions: [
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx, ImageSource.camera),
          child: Text(l10n.ocrCameraOption),
        ),
        CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx, ImageSource.gallery),
          child: Text(l10n.ocrGalleryOption),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        isDefaultAction: true,
        onPressed: () => Navigator.pop(ctx),
        child: Text(l10n.cancel),
      ),
    ),
  );
  if (source == null || !context.mounted) return null;

  try {
    final text = await ref.read(labOcrServiceProvider).pickAndRecognizeText(source);
    if (text == null) return null; // User cancelled picker.
    if (text.isEmpty) {
      if (context.mounted) {
        await _showOcrAlert(context, l10n.ocrNoTextFound);
      }
      return null;
    }
    return text;
  } on PlatformException catch (e) {
    if (context.mounted) {
      await _showOcrAlert(context, e.message ?? l10n.ocrNoTextFound);
    }
    return null;
  } catch (_) {
    if (context.mounted) {
      await _showOcrAlert(context, l10n.ocrNoTextFound);
    }
    return null;
  }
}

Future<void> _showOcrAlert(BuildContext context, String message) {
  return showCupertinoDialog<void>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      content: Text(message),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(context.l10n.ok),
        ),
      ],
    ),
  );
}
