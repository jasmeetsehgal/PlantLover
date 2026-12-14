import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:plant_lover/app/providers.dart';
import 'package:plant_lover/app/theme/app_theme.dart';

/// Displays an app-private plant photo or a calm botanical placeholder.
class PlantPhoto extends ConsumerWidget {
  const PlantPhoto({
    super.key,
    required this.relativePath,
    this.size = 56,
    this.borderRadius = AppTokens.radiusMd,
    this.semanticLabel = 'Plant photo',
  });

  final String? relativePath;
  final double size;
  final double borderRadius;
  final String semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = relativePath;
    if (path == null || path.trim().isEmpty) {
      return _PlaceholderBox(size: size, borderRadius: borderRadius);
    }

    final fileAsync = ref.watch(resolvedPhotoFileProvider(path));
    return fileAsync.when(
      data: (File? file) {
        if (file == null) {
          return _PlaceholderBox(size: size, borderRadius: borderRadius);
        }
        return Semantics(
          label: semanticLabel,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  _PlaceholderBox(size: size, borderRadius: borderRadius),
            ),
          ),
        );
      },
      loading: () => _PlaceholderBox(size: size, borderRadius: borderRadius),
      error: (_, _) => _PlaceholderBox(size: size, borderRadius: borderRadius),
    );
  }
}

class _PlaceholderBox extends StatelessWidget {
  const _PlaceholderBox({required this.size, required this.borderRadius});

  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTokens.sageContainer,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.local_florist_outlined,
        size: size * 0.45,
        color: AppTokens.forestPrimary,
      ),
    );
  }
}
