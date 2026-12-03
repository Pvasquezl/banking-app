import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';

/// Carrusel horizontal con indicador de posición cuando hay más de un elemento.
class AccountCarousel extends StatefulWidget {
  const AccountCarousel({
    required this.children,
    required this.pageHeight,
    super.key,
  });

  final List<Widget> children;

  /// Alto de cada página según el ancho disponible y la escala de texto.
  final double Function(BuildContext context, double pageWidth) pageHeight;

  @override
  State<AccountCarousel> createState() => _AccountCarouselState();
}

class _AccountCarouselState extends State<AccountCarousel> {
  static const _viewportFraction = 0.92;

  final _controller = PageController(viewportFraction: _viewportFraction);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.children.length;
    final scheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            height: widget.pageHeight(
              context,
              constraints.maxWidth * _viewportFraction,
            ),
            child: PageView.builder(
              controller: _controller,
              itemCount: count,
              padEnds: count == 1,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (_, index) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: widget.children[index],
              ),
            ),
          ),
        ),
        if (count > 1)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Semantics(
              label: l10n.homeCarouselPosition(_page + 1, count),
              excludeSemantics: true,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _page ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _page
                            ? scheme.primary
                            : scheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
