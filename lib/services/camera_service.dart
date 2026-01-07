import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  final ImagePicker _picker = ImagePicker();

  /// Capture a photo using the camera
  /// Returns the file path if successful, null otherwise
  Future<String?> capturePhoto() async {
    try {
      // Check and request camera permission
      final permissionStatus = await _checkCameraPermission();
      if (!permissionStatus) {
        return null;
      }

      // Capture photo from camera
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85, // Balance between quality and file size
        preferredCameraDevice: CameraDevice.rear,
      );

      if (photo == null) {
        // User cancelled
        return null;
      }

      // Save photo to app directory
      final String? savedPath = await _savePhotoToAppDirectory(photo);
      return savedPath;
    } catch (e) {
      // Handle any errors gracefully
      return null;
    }
  }

  /// Check and request camera permission
  Future<bool> _checkCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }

    if (status.isPermanentlyDenied) {
      // User has permanently denied permission
      // Could show dialog to open settings
      return false;
    }

    return false;
  }

  /// Save photo to app's permanent directory
  Future<String?> _savePhotoToAppDirectory(XFile photo) async {
    try {
      // Get app's documents directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String photosDir = '${appDir.path}/photos';

      // Create photos directory if it doesn't exist
      final Directory photosDirObj = Directory(photosDir);
      if (!await photosDirObj.exists()) {
        await photosDirObj.create(recursive: true);
      }

      // Generate unique filename with timestamp
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'worklog_$timestamp.jpg';
      final String filePath = '$photosDir/$fileName';

      // Copy file to app directory
      final File sourceFile = File(photo.path);
      await sourceFile.copy(filePath);

      return filePath;
    } catch (e) {
      return null;
    }
  }

  /// Delete a photo by path (for cleanup if needed)
  Future<bool> deletePhoto(String photoPath) async {
    try {
      final File file = File(photoPath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Check if a photo exists at the given path
  Future<bool> photoExists(String photoPath) async {
    try {
      final File file = File(photoPath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}
