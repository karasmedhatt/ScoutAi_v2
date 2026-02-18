import 'dart:io';
import 'package:dio/dio.dart';
import '../config/supabase_config.dart';

class CloudflareService {
  final Dio _dio = Dio();

  // Upload video to Cloudflare R2
  Future<Map<String, dynamic>> uploadVideo({
    required File videoFile,
    required String fileName,
    Function(int, int)? onProgress,
  }) async {
    try {
      // For now, we'll use a simplified approach
      // In production, you'd generate a presigned URL from your backend
      // and upload directly to R2

      final String uploadUrl = '${SupabaseConfig.r2PublicUrl}/$fileName';

      // Read file as bytes
      final bytes = await videoFile.readAsBytes();

      // Upload to R2 (simplified - you'll need to implement presigned URLs)
      final response = await _dio.put(
        uploadUrl,
        data: bytes,
        options: Options(
          headers: {
            'Content-Type': 'video/mp4',
            'Content-Length': bytes.length.toString(),
          },
        ),
        onSendProgress: (sent, total) {
          if (onProgress != null) {
            onProgress(sent, total);
          }
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'url': uploadUrl,
        };
      }

      return {
        'success': false,
        'error': 'Upload failed with status: ${response.statusCode}',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Upload failed: ${e.toString()}',
      };
    }
  }

  // Upload thumbnail to R2
  Future<Map<String, dynamic>> uploadThumbnail({
    required File thumbnailFile,
    required String fileName,
  }) async {
    try {
      final String uploadUrl = '${SupabaseConfig.r2PublicUrl}/thumbs/$fileName';
      final bytes = await thumbnailFile.readAsBytes();

      final response = await _dio.put(
        uploadUrl,
        data: bytes,
        options: Options(
          headers: {
            'Content-Type': 'image/jpeg',
            'Content-Length': bytes.length.toString(),
          },
        ),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'url': uploadUrl,
        };
      }

      return {
        'success': false,
        'error': 'Thumbnail upload failed',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Thumbnail upload failed: ${e.toString()}',
      };
    }
  }

  // Generate presigned URL for upload (to be implemented with backend)
  Future<String?> getPresignedUploadUrl(String fileName) async {
    try {
      // TODO: Call your backend API to generate presigned URL
      // For now, return a placeholder
      return '${SupabaseConfig.r2PublicUrl}/$fileName';
    } catch (e) {
      print('Error generating presigned URL: $e');
      return null;
    }
  }
}
