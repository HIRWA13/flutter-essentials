import 'package:equatable/equatable.dart';

enum DownloadStatus {
  notDownloaded,
  downloading,
  paused,
  completed,
  failed,
}

class DownloadInfo extends Equatable {
  final String videoId;
  final String? localPath;
  final int downloadedBytes;
  final int? totalBytes;
  final DownloadStatus status;

  const DownloadInfo({
    required this.videoId,
    this.localPath,
    this.downloadedBytes = 0,
    this.totalBytes,
    this.status = DownloadStatus.notDownloaded,
  });

  Map<String, dynamic> toJson() => {
    'videoId': videoId,
    'localPath': localPath,
    'downloadedBytes': downloadedBytes,
    'totalBytes': totalBytes,
    'status': status.index,
  };

  static DownloadInfo fromJson(Map<String, dynamic> json) => DownloadInfo(
    videoId: json['videoId'] as String,
    localPath: json['localPath'] as String?,
    downloadedBytes: (json['downloadedBytes'] as num?)?.toInt() ?? 0,
    totalBytes: (json['totalBytes'] as num?)?.toInt(),
    status: DownloadStatus.values[(json['status'] as int?) ?? 0],
  );

  DownloadInfo copyWith({
    String? localPath,
    int? downloadedBytes,
    int? totalBytes,
    DownloadStatus? status,
  }) => DownloadInfo(
    videoId: videoId,
    localPath: localPath ?? this.localPath,
    downloadedBytes: downloadedBytes ?? this.downloadedBytes,
    totalBytes: totalBytes ?? this.totalBytes,
    status: status ?? this.status,
  );


  @override
  List<Object?> get props => [videoId, localPath, downloadedBytes, totalBytes, status];
}
