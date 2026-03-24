// ignore_for_file: use_build_context_synchronously
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:open_file/open_file.dart';

class UpdateService {
  // Update check URL pointing to your GitHub repo
  static const String UPDATE_CHECK_URL = "https://raw.githubusercontent.com/Luohino/flappy-bird-updates/main/update.json";
  
  /// Check if an update is available
  static Future<Map<String, dynamic>?> checkForUpdate() async {
    try {
      final dio = Dio();
      final response = await dio.get(UPDATE_CHECK_URL);
      
      if (response.statusCode == 200) {
        final data = response.data;
        final latestVersion = data['version'] as String;
        final currentVersion = await _getCurrentVersion();
        
        if (_isNewerVersion(currentVersion, latestVersion)) {
          return data;
        }
      }
    } catch (e) {
      print("Error checking for updates: $e");
    }
    return null;
  }
  
  /// Get current app version
  static Future<String> _getCurrentVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }
  
  /// Compare version numbers
  static bool _isNewerVersion(String current, String latest) {
    final currentParts = current.split('.').map(int.parse).toList();
    final latestParts = latest.split('.').map(int.parse).toList();
    
    for (int i = 0; i < latestParts.length; i++) {
      if (i >= currentParts.length) return true;
      if (latestParts[i] > currentParts[i]) return true;
      if (latestParts[i] < currentParts[i]) return false;
    }
    return false;
  }
  
  /// Download and install update
  static Future<void> downloadAndInstallUpdate(
    BuildContext context,
    String downloadUrl,
    Function(double) onProgress,
  ) async {
    try {
      // Request storage permission
      if (await Permission.storage.request().isGranted ||
          await Permission.manageExternalStorage.request().isGranted) {
        
        final dio = Dio();
        final dir = await getExternalStorageDirectory();
        final filePath = '${dir!.path}/flappy_bird_update.apk';
        
        // Download APK
        await dio.download(
          downloadUrl,
          filePath,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              onProgress(received / total);
            }
          },
        );
        
        // Install APK
        await OpenFile.open(filePath);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Storage permission denied')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $e')),
      );
    }
  }
  
  /// Show update dialog
  static Future<void> showUpdateDialog(
    BuildContext context,
    Map<String, dynamic> updateInfo,
  ) async {
    final version = updateInfo['version'] as String;
    final description = updateInfo['description'] as String? ?? 'New update available!';
    final downloadUrl = updateInfo['download_url'] as String;
    final isForced = updateInfo['force_update'] as bool? ?? false;
    
    return showDialog(
      context: context,
      barrierDismissible: !isForced,
      builder: (context) => AlertDialog(
        title: Text('Update Available', style: TextStyle(fontFamily: 'Magic4')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Version: $version', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(description),
          ],
        ),
        actions: [
          if (!isForced)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showDownloadProgress(context, downloadUrl);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Update Now'),
          ),
        ],
      ),
    );
  }
  
  /// Show download progress dialog
  static void _showDownloadProgress(BuildContext context, String downloadUrl) {
    double progress = 0.0;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          downloadAndInstallUpdate(context, downloadUrl, (p) {
            setState(() => progress = p);
          });
          
          return AlertDialog(
            title: const Text('Downloading Update...'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 10),
                Text('${(progress * 100).toStringAsFixed(0)}%'),
              ],
            ),
          );
        },
      ),
    );
  }
  
  /// Auto-check for updates on app start
  static Future<void> autoCheckForUpdates(BuildContext context) async {
    final updateInfo = await checkForUpdate();
    if (updateInfo != null) {
      showUpdateDialog(context, updateInfo);
    }
  }
}
