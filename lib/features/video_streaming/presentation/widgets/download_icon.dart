// lib/presentation/widgets/download_icon.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';
import 'package:flutter_essentials/features/video_streaming/presentation/cubits/download_cubit.dart';

class DownloadIcon extends StatelessWidget {
  final Video video;
  const DownloadIcon({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DownloadCubit, dynamic>(
      buildWhen: (_, __) => true,
      builder: (context, state) {
        final cubit = context.read<DownloadCubit>();
        final info = cubit.infoFor(video.id);

        switch (info.status) {
          case DownloadStatus.notDownloaded:
            return IconButton(
              icon: const Icon(Icons.download_rounded, color: Colors.white),
              onPressed: () => cubit.start(video),
              tooltip: 'Download',
            );
          case DownloadStatus.downloading:
            final progress = (info.totalBytes != null && info.totalBytes! > 0)
                ? info.downloadedBytes / info.totalBytes!
                : null;
            return Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 3,
                    backgroundColor: Colors.white24,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.stop),
                  onPressed: () => cubit.stop(video.id),
                  tooltip: 'Stop',
                ),
              ],
            );
          case DownloadStatus.paused:
            return IconButton(
              icon: const Icon(Icons.play_arrow),
              onPressed: () => cubit.start(video),
              tooltip: 'Resume',
            );
          case DownloadStatus.completed:
            return const Icon(Icons.check_circle, color: Colors.green);
          case DownloadStatus.failed:
            return IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => cubit.start(video),
              tooltip: 'Retry',
            );
        }
      },
    );
  }
}
