import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_theme.dart';



class ImagePickerField extends StatelessWidget {
  const ImagePickerField({
    super.key,
    required this.paths,
    required this.onChanged,
    this.maxImages = 5,
    this.enabled = true,
  });

  final List<String> paths;
  final ValueChanged<List<String>> onChanged;
  final int maxImages;
  final bool enabled;

  static const _maxBytes = 2 * 1024 * 1024;

  Future<void> _pick(BuildContext context) async {
    final remaining = maxImages - paths.length;
    if (remaining <= 0) return;

    final picked = await ImagePicker().pickMultiImage(
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked.isEmpty || !context.mounted) return;

    final accepted = <String>[];
    var tooLarge = 0;
    for (final file in picked) {
      if (accepted.length >= remaining) break;
      if (await File(file.path).length() > _maxBytes) {
        tooLarge++;
        continue;
      }
      accepted.add(file.path);
    }
    if (!context.mounted) return;

    final overLimit = picked.length - tooLarge - accepted.length;
    if (tooLarge > 0 || overLimit > 0) {
      final parts = <String>[
        if (tooLarge > 0) '$tooLarge over 2 MB',
        if (overLimit > 0) '$overLimit over the $maxImages-photo limit',
      ];
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Skipped ${parts.join(' and ')}')),
      );
    }

    if (accepted.isNotEmpty) onChanged([...paths, ...accepted]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAdd = enabled && paths.length < maxImages;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Photos (optional)', style: theme.textTheme.titleSmall),
            const Spacer(),
            Text(
              '${paths.length}/$maxImages',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: AppColors.textMid),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 84,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              if (paths.length < maxImages)
                GestureDetector(
                  onTap: canAdd ? () => _pick(context) : null,
                  child: Container(
                    width: 84,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: AppColors.lavender.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_rounded,
                            color: canAdd
                                ? AppColors.primary
                                : AppColors.textLight),
                        const SizedBox(height: 4),
                        Text('Add',
                            style: theme.textTheme.labelSmall?.copyWith(
                                color: canAdd
                                    ? AppColors.primary
                                    : AppColors.textLight)),
                      ],
                    ),
                  ),
                ),
              for (var i = 0; i < paths.length; i++)
                _Thumb(
                  path: paths[i],
                  onRemove: enabled
                      ? () => onChanged([...paths]..removeAt(i))
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path, required this.onRemove});
  final String path;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      margin: const EdgeInsets.only(right: 10),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.file(File(path), fit: BoxFit.cover),
          ),
          if (onRemove != null)
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded,
                      size: 14, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}