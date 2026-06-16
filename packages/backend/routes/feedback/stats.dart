import 'package:backend/src/firestore_feedback_repository.dart';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final repository = context.read<FirestoreFeedbackRepository>();
  final stats = await repository.stats();
  return Response.json(body: stats.toJson());
}
