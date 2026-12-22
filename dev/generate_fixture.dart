import 'dart:convert';
import 'dart:io';

void main() {
  final source = File.fromUri(Platform.script.resolve('client.json'));
  final json = jsonEncode(jsonDecode(source.readAsStringSync()));
  final literal = jsonEncode(json).replaceAll(r'$', r'\$');
  final output = Platform.script.resolve('../test/support/client_data.g.dart');
  File.fromUri(output).writeAsStringSync(
    '// Generated from dev/client.json by dart dev/generate_fixture.dart.\n'
    'const clientJson =\n    $literal;\n',
  );
}
