// lib/presentation/cubit/download_state.dart
import 'package:equatable/equatable.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';

class DownloadState extends Equatable {
  final List<DownloadInfo> downloads;
  final String? error;

  const DownloadState({this.downloads = const [], this.error});

  DownloadState copyWith({List<DownloadInfo>? downloads, String? error}) {
    return DownloadState(
      downloads: downloads ?? this.downloads,
      error: error,
    );
  }

  @override
  List<Object?> get props => [downloads, error];
}
