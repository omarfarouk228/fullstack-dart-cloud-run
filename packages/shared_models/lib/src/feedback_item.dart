import 'package:json_annotation/json_annotation.dart';

part 'feedback_item.g.dart';

enum FeedbackCategory {
  uiUx,
  performance,
  featureRequest,
  bug,
  other,
}

@JsonSerializable()
class FeedbackItem {
  final String id;
  final String message;
  final int rating;
  final FeedbackCategory category;
  final DateTime createdAt;
  final String? authorId;

  FeedbackItem({
    required this.id,
    required this.message,
    required this.rating,
    required this.category,
    required this.createdAt,
    this.authorId,
  });

  factory FeedbackItem.fromJson(Map<String, dynamic> json) =>
      _$FeedbackItemFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackItemToJson(this);
}

@JsonSerializable()
class CreateFeedbackRequest {
  final String message;
  final int rating;
  final FeedbackCategory category;

  CreateFeedbackRequest({
    required this.message,
    required this.rating,
    required this.category,
  });

  factory CreateFeedbackRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateFeedbackRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateFeedbackRequestToJson(this);
}

@JsonSerializable()
class FeedbackStats {
  final int totalCount;
  final double averageRating;
  final Map<String, int> countByCategory;

  FeedbackStats({
    required this.totalCount,
    required this.averageRating,
    required this.countByCategory,
  });

  factory FeedbackStats.fromJson(Map<String, dynamic> json) =>
      _$FeedbackStatsFromJson(json);

  Map<String, dynamic> toJson() => _$FeedbackStatsToJson(this);
}
