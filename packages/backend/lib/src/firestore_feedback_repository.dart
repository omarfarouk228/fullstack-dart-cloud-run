import 'package:googleapis/firestore/v1.dart' as fs;
import 'package:googleapis_auth/auth_io.dart';
import 'package:shared_models/shared_models.dart';
import 'package:uuid/uuid.dart';

/// Stores [FeedbackItem]s in Cloud Firestore using the official `googleapis`
/// client. There is no dedicated server-side Firestore SDK for Dart (the
/// `cloud_firestore` package is Flutter/client-only), so this talks to the
/// Firestore v1 REST API directly via the generated `googleapis` client,
/// authenticated through Application Default Credentials -- the same
/// credentials Cloud Run injects automatically via its attached service
/// account, no key file needed in production.
class FirestoreFeedbackRepository {
  FirestoreFeedbackRepository._(this._api, this._parent);

  static const _collectionId = 'feedback';

  final fs.FirestoreApi _api;
  final String _parent;

  static Future<FirestoreFeedbackRepository> connect({
    required String projectId,
    String databaseId = '(default)',
  }) async {
    final client = await clientViaApplicationDefaultCredentials(
      scopes: [fs.FirestoreApi.datastoreScope],
    );
    final api = fs.FirestoreApi(client);
    final parent = 'projects/$projectId/databases/$databaseId/documents';
    return FirestoreFeedbackRepository._(api, parent);
  }

  Future<List<FeedbackItem>> list({
    String? search,
    FeedbackCategory? category,
  }) async {
    final response = await _api.projects.databases.documents.listDocuments(
      _parent,
      _collectionId,
      pageSize: 300,
      orderBy: 'createdAt desc',
    );
    final items = (response.documents ?? []).map(_fromDocument).toList();

    return items.where((item) {
      final matchesCategory = category == null || item.category == category;
      final query = search?.trim().toLowerCase();
      final matchesSearch =
          query == null || query.isEmpty || item.message.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<FeedbackItem> create(
    CreateFeedbackRequest request, {
    String? authorId,
  }) async {
    final item = FeedbackItem(
      id: const Uuid().v4(),
      message: request.message,
      rating: request.rating,
      category: request.category,
      createdAt: DateTime.now().toUtc(),
      authorId: authorId,
    );

    final document = await _api.projects.databases.documents.createDocument(
      fs.Document(fields: _toFields(item)),
      _parent,
      _collectionId,
      documentId: item.id,
    );
    return _fromDocument(document);
  }

  Future<bool> delete(String id) async {
    try {
      await _api.projects.databases.documents.delete('$_parent/$_collectionId/$id');
      return true;
    } on fs.DetailedApiRequestError catch (e) {
      if (e.status == 404) return false;
      rethrow;
    }
  }

  Future<FeedbackStats> stats() async {
    final items = await list();
    final countByCategory = <String, int>{};
    var ratingSum = 0;

    for (final item in items) {
      ratingSum += item.rating;
      final key = item.category.name;
      countByCategory[key] = (countByCategory[key] ?? 0) + 1;
    }

    return FeedbackStats(
      totalCount: items.length,
      averageRating: items.isEmpty ? 0 : ratingSum / items.length,
      countByCategory: countByCategory,
    );
  }

  Map<String, fs.Value> _toFields(FeedbackItem item) => {
        'message': fs.Value(stringValue: item.message),
        'rating': fs.Value(integerValue: '${item.rating}'),
        'category': fs.Value(stringValue: item.category.name),
        'createdAt': fs.Value(timestampValue: item.createdAt.toIso8601String()),
        if (item.authorId != null) 'authorId': fs.Value(stringValue: item.authorId),
      };

  FeedbackItem _fromDocument(fs.Document document) {
    final fields = document.fields ?? {};
    final id = document.name!.split('/').last;

    return FeedbackItem(
      id: id,
      message: fields['message']?.stringValue ?? '',
      rating: int.parse(fields['rating']?.integerValue ?? '0'),
      category: FeedbackCategory.values.firstWhere(
        (category) => category.name == fields['category']?.stringValue,
        orElse: () => FeedbackCategory.other,
      ),
      createdAt: DateTime.parse(
        fields['createdAt']?.timestampValue ?? document.createTime!,
      ),
      authorId: fields['authorId']?.stringValue,
    );
  }
}
