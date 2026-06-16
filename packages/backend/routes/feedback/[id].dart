import 'package:backend/src/firestore_feedback_repository.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.delete) {
    return Response(statusCode: 405);
  }

  final uid = await context.read<Future<String?>>();
  if (uid == null) {
    return Response.json(statusCode: 401, body: {'error': 'Sign in required'});
  }

  final repository = context.read<FirestoreFeedbackRepository>();
  final deleted = await repository.delete(id);
  return Response(statusCode: deleted ? 204 : 404);
}
