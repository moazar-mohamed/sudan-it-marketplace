import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// A short mark on this device only: the guide was seen. Nothing about the
/// person. Without storage (a test) the guide never starts by itself.
const siteGuideSeenKey = 'sictm-v';

bool siteGuideSeen(WidgetRef ref) {
  final prefs = ref.read(sharedPreferencesProvider);
  return prefs == null || (prefs.getBool(siteGuideSeenKey) ?? false);
}

void markSiteGuideSeen(WidgetRef ref) {
  ref.read(sharedPreferencesProvider)?.setBool(siteGuideSeenKey, true);
}

/// Counts the times someone asked to see the guide again.
final siteGuideRequestProvider = NotifierProvider<SiteGuideRequests, int>(
  SiteGuideRequests.new,
);

class SiteGuideRequests extends Notifier<int> {
  @override
  int build() => 0;

  void ask() => state++;
}

/// Back to the home with the guide running («شغّل الإرشادات»).
void showSiteGuide(BuildContext context, WidgetRef ref) {
  ref.read(siteGuideRequestProvider.notifier).ask();
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// The parts of the customer page the guide lights.
class SiteGuideTargets {
  final search = GlobalKey();
  final products = GlobalKey();
  final services = GlobalKey();
  final companies = GlobalKey();
  final account = GlobalKey();
}

/// Hands the targets to the bar and the home under it.
class SiteGuideKeys extends InheritedWidget {
  const SiteGuideKeys({super.key, required this.targets, required super.child});

  final SiteGuideTargets targets;

  static SiteGuideTargets? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SiteGuideKeys>()?.targets;

  @override
  bool updateShouldNotify(SiteGuideKeys oldWidget) =>
      oldWidget.targets != targets;
}

/// Shows a first-time visitor around, one lit button at a time
/// (`FirstVisitGuide` on sictm.net).
class SiteGuide extends StatefulWidget {
  const SiteGuide({
    super.key,
    required this.targets,
    required this.signedIn,
    required this.onClose,
  });

  final SiteGuideTargets targets;
  final bool signedIn;
  final VoidCallback onClose;

  @override
  State<SiteGuide> createState() => _SiteGuideState();
}

class _SiteGuideState extends State<SiteGuide> with WidgetsBindingObserver {
  int _index = 0;
  Rect? _hole;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _show(0);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeMetrics() => _show(_index);

  List<(GlobalKey, String, String)> _steps(BuildContext context) {
    final l10n = context.l10n;
    final t = widget.targets;
    return [
      (t.search, l10n.siteGuideSearchTitle, l10n.siteGuideSearchText),
      (t.products, l10n.siteGuideProductsTitle, l10n.siteGuideProductsText),
      (t.services, l10n.siteGuideServicesTitle, l10n.siteGuideServicesText),
      (t.companies, l10n.siteGuideCompaniesTitle, l10n.siteGuideCompaniesText),
      // Someone signed in has an account already.
      if (!widget.signedIn)
        (t.account, l10n.siteGuideAccountTitle, l10n.siteGuideAccountText),
    ];
  }

  /// Brings the step's target into view, then lights where it is.
  void _show(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _steps(context)[index].$1;
      final target = key.currentContext;
      // Jumps there (no animation), so the next frame has its final place.
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.5);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final box = key.currentContext?.findRenderObject();
        final own = context.findRenderObject();
        setState(() {
          _index = index;
          _hole = box is RenderBox && box.hasSize && own is RenderBox
              ? (own.globalToLocal(box.localToGlobal(Offset.zero)) & box.size)
                    .inflate(5)
              : null;
        });
      });
      WidgetsBinding.instance.ensureVisualUpdate();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final steps = _steps(context);
    final (_, title, text) = steps[_index];
    final last = _index == steps.length - 1;
    final hole = _hole;

    // The phone's back button skips the guide instead of leaving the app.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onClose();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final width = math.min(340.0, size.width - 28);
          final middle = hole?.center.dx ?? size.width / 2;
          final left = (middle - width / 2)
              .clamp(14.0, size.width - width - 14)
              .toDouble();
          final below = hole == null || hole.center.dy < size.height / 2;
          return Stack(
            children: [
              const ModalBarrier(dismissible: false),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _HolePainter(hole, colors.action),
                  ),
                ),
              ),
              Positioned(
                left: left,
                width: width,
                top: below
                    ? (hole == null ? size.height / 3 : hole.bottom + 14)
                    : null,
                bottom: below ? null : size.height - hole.top + 14,
                child: Material(
                  key: const ValueKey('site-guide'),
                  color: colors.surface,
                  elevation: 12,
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(
                                  title,
                                  style: AppTextStyles.bodyStrong.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.siteGuideCount(_index + 1, steps.length),
                              style: AppTextStyles.body.copyWith(
                                fontSize: 13,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          text,
                          style: AppTextStyles.body.copyWith(
                            fontSize: 15,
                            height: 1.7,
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            for (var i = 0; i < steps.length; i++)
                              Container(
                                width: i == _index ? 20 : 7,
                                height: 7,
                                margin: const EdgeInsetsDirectional.only(
                                  end: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? colors.action
                                      : colors.borderDefault,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 6,
                            children: [
                              TextButton(
                                key: const ValueKey('site-guide-skip'),
                                onPressed: widget.onClose,
                                child: Text(
                                  l10n.siteGuideSkip,
                                  style: TextStyle(color: colors.textSecondary),
                                ),
                              ),
                              Wrap(
                                spacing: 4,
                                children: [
                                  if (_index > 0)
                                    TextButton(
                                      key: const ValueKey('site-guide-back'),
                                      onPressed: () => _show(_index - 1),
                                      child: Text(l10n.siteGuideBack),
                                    ),
                                  FilledButton(
                                    key: const ValueKey('site-guide-next'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colors.action,
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size(0, 44),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: last
                                        ? widget.onClose
                                        : () => _show(_index + 1),
                                    child: Text(
                                      last
                                          ? l10n.siteHowShop
                                          : l10n.siteGuideNext,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The dark sheet with the lit target cut out of it.
class _HolePainter extends CustomPainter {
  const _HolePainter(this.hole, this.ring);

  final Rect? hole;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final sheet = Path()..addRect(Offset.zero & size);
    final lit = hole;
    final dark = Paint()..color = const Color(0xA8051428);
    if (lit == null) {
      canvas.drawPath(sheet, dark);
      return;
    }
    final shape = RRect.fromRectAndRadius(lit, const Radius.circular(14));
    canvas.drawPath(
      Path.combine(PathOperation.difference, sheet, Path()..addRRect(shape)),
      dark,
    );
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );
  }

  @override
  bool shouldRepaint(_HolePainter oldDelegate) =>
      oldDelegate.hole != hole || oldDelegate.ring != ring;
}
