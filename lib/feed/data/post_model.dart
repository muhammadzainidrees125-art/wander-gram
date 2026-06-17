class PostModel {
  final String id;
  final String userId;
  final String username;
  final String imageUrl;
  final String caption;
  final String location;
  final Map<String, dynamic> likes;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.userId,
    required this.username,
    required this.imageUrl,
    required this.caption,
    required this.location,
    required this.likes,
    required this.createdAt,
  });

  factory PostModel.fromJson(Map<String, dynamic> json, String docId) {
    return PostModel(
      id: docId,
      userId: json['userId'] ?? '',
      username: json['username'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      caption: json['caption'] ?? '',
      location: json['location'] ?? '',
      likes: Map<String, dynamic>.from(json['likes'] ?? {}),
      createdAt: json['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'username': username,
      'imageUrl': imageUrl,
      'caption': caption,
      'location': location,
      'likes': likes,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
