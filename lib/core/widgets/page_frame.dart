import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'backdrop.dart';

/// Alt menyusu olmayan səhifə: geri düyməsi, başlıq, sürüşən məzmun, alt panel.
class PageFrame extends StatelessWidget {
  const PageFrame({
    required this.title,
    required this.fallback,
    required this.child,
    this.actions = const [],
    this.bottom,
    this.maxWidth = 640,
    this.scroll = true,
    this.onClose,
    super.key,
  });

  final String title;

  /// Səhifə birbaşa linklə açılıbsa, geri düyməsi bura aparır.
  final String fallback;
  final Widget child;
  final List<Widget> actions;
  final Widget? bottom;
  final double maxWidth;
  final bool scroll;

  /// Verilsə, geri düyməsi səhifədən çıxmır, bunu çağırır (seçim rejimi).
  final VoidCallback? onClose;

  static void leave(BuildContext context, String fallback) =>
      context.canPop() ? context.pop() : context.go(fallback);

  @override
  Widget build(BuildContext context) {
    Widget narrow(Widget child) => Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
    final l = AppLocalizations.of(context);
    final page = Scaffold(
      body: Backdrop(
        child: SafeArea(
          child: narrow(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSize.gutter,
                    12,
                    AppSize.gutter,
                    12,
                  ),
                  child: Row(
                    spacing: 12,
                    children: [
                      IconButton(
                        tooltip: onClose == null ? l.back : l.cancel,
                        icon: Icon(
                          onClose == null ? Icons.arrow_back : Icons.close,
                        ),
                        onPressed: onClose ?? () => leave(context, fallback),
                      ),
                      Expanded(
                        child: Text(
                          title,
                          style: context.text.headlineMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                Expanded(
                  // ListView ekrandan çıxan sahəni silir və forma onu yoxlamır,
                  // ona görə Column.
                  child: scroll
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSize.gutter,
                            4,
                            AppSize.gutter,
                            32,
                          ),
                          child: child,
                        )
                      : child,
                ),
                if (bottom case final bottom?)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSize.gutter,
                      8,
                      AppSize.gutter,
                      16,
                    ),
                    child: bottom,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return PopScope(
      canPop: onClose == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onClose?.call();
      },
      child: page,
    );
  }
}

/// Yumru künclü şəffaf panel.
class Panel extends StatelessWidget {
  const Panel({
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSize.cardRadius),
      side: BorderSide(color: context.colors.edge),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(48),
    child: Center(child: CircularProgressIndicator()),
  );
}
