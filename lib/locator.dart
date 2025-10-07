import 'package:flutter_essentials/features/video_streaming/data/repositories/dio_video_repository.dart';
import 'package:flutter_essentials/features/video_streaming/domain/repository/video_repository.dart';
import 'package:flutter_essentials/features/video_streaming/presentation/cubits/download_cubit.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;


Future<void> setupLocator () async {
  // repositories
  sl.registerLazySingleton<VideoRepository>(() => DioVideoRepository());

  // cubits

  sl.registerFactory(() => DownloadCubit(repository: sl()));

  // use cases: 
    // sl.registerLazySingleton(() => StartDownload(sl()));
  // sl.registerLazySingleton(() => StopDownload(sl()));

}