import 'package:flutter_essentials/features/video_streaming/domain/repository/video_repository.dart';

class StopDownload {
  VideoRepository repository;

  StopDownload(this.repository);

  Future<void> call(String videoId) => repository.stopDownload(videoId);
}
