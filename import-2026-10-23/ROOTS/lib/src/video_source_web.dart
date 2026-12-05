import 'dart:js_interop';

import 'package:video_player/video_player.dart';
import 'package:web/web.dart' as web;

import 'api.dart';

Future<({VideoPlayerController controller, void Function() release})>
makeVideoSource(RootsApi api, String postId) async {
  final bytes = await api.videoBytes(postId);
  // HTML video requests cannot attach a bearer header. Keep the URL local to this tab.
  final blob = web.Blob(
    [bytes.toJS].toJS,
    web.BlobPropertyBag(type: 'video/mp4'),
  );
  final url = web.URL.createObjectURL(blob);
  return (
    controller: VideoPlayerController.networkUrl(Uri.parse(url)),
    release: () => web.URL.revokeObjectURL(url),
  );
}
