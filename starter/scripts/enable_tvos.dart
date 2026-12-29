import 'utils.dart';

/// Turns the Apple TV (tvOS) plugin packages in pubspec.yaml on or off.
///
/// Lines marked `# [tvos]` are always turned on. Lines marked
/// `# [tvos:<package>]` are turned on only when <package> (an Ensemble module)
/// is already a dependency, so run this again after enabling more modules.
/// With `disable=true`, every Apple TV line is commented out again; modules
/// are left alone.
///
/// The packages only take effect when building with flutter-tvos; normal
/// Flutter builds ignore them. See doc/APPLE_TV.md.
void main(List<String> arguments) {
  final lines = readFileContent(pubspecFilePath).split('\n');
  if (getArgumentValue(arguments, 'disable') == 'true') {
    _disable(lines);
  } else {
    _enable(lines);
  }
}

void _enable(List<String> lines) {
  final enabledModules = {
    for (final line in lines)
      if (RegExp(r'^  ([a-z_]+):').firstMatch(line) case final match?)
        match.group(1)!,
  };

  final turnedOn = <String>[];
  final waiting = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final match =
        RegExp(r'^  # \[tvos(?::([a-z_]+))?\] (\S+:.*)$').firstMatch(lines[i]);
    if (match == null) continue;
    final module = match.group(1);
    final dependency = match.group(2)!;
    if (module != null && !enabledModules.contains(module)) {
      waiting.add('$dependency (needs $module)');
      continue;
    }
    lines[i] = '  $dependency # [tvos${module == null ? '' : ':$module'}]';
    turnedOn.add(dependency);
  }

  writeFileContent(pubspecFilePath, lines.join('\n'));

  if (turnedOn.isEmpty) {
    print('Apple TV packages are already on.');
  } else {
    print('Turned on Apple TV packages:');
    for (final dependency in turnedOn) {
      print('  $dependency');
    }
  }
  if (waiting.isNotEmpty) {
    print('Not needed yet (their module is not enabled):');
    for (final dependency in waiting) {
      print('  $dependency');
    }
  }
  print('Build for Apple TV with flutter-tvos. See doc/APPLE_TV.md.');
}

void _disable(List<String> lines) {
  final turnedOff = <String>[];
  for (var i = 0; i < lines.length; i++) {
    final match =
        RegExp(r'^  (\S+:.*?) # \[(tvos(?::[a-z_]+)?)\]$').firstMatch(lines[i]);
    if (match == null) continue;
    lines[i] = '  # [${match.group(2)}] ${match.group(1)}';
    turnedOff.add(match.group(1)!);
  }

  writeFileContent(pubspecFilePath, lines.join('\n'));

  if (turnedOff.isEmpty) {
    print('Apple TV packages are already off.');
  } else {
    print('Turned off Apple TV packages:');
    for (final dependency in turnedOff) {
      print('  $dependency');
    }
    print('Run `flutter pub get` to update the lock file.');
  }
}
