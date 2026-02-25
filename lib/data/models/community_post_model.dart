class CommunityPostModel {
  final String id;
  final String userName;
  final String userAvatar;
  final String location;
  final String timeAgo;
  final String content;
  final String? imageUrl;
  final String weatherCondition;
  final String temperature;
  final int likes;
  final int comments;

  CommunityPostModel({
    required this.id,
    required this.userName,
    required this.userAvatar,
    required this.location,
    required this.timeAgo,
    required this.content,
    this.imageUrl,
    required this.weatherCondition,
    required this.temperature,
    required this.likes,
    required this.comments,
  });
}
