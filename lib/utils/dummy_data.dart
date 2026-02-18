import '../models/user_model.dart';
import '../models/post_model.dart';
import '../features/auth/domain/entities/user.dart';
import '../models/reel_model.dart';

class DummyData {
  // Sample Users
  static final List<UserModel> users = [
    UserModel(
      id: '1',
      name: 'Mohamed Salah',
      email: 'msalah@example.com',
      phone: '+20 123 456 7890',
      profileImage: 'https://i.pravatar.cc/300?img=1',
      coverImage: 'https://picsum.photos/800/300?random=1',
      role: UserRole.player,
      experience: 12,
      height: 175,
      weight: 71,
      position: 'Forward',
      club: 'Liverpool FC',
      jerseyNumber: 11,
      country: 'Egypt',
      bio:
          'Professional footballer playing for Liverpool FC and Egyptian national team.',
      skills: ['Speed', 'Dribbling', 'Finishing', 'Vision'],
      achievements: [
        'Premier League Golden Boot',
        'Champions League Winner',
        'African Player of the Year (3x)'
      ],
      profileViews: 125000,
      connectionCount: 3500,
      postCount: 245,
      reelCount: 89,
    ),
    UserModel(
      id: '2',
      name: 'Jürgen Klopp',
      email: 'jklopp@example.com',
      phone: '+49 123 456 7890',
      profileImage: 'https://i.pravatar.cc/300?img=2',
      coverImage: 'https://picsum.photos/800/300?random=2',
      role: UserRole.coach,
      experience: 22,
      certifications: ['UEFA Pro License', 'DFB Coaching Badge'],
      associationId: 'UEFA-DE-1234',
      bio:
          'Manager of Liverpool FC. Former player and coach of Borussia Dortmund.',
      skills: ['Tactics', 'Team Building', 'Motivation', 'Gegenpressing'],
      achievements: [
        'Champions League Winner',
        'Premier League Winner',
        'Bundesliga Winner (2x)'
      ],
      profileViews: 89000,
      connectionCount: 1200,
      postCount: 156,
      reelCount: 45,
    ),
    UserModel(
      id: '3',
      name: 'Sarah Williams',
      email: 'swilliams@example.com',
      phone: '+44 123 456 7890',
      profileImage: 'https://i.pravatar.cc/300?img=3',
      coverImage: 'https://picsum.photos/800/300?random=3',
      role: UserRole.scout,
      experience: 8,
      certifications: ['FA Scouting Certificate', 'Sports Analytics Diploma'],
      associationId: 'FA-UK-5678',
      bio:
          'Talent scout specializing in youth development and player analytics.',
      skills: [
        'Player Evaluation',
        'Data Analysis',
        'Scout Reporting',
        'Talent ID'
      ],
      achievements: [
        'Discovered 5 Premier League players',
        'Youth Development Award'
      ],
      profileViews: 34000,
      connectionCount: 890,
      postCount: 78,
      reelCount: 23,
    ),
    UserModel(
      id: '4',
      name: 'Ahmed Hassan',
      email: 'ahassan@example.com',
      profileImage: 'https://i.pravatar.cc/300?img=4',
      coverImage: 'https://picsum.photos/800/300?random=4',
      role: UserRole.player,
      experience: 3,
      height: 182,
      weight: 78,
      position: 'Midfielder',
      club: 'Al Ahly SC',
      jerseyNumber: 8,
      country: 'Egypt',
      bio:
          'Rising star in Egyptian football. Looking to make my mark on the international stage.',
      skills: ['Passing', 'Vision', 'Ball Control', 'Stamina'],
      achievements: [
        'Egyptian Premier League Winner',
        'U21 Player of the Year'
      ],
      profileViews: 12500,
      connectionCount: 450,
      postCount: 67,
      reelCount: 34,
    ),
    UserModel(
      id: '5',
      name: 'Carlos Rodriguez',
      email: 'crodriguez@example.com',
      profileImage: 'https://i.pravatar.cc/300?img=5',
      coverImage: 'https://picsum.photos/800/300?random=5',
      role: UserRole.player,
      experience: 7,
      height: 178,
      weight: 74,
      position: 'Winger',
      club: 'Real Madrid',
      jerseyNumber: 7,
      country: 'Spain',
      bio:
          'Fast winger with exceptional dribbling skills. Passionate about the beautiful game.',
      skills: ['Pace', 'Crossing', 'Dribbling', 'Set Pieces'],
      achievements: [
        'La Liga Winner',
        'Copa del Rey Winner',
        'Spanish U23 Cap'
      ],
      profileViews: 45000,
      connectionCount: 1800,
      postCount: 134,
      reelCount: 56,
    ),
  ];

  // Sample Posts
  static final List<PostModel> posts = [
    PostModel(
      id: 'p1',
      authorId: '1',
      authorName: 'Mohamed Salah',
      authorImage: 'https://i.pravatar.cc/300?img=1',
      authorRole: 'Player',
      content:
          'Great training session today! Focused on finishing and movement in the box. Ready for the weekend match! ⚽💪',
      mediaUrls: ['https://picsum.photos/800/600?random=10'],
      mediaType: PostMediaType.image,
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      likes: 8924,
      comments: 234,
      shares: 156,
      bookmarks: 89,
    ),
    PostModel(
      id: 'p2',
      authorId: '2',
      authorName: 'Jürgen Klopp',
      authorImage: 'https://i.pravatar.cc/300?img=2',
      authorRole: 'Coach',
      content:
          'Tactics session with the team. Working on our defensive transitions and high pressing. The boys are showing great commitment! 🔴',
      mediaUrls: [
        'https://picsum.photos/800/600?random=11',
        'https://picsum.photos/800/600?random=12'
      ],
      mediaType: PostMediaType.multiImage,
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      likes: 5643,
      comments: 178,
      shares: 92,
      bookmarks: 45,
    ),
    PostModel(
      id: 'p3',
      authorId: '4',
      authorName: 'Ahmed Hassan',
      authorImage: 'https://i.pravatar.cc/300?img=4',
      authorRole: 'Player',
      content:
          'Honored to represent my club in the derby match. The atmosphere was electric! Thank you to all the fans for the incredible support. 🏆',
      mediaUrls: ['https://picsum.photos/800/600?random=13'],
      mediaType: PostMediaType.image,
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      likes: 3421,
      comments: 89,
      shares: 67,
      bookmarks: 34,
    ),
    PostModel(
      id: 'p4',
      authorId: '3',
      authorName: 'Sarah Williams',
      authorImage: 'https://i.pravatar.cc/300?img=3',
      authorRole: 'Scout',
      content:
          'Just watched an incredible U19 match. Spotted three players with exceptional potential. The future of football is bright! 🌟',
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      likes: 1234,
      comments: 56,
      shares: 23,
      bookmarks: 78,
    ),
    PostModel(
      id: 'p5',
      authorId: '5',
      authorName: 'Carlos Rodriguez',
      authorImage: 'https://i.pravatar.cc/300?img=5',
      authorRole: 'Player',
      content:
          'Recovery day at the gym. Strength and conditioning work to prepare for the upcoming fixtures. No days off! 💯',
      mediaUrls: ['https://picsum.photos/800/600?random=14'],
      mediaType: PostMediaType.image,
      timestamp: DateTime.now().subtract(const Duration(hours: 12)),
      likes: 4567,
      comments: 123,
      shares: 45,
      bookmarks: 67,
    ),
  ];

  // Sample Reels - Updated for new ReelModel
  static final List<ReelModel> reels = [
    ReelModel(
      id: 'r1',
      userId: '1',
      caption: 'Training drill: Speed and agility work 🔥 #Football #Training',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
      thumbnailUrl: 'https://picsum.photos/400/700?random=20',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      likesCount: 15420,
      commentsCount: 567,
      viewsCount: 234500,
      sharesCount: 892,
      tags: ['Football', 'Training', 'Speed'],
    ),
    ReelModel(
      id: 'r2',
      userId: '5',
      caption: 'Dribbling practice session. Work on your skills every day! ⚽',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4',
      thumbnailUrl: 'https://picsum.photos/400/700?random=21',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      likesCount: 8934,
      commentsCount: 234,
      viewsCount: 156700,
      sharesCount: 456,
      tags: ['Skills', 'Dribbling', 'Practice'],
    ),
    ReelModel(
      id: 'r3',
      userId: '4',
      caption: 'Match highlights from yesterday! What a game 🏆',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      thumbnailUrl: 'https://picsum.photos/400/700?random=22',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      likesCount: 12300,
      commentsCount: 445,
      viewsCount: 198000,
      sharesCount: 678,
      tags: ['Match', 'Highlights', 'Victory'],
    ),
    ReelModel(
      id: 'r4',
      userId: '2',
      caption: 'Tactical breakdown: How we pressed in the final third 🎯',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4',
      thumbnailUrl: 'https://picsum.photos/400/700?random=23',
      createdAt: DateTime.now().subtract(const Duration(hours: 10)),
      likesCount: 6789,
      commentsCount: 189,
      viewsCount: 87600,
      sharesCount: 234,
      tags: ['Tactics', 'Coaching', 'Analysis'],
    ),
    ReelModel(
      id: 'r5',
      userId: '1',
      caption: 'Shooting practice 🎯 Precision is everything!',
      videoUrl:
          'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4',
      thumbnailUrl: 'https://picsum.photos/400/700?random=24',
      createdAt: DateTime.now().subtract(const Duration(hours: 18)),
      likesCount: 18920,
      commentsCount: 678,
      viewsCount: 312000,
      sharesCount: 1023,
      tags: ['Shooting', 'Training', 'Goals'],
    ),
  ];

  // Get current user (for demo purposes, return the first player)
  static UserModel get currentUser => users[0];
}
