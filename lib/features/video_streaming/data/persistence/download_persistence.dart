import 'dart:convert';
import 'dart:io';

import 'package:flutter_essentials/features/video_streaming/domain/entity/download_info.dart';
import 'package:path_provider/path_provider.dart';

class DownloadPersistence {
  Future<File> _metaFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final f = File('${dir.path}/downloads_meta.json');

    if (!await f.exists()) await f.create(recursive: true);

    return f;
  }

  // save video:
  Future<void> save(DownloadInfo info) async {
    final f = await _metaFile();
    final content = await f.readAsString();
    Map<String, dynamic> jsonMap = {};

    if (content.trim().isNotEmpty) {
      try {
        final decoded = json.decode(content) as Map<String, dynamic>;
        jsonMap = decoded;
      } catch (_) {
        jsonMap = {};
      }
    }

    jsonMap[info.videoId] = info.toJson();
    await f.writeAsString(json.encode(jsonMap));
  }

  Future<DownloadInfo?> load(String videoId) async {
    final f = await _metaFile();
    final content = await f.readAsString();
    if (content.trim().isEmpty) return null;
    try {
      final parsed = json.decode(content) as Map<String, dynamic>;
      if (!parsed.containsKey(videoId)) return null;
      return DownloadInfo.fromJson(parsed[videoId]);
    } catch (_) {
      return null;
    }
  }

  Future<List<DownloadInfo>> loadAll() async {
    final f = await _metaFile();
    final content = await f.readAsString();
    if (content.trim().isEmpty) return [];
    try {
      final parsed = json.decode(content) as Map<String, dynamic>;
      return parsed.values.map((e) => DownloadInfo.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }
}
