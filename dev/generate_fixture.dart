import 'dart:convert';
import 'dart:io';

// Embed only in the dev entry point, without adding fixtures to Flutter assets.
void main() {
  final source = File.fromUri(Platform.script.resolve('client.json'));
  final json = jsonEncode(jsonDecode(source.readAsStringSync()));
  final literal = jsonEncode(json).replaceAll(r'$', r'\$');
  File.fromUri(Platform.script.resolve('client_data.g.dart')).writeAsStringSync(
    '// Generated from dev/client.json by dart dev/generate_fixture.dart.\n'
    'const clientJson =\n    $literal;\n',
  );
}
