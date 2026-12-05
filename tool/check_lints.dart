import 'dart:async';
import 'dart:io';

/// Custom lint checker for the Smart Student Card Flutter app.
///
/// Rules (severity):
///  - WARN  file exceeds 300 lines of code.
///  - ERROR file exceeds 450 lines of code.
///  - WARN  file declares more than one public top-level class.
///  - WARN  hardcoded dimension literal that matches an AppDimensions token.
///  - WARN  hardcoded Color literal that matches an AppColors token.
///  - WARN  hardcoded UI text in widget/ui files (use a strings constants).
///  - ERROR print/debugPrint in lib code.
///  - ERROR cross-layer import violation (core/shared must not import
///    features; features must not import sibling features).
///  - INFO  TODO/FIXME/HACK comment.
///
/// Usage:
///   dart run tool/check_lints.dart [--watch]
final _propertyPattern = RegExp(
  r'\b(fontSize|lineHeight|letterSpacing|width|height|maxWidth|minWidth|'
  'maxHeight|minHeight|borderRadius|radius|blurRadius|size|iconSize|'
  'strokeWidth|thickness|indent|childAspectRatio|aspectRatio|'
  'mainAxisSpacing|crossAxisSpacing|runSpacing|spacing|horizontal|'
  'vertical|top|bottom|left|right|elevation|itemExtent|extent|dimension)'
  r'\s*:\s*(-?(?:\d+(?:\.\d*)?|\.\d+))\b',
);

final _constructorPattern = RegExp(
  r'\b(EdgeInsets\.all|EdgeInsets\.fromLTRB|'
  r'BorderRadius(?:Directional)?\.circular|Radius\.circular|Offset)'
  r'\s*\(([^()]*)\)',
);

final _numberPattern = RegExp(r'-?(?:\d+(?:\.\d*)?|\.\d+)');

final _colorPattern = RegExp(r'Color\s*\(\s*0x([0-9A-Fa-f]{8})\b');

final _importPattern = RegExp(
  "import\\s+['\"]package:student_card_mobile/([^'\"]+)['\"]",
);

final _printPattern = RegExp(r'\b(print|debugPrint)\s*\(');

final _topLevelClassPattern = RegExp(
  r'^(?:abstract\s+)?(?:final\s+|base\s+|interface\s+|sealed\s+)?'
  r'(?:class|mixin|enum)\s+(\w+)',
  multiLine: true,
);

final _todoPattern = RegExp(
  r'//\s*(TODO|FIXME|HACK)\b[: ]?',
  caseSensitive: false,
);

final _textWidgetPattern = RegExp(r'\bText\s*\(');

final _uiTextPropertyPattern = RegExp(
  r'\b(?:title|label|hintText|helperText|errorText|tooltip|'
  r'textContentSemanticLabel|semanticLabel)\s*:\s*',
);

const _fileSizeWarnLines = 300;
const _fileSizeErrorLines = 450;

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    _check();
    return;
  }
  if (args.length == 1 && args.single == '--watch') {
    await _watch();
    return;
  }
  stderr.writeln('Usage: dart run tool/check_lints.dart [--watch]');
  exitCode = 64;
}

Future<void> _watch() async {
  final libDirectory = Directory('lib');
  if (!libDirectory.existsSync()) {
    stderr.writeln('Cannot watch: lib directory does not exist.');
    exitCode = 1;
    return;
  }

  _check();
  Timer? pendingCheck;
  await for (final event in libDirectory.watch(recursive: true)) {
    if (!event.path.endsWith('.dart')) continue;
    pendingCheck?.cancel();
    pendingCheck = Timer(const Duration(milliseconds: 150), _check);
  }
}

void _check() {
  stdout.writeln('Checking lint rules...');

  final libDirectory = Directory('lib');
  if (!libDirectory.existsSync()) {
    stderr.writeln('[ERROR] lib:1: Source directory does not exist.');
    stdout.writeln('Done.');
    exitCode = 1;
    return;
  }

  final dimensions = _readDimensions();
  final colors = _readColors();

  final files =
      libDirectory
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  var totalFindings = 0;
  for (final file in files) {
    totalFindings += _checkFile(file, dimensions, colors);
  }
  stdout
    ..writeln(
      'Checked ${files.length} files with 9 rules, '
      '$totalFindings finding(s).',
    )
    ..writeln('Done.');
}

