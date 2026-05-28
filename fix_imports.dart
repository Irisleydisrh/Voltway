import 'dart:io';

void main() async {
  final libDir = Directory('lib');
  final testDir = Directory('test');

  final Map<String, String> fileMap = {};

  void mapFiles(Directory dir) {
    if (!dir.existsSync()) return;
    for (var entity in dir.listSync(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final normalizedPath = entity.path.replaceAll('\\', '/');
        if (normalizedPath.startsWith('lib/')) {
          final packagePath = "package:voltway/${normalizedPath.substring(4)}";
          final basename = normalizedPath.split('/').last;

          fileMap[basename] = packagePath;

          if (basename.endsWith('_view.dart')) {
            final base = basename.replaceAll('_view.dart', '');
            fileMap['${base}_screen.dart'] = packagePath;
            fileMap['${base}_page.dart'] = packagePath;
          } else if (basename.endsWith('_viewmodel.dart')) {
            final base = basename.replaceAll('_viewmodel.dart', '');
            fileMap['${base}_bloc.dart'] = packagePath;
            fileMap['${base}_cubit.dart'] = packagePath;
            fileMap['${base}_controller.dart'] = packagePath;
          } else if (basename.endsWith('_model.dart')) {
            final base = basename.replaceAll('_model.dart', '');
            fileMap['${base}_dto.dart'] = packagePath;
          }
        }
      }
    }
  }

  mapFiles(libDir);
  print('Mapped ${fileMap.length} files.');

  int fixedFilesCount = 0;
  final importRegex =
      RegExp(r"import\s+['" "]([^'" "]+)['" "]((?:s+ass+w+)?)(s*);");

  void processFiles(Directory dir) {
    if (!dir.existsSync()) return;
    for (var entity in dir.listSync(recursive: true)) {
      if (entity is File &&
          (entity.path.endsWith('.dart') ||
              entity.path.endsWith('.freezed.dart') ||
              entity.path.endsWith('.g.dart'))) {
        String content = entity.readAsStringSync();
        String originalContent = content;

        content = content.replaceAll('package:phase/', 'package:voltway/');

        content = content.replaceAllMapped(importRegex, (match) {
          final importPath = match.group(1)!;

          if (importPath.startsWith('dart:')) return match.group(0)!;
          if (importPath.startsWith('package:') &&
              !importPath.startsWith('package:voltway/') &&
              !importPath.startsWith('package:phase/')) {
            return match.group(0)!;
          }

          final importBasename = importPath.split('/').last;

          if (fileMap.containsKey(importBasename)) {
            final newPath = fileMap[importBasename]!;
            final alias = match.group(2) ?? '';
            final suffix = match.group(3) ?? '';
            // print('Updating ${entity.path}: $importPath -> $newPath');
            return "import '$newPath'$alias$suffix;";
          }

          return match.group(0)!;
        });

        if (content != originalContent) {
          entity.writeAsStringSync(content);
          fixedFilesCount++;
        }
      }
    }
  }

  processFiles(libDir);
  processFiles(testDir);

  print('Updated imports in $fixedFilesCount files.');
}
