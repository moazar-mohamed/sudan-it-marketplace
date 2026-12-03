import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../companies/presentation/companies_providers.dart';
import '../../../company_admin/presentation/widgets/technician_picker_sheet.dart';
import '../../../customer_dashboard/presentation/site/site_detail_parts.dart';
import '../../../customer_dashboard/presentation/site/site_look.dart';
import '../../../customer_dashboard/presentation/site/site_orders.dart';
import '../../../orders/domain/entities/order_receipt.dart';
import '../../../orders/domain/entities/visit_slot.dart';
import '../../../orders/presentation/widgets/order_visit.dart';
import '../../../orders/presentation/widgets/payment_parts.dart';
import '../../../orders/presentation/widgets/receipt_viewer.dart';
import '../../../tech_chat/domain/tech_chat.dart';
import '../../../tech_chat/presentation/tech_chat_screen.dart';
import '../../../technicians/domain/entities/technician.dart';
import '../../../technicians/presentation/technicians_providers.dart';
import '../../domain/entities/service_request.dart';
import '../service_request_labels.dart';
import '../service_work.dart';

const _gap = EdgeInsets.only(top: AppSpacing.s12);

/// A typed price: Arabic digits and thousands separators are accepted.
double? parseServicePrice(String text) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final latin = text
      .replaceAllMapped(RegExp('[٠-٩]'), (m) => '${arabic.indexOf(m[0]!)}')
      .replaceAll('٫', '.')
      .replaceAll(RegExp(r'[,٬\s]'), '');
  final value = double.tryParse(latin);
  return value != null && value > 0 && value <= 1000000000 ? value : null;
}

/// On the customer's request: what was agreed, its technician and its payment.
class CustomerServiceWork extends StatelessWidget {
  const CustomerServiceWork({super.key, required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = request.agreedPrice;
    final suggested = request.preferredVisit;
    if (price == null) {
      if (suggested == null) return const SizedBox.shrink();
      return Padding(
        padding: _gap,
        child: SiteSection(
          title: l10n.swSuggestedTime,
          children: [SiteProse(visitLabel(l10n, suggested))],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: _gap,
          child: SiteSection(
            key: const ValueKey('service-agreement'),
            title: l10n.swAgreement,
            children: [
              KeyValueRow(
                label: l10n.swAgreedPrice,
                value: sitePrice(context, price),
                emphasize: true,
              ),
              KeyValueRow(
                label: l10n.swPaymentTime,
                value: request.paymentTiming == ServicePaymentTiming.before
                    ? l10n.swBefore
                    : l10n.swAfter,
              ),
              KeyValueRow(
                label: l10n.visitTitle,
                value: request.visit == null
                    ? l10n.visitNotFixed
                    : visitLabel(l10n, request.visit!),
              ),
              if (request.hasTechnician)
                KeyValueRow(
                  label: l10n.swTechnician,
                  value: request.technicianName,
                ),
              if (request.status == ServiceRequestStatus.accepted)
                Text(
                  l10n.swAgreementHint,
                  style: AppTextStyles.caption
                      .copyWith(color: context.colors.textSecondary),
                ),
              if (request.hasTechnician) ...[
                const SizedBox(height: AppSpacing.s8),
                TechChatButton(
                  orderId:
                      serviceTechChatId(request.id, request.technicianId!),
                  viewer: TechChatViewer.customer,
                  label: l10n.tcChatWithTechnician,
                ),
              ],
            ],
          ),
        ),
        if (request.canPay)
          Padding(padding: _gap, child: _PayForm(request: request))
        else if (request.status != ServiceRequestStatus.cancelled &&
            request.status != ServiceRequestStatus.rejected)
          Padding(
            padding: _gap,
            child: SiteSection(
              title: l10n.swPayment,
              trailing: switch (request.paymentStatus) {
                ServicePaymentStatus.confirmed => SiteTonePill(
                    label: l10n.swTagConfirmed,
                    tone: SiteTone.ok,
                  ),
                ServicePaymentStatus.submitted => SiteTonePill(
                    label: l10n.swTagWaiting,
                    tone: SiteTone.warn,
                  ),
                _ => null,
              },
              children: [
                SiteProse(
                  switch (request.paymentStatus) {
                    ServicePaymentStatus.confirmed => l10n.swConfirmed,
                    ServicePaymentStatus.submitted => l10n.swSubmitted,
                    _ => l10n.swPayLater,
                  },
                ),
                if (request.receiptSent)
                  ReceiptViewButton(orderId: request.id, ofService: true),
              ],
            ),
          ),
      ],
    );
  }
}

/// The company's accounts and the receipt the customer sends.
class _PayForm extends ConsumerStatefulWidget {
  const _PayForm({required this.request});