int _checkFile(
  File file,
  Map<String, double> dimensions,
  Map<int, String> colors,
) {
  final path = file.path.replaceAll(r'\', '/');
  final source = file.readAsStringSync();
  final masked = _maskCommentsAndStrings(source);
  final findings = <_Finding>[];
  final seenOffsets = <int>{};

  void addAt(_Severity severity, int offset, String message) {
    if (!seenOffsets.add(offset)) return;
    findings.add(_Finding(severity, offset, message));
  }

  void add(int offset, String message) =>
      addAt(_Severity.warning, offset, message);
  void addError(int offset, String message) =>
      addAt(_Severity.error, offset, message);
  void addInfo(int offset, String message) =>
      addAt(_Severity.info, offset, message);

  _checkTodos(source, addInfo);

  if (path.startsWith('lib/core/theme/')) {
    _emit(findings, path, source);
    return findings.length;
  }

  _checkFileSize(source, addError);
  _checkClassCount(source, add);
  _checkPrints(masked, addError);
  _checkImports(source, path, addError);
  if (_isUiFile(path)) {
    _checkDimensions(masked, dimensions, add);
    _checkColors(masked, colors, add);
    _checkTexts(source, add);
  }

  _emit(findings, path, source);
  return findings.length;
}

bool _isUiFile(String path) =>
    path.contains('/presentation/') ||
    path.contains('/pages/') ||
    path.contains('/widgets/') ||
    path.contains('/shared/components/');

bool _isFeatureFile(String path) => path.startsWith('lib/features/');

void _emit(List<_Finding> findings, String path, String source) {
  findings.sort((a, b) => a.offset.compareTo(b.offset));
  for (final finding in findings) {
    final line =
        '\n'.allMatches(source.substring(0, finding.offset)).length + 1;
    stdout.writeln(
      '[${_severityLabels[finding.severity]}] $path:$line: ${finding.message}',
    );
  }
}

void _checkFileSize(String source, void Function(int, String) addError) {
  final lines = _codeLineCount(source);
  if (lines > _fileSizeErrorLines) {
    addError(
      1,
      'File exceeds $_fileSizeErrorLines lines of '
      'code ($lines lines); split the file.',
    );
  } else if (lines > _fileSizeWarnLines) {
    addError(
      1,
      'File exceeds $_fileSizeWarnLines lines of '
      'code ($lines lines); consider splitting it.',
    );
  }
}

void _checkClassCount(String source, void Function(int, String) add) {
  final masked = _maskCommentsAndStrings(source);
  final publicClasses = _topLevelClassPattern
      .allMatches(masked)
      .map((m) => m.group(1)!)
      .where((name) => !name.startsWith('_'))
      .toList();
  if (publicClasses.length > 1) {
    add(
      1,
      'File declares ${publicClasses.length} public top-level '
      'classes (${publicClasses.join(', ')}); keep one public class per file.',
    );
  }
}

void _checkPrints(String masked, void Function(int, String) addError) {
  for (final match in _printPattern.allMatches(masked)) {
    final name = match.group(1)!;
    addError(
      match.start,
      'Remove $name; use a logger '
      '(lib/core/logging) instead of console output.',
    );
  }
}

void _checkTodos(String source, void Function(int, String) addInfo) {
  for (final match in _todoPattern.allMatches(source)) {
    addInfo(
      match.start,
      '${match.group(1)!.toUpperCase()} comment found; track it and '
      'remove when done.',
    );
  }
}

void _checkImports(
  String source,
  String path,
  void Function(int, String) addError,
) {
  for (final match in _importPattern.allMatches(source)) {
    final uri = match.group(1)!;
    final layer = _layerOf(uri);
    if (layer == null) continue;
    if (path.startsWith('lib/features/') &&
        _isFeatureFile(path) &&
        layer.startsWith('lib/features/')) {
      final ownFeature = _featureOf(path);
      final otherFeature = _featureOf(layer);
      if (ownFeature != null && otherFeature != ownFeature) {
        addError(
          match.start,
          'Feature cross-import: $path must not import '
          '$uri; extract the shared code into lib/shared or go through '
          'the DI layer.',
        );
      }
    } else if (path.startsWith('lib/core/') &&
        (layer.startsWith('lib/features/') || layer.startsWith('lib/di/'))) {
      addError(
        match.start,
        'Layer violation: lib/core must not import $uri.',
      );
    } else if (path.startsWith('lib/shared/') &&
        layer.startsWith('lib/features/')) {
      addError(
        match.start,
        'Layer violation: lib/shared must not import $uri.',
      );
    }
  }
}

String? _layerOf(String uri) {
  if (uri.startsWith('core/')) return 'lib/core/';
  if (uri.startsWith('shared/')) return 'lib/shared/';
  if (uri.startsWith('di/')) return 'lib/di/';
  if (uri.startsWith('features/')) return 'lib/$uri';
  if (uri.startsWith('theme/')) return 'lib/theme/';
  return null;
}

String? _featureOf(String path) {
  final match = RegExp('lib/features/([^/]+)/').firstMatch(path);
  return match?.group(1);
}

void _checkDimensions(
  String masked,
  Map<String, double> dimensions,
  void Function(int, String) add,
) {
  final seenOffsets = <int>{};

  void addPropertyFinding(String property, String literal, int numberStart) {
    if (!seenOffsets.add(numberStart)) return;
    final value = double.parse(literal);
    if (value == 0) return;
    final constant = _matchingDimension(property, value, dimensions);
    if (constant != null) {
      add(numberStart, 'Replace $literal with AppDimensions.$constant.');
      return;
    }
    if (_isDimensionProperty(property)) {
      add(
        numberStart,
        'Hardcoded dimension $literal in UI file; add an '
        'AppDimensions constant or use an existing token.',
      );
    }
  }

  for (final match in _propertyPattern.allMatches(masked)) {
    final property = match.group(1)!;
    final literal = match.group(2)!;
    final numberStart = match.start + match.group(0)!.length - literal.length;
    addPropertyFinding(property, literal, numberStart);
  }

  for (final match in _constructorPattern.allMatches(masked)) {
    final constructor = match.group(1)!;
    final property = switch (constructor) {
      'EdgeInsets.all' || 'EdgeInsets.fromLTRB' => 'spacing',
      'BorderRadius.circular' ||
      'BorderRadiusDirectional.circular' ||
      'Radius.circular' => 'radius',
      _ => 'offset',
    };
    final arguments = match.group(2)!;
    final argumentsStart = match.start + match.group(0)!.indexOf('(') + 1;
    for (final number in _numberPattern.allMatches(arguments)) {
      if (!_isStandaloneNumber(arguments, number.start, number.end)) continue;
      addPropertyFinding(
        property,
        number.group(0)!,
        argumentsStart + number.start,
      );
    }
  }
}

bool _isDimensionProperty(String property) {
  switch (property) {
    case 'aspectRatio':
    case 'childAspectRatio':
    case 'elevation':
      return false;
    default:
      return true;
  }
}

void _checkColors(
  String masked,
  Map<int, String> colors,
  void Function(int, String) add,
) {
  for (final match in _colorPattern.allMatches(masked)) {
    final literal = match.group(1)!;
    final name = colors[int.parse(literal, radix: 16)];
    if (name != null) {
      add(
        match.start,
        'Replace Color(0x${literal.toUpperCase()}) with AppColors.$name.',
      );
    } else {
      add(
        match.start,
        'Hardcoded color Color(0x${literal.toUpperCase()}) in UI file; add '
        'an AppColors constant or use an existing token.',
      );
    }
  }
}

void _checkTexts(String source, void Function(int, String) add) {
  for (final match in _textWidgetPattern.allMatches(source)) {
    final argsStart = match.start + match.group(0)!.length;
    for (final found in _stringsIn(
      source,
      argsStart,
      source.indexOf(')', argsStart),
    )) {
      _addTextFinding(found, add);
    }
  }
  for (final match in _uiTextPropertyPattern.allMatches(source)) {
    for (final found in _stringsIn(source, match.end, match.end + 120)) {
      _addTextFinding(found, add);
    }
  }
}

void _addTextFinding(_StringSpan found, void Function(int, String) add) {
  final content = found.content;
  if (content.length < 2 ||
      content.contains(r'$') ||
      content.contains('\n') ||
      content.contains('%') ||
      content.contains('{')) {
    return;
  }
  if (!content.contains(RegExp('[A-Za-z]{2,}'))) return;
  add(
    found.start,
    'Hardcoded UI text "$content"; move it to a strings '
    'constants class (e.g. AppStrings).',
  );
}

Iterable<_StringSpan> _stringsIn(String source, int from, int to) sync* {
  final end = to.clamp(from, source.length);
  var index = from;
  while (index < end) {
    final quote = source.codeUnitAt(index);
    if (quote != 39 && quote != 34) {
      index++;
      continue;
    }
    final quoteChar = String.fromCharCode(quote);
    var triple = false;
    if (index + 2 < end &&
        source.codeUnitAt(index + 1) == quote &&
        source.codeUnitAt(index + 2) == quote) {
      triple = true;
    }
    final delimiterLength = triple ? 3 : 1;
    final contentStart = index + delimiterLength;
    var cursor = contentStart;
    final buffer = StringBuffer();
    while (cursor < end) {
      final unit = source.codeUnitAt(cursor);
      if (unit == 92 && !triple) {
        cursor += 2;
        continue;
      }
      if (source.startsWith(quoteChar, cursor)) {
        break;
      }
      if (triple && source.startsWith(quoteChar * 3, cursor)) {
        break;
      }
      buffer.writeCharCode(unit);
      cursor++;
    }
    yield _StringSpan(index, cursor, buffer.toString());
    index = cursor + delimiterLength;
  }
}

class _StringSpan {
  const _StringSpan(this.start, this.end, this.content);

  final int start;
  final int end;
  final String content;
}

Map<String, double> _readDimensions() {
  const path = 'lib/core/theme/app_dimensions.dart';
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln(
      '[ERROR] $path:1: AppDimensions is missing; '
      'dimension checks were skipped.',
    );
    return const {};
  }
  final pattern = RegExp(
    r'static\s+const\s+double\s+(\w+)\s*=\s*(-?\d+(?:\.\d+)?)',
  );
  final constants = <String, double>{};
  for (final match in pattern.allMatches(file.readAsStringSync())) {
    constants[match.group(1)!] = double.parse(match.group(2)!);
  }
  return constants;
}

