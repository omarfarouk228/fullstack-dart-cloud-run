// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FeedbackItem _$FeedbackItemFromJson(Map<String, dynamic> json) => FeedbackItem(
  id: json['id'] as String,
  message: json['message'] as String,
  rating: (json['rating'] as num).toInt(),
  category: $enumDecode(_$FeedbackCategoryEnumMap, json['category']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  authorId: json['authorId'] as String?,
);

Map<String, dynamic> _$FeedbackItemToJson(FeedbackItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'message': instance.message,
      'rating': instance.rating,
      'category': _$FeedbackCategoryEnumMap[instance.category]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'authorId': instance.authorId,
    };

const _$FeedbackCategoryEnumMap = {
  FeedbackCategory.uiUx: 'uiUx',
  FeedbackCategory.performance: 'performance',
  FeedbackCategory.featureRequest: 'featureRequest',
  FeedbackCategory.bug: 'bug',
  FeedbackCategory.other: 'other',
};

CreateFeedbackRequest _$CreateFeedbackRequestFromJson(
  Map<String, dynamic> json,
) => CreateFeedbackRequest(
  message: json['message'] as String,
  rating: (json['rating'] as num).toInt(),
  category: $enumDecode(_$FeedbackCategoryEnumMap, json['category']),
);

Map<String, dynamic> _$CreateFeedbackRequestToJson(
  CreateFeedbackRequest instance,
) => <String, dynamic>{
  'message': instance.message,
  'rating': instance.rating,
  'category': _$FeedbackCategoryEnumMap[instance.category]!,
};

FeedbackStats _$FeedbackStatsFromJson(Map<String, dynamic> json) =>
    FeedbackStats(
      totalCount: (json['totalCount'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
      countByCategory: Map<String, int>.from(json['countByCategory'] as Map),
    );

Map<String, dynamic> _$FeedbackStatsToJson(FeedbackStats instance) =>
    <String, dynamic>{
      'totalCount': instance.totalCount,
      'averageRating': instance.averageRating,
      'countByCategory': instance.countByCategory,
    };
