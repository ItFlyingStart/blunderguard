import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database.dart';
import '../engine/engine_service.dart';
import '../engine/uci_transport.dart';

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