  final ServiceRequest request;

  @override
  ConsumerState<_PayForm> createState() => _PayFormState();
}

class _PayFormState extends ConsumerState<_PayForm> {
  ReceiptImage? _receipt;
  bool _preparing = false;
  bool _sending = false;

  Future<void> _pick() async {
    final image = await pickReceiptImage(
      context,
      ref,
      onPreparing: (value) {
        if (mounted) setState(() => _preparing = value);
      },
    );
    if (image != null && mounted) setState(() => _receipt = image);
  }

  Future<void> _send() async {
    final receipt = _receipt;
    if (receipt == null) {
      showAppSnackBar(
        context,
        context.l10n.paymentReceiptRequired,
        tone: AppTone.error,
      );
      return;
    }
    setState(() => _sending = true);
    final error = await ref
        .read(serviceWorkActionsProvider)
        .pay(widget.request, receipt);
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) showAppSnackBar(context, error, tone: AppTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final accountsAsync =
        ref.watch(companyPaymentAccountsProvider(widget.request.companyId));
    final accounts = accountsAsync.asData?.value ?? const [];
    final receipt = _receipt;
    return SiteSection(
      key: const ValueKey('service-payment'),
      title: l10n.swPayCompany,
      children: [
        if (widget.request.paymentStatus == ServicePaymentStatus.rejected) ...[
          Text(
            l10n.swRefused,
            style: AppTextStyles.body.copyWith(color: colors.errorText),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        SiteProse(l10n.swPayHint),
        KeyValueRow(
          label: l10n.paymentAmountToTransfer,
          value: sitePrice(context, widget.request.agreedPrice!),
          emphasize: true,
        ),
        const SizedBox(height: AppSpacing.s8),
        if (accounts.isEmpty && accountsAsync.isLoading)
          const AppLoadingState()
        else if (accounts.isEmpty)
          Text(
            l10n.paymentNoAccountsForCompany,
            style: AppTextStyles.body.copyWith(color: colors.errorText),
          )
        else
          for (final account in accounts) ...[
            PaymentAccountCard(account: account),
            const SizedBox(height: AppSpacing.s8),
          ],
        if (receipt != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: Image.memory(
                receipt.bytes,
                fit: BoxFit.contain,
                width: double.infinity,
                key: const ValueKey('receipt-preview'),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        AppButton.outlined(
          key: const ValueKey('service-receipt-pick'),
          expand: true,
          icon: Icons.upload_file_outlined,
          loading: _preparing,
          label: _preparing
              ? l10n.receiptPreparing
              : receipt == null
                  ? l10n.paymentTapToUpload
                  : l10n.paymentReplace,
          onPressed: _preparing || _sending ? null : _pick,
        ),
        const SizedBox(height: AppSpacing.s8),
        AppButton.primary(
          key: const ValueKey('service-receipt-send'),
          expand: true,
          loading: _sending,
          label: _sending ? l10n.paymentSubmitting : l10n.paymentSubmit,
          onPressed: accounts.isEmpty || _preparing || _sending ? null : _send,
        ),
      ],
    );
  }
}

/// On the company's side: the agreement, the payment and the technician.
class CompanyServiceWork extends StatelessWidget {
  const CompanyServiceWork({super.key, required this.request});

  final ServiceRequest request;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = request.agreedPrice;
    final accepted = request.status == ServiceRequestStatus.accepted;
    final suggested = request.preferredVisit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (accepted)
          Padding(
            padding: _gap,
            child: _AgreementForm(key: ValueKey(request.id), request: request),
          )
        else if (price != null)
          Padding(
            padding: _gap,
            child: SectionCard(
              title: l10n.swAgreementCompany,
              children: [
                KeyValueRow(
                  label: l10n.swAgreedPrice,
                  value: formatServicePrice(price),
                  emphasize: true,
                ),
                if (request.visit != null)
                  KeyValueRow(
                    label: l10n.visitTitle,
                    value: visitLabel(l10n, request.visit!),
                  ),
                if (request.hasTechnician)
                  KeyValueRow(
                    label: l10n.swTechnician,
                    value: request.technicianName,
                  ),
              ],
            ),
          )
        else if (suggested != null)
          Padding(
            padding: _gap,
            child: Text(
              l10n.visitCustomerSuggested(visitLabel(l10n, suggested)),
              style: AppTextStyles.body
                  .copyWith(color: context.colors.textSecondary),
            ),
          ),
        if (price != null)
          Padding(padding: _gap, child: _CompanyPayment(request: request)),
        if (request.hasTechnician)
          Padding(
            padding: _gap,
            child: TechChatButton(
              orderId: serviceTechChatId(request.id, request.technicianId!),
              viewer: TechChatViewer.company,
              label: l10n.tcChatCustomerTechnician,
            ),
          ),
      ],
    );
  }
}

class _AgreementForm extends ConsumerStatefulWidget {
  const _AgreementForm({super.key, required this.request});

  final ServiceRequest request;

  @override
  ConsumerState<_AgreementForm> createState() => _AgreementFormState();
}

class _AgreementFormState extends ConsumerState<_AgreementForm> {
  late final TextEditingController _price;
  late ServicePaymentTiming _timing;
  late VisitSlot? _visit;
  Technician? _technician;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final r = widget.request;
    final price = r.agreedPrice ?? r.price;
    _price = TextEditingController(
      text: price == null
          ? ''
          : price == price.roundToDouble()
              ? '${price.round()}'
              : '$price',
    );
    _timing = r.paymentTiming ?? ServicePaymentTiming.after;
    // The customer's suggestion is the start, saved with the agreement.
    _visit = r.visit ?? r.preferredVisit;
  }

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final price = parseServicePrice(_price.text);
    if (price == null) {
      showAppSnackBar(context, l10n.swPriceInvalid, tone: AppTone.error);
      return;
    }
    setState(() => _busy = true);
    String message;
    var tone = AppTone.success;
    try {
      final told = await ref.read(serviceWorkActionsProvider).saveAgreement(
            widget.request,
            price: price,
            timing: _timing,
            visit: _visit,
            technician: _technician,
          );
      message = told ? l10n.swSaved : l10n.swSavedNotTold;
    } catch (_) {
      message = l10n.swSaveFailed;
      tone = AppTone.error;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(context, message, tone: tone);
  }

