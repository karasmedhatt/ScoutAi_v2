import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/reel_model.dart';
import 'cloudflare_service.dart';

class ReelsService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final CloudflareService _cloudflareService = CloudflareService();
  final Uuid _uuid = const Uuid();

  // Create a new reel
  Future<Map<String, dynamic>> createReel({
    required File videoFile,
    required String caption,
    File? thumbnailFile,
    List<String>? tags,
    Function(int, int)? onProgress,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return {
          'success': false,
          'error': 'User not authenticated',
        };
      }

      // Generate unique filename
      final reelId = _uuid.v4();
      final videoFileName = 'reels/${currentUser.id}/$reelId.mp4';
      final thumbnailFileName = 'reels/${currentUser.id}/${reelId}_thumb.jpg';

      // Upload video to Cloudflare R2
      final videoUpload = await _cloudflareService.uploadVideo(
        videoFile: videoFile,
        fileName: videoFileName,
        onProgress: onProgress,
      );

      if (videoUpload['success'] != true) {
        return videoUpload;
      }

      // Upload thumbnail if provided
      String? thumbnailUrl;
      if (thumbnailFile != null) {
        final thumbnailUpload = await _cloudflareService.uploadThumbnail(
          thumbnailFile: thumbnailFile,
          fileName: thumbnailFileName,
        );
        if (thumbnailUpload['success'] == true) {
          thumbnailUrl = thumbnailUpload['url'];
        }
      }

      // Create reel record in Supabase
      final reelData = {
        'id': reelId,
        'user_id': currentUser.id,
        'caption': caption,
        'video_url': videoUpload['url'],
        'thumbnail_url': thumbnailUrl,
        'tags': tags,
        'created_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('reels').insert(reelData);

      return {
        'success': true,
        'reel_id': reelId,
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to create reel: ${e.toString()}',
      };
    }
  }

  // Get reels feed with pagination
  Future<List<ReelModel>> getReelsFeed({
    int limit = 10,
    int offset = 0,
  }) async {
    try {
      final response = await _supabase
          .from('reels')
          .select('''
            *,
            user:users(*)
          ''')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return (response as List)
          .map((json) => ReelModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching reels feed: $e');
      return [];
    }
  }

  // Get reels by user
  Future<List<ReelModel>> getUserReels(String userId) async {
    try {
      final response = await _supabase.from('reels').select('''
            *,
            user:users(*)
          ''').eq('user_id', userId).order('created_at', ascending: false);

      return (response as List)
          .map((json) => ReelModel.fromJson(json))
          .toList();
    } catch (e) {
      print('Error fetching user reels: $e');
      return [];
    }
  }

  // Like a reel
  Future<bool> likeReel(String reelId) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) return false;

      // Insert like record
      await _supabase.from('reel_likes').insert({
        'reel_id': reelId,
        'user_id': currentUser.id,
      });

      // Increment likes count
      await _supabase.rpc('increment_reel_likes', params: {'reel_id': reelId});

      return true;
    } catch (e) {
      print('Error liking reel: $e');
      return false;
    }
  }

  // Unlike a reel
  Future<bool> unlikeReel(String reelId) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) return false;

      // Delete like record
      await _supabase
          .from('reel_likes')
          .delete()
          .eq('reel_id', reelId)
          .eq('user_id', currentUser.id);

      // Decrement likes count
      await _supabase.rpc('decrement_reel_likes', params: {'reel_id': reelId});

      return true;
    } catch (e) {
      print('Error unliking reel: $e');
      return false;
    }
  }

  // Increment reel views
  Future<void> incrementViews(String reelId) async {
    try {
      await _supabase.rpc('increment_reel_views', params: {'reel_id': reelId});
    } catch (e) {
      print('Error incrementing reel views: $e');
    }
  }

  // Subscribe to new reels (real-time)
  Stream<ReelModel> subscribeToNewReels() {
    return _supabase
        .from('reels')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => ReelModel.fromJson(json)))
        .expand((reels) => reels);
  }
}