Map<int, String> _readColors() {
  const path = 'lib/core/theme/app_colors.dart';
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln(
      '[ERROR] $path:1: AppColors is missing; color checks were skipped.',
    );
    return const {};
  }
  final pattern = RegExp(
    r'static\s+const\s+Color\s+(\w+)\s*=\s*Color\(0x([0-9A-Fa-f]{8})\)',
  );
  final colors = <int, String>{};
  for (final match in pattern.allMatches(file.readAsStringSync())) {
    colors[int.parse(match.group(2)!, radix: 16)] = match.group(1)!;
  }
  return colors;
}

String? _matchingDimension(
  String property,
  double value,
  Map<String, double> dimensions,
) {
  final prefixes = switch (property) {
    'fontSize' => ['fontSize'],
    'lineHeight' => ['lineHeight'],
    'letterSpacing' => ['letterSpacing'],
    'borderRadius' || 'radius' => ['radius'],
    'blurRadius' => ['shadowBlur'],
    'offset' => ['shadowOffset', 'spacing'],
    'size' || 'iconSize' => ['sizeIcon'],
    'height' when value > 1 && value < 2 => ['lineHeight'],
    'width' || 'minWidth' => ['size', 'spacing'],
    'height' => ['size', 'headerHeight', 'bottomNavHeight', 'spacing'],
    'maxWidth' => ['maxWidth', 'size', 'spacing'],
    'maxHeight' => ['headerHeight', 'bottomNavHeight', 'size', 'spacing'],
    'minHeight' => ['progressMinHeight', 'size', 'spacing'],
    'itemExtent' || 'extent' || 'dimension' => ['size', 'spacing'],
    'aspectRatio' || 'childAspectRatio' || 'elevation' => <String>[],
    _ => ['spacing'],
  };

  for (final prefix in prefixes) {
    for (final entry in dimensions.entries) {
      if (entry.key.startsWith(prefix) && entry.value == value) {
        return entry.key;
      }
    }
  }
  return null;
}

