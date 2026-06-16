import 'package:backend/src/firestore_feedback_repository.dart';
import 'package:dart_frog/dart_frog.dart';

import '../main.dart' as entrypoint;

Handler middleware(Handler handler) {
  return handler
      .use(
        provider<FirestoreFeedbackRepository>(
          (context) => entrypoint.feedbackRepository,
        ),
      )
      .use(_cors());
}

Middleware _cors() {
  return (handler) {
    return (context) async {
      if (context.request.method == HttpMethod.options) {
        return Response(headers: _corsHeaders);
      }
      final response = await handler(context);
      return response.copyWith(headers: {...response.headers, ..._corsHeaders});
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};
