import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plant_lover/core/errors/app_error.dart';

enum PhotoSourceKind { camera, gallery }

/// Abstract picker so UI stays decoupled from platform plugin calls in tests.
abstract interface class PhotoPicker {
  /// Returns a temporary local file path for the picked image, or null if cancelled.
  Future<String?> pickImage(PhotoSourceKind source);
}

final class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pickImage(PhotoSourceKind source) async {
    try {
      final picked = await _picker.pickImage(
        source: source == PhotoSourceKind.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      return picked?.path;
    } on PlatformException catch (error) {
      if (error.code == 'camera_access_denied') {
        throw const PhotoStorageError(
          'Camera permission was denied. You can still choose a photo from your gallery or save the plant without a photo.',
        );
      }
      if (error.code == 'photo_access_denied') {
        throw const PhotoStorageError(
          'Photo library access was denied. You can still save the plant without a photo.',
        );
      }
      throw PhotoStorageError(
        'Could not open ${source == PhotoSourceKind.camera ? 'camera' : 'gallery'}. You can still save your plant without a photo.',
        cause: error,
      );
    } catch (error) {
      throw PhotoStorageError(
        'Could not select a photo right now.',
        cause: error,
      );
    }
  }
}
