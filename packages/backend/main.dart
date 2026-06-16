import 'dart:io';

import 'package:backend/src/firebase_auth_verifier.dart';
import 'package:backend/src/firestore_feedback_repository.dart';
import 'package:dart_frog/dart_frog.dart';

late final FirestoreFeedbackRepository feedbackRepository;
late final FirebaseAuthVerifier authVerifier;

Future<HttpServer> run(Handler handler, InternetAddress ip, int port) async {
  feedbackRepository = await FirestoreFeedbackRepository.connect(
    projectId:
        Platform.environment['GOOGLE_CLOUD_PROJECT'] ?? 'fsdart-codelab-demo',
  );
  authVerifier = FirebaseAuthVerifier(
    apiKey: Platform.environment['FIREBASE_API_KEY'] ??
        'AIzaSyBnWP6Xi-6-PaYX4G8sZZRxJiWJdDL2Kzk',
  );
  return serve(handler, ip, port);
}
