import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';
import 'package:flutter_essentials/features/video_streaming/domain/repository/video_repository.dart';

class StartDownload {
  final VideoRepository repository;

  StartDownload(this.repository);

  Future<DownloadInfo> call(Video video) => repository.startDownload(video);
}
