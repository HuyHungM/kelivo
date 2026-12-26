import 'dart:ffi';
import 'dart:io';

enum UpdateTarget {
  android,
  releasePage;

  bool get external => this == releasePage;
}

class UpdatePlatform {
  const UpdatePlatform(this.target, {this.arch = ''});

  final UpdateTarget target;
  final String arch;

  static Future<UpdatePlatform> detect() async {
    if (Platform.isAndroid) {
      final arch = {
        Abi.androidArm: 'armeabi-v7a',
        Abi.androidArm64: 'arm64-v8a',
        Abi.androidX64: 'x86_64',
      }[Abi.current()];
      if (arch != null) return UpdatePlatform(UpdateTarget.android, arch: arch);
    }
    return const UpdatePlatform(UpdateTarget.releasePage);
  }
}

class UpdateNoteSection {
  const UpdateNoteSection(this.title, this.items);
  final String? title;
  final List<String> items;

  factory UpdateNoteSection.fromJson(Map<String, dynamic> json) =>
      UpdateNoteSection(
        json['title'] as String?,
        (json['items'] as List).cast<String>().toList(growable: false),
      );
  Map<String, Object?> toJson() => {
    if (title != null) 'title': title,
    'items': items,
  };
}

class UpdateManifest {
  const UpdateManifest({
    required this.version,
    required this.build,
    required this.date,
    required this.notes,
  });

  final String version;
  final int build;
  final DateTime date;
  final Map<String, List<UpdateNoteSection>> notes;

  List<UpdateNoteSection> notesFor(String languageCode) =>
      notes[languageCode == 'zh' ? 'zh' : 'en']!;

  static final _versionPattern = RegExp(r'^\d{1,8}(?:\.\d{1,8}){0,2}$');
  static int compareVersions(String first, String second) {
    List<int> parts(String version) {
      if (!_versionPattern.hasMatch(version)) {
        throw FormatException('Invalid release version', version);
      }
      return [...version.split('.').map(int.parse), 0, 0];
    }

    final a = parts(first);
    final b = parts(second);
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }

  factory UpdateManifest.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final build = json['build'];
    if (version is! String ||
        !_versionPattern.hasMatch(version) ||
        build is! int ||
        build <= 0) {
      throw const FormatException('Invalid release identity');
    }
    final notes = json['notes'] as Map<String, dynamic>;
    return UpdateManifest(
      version: version,
      build: build,
      date: DateTime.parse(json['date'] as String),
      notes: {
        for (final lang in ['zh', 'en'])
          lang: (notes[lang] as List)
              .map((s) => UpdateNoteSection.fromJson(s as Map<String, dynamic>))
              .toList(growable: false),
      },
    );
  }
  Map<String, Object?> toJson() => {
    'version': version,
    'build': build,
    'date': date.toIso8601String(),
    'notes': {
      for (final entry in notes.entries)
        entry.key: entry.value.map((s) => s.toJson()).toList(),
    },
  };

  String? filename(UpdatePlatform platform) {
    final id = '$version+$build';
    return switch (platform.target) {
      UpdateTarget.android => 'Kelivo_android_${id}_${platform.arch}.apk',
      UpdateTarget.releasePage => null,
    };
  }

  static Uri releasePage(String version) =>
      Uri.https('github.com', '/Chevey339/kelivo/releases/tag/v$version');
  static final downloadPage = Uri.https('kelivo.psycheas.top', '/downloads');
  List<Uri> packageUrls(UpdatePlatform platform) {
    final name = filename(platform);
    if (name == null) return const [];
    return [
      Uri.https('kelivo.psycheas.top', '/dl/v$version/$name'),
      Uri.https(
        'github.com',
        '/Chevey339/kelivo/releases/download/v$version/$name',
      ),
    ];
  }
}
