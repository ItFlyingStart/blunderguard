import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/catalogue.dart';
import '../data/catalogue_loader.dart';
import '../data/database.dart';
import '../domain/lesson.dart';
import '../engine/engine_service.dart';
import '../engine/stockfish_transport.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// The engine process itself starts with the first search.
final engineProvider = Provider<EngineService>((ref) {
  final service = EngineService(StockfishTransport.start);
  ref.onDispose(service.dispose);
  return service;
});

/// The chosen language code, or null to follow the device.
final languageProvider = StreamProvider<String?>(
  (ref) => ref.watch(databaseProvider).watchSetting(SettingKey.language),
);

final catalogueProvider = FutureProvider<Catalogue>((ref) async {
  final directory = await getApplicationSupportDirectory();
  final catalogue = await openCatalogue(directory, rootBundle);
  ref.onDispose(catalogue.close);
  return catalogue;
});

final lessonsProvider = FutureProvider<List<Lesson>>(
  (ref) async => Lesson.parseAll(
    await rootBundle.loadString('assets/content/lessons.json'),
  ),
);
