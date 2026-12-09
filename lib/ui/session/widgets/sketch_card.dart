import 'package:material_ui/material_ui.dart';

import '../../../config/assets.dart';
import 'sketch_signature_view.dart';

class SketchCard extends StatelessWidget {
  final ImageProvider imageProvider;
  final String? caption;
  final bool isHome;
  final bool isGrid;
  final bool useSignature;
  final String? routePolyline;

  const SketchCard({
    super.key,
    required this.imageProvider,
    this.caption,
    this.isHome = false,
    this.isGrid = false,
    this.useSignature = false,
    this.routePolyline,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final cardContent = AspectRatio(
      aspectRatio: caption != null ? 0.9 : 1,
      child: Container(
        padding: isGrid ? const EdgeInsets.all(4) : const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: colorScheme.outlineVariant,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: isHome
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.0,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Image(
                        image: AssetImage(Assets.errorSketch),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  if (useSignature &&
                      routePolyline != null &&
                      routePolyline!.isNotEmpty)
                    Positioned(
                      right: isGrid ? 4 : 8,
                      bottom: isGrid ? 4 : 8,
                      child: SketchSignatureView(
                        routePolyline: routePolyline,
                        size: isGrid ? 28 : (isHome ? 68 : 80),
                      ),
                    ),
                ],
              ),
            ),
            caption != null
                ? Expanded(
                    child: Text(
                      caption!,
                      style: isHome
                          ? textTheme.titleLarge
                          : textTheme.titleMedium,
                    ),
                  )
                : const SizedBox.shrink(),
          ],
        ),
      ),
    );

    if (isGrid) {
      return Center(
        child: FractionallySizedBox(widthFactor: 0.9, child: cardContent),
      );
    }

    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth = (constraints.maxWidth * 0.8).clamp(0.0, 360.0);

          return SizedBox(width: cardWidth, child: cardContent);
        },
      ),
    );
  }
}
