import 'package:sqlite3/sqlite3.dart';

class VideoSetting {
  // ===== TẠO TABLE =====
  static void createTables(Database database) {
    database.execute('''
      CREATE TABLE IF NOT EXISTS video_setting (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        top_video_enabled INTEGER NOT NULL DEFAULT 1
      );
    ''');

    // đảm bảo luôn có đúng 1 dòng
    database.execute('''
      INSERT OR IGNORE INTO video_setting (id, top_video_enabled)
      VALUES (1, 1);
    ''');
  }

  // ===== GET =====
  static int getTopVideoEnabled(Database database) {
    final result = database
        .select('SELECT top_video_enabled FROM video_setting WHERE id = 1');

    if (result.isEmpty) {
      return 1; // mặc định bật
    }

    return (result.first['top_video_enabled'] as num).toInt();
  }

  // ===== SET =====
  static void setTopVideoEnabled(Database database, int value) {
    database.execute(
      '''
      UPDATE video_setting
      SET top_video_enabled = ?
      WHERE id = 1
      ''',
      [value],
    );
  }
}
