import 'dart:io';

void main() {
  final dir = Directory('lib/services');
  if (!dir.existsSync()) {
    print('Directory not found: ${dir.path}');
    return;
  }

  dir.listSync(recursive: true).forEach((file) {
    if (file is File && file.path.endsWith('.dart')) {
      var content = file.readAsStringSync();
      
      // 1. Double import of dart_jsonwebtoken
      // 2. Already defined 'result' shadowing
      // 3. PostgreSQLConnection name is gone
      
      // Replace final connection = await _db.connection; and any use of connection.query
      // with _db.query
      
      // Pattern: final connection = await _db.connection;
      // then later: final result = await connection.query(
      
      // We can just replace 'await connection.query(' with 'await _db.query(' 
      // and remove 'final connection = await _db.connection;' lines.
      
      content = content.replaceAll(RegExp(r'final\s+connection\s+=\s+await\s+_db\.connection;?\s*'), '');
      content = content.replaceAll('connection.query(', '_db.query(');
      content = content.replaceAll('connection.execute(', '_db.execute(');
      content = content.replaceAll('connection.transaction(', '_db.transaction(');
      
      // Fix PostgreSQLConnection -> Connection (it's already done in database_connection but maybe some types remain in services)
      content = content.replaceAll('PostgreSQLConnection', 'Connection');
      content = content.replaceAll('PostgreSQLResult', 'List<List<dynamic>>');
      content = content.replaceAll('PostgreSQLExecutionContext', 'Session');

      file.writeAsStringSync(content);
      print('Updated: ${file.path}');
    }
  });

  // Also fix lib/services.dart if needed (checked, it just exports)
  
  // Also fix lib/services/service_locator.dart
  final slFile = File('lib/services/service_locator.dart');
  if (slFile.existsSync()) {
    var slContent = slFile.readAsStringSync();
    slContent = slContent.replaceAll(RegExp(r'final\s+connection\s+=\s+await\s+_db\.connection;?\s*'), '');
    slContent = slContent.replaceAll('connection.query(', '_db.query(');
    slFile.writeAsStringSync(slContent);
    print('Updated: ${slFile.path}');
  }
}
