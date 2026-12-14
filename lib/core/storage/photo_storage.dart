import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:plant_lover/core/errors/app_error.dart';
import 'package:uuid/uuid.dart';

/// Contract for storing and archiving plant photos in app-private storage.
///
/// Persists only relative paths in the database so absolute container paths
/// never leak into database rows or user-facing logs.
abstract interface class PhotoStorage {
  /// Copies [sourceFilePath] into app-private active photo storage and returns
  /// the resulting relative path.
  Future<String> importPhoto(String sourceFilePath);

  /// Measures the byte size of an arbitrary source file before importing.
  Future<int> measureSourceFileBytes(String sourceFilePath);

  /// Returns the byte size of an app-owned photo at [relativePath].
  Future<int> getPhotoSizeBytes(String relativePath);

  /// Moves an active photo into the archive directory and returns the new
  /// archived relative path.
  Future<String> archivePhoto(String relativePath);

  /// Deletes an app-owned photo at [relativePath] if it exists.
  Future<void> deletePhoto(String relativePath);

  /// Resolves [relativePath] to a readable [File], or throws [PhotoStorageError]
  /// if invalid.
  Future<File?> resolvePhotoFile(String? relativePath);
}

/// File-backed [PhotoStorage] rooted in the application documents directory.
final class AppPrivatePhotoStorage implements PhotoStorage {
  AppPrivatePhotoStorage({
    Future<Directory> Function()? rootDirectoryProvider,
    Uuid? uuid,
  }) : _rootDirectoryProvider =
           rootDirectoryProvider ?? getApplicationDocumentsDirectory,
       _uuid = uuid ?? const Uuid();

  static const String _photosFolder = 'plant_photos';
  static const String _archiveFolder = 'plant_archive';
  static const Set<String> _allowedExtensions = {
    '.jpg',
    '.jpeg',
    '.png',
    '.webp',
    '.heic',
    '.heif',
  };

  final Future<Directory> Function() _rootDirectoryProvider;
  final Uuid _uuid;

  Future<Directory> _ensureSubdir(String folder) async {
    final docs = await _rootDirectoryProvider();
    final dir = Directory(p.join(docs.path, folder));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  @override
  Future<int> measureSourceFileBytes(String sourceFilePath) async {
    try {
      final file = File(sourceFilePath);
      if (!await file.exists()) {
        throw const PhotoStorageError(
          'Selected photo could not be read. Please choose another image.',
        );
      }
      return await file.length();
    } on PhotoStorageError {
      rethrow;
    } catch (error) {
      throw PhotoStorageError(
        'Could not measure selected photo size.',
        cause: error,
      );
    }
  }

  @override
  Future<int> getPhotoSizeBytes(String relativePath) async {
    final file = await resolvePhotoFile(relativePath);
    if (file == null) return 0;
    try {
      return await file.length();
    } catch (_) {
      return 0;
    }
  }

  @override
  Future<String> importPhoto(String sourceFilePath) async {
    try {
      final source = File(sourceFilePath);
      if (!await source.exists()) {
        throw const PhotoStorageError(
          'Selected photo could not be read. Please choose another image.',
        );
      }
      final docs = await _rootDirectoryProvider();
      await _ensureSubdir(_photosFolder);

      final rawExt = p.extension(sourceFilePath).toLowerCase();
      final ext = _allowedExtensions.contains(rawExt) ? rawExt : '.jpg';
      final fileName = '${_uuid.v4()}$ext';
      final relativePath = p.posix.join(_photosFolder, fileName);
      final targetPath = p.join(docs.path, _photosFolder, fileName);

      await source.copy(targetPath);
      return relativePath;
    } on PhotoStorageError {
      rethrow;
    } catch (error) {
      throw PhotoStorageError(
        'Could not save the selected photo to device storage.',
        cause: error,
      );
    }
  }

  @override
  Future<String> archivePhoto(String relativePath) async {
    final normalized = p.posix.normalize(relativePath.replaceAll('\\', '/'));
    if (normalized.startsWith('$_archiveFolder/')) {
      return normalized;
    }
    try {
      final source = await _resolveOwnedFile(normalized);
      if (source == null || !await source.exists()) {
        throw const PhotoStorageError(
          'Photo file was missing and could not be archived.',
        );
      }
      final docs = await _rootDirectoryProvider();
      await _ensureSubdir(_archiveFolder);
      final fileName = p.posix.basename(normalized);
      final archivedRelative = p.posix.join(_archiveFolder, fileName);
      final targetPath = p.join(docs.path, _archiveFolder, fileName);
      try {
        await source.rename(targetPath);
      } catch (_) {
        await source.copy(targetPath);
        await source.delete();
      }
      return archivedRelative;
    } on PhotoStorageError {
      rethrow;
    } catch (error) {
      throw PhotoStorageError('Could not move photo to archive.', cause: error);
    }
  }

  @override
  Future<void> deletePhoto(String relativePath) async {
    try {
      final target = await _resolveOwnedFile(relativePath);
      if (target != null && await target.exists()) {
        await target.delete();
      }
    } on PhotoStorageError {
      rethrow;
    } catch (error) {
      throw PhotoStorageError(
        'Could not remove the plant photo from device storage.',
        cause: error,
      );
    }
  }

  @override
  Future<File?> resolvePhotoFile(String? relativePath) async {
    if (relativePath == null || relativePath.trim().isEmpty) {
      return null;
    }
    final file = await _resolveOwnedFile(relativePath);
    if (file == null || !await file.exists()) {
      return null;
    }
    return file;
  }

  Future<File?> _resolveOwnedFile(String relativePath) async {
    final normalized = p.posix.normalize(relativePath.replaceAll('\\', '/'));
    final isAllowedFolder =
        normalized.startsWith('$_photosFolder/') ||
        normalized.startsWith('$_archiveFolder/');
    if (normalized.startsWith('..') ||
        p.posix.isAbsolute(normalized) ||
        !isAllowedFolder) {
      throw const PhotoStorageError('Invalid photo reference.');
    }
    final docs = await _rootDirectoryProvider();
    final docsRoot = p.canonicalize(docs.path);
    final candidate = p.canonicalize(p.join(docsRoot, normalized));
    if (!p.isWithin(docsRoot, candidate)) {
      throw const PhotoStorageError('Invalid photo reference.');
    }
    return File(candidate);
  }
}
