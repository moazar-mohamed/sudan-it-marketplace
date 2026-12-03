import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/services/receipt_image_compressor.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../../core/widgets/image_picker_strings.dart';
import '../../../companies/domain/entities/payment_account.dart';
import '../../../customer_dashboard/presentation/site/site_detail_parts.dart';
import '../../domain/entities/order_receipt.dart';
import '../receipt_picker.dart';

/// Lets the customer choose a receipt image (gallery or camera) and shrinks
/// it to a small JPEG. Null when dismissed or refused (the reason is shown).
Future<ReceiptImage?> pickReceiptImage(
  BuildContext context,
  WidgetRef ref, {
  required ValueChanged<bool> onPreparing,
}) async {
  final source = await showModalBottomSheet<ReceiptSource>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _ReceiptSourceSheet(),
  );
  if (source == null || !context.mounted) return null;

  void fail(String Function() message) {
    if (context.mounted) {
      showAppSnackBar(context, message(), tone: AppTone.error);
    }
  }

  onPreparing(true);
  try {
    final file = await ref.read(receiptPickerProvider)(source);
    if (file == null || !context.mounted) return null; // dismissed
    return await ref
        .read(receiptCompressorProvider)
        .compress(file.bytes, fileName: file.name);
  } on ReceiptPickException catch (error) {
    fail(() {
      final strings = ImagePickerStrings.of(context);
      return switch (error.failure) {
        ReceiptPickFailure.cameraDenied => strings.cameraDenied,
        ReceiptPickFailure.galleryDenied => strings.galleryDenied,
        ReceiptPickFailure.cameraUnavailable => strings.cameraUnavailable,
        ReceiptPickFailure.unsupported => strings.unsupportedFile,
        ReceiptPickFailure.tooLarge => context.l10n.receiptTooLarge,
        ReceiptPickFailure.failed => strings.pickFailed,
      };
    });
  } on ReceiptCompressionException catch (error) {
    fail(
      () => error.error == ReceiptCompressionError.tooLarge
          ? context.l10n.receiptTooLarge
          : context.l10n.receiptUnreadable,
    );
  } catch (_) {
    fail(() => ImagePickerStrings.of(context).pickFailed);
  } finally {
    onPreparing(false);
  }
  return null;
}

/// One of a company's payment accounts, with buttons that copy its numbers.
class PaymentAccountCard extends StatelessWidget {
  const PaymentAccountCard({super.key, required this.account});

  final PaymentAccount account;

  void _copy(BuildContext context, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    showAppSnackBar(
      context,
      context.l10n.paymentCopied(label),
      tone: AppTone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SiteTile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            account.bankName,
            style: AppTextStyles.bodyStrong.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          if (account.accountName.isNotEmpty)
            KeyValueRow(
              label: l10n.paymentAccountName,
              value: account.accountName,
            ),
          _copyableRow(
            context,
            label: l10n.paymentAccountMban,
            value: account.accountNumber,
            copiedLabel: l10n.paymentAccountNumberLabel,
          ),
          if (account.phoneNumber.isNotEmpty)
            _copyableRow(
              context,
              label: l10n.paymentPhoneIdentifier,
              value: account.phoneNumber,
              display: displayPhone(account.phoneNumber),
              copiedLabel: l10n.paymentPhoneNumberLabel,
            ),
        ],
      ),
    );
  }

  /// Account number or phone with a 48 px copy button at the end.
  Widget _copyableRow(
    BuildContext context, {
    required String label,
    required String value,
    required String copiedLabel,
    String? display,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: KeyValueRow(
            label: label,
            value: display ?? value,
            // Numbers stay left-to-right inside an RTL screen.
            valueTextDirection: TextDirection.ltr,
          ),
        ),
        IconButton(
          tooltip: context.l10n.commonCopy,
          onPressed: () => _copy(context, value, copiedLabel),
          icon: Icon(
            Icons.copy_rounded,
            size: AppSize.iconMd,
            color: context.colors.iconBrand,
          ),
        ),
      ],
    );
  }
}

/// "Choose from device" / "Take a photo" for the receipt.
class _ReceiptSourceSheet extends StatelessWidget {
  const _ReceiptSourceSheet();

  @override
  Widget build(BuildContext context) {
    final strings = ImagePickerStrings.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(strings.chooseFromDevice),
            onTap: () => Navigator.of(context).pop(ReceiptSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(strings.takePhoto),
            onTap: () => Navigator.of(context).pop(ReceiptSource.camera),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    );
  }
}
