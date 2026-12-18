import 'dart:convert';

final class Finding {
  const Finding(this.code, this.path, this.message);
  final String code;
  final String path;
  final String message;

  Map<String, String> toJson() => {
        'code': code,
        'path': path,
        'message': message,
      };
}

String renderFindings(List<Finding> findings, {required bool json}) {
  if (json) {
    return const JsonEncoder.withIndent('  ').convert({
      'schema_version': 1,
      'findings': findings.map((finding) => finding.toJson()).toList(),
    });
  }
  if (findings.isEmpty) {
    return 'No findings in the files checked. Verify with an iOS build.';
  }
  return findings
      .map((item) => '${item.code}: ${item.path}: ${item.message}')
      .join('\n');
}