  Future<void> _pickTechnician(List<Technician> technicians) async {
    final chosen = await showTechnicianPicker(
      context,
      technicians: technicians,
      assignedId: _technician?.id ?? widget.request.technicianId,
    );
    if (chosen != null && mounted) setState(() => _technician = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.request;
    final technicians = (ref
                .watch(companyTechniciansStreamProvider(r.companyId))
                .asData
                ?.value ??
            const <Technician>[])
        .where((x) => x.isActive)
        .toList();
    final name = _technician?.fullName ?? r.technicianName;
    return SectionCard(
      key: const ValueKey('service-agreement-form'),
      title: l10n.swAgreementCompany,
      children: [
        if (r.preferredVisit != null) ...[
          Text(
            l10n.visitCustomerSuggested(visitLabel(l10n, r.preferredVisit!)),
            style: AppTextStyles.caption
                .copyWith(color: context.colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        AppTextField(
          label: l10n.swAgreedPrice,
          controller: _price,
          enabled: !r.receiptSent,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(height: AppSpacing.s12),
        IgnorePointer(
          ignoring: r.receiptSent,
          child: SiteSegment<ServicePaymentTiming>(
            value: _timing,
            options: [
              (ServicePaymentTiming.before, l10n.swBefore, null),
              (ServicePaymentTiming.after, l10n.swAfter, null),
            ],
            onChanged: (value) => setState(() => _timing = value),
          ),
        ),
        if (r.receiptSent)
          Text(
            l10n.swLocked,
            style: AppTextStyles.caption
                .copyWith(color: context.colors.textSecondary),
          ),
        const SizedBox(height: AppSpacing.s12),
        AppButton.outlined(
          key: const ValueKey('service-visit'),
          expand: true,
          icon: Icons.event_outlined,
          label: _visit == null ? l10n.visitFix : visitLabel(l10n, _visit!),
          onPressed: () async {
            final slot = await showVisitPicker(
              context,
              title: l10n.visitFix,
              initial: _visit,
            );
            if (slot != null && mounted) setState(() => _visit = slot);
          },
        ),
        const SizedBox(height: AppSpacing.s8),
        AppButton.outlined(
          key: const ValueKey('service-technician'),
          expand: true,
          icon: Icons.engineering_outlined,
          label: name.isEmpty
              ? l10n.swPickTechnician
              : '${l10n.swTechnician}: $name',
          onPressed: () => _pickTechnician(technicians),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppButton.primary(
          key: const ValueKey('service-agreement-save'),
          expand: true,
          loading: _busy,
          label: l10n.swSave,
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}

class _CompanyPayment extends ConsumerStatefulWidget {
  const _CompanyPayment({required this.request});

  final ServiceRequest request;

  @override
  ConsumerState<_CompanyPayment> createState() => _CompanyPaymentState();
}

class _CompanyPaymentState extends ConsumerState<_CompanyPayment> {
  bool _busy = false;

  Future<void> _answer(bool confirmed) async {
    final l10n = context.l10n;
    setState(() => _busy = true);
    String message =
        confirmed ? l10n.swPayConfirmedDone : l10n.swPayRefusedDone;
    var tone = AppTone.success;
    try {
      await ref
          .read(serviceWorkActionsProvider)
          .answerPayment(widget.request, confirmed: confirmed);
    } catch (_) {
      message = l10n.swPayAnswerFailed;
      tone = AppTone.error;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showAppSnackBar(context, message, tone: tone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = widget.request;
    return SectionCard(
      key: const ValueKey('service-company-payment'),
      title: l10n.swPayment,
      trailing: switch (r.paymentStatus) {
        ServicePaymentStatus.confirmed =>
          StatusChip(label: l10n.swTagConfirmed, tone: AppTone.success),
        ServicePaymentStatus.submitted =>
          StatusChip(label: l10n.swTagWaiting, tone: AppTone.warning),
        _ => null,
      },
      children: [
        if (!r.receiptSent)
          Text(
            r.paymentStatus == ServicePaymentStatus.rejected
                ? l10n.swCompanyRefused
                : r.waitsForPayment
                    ? l10n.swCompanyWaitBefore
                    : l10n.swCompanyWaitAfter,
            style: AppTextStyles.body
                .copyWith(color: context.colors.textSecondary),
          )
        else
          ReceiptViewButton(orderId: r.id, ofService: true),
        if (r.paymentStatus == ServicePaymentStatus.submitted &&
            r.status != ServiceRequestStatus.cancelled) ...[
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(
                child: AppButton.destructiveOutlined(
                  label: l10n.swRefuse,
                  onPressed: _busy ? null : () => _answer(false),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: AppButton.primary(
                  key: const ValueKey('service-payment-confirm'),
                  label: l10n.swConfirmPay,
                  loading: _busy,
                  onPressed: _busy ? null : () => _answer(true),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
