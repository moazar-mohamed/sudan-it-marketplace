import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/widgets/app_widgets.dart';
import '../../../location/presentation/location_strings.dart';
import '../../../location/presentation/widgets/open_location_button.dart';
import '../../../orders/presentation/widgets/order_visit.dart';
import '../../../service_requests/domain/entities/service_request.dart';
import '../../../service_requests/presentation/service_request_labels.dart';
import '../../../service_requests/presentation/service_request_providers.dart';
import '../../../service_requests/presentation/service_work.dart';
import '../../../tech_chat/domain/tech_chat.dart';
import '../../../tech_chat/presentation/tech_chat_screen.dart';
import '../technician_job_helpers.dart';
import '../widgets/technician_widgets.dart';

String _customerOf(BuildContext context, ServiceRequest request) =>
    request.customerName.trim().isEmpty
        ? context.l10n.chatCustomerFallback
        : request.customerName.trim();

/// The service requests assigned to a technician, under their own heading.
/// Nothing is shown when there are none.
class TechnicianServicesSection extends ConsumerWidget {
  const TechnicianServicesSection({
    super.key,
    required this.technicianId,
    this.openOnly = false,
  });

  final String technicianId;
  final bool openOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final all =
        ref.watch(technicianServicesProvider(technicianId)).asData?.value ??
            const <ServiceRequest>[];
    // Open ones first, each group in the order of its visits.
    final items = [
      ...all.where((r) => r.isOpenJob),
      if (!openOnly) ...all.where((r) => !r.isOpenJob),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
          child: Text(
            l10n.swTechSection,
            style: AppTextStyles.captionStrong
                .copyWith(color: context.colors.textSecondary),
          ),
        ),
        for (final request in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s12),
            child: AppCard(
              key: ValueKey('service-job-${request.id}'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      TechnicianServiceScreen(requestId: request.id),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          request.serviceName,
                          style: AppTextStyles.bodyStrong,
                        ),
                      ),
                      StatusChip(
                        label: request.status.label(l10n),
                        tone: request.status.tone,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  Text(
                    _customerOf(context, request),
                    style: AppTextStyles.body,
                  ),
                  Text(
                    request.visit == null
                        ? l10n.visitNotFixed
                        : visitLabel(l10n, request.visit!),
                    style: AppTextStyles.caption
                        .copyWith(color: context.colors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// One service request as its technician sees it. No receipt is shown here.
class TechnicianServiceScreen extends ConsumerStatefulWidget {
  const TechnicianServiceScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<TechnicianServiceScreen> createState() =>
      _TechnicianServiceScreenState();
}

class _TechnicianServiceScreenState
    extends ConsumerState<TechnicianServiceScreen> {
  bool _busy = false;

  Future<void> _advance(
    ServiceRequest request,
    ServiceRequestStatus status,
  ) async {
    final l10n = context.l10n;
    if (status == ServiceRequestStatus.completed) {
      final ok = await showConfirmationDialog(
        context,
        title: l10n.swTechDone,
        body: l10n.swTechDoneAsk,
        confirmLabel: l10n.swTechDone,
      );
      if (!ok || !mounted) return;
    }
    setState(() => _busy = true);
    final error =
        await ref.read(serviceWorkActionsProvider).advance(request, status);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) showAppSnackBar(context, error, tone: AppTone.error);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(serviceRequestStreamProvider(widget.requestId));
    final request = async.asData?.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          request == null
              ? l10n.swTechTitle
              : '${l10n.swTechTitle} #${request.shortId}',
        ),
      ),
      body: request == null
          ? (async.isLoading
              ? const AppLoadingState()
              : TechnicianErrorState(message: l10n.serviceRequestNotFound))
          : _body(context, request),
      bottomNavigationBar: request == null || !request.isOpenJob
          ? null
          : AppBottomBar(
              child: request.status == ServiceRequestStatus.accepted
                  ? AppButton.primary(
                      key: const ValueKey('service-start'),
                      expand: true,
                      loading: _busy,
                      label: l10n.swTechStart,
                      onPressed: _busy || request.waitsForPayment
                          ? null
                          : () => _advance(
                                request,
                                ServiceRequestStatus.inProgress,
                              ),
                    )
                  : AppButton.primary(
                      key: const ValueKey('service-done'),
                      expand: true,
                      loading: _busy,
                      label: l10n.swTechDone,
                      onPressed: _busy
                          ? null
                          : () => _advance(
                                request,
                                ServiceRequestStatus.completed,
                              ),
                    ),
            ),
    );
  }

  Widget _body(BuildContext context, ServiceRequest request) {
    final l10n = context.l10n;
    final price = request.agreedPrice;
    final mapLabel = LocationStrings.of(context).viewOnMap;
    return AppCenteredList(
      children: [
        TechnicianSectionCard(
          title: request.serviceName,
          trailing: StatusChip(
            label: request.status.label(l10n),
            tone: request.status.tone,
          ),
          children: [
            if (request.isOpenJob &&
                request.status == ServiceRequestStatus.accepted &&
                request.waitsForPayment) ...[
              Text(
                l10n.swTechWait,
                style: AppTextStyles.body
                    .copyWith(color: context.colors.warningText),
              ),
              const SizedBox(height: AppSpacing.s8),
            ],
            TechnicianInfoRow(
              label: l10n.visitTitle,
              value: request.visit == null
                  ? l10n.visitNotFixed
                  : visitLabel(l10n, request.visit!),
            ),
            if (price != null)
              TechnicianInfoRow(
                label: l10n.swAgreedPrice,
                value: formatServicePrice(price),
                valueTextDirection: TextDirection.ltr,
              ),
            if (request.paymentTiming == ServicePaymentTiming.after)
              Text(
                l10n.swTechPayAfter,
                style: AppTextStyles.caption
                    .copyWith(color: context.colors.textSecondary),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        TechnicianSectionCard(
          title: l10n.serviceRequestViewDetails,
          children: [
            SelectableText(request.details, style: AppTextStyles.body),
          ],
        ),
        const SizedBox(height: AppSpacing.s12),
        TechnicianSectionCard(
          title: _customerOf(context, request),
          children: [
            if (request.addressText != null)
              TechnicianInfoRow(
                label: l10n.serviceRequestAddress,
                value: request.addressText!,
              ),
            if (request.contactPhone.trim().isNotEmpty)
              TechnicianInfoRow(
                label: l10n.checkoutContactPhone,
                value: displayPhone(request.contactPhone),
                valueTextDirection: TextDirection.ltr,
              ),
            const SizedBox(height: AppSpacing.s8),
            if (request.hasLocation) ...[
              OpenLocationButton(
                label: mapLabel,
                viewerTitle: mapLabel,
                coordinates: request.coordinates,
                text: request.addressText,
                allowTextSearch: true,
              ),
              const SizedBox(height: AppSpacing.s8),
            ],
            AppButton.outlined(
              expand: true,
              icon: Icons.phone_outlined,
              label: l10n.tjCall,
              onPressed: request.contactPhone.trim().isEmpty
                  ? null
                  : () => callCustomer(context, request.contactPhone),
            ),
            if (request.hasTechnician) ...[
              const SizedBox(height: AppSpacing.s8),
              TechChatButton(
                orderId: serviceTechChatId(request.id, request.technicianId!),
                viewer: TechChatViewer.technician,
                label: l10n.tcChatWithCustomer,
              ),
            ],
          ],
        ),
      ],
    );
  }
}
