import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Upload profile image to Supabase Storage
  Future<String?> uploadProfileImage(String userId, File imageFile) async {
    try {
      final String fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String filePath = 'avatars/$userId/$fileName';

      // Upload to images bucket (subfolder: avatars)
      await _supabase.storage.from('images').upload(
            filePath,
            imageFile,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );

      // Get public URL
      final String publicUrl = _supabase.storage.from('images').getPublicUrl(filePath);

      print('✅ Profile image uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('❌ Error uploading profile image: $e');
      return null;
    }
  }

  /// Upload cover image to Supabase Storage
  Future<String?> uploadCoverImage(String userId, File imageFile) async {
    try {
      final String fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final String filePath = 'covers/$userId/$fileName';

      // Upload to images bucket (subfolder: covers)
      await _supabase.storage.from('images').upload(
            filePath,
            imageFile,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );

      // Get public URL
      final String publicUrl = _supabase.storage.from('images').getPublicUrl(filePath);

      print('✅ Cover image uploaded: $publicUrl');
      return publicUrl;
    } catch (e) {
      print('❌ Error uploading cover image: $e');
      return null;
    }
  }

  /// Delete old image from storage
  Future<bool> deleteImage(String imageUrl) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      
      // Find the index where 'images' appears
      final bucketIndex = pathSegments.indexOf('images');
      if (bucketIndex == -1 || bucketIndex + 1 >= pathSegments.length) {
        print('⚠️ Could not extract file path from URL');
        return false;
      }
      
      // Get the path after the bucket name
      final filePath = pathSegments.sublist(bucketIndex + 1).join('/');

      await _supabase.storage.from('images').remove([filePath]);

      print('✅ Image deleted: $filePath');
      return true;
    } catch (e) {
      print('❌ Error deleting image: $e');
      return false;
    }
  }
}
