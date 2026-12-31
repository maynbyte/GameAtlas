import 'package:flutter/material.dart';

/// One local WebP per PokéAPI Pokémon ID, shared across all editions.
class PokemonArt extends StatelessWidget {
  const PokemonArt({
    super.key,
    required this.speciesId,
    required this.name,
    this.formId = '',
    this.formName = '',
    this.thumbnail = false,
    this.caught = false,
  });

  final String speciesId, name, formId, formName;
  final bool thumbnail, caught;

  // The pinned PokéAPI catalog has no illustration for these ride modes.
  static const missingForms = {'10264', '10266', '10268', '10270'};

  static String path(String speciesId, String formId) {
    final id = formId.isEmpty || missingForms.contains(formId)
        ? speciesId
        : formId;
    return 'assets/pokemon/$id.webp';
  }

  @override
  Widget build(BuildContext context) {
    final fallback = missingForms.contains(formId);
    final image = path(speciesId, formId);
    final label = formId.isEmpty || fallback ? name : '$name · $formName';
    final art = Image.asset(
      image,
      key: ValueKey(image),
      fit: BoxFit.contain,
      // Keep scrolling memory bounded and decode the full asset on profiles.
      cacheWidth: thumbnail ? 112 : null,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const Icon(
        Icons.image_not_supported_outlined,
        color: Color(0xff395463),
        semanticLabel: 'Artwork unavailable',
      ),
    );
    if (thumbnail) {
      return SizedBox.square(
        dimension: 52,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xffe2f1ec),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(padding: const EdgeInsets.all(2), child: art),
            ),
            if (caught)
              const Positioned(
                bottom: 0,
                right: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xff095a4a),
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: Color(0xff82f3d6),
                    size: 19,
                    semanticLabel: 'Caught',
                  ),
                ),
              ),
          ],
        ),
      );
    }
    return Column(
      children: [
        Semantics(
          image: true,
          label: label,
          child: Container(
            height: 178,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const RadialGradient(
                radius: 1.15,
                colors: [Color(0xfff8fff9), Color(0xffb5dbd6)],
              ),
            ),
            child: art,
          ),
        ),
        if (fallback)
          const Text(
            'Standard artwork shown. This form has no separate illustration.',
          ),
      ],
    );
  }
}
