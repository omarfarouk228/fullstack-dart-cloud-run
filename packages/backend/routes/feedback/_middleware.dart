import 'package:dart_frog/dart_frog.dart';

import '../../main.dart' as entrypoint;

/// Provides the authenticated user's UID (if any) to every route under
/// `/feedback`. Routes that require auth read it and return 401 themselves
/// when it resolves to `null` -- this middleware never blocks the request,
/// so read-only routes (list, stats) stay accessible without a token.
Handler middleware(Handler handler) {
  return handler.use(
    provider<Future<String?>>((context) {
      final header = context.request.headers['authorization'];
      if (header == null || !header.startsWith('Bearer ')) {
        return Future.value();
      }
      final token = header.substring('Bearer '.length);
      return entrypoint.authVerifier.verifyIdToken(token);
    }),
  );
}
