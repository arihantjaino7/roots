import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'api.dart';
import 'copy.dart';
import 'sketch.dart';
import 'video_source_native.dart'
    if (dart.library.js_interop) 'video_source_web.dart';

class PostVideo extends StatefulWidget {
  const PostVideo({
    super.key,
    required this.api,
    required this.postId,
    this.cover,
  });

  final RootsApi api;
  final String postId;
  final Widget? cover;

  @override
  State<PostVideo> createState() => _PostVideoState();
}

class _PostVideoState extends State<PostVideo> {
  ({VideoPlayerController controller, void Function() release})? source;
  bool loading = false, failed = false;

  void releaseSource() {
    final previous = source;
    if (previous == null) return;
    source = null;
    previous.controller.dispose().whenComplete(previous.release);
  }

  @override
  void dispose() {
    releaseSource();
    super.dispose();
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final next = await makeVideoSource(widget.api, widget.postId);
      if (!mounted) {
        await next.controller.dispose();
        next.release();
        return;
      }
      source = next;
      await next.controller.initialize();
      if (!mounted) return;
      setState(() => loading = false);
      await next.controller.play();
    } catch (_) {
      if (!mounted) return;
      if (source?.controller.value.isInitialized == true &&
          source?.controller.value.hasError == false) {
        // A browser can require another tap after the download before playing.
        return;
      }
      releaseSource();
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = CopyScope.of(context).copy;
    final controller = source?.controller;
    final idle = Stack(
      fit: StackFit.expand,
      children: [
        if (widget.cover != null)
          widget.cover!
        else
          const ColoredBox(color: wash),
        Center(
          child: loading
              ? const CircularProgressIndicator()
              : FilledButton.icon(
                  icon: const Icon(Icons.play_circle_outline, size: 30),
                  label: Text(
                    failed
                        ? c('Retry video', 'वीडियो फिर चलाएँ')
                        : c('Play video', 'वीडियो चलाएँ'),
                  ),
                  onPressed: load,
                ),
        ),
        if (failed)
          Align(
            alignment: Alignment.bottomCenter,
            child: ColoredBox(
              color: paper,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  c(
                    'Video unavailable. Check your connection.',
                    'वीडियो उपलब्ध नहीं है। इंटरनेट कनेक्शन जाँचें।',
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (loading || controller == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: widget.cover == null
            ? AspectRatio(aspectRatio: 16 / 9, child: idle)
            : idle,
      );
    }

    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        if (value.hasError) {
          return Center(
            child: TextButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(
                c(
                  'Could not play. Try again.',
                  'वीडियो नहीं चला। फिर कोशिश करें।',
                ),
              ),
              onPressed: () {
                releaseSource();
                load();
              },
            ),
          );
        }
        final player = AspectRatio(
          aspectRatio: value.aspectRatio,
          child: VideoPlayer(controller),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.cover == null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: player,
                ),
              )
            else
              Expanded(child: Center(child: player)),
            Row(
              children: [
                IconButton(
                  tooltip: value.isPlaying
                      ? c('Pause video', 'वीडियो रोकें')
                      : c('Play video', 'वीडियो चलाएँ'),
                  icon: Icon(value.isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () async {
                    try {
                      if (value.isPlaying) {
                        await controller.pause();
                      } else {
                        if (value.isCompleted) {
                          await controller.seekTo(Duration.zero);
                        }
                        await controller.play();
                      }
                    } catch (_) {
                      if (!mounted) return;
                      releaseSource();
                      setState(() => failed = true);
                    }
                  },
                ),
                Expanded(
                  child: Slider(
                    label: c('Video position', 'वीडियो की स्थिति'),
                    value: value.position.inMilliseconds
                        .clamp(0, value.duration.inMilliseconds)
                        .toDouble(),
                    max: value.duration.inMilliseconds.toDouble(),
                    onChanged: (ms) =>
                        controller.seekTo(Duration(milliseconds: ms.round())),
                  ),
                ),
                Text(
                  '${value.position.inSeconds} / ${value.duration.inSeconds}',
                ),
                const SizedBox(width: 8),
              ],
            ),
          ],
        );
      },
    );
  }
}
