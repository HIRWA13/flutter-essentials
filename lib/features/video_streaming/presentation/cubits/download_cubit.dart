// lib/presentation/cubit/download_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';
import 'package:flutter_essentials/features/video_streaming/domain/repository/video_repository.dart';
import '../../domain/use_cases/start_download.dart';
import '../../domain/use_cases/stop_download.dart';

import 'download_state.dart';

class DownloadCubit extends Cubit<DownloadState> {
  final VideoRepository repository;
  final StartDownload _startDownload;
  final StopDownload _stopDownload;

  DownloadCubit({required this.repository})
    : _startDownload = StartDownload(repository),
      _stopDownload = StopDownload(repository),
      super(const DownloadState());

  /// Load persisted download infos
  Future<void> loadAll() async {
    final list = await repository.getAllDownloads();
    emit(state.copyWith(downloads: list, error: null));
  }

  DownloadInfo infoFor(String videoId) {
    return state.downloads.firstWhere(
      (d) => d.videoId == videoId,
      orElse: () => DownloadInfo(videoId: videoId),
    );
  }

  /// Start or resume download; updates state as persistence changes
  Future<void> start(Video video) async {
    try {
      // optimistic: set downloading state
      final current = infoFor(video.id);
      final updated = current.copyWith(status: DownloadStatus.downloading);
      _upsert(updated);

      final result = await _startDownload(video);
      _upsert(result);
    } catch (e) {
      final current = infoFor(video.id);
      final failed = current.copyWith(status: DownloadStatus.failed);
      _upsert(failed);
      emit(state.copyWith(error: e.toString()));
    }
  }

  /// Stop (pause) a running download
  Future<void> stop(String videoId) async {
    try {
      await _stopDownload(videoId);
      // repository will have updated persisted state (pause) when cancel observed.
      final maybe = await repository.getDownloadInfo(videoId);
      if (maybe != null) {
        _upsert(maybe);
      } else {
        // mark paused locally if no persisted info
        final cur = infoFor(videoId);
        _upsert(cur.copyWith(status: DownloadStatus.paused));
      }
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  void _upsert(DownloadInfo info) {
    final list = List<DownloadInfo>.from(state.downloads);
    final idx = list.indexWhere((d) => d.videoId == info.videoId);
    if (idx >= 0) {
      list[idx] = info;
    } else {
      list.add(info);
    }
    emit(state.copyWith(downloads: list, error: null));
  }
}
