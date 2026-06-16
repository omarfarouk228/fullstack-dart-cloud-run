import 'dart:convert';

import 'package:backend/src/firestore_feedback_repository.dart';
import 'package:dart_frog/dart_frog.dart';
import 'package:shared_models/shared_models.dart';

Future<Response> onRequest(RequestContext context) async {
  final repository = context.read<FirestoreFeedbackRepository>();

  switch (context.request.method) {
    case HttpMethod.get:
      final params = context.request.uri.queryParameters;
      final category = params['category'] == null
          ? null
          : FeedbackCategory.values.firstWhere(
              (value) => value.name == params['category'],
              orElse: () => FeedbackCategory.other,
            );
      final items = await repository.list(
        search: params['search'],
        category: category,
      );
      return Response.json(body: items.map((item) => item.toJson()).toList());

    case HttpMethod.post:
      final uid = await context.read<Future<String?>>();
      if (uid == null) {
        return Response.json(statusCode: 401, body: {'error': 'Sign in required'});
      }
      final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;
      final request = CreateFeedbackRequest.fromJson(body);
      final created = await repository.create(request, authorId: uid);
      return Response.json(statusCode: 201, body: created.toJson());

    default:
      return Response(statusCode: 405);
  }
}
