import 'package:skycast/data/models/community_post_model.dart';

class CommunityMockData {
  static List<CommunityPostModel> getMockPosts() {
    return [
      CommunityPostModel(
        id: '1',
        userName: 'SkyCast Explorer',
        userAvatar: 'https://i.pravatar.cc/150?u=explorer',
        location: 'Seattle, WA',
        timeAgo: '12m ago',
        content:
            'Heavy fog rolling in off the coast this morning. Visibility is less than 50ft. Stay safe on the roads! 🌫️',
        imageUrl:
            'https://images.unsplash.com/photo-1485236715598-c8879a928991?q=80&w=1000&auto=format&fit=crop',
        weatherCondition: 'Foggy',
        temperature: '48°F',
        likes: 124,
        comments: 18,
      ),
      CommunityPostModel(
        id: '2',
        userName: 'SkyCast Official',
        userAvatar: 'https://i.pravatar.cc/150?u=skycast',
        location: 'Global',
        timeAgo: '1h ago',
        content:
            'We are monitoring a new weather pattern in the North. Stay tuned for live updates! 🛰️',
        imageUrl:
            'https://images.unsplash.com/photo-1549416878-b9ca95e26903?q=80&w=1000&auto=format&fit=crop',
        weatherCondition: 'Cloudy',
        temperature: '65°F',
        likes: 2450,
        comments: 89,
      ),
    ];
  }
}
