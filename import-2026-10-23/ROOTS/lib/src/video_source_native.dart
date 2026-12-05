import 'package:video_player/video_player.dart';
import 'api.dart';

Future<({VideoPlayerController controller, void Function() release})>
makeVideoSource(RootsApi api, String postId) async => (
  controller: VideoPlayerController.networkUrl(
    api.videoUri(postId),
    httpHeaders: api.authorization,
  ),
  release: () {},
);
