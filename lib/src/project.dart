import 'dart:io';

const projectFile = 'ios/Runner.xcodeproj/project.pbxproj';
const schemesDir = 'ios/Runner.xcodeproj/xcshareddata/xcschemes';

/// File contents only. Rules do not use the filesystem.
final class Project {
  Project(Map<String, String> files, Set<String> artifacts)
    : files = Map.unmodifiable(files),
      artifacts = Set.unmodifiable(artifacts);

  final Map<String, String> files;
  final Set<String> artifacts;
}

/// Reads only the conventional Flutter iOS layout. Does not follow symlinks.
Project readProject(Directory root) {
  final base = Directory(root.resolveSymbolicLinksSync());
  final files = <String, String>{};
  final artifacts = <String>{};

  String guardedPath(String relative) {
    var location = base.path;
    for (final part in relative.split('/')) {
      location += '${Platform.pathSeparator}$part';
      if (FileSystemEntity.typeSync(location, followLinks: false) ==
          FileSystemEntityType.link) {
        throw FormatException('Cannot inspect a symbolic link: $relative.');
      }
    }
    return location;
  }

  void read(String relative) {
    final file = File(guardedPath(relative));
    if (!file.existsSync()) {
      throw FormatException(
        'Missing $relative. Pass a Flutter app root with an iOS Runner project.',
      );
    }
    files[relative] = file.readAsStringSync();
  }

  void readMatching(String relative, String suffix) {
    final directory = Directory(guardedPath(relative));
    if (!directory.existsSync()) return;
    final candidates =
        directory
            .listSync(followLinks: false)
            .map(
              (entry) =>
                  entry.uri.pathSegments.where((part) => part.isNotEmpty).last,
            )
            .where((name) => name.endsWith(suffix))
            .toList()
          ..sort();
    for (final name in candidates) {
      // Backslash is legal in a POSIX filename and is not a path separator here.
      final path = '$relative/$name';
      if (FileSystemEntity.typeSync(guardedPath(path)) ==
          FileSystemEntityType.file) {
        read(path);
      }
    }
  }

  read('pubspec.yaml');
  read(projectFile);
  readMatching('ios/Flutter', '.xcconfig');
  readMatching(schemesDir, '.xcscheme');
  for (final path in ['ios/Podfile', 'ios/Podfile.lock', 'ios/Pods']) {
    final absolute =
        '${guardedPath('ios')}${Platform.pathSeparator}${path.substring(4)}';
    if (FileSystemEntity.typeSync(absolute, followLinks: false) !=
        FileSystemEntityType.notFound) {
      artifacts.add(path);
    }
  }
  return Project(files, artifacts);
}
