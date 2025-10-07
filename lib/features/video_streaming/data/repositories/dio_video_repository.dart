// lib/data/repositories/dio_video_repository.dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_essentials/features/video_streaming/data/persistence/download_persistence.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:flutter_essentials/features/video_streaming/domain/entity/video.dart';
import 'package:flutter_essentials/features/video_streaming/domain/repository/video_repository.dart';
import 'package:path_provider/path_provider.dart';

class DioVideoRepository implements VideoRepository {
  final Dio _dio;
  final Map<String, CancelToken> _cancelTokens = {};
  final DownloadPersistence _persistence;

  DioVideoRepository({Dio? dio, DownloadPersistence? persistence})
      : _dio = dio ?? Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(minutes: 10),
          sendTimeout: const Duration(seconds: 30),
        )),
        _persistence = persistence ?? DownloadPersistence();

  @override
  Future<DownloadInfo> startDownload(Video video) async {
    print('[DioVideoRepository] startDownload called for video: ${video.id}, url: ${video.url}');
    
    // Validate URL
    final uri = Uri.tryParse(video.url);
    if (uri == null || !uri.hasAbsolutePath) {
      throw Exception('Invalid video URL: ${video.url}');
    }
    // If already completed, return existing
    final existing = await _persistence.load(video.id);
    if (existing != null && existing.status == DownloadStatus.completed && existing.localPath != null) {
      print('[DioVideoRepository] Download already completed for video: \\${video.id}');
      return existing;
    }


    Directory? dir;
    try {
      dir = await getApplicationDocumentsDirectory();
      print('[DioVideoRepository] Got application documents directory: ${dir.path}');
    } catch (e, st) {
      print('[DioVideoRepository] ERROR getting documents directory: $e\n$st');
      rethrow;
    }

    final savePath = '${dir.path}/${_sanitizeFileName(video.title)}_${video.id}.mp4';
    final tmpPath = '$savePath.part';

    File tmpFile;
    try {
      tmpFile = File(tmpPath);
      if (!await tmpFile.exists()) {
        print('[DioVideoRepository] Creating temp file at: $tmpPath');
        await tmpFile.create(recursive: true);
      }
    } catch (e, st) {
      print('[DioVideoRepository] ERROR creating temp file: $e\n$st');
      rethrow;
    }

    int existingBytes = 0;
    try {
      existingBytes = await tmpFile.length();
      print('[DioVideoRepository] Existing bytes: $existingBytes');
    } catch (e, st) {
      print('[DioVideoRepository] ERROR getting temp file length: $e\n$st');
      rethrow;
    }

    int? totalBytes;
    try {
      final headResp = await _dio.head(video.url);
      final cl = headResp.headers.value('content-length');
      if (cl != null) totalBytes = int.tryParse(cl);
      print('[DioVideoRepository] HEAD request success. Total bytes: $totalBytes');
    } catch (e, st) {
      print('[DioVideoRepository] HEAD request failed for url: ${video.url}, error: $e\n$st');
      if (e is DioException && e.response?.statusCode == 404) {
        throw Exception('Video not found: ${video.url}');
      }
    }

    final headers = <String, dynamic>{};
    if (existingBytes > 0) {
      headers['range'] = 'bytes=$existingBytes-';
      print('[DioVideoRepository] Resuming download from byte: $existingBytes');
    }

    final cancelToken = CancelToken();
    _cancelTokens[video.id] = cancelToken;

    final infoDownloading = DownloadInfo(
      videoId: video.id,
      localPath: null,
      downloadedBytes: existingBytes,
      totalBytes: totalBytes,
      status: DownloadStatus.downloading,
    );
    await _persistence.save(infoDownloading);

    late Response<ResponseBody> response;
    try {
      print('[DioVideoRepository] Starting GET request for url: \\${video.url}');
      response = await _dio.get<ResponseBody>(
        video.url,
        options: Options(
          responseType: ResponseType.stream,
          headers: headers,
          followRedirects: true,
          validateStatus: (status) => status != null && status < 500,
        ),
        cancelToken: cancelToken,
      );
      print('[DioVideoRepository] GET request started, status: \\${response.statusCode}');
    } catch (e) {
      print('[DioVideoRepository] GET request failed: $e');
      final failed = infoDownloading.copyWith(status: DownloadStatus.failed);
      await _persistence.save(failed);
      if (e is DioException) {
        throw Exception('Download failed: ${e.message ?? e.type.toString()}');
      }
      rethrow;
    }

    final headerContentLengthStr = response.headers.value('content-length');
    final contentLength = int.tryParse(headerContentLengthStr ?? '0') ?? 0;
    print('[DioVideoRepository] Response content-length: $contentLength');

    final total = (totalBytes != null) ? totalBytes : (existingBytes + contentLength);
    print('[DioVideoRepository] Total bytes to download: $total');

    final raf = tmpFile.openSync(mode: FileMode.append);
    int received = existingBytes;

    final stream = response.data!.stream;
    try {
      print('[DioVideoRepository] Starting to receive stream...');
      await for (final chunk in stream) {
        if (cancelToken.isCancelled) {
          // mark paused and return
          raf.closeSync();
          final paused = DownloadInfo(
            videoId: video.id,
            localPath: null,
            downloadedBytes: received,
            totalBytes: total,
            status: DownloadStatus.paused,
          );
          await _persistence.save(paused);
          print('[DioVideoRepository] Download paused by user at $received bytes');
          return paused;
        }
        raf.writeFromSync(chunk);
        received += chunk.length;
        print('[DioVideoRepository] Downloaded $received / $total bytes');
        final progressInfo = DownloadInfo(
          videoId: video.id,
          localPath: null,
          downloadedBytes: received,
          totalBytes: total,
          status: DownloadStatus.downloading,
        );
        await _persistence.save(progressInfo);
      }
    } catch (e) {
      raf.closeSync();
      final failed = DownloadInfo(
        videoId: video.id,
        localPath: null,
        downloadedBytes: received,
        totalBytes: total,
        status: DownloadStatus.failed,
      );
      await _persistence.save(failed);
      print('[DioVideoRepository] Error during stream: $e');
      rethrow;
    } finally {
      raf.closeSync();
      print('[DioVideoRepository] Stream closed');
    }

    // finished -> rename
    final finalFile = File(savePath);
    if (await finalFile.exists()) await finalFile.delete();
    print('[DioVideoRepository] Renaming temp file to final: $savePath');
    await tmpFile.rename(savePath);

    final completed = DownloadInfo(
      videoId: video.id,
      localPath: savePath,
      downloadedBytes: total,
      totalBytes: total,
      status: DownloadStatus.completed,
    );
    await _persistence.save(completed);
    print('[DioVideoRepository] Download completed for video: \\${video.id}');
    _cancelTokens.remove(video.id);
    return completed;
  }

  @override
  Future<void> stopDownload(String videoId) async {
    final ct = _cancelTokens[videoId];
    if (ct != null && !ct.isCancelled) {
      ct.cancel("user_stopped");
    }
    // allow repository to update persistence when cancellation is observed in stream loop
  }

  @override
  Future<DownloadInfo?> getDownloadInfo(String videoId) => _persistence.load(videoId);

  @override
  Future<List<DownloadInfo>> getAllDownloads() => _persistence.loadAll();

  String _sanitizeFileName(String input) {
    return input.replaceAll(RegExp(r'[^\w\s\-\.]'), '_').replaceAll(' ', '_');
  }
}
