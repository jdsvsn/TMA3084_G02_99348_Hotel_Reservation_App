// Fails when line coverage in coverage/lcov.info is below the minimum.
// Usage: dart run tool/coverage_check.dart [minPercent]
import 'dart:io';

// Generated or platform-only files that unit tests cannot reach.
const excluded = ['lib/firebase_options.dart'];

void main(List<String> args) {
  final min = args.isEmpty ? 60.0 : double.parse(args.first);
  final file = File('coverage/lcov.info');
  if (!file.existsSync()) {
    stderr.writeln('coverage/lcov.info not found: run flutter test --coverage');
    exit(1);
  }
  var found = 0, hit = 0;
  var skip = false;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = line.substring(3).replaceAll(r'\', '/');
      skip = excluded.any(path.endsWith);
    } else if (!skip && line.startsWith('LF:')) {
      found += int.parse(line.substring(3));
    } else if (!skip && line.startsWith('LH:')) {
      hit += int.parse(line.substring(3));
    }
  }
  final pct = found == 0 ? 0 : hit * 100 / found;
  stdout.writeln(
    'Line coverage: ${pct.toStringAsFixed(1)}% ($hit/$found lines), '
    'minimum $min%',
  );
  if (pct < min) exit(1);
}
