import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/navigation/app_keys.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/account_deletion.dart';
import 'profile_controller.dart';
import 'site/site_detail_parts.dart';
import 'site/site_orders.dart';

/// «حذف حسابي» (sictm.net's /delete-account): what goes, what stays for 90
/// days, then the deletion itself.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() =>
      _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();
  bool _sure = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete(bool withPassword) async {
    final l10n = context.l10n;
    if (withPassword && _password.text.isEmpty) {
      setState(() => _error = l10n.profileCurrentPasswordRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final auth = ref.read(authControllerProvider.notifier);
    final result = await ref
        .read(accountDeletionProvider)
        .deleteMine(password: withPassword ? _password.text : null);
    if (result == AccountDeletionResult.done) {
      // Back to the shop, as a visitor.
      if (navigator.mounted) navigator.popUntil((route) => route.isFirst);
      final messages = appScaffoldMessengerKey.currentState;
      messages?.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
      await auth.signOut();
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = switch (result) {
        AccountDeletionResult.openWork => l10n.deleteAccountOpenWork,
        AccountDeletionResult.wrongPassword => l10n.deleteAccountWrongPassword,
        AccountDeletionResult.wrongGoogleAccount =>
          l10n.deleteAccountWrongGoogle,
        AccountDeletionResult.failed => l10n.deleteAccountFailed,
        AccountDeletionResult.cancelled || AccountDeletionResult.done => null,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final withPassword = ref.watch(hasPasswordProvider);
    final muted = AppTextStyles.body.copyWith(
      fontSize: 14,
      height: 1.7,
      color: colors.textSecondary,
    );

    Widget tile(String title, List<String> lines, {String? note}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SiteTile(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SiteTileTitle(title),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  lines.length > 1 ? '• $line' : line,
                  style: AppTextStyles.body.copyWith(height: 1.7),
                ),
              ),
            if (note != null) Text(note, style: muted),
          ],
        ),
      ),
    );

    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 48),
          children: [
            SitePageTitle(l10n.deleteAccountTitle),
            const SizedBox(height: 16),
            tile(l10n.deleteAccountNow, [
              l10n.deleteAccountNow1,
              l10n.deleteAccountNow2,
              l10n.deleteAccountNow3,
            ]),
            tile(l10n.deleteAccountLater, [
              l10n.deleteAccountLater1,
              l10n.deleteAccountLater2,
              l10n.deleteAccountLater3,
            ], note: l10n.deleteAccountWhy),
            tile(l10n.deleteAccountStays, [l10n.deleteAccountStays1]),
            SiteTile(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SiteTileTitle(l10n.deleteAccountConfirm),
                  const SizedBox(height: 8),
                  Text(l10n.deleteAccountForever, style: muted),
                  if (withPassword) ...[
                    const SizedBox(height: 16),
                    AppTextField(
                      key: const ValueKey('delete-account-password'),
                      label: l10n.profileCurrentPassword,
                      controller: _password,
                      password: true,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Material(
                    type: MaterialType.transparency,
                    child: CheckboxListTile(
                      key: const ValueKey('delete-account-sure'),
                      value: _sure,
                      onChanged: _busy
                          ? null
                          : (value) => setState(() => _sure = value ?? false),
                      title: Text(
                        l10n.deleteAccountSure,
                        style: AppTextStyles.body,
                      ),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      style: AppTextStyles.body.copyWith(
                        color: colors.errorText,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  AppButton.destructive(
                    key: const ValueKey('delete-account-do'),
                    label: withPassword
                        ? l10n.deleteAccountDo
                        : l10n.deleteAccountDoGoogle,
                    loading: _busy,
                    expand: true,
                    onPressed: _sure ? () => _delete(withPassword) : null,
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