int _codeLineCount(String source) {
  final masked = _maskCommentsAndStrings(source);
  var count = 0;
  for (final line in masked.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.isNotEmpty &&
        !(trimmed.startsWith('//') || trimmed.startsWith('/*'))) {
      count++;
    }
  }
  return count;
}

bool _isStandaloneNumber(String text, int start, int end) {
  if (start > 0 && _isIdentifierCharacter(text.codeUnitAt(start - 1))) {
    return false;
  }
  if (end < text.length && _isIdentifierCharacter(text.codeUnitAt(end))) {
    return false;
  }
  return true;
}

bool _isIdentifierCharacter(int codeUnit) =>
    (codeUnit >= 48 && codeUnit <= 57) ||
    (codeUnit >= 65 && codeUnit <= 90) ||
    (codeUnit >= 97 && codeUnit <= 122) ||
    codeUnit == 95 ||
    codeUnit == 36;

String _maskCommentsAndStrings(String source) {
  final units = source.codeUnits;
  final masked = List<int>.from(units);
  var index = 0;
  var blockDepth = 0;
  var inLineComment = false;
  String? stringDelimiter;
  var rawString = false;

  bool startsWith(String value) {
    if (index + value.length > units.length) return false;
    for (var offset = 0; offset < value.length; offset++) {
      if (units[index + offset] != value.codeUnitAt(offset)) return false;
    }
    return true;
  }

  void mask(int position) {
    if (position >= units.length) return;
    if (units[position] != 10 && units[position] != 13) masked[position] = 32;
  }

  while (index < units.length) {
    if (inLineComment) {
      mask(index);
      if (units[index] == 10) inLineComment = false;
      index++;
    } else if (blockDepth > 0) {
      if (startsWith('/*')) {
        mask(index);
        mask(index + 1);
        blockDepth++;
        index += 2;
      } else if (startsWith('*/')) {
        mask(index);
        mask(index + 1);
        blockDepth--;
        index += 2;
      } else {
        mask(index++);
      }
    } else if (stringDelimiter != null) {
      if (startsWith(stringDelimiter)) {
        for (var offset = 0; offset < stringDelimiter.length; offset++) {
          mask(index + offset);
        }
        index += stringDelimiter.length;
        stringDelimiter = null;
        rawString = false;
      } else if (!rawString && units[index] == 92) {
        mask(index++);
        if (index < units.length) mask(index++);
      } else {
        mask(index++);
      }
    } else if (startsWith('//')) {
      mask(index);
      mask(index + 1);
      inLineComment = true;
      index += 2;
    } else if (startsWith('/*')) {
      mask(index);
      mask(index + 1);
      blockDepth = 1;
      index += 2;
    } else if (units[index] == 39 || units[index] == 34) {
      final quote = String.fromCharCode(units[index]);
      final triple = startsWith('$quote$quote$quote');
      stringDelimiter = triple ? '$quote$quote$quote' : quote;
      rawString =
          index > 0 &&
          (units[index - 1] == 114 || units[index - 1] == 82) &&
          (index < 2 || !_isIdentifierCharacter(units[index - 2]));
      for (var offset = 0; offset < stringDelimiter.length; offset++) {
        mask(index + offset);
      }
      index += stringDelimiter.length;
    } else {
      index++;
    }
  }
  return String.fromCharCodes(masked);
}

enum _Severity { info, warning, error }

const _severityLabels = <_Severity, String>{
  _Severity.info: 'INFO',
  _Severity.warning: 'WARN',
  _Severity.error: 'ERROR',
};

class _Finding {
  const _Finding(this.severity, this.offset, this.message);

  final _Severity severity;
  final int offset;
  final String message;
}
