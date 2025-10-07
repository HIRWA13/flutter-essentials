import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_essentials/app.dart';
import 'package:flutter_essentials/features/video_streaming/presentation/cubits/download_cubit.dart';
import 'package:flutter_essentials/locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  
  final file = File('/var/mobile/Containers/Data/Application/9F162692-73D2-421B-A29B-D2F5805F2F57/Documents/Butterfly_butterfly.mp4');
  debugPrint('File exists: ${await file.exists()}');
  debugPrint('File size: ${await file.length()} bytes');
  
  runApp(MultiBlocProvider(providers: [
    BlocProvider(create: (_) => sl<DownloadCubit>())
  ], child: App()));
}
