import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';

abstract class VideoRepository {
  // start download for video. returns updated download info.
  Future<DownloadInfo> startDownload(Video video);

  // Stop or cancel  a running download
  Future<void> stopDownload(String videoId);

  // load persisted info (if any)
  Future<DownloadInfo?>  getDownloadInfo(String videoId);

  // load all infos

  Future<List<DownloadInfo>> getAllDownloads();
}