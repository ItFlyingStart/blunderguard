import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/database.dart';
import 'board_camera.dart';
import 'daylight.dart';

enum BoardMotion {
  off(Duration.zero, Duration.zero),
  fast(Duration(milliseconds: 200), Duration(milliseconds: 300)),
  standard(Duration(milliseconds: 450), Duration(milliseconds: 750)),

  /// Slower, and the camera comes closer when a piece is captured.
  cinematic(Duration(milliseconds: 1000), Duration(milliseconds: 1700));

  const BoardMotion(this._quiet, this._long);

  final Duration _quiet;

  /// For moves with more to see: captures, castling and promotion.
  final Duration _long;

  Duration duration({required bool long}) => long ? _long : _quiet;
}

/// Fixed places to look from.
enum BoardView {
  angled(54),
  low(38),

  // Not quite straight down, so that figures can still be told apart.
  top(74);

  const BoardView(this.degrees);

  /// How steeply the camera looks down.
  final double degrees;
}

final boardViewProvider = NotifierProvider<BoardViewChoice, BoardView>(
  BoardViewChoice.new,
);

class BoardViewChoice extends Notifier<BoardView> {
  @override
  BoardView build() => BoardView.angled;

  void next() =>
      state = BoardView.values[(state.index + 1) % BoardView.values.length];
}

/// How near the camera is; 1 shows exactly the whole board.
final boardZoomProvider = NotifierProvider.autoDispose<BoardZoom, double>(
  BoardZoom.new,
);

class BoardZoom extends Notifier<double> {
  static const step = 1.4;

  @override
  double build() => 1;

  void to(double zoom) =>
      state = zoom.clamp(BoardCamera.minZoom, BoardCamera.maxZoom);
}

final boardMotionProvider = StreamProvider<BoardMotion>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.boardMotion)
      .map((name) => BoardMotion.values.asNameMap()[name] ?? .standard),
);

/// The time of day around the board; null follows the clock.
final dayTimeProvider = StreamProvider<DayTime?>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.dayTime)
      .map(
        (name) => name == followClock
            ? null
            : DayTime.values.asNameMap()[name] ?? DayTime.afternoon,
      ),
);
const followClock = 'clock';

/// Whether water, leaves and animals move while nothing happens on the board.
final livingWorldProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.livingWorld)
      .map((saved) => saved != 'off'),
);

/// Whether the 3D board also shows training and replays. Only matters when it
/// is in use at all.
final training3dProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(databaseProvider)
      .watchSetting(SettingKey.training3d)
      .map((saved) => saved != 'off'),
);

/// Whether to use the 3D board.
///
/// A phone with a faulty graphics driver could stop the app while the board
/// starts. The setting then still says so at the next start, and the normal
/// board returns.
final board3dProvider = AsyncNotifierProvider<Board3dSetting, bool>(
  Board3dSetting.new,
);

class Board3dSetting extends AsyncNotifier<bool> {
  static const _on = 'on';
  static const _starting = 'starting';

  AppDatabase get _db => ref.read(databaseProvider);

  @override
  Future<bool> build() async {
    final saved = await _db.readSetting(SettingKey.board3d);
    if (saved == _starting) await _db.setSetting(SettingKey.board3d, null);
    return saved == _on;
  }

  Future<void> choose({required bool on}) async {
    state = AsyncData(on);
    await _db.setSetting(SettingKey.board3d, on ? _on : null);
  }

  Future<void> starting() => _mark(_starting);

  Future<void> started() => _mark(_on);

  Future<void> _mark(String value) async {
    if (state.value ?? false) await _db.setSetting(SettingKey.board3d, value);
  }
}
