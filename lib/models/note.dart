import 'dart:convert';

class ChecklistItem {
  final String id;
  final String text;
  final bool isDone;
  final ChecklistItemType type;
  final int count;
  final int target;
  final double value;

  ChecklistItem({
    required this.id,
    required this.text,
    required this.isDone,
    this.type = ChecklistItemType.text,
    this.count = 0,
    this.target = 1,
    this.value = 0.0,
  });

  ChecklistItem copyWith({
    String? id,
    String? text,
    bool? isDone,
    ChecklistItemType? type,
    int? count,
    int? target,
    double? value,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
      type: type ?? this.type,
      count: count ?? this.count,
      target: target ?? this.target,
      value: value ?? this.value,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'isDone': isDone,
      'type': type.name,
      'count': count,
      'target': target,
      'value': value,
    };
  }

  factory ChecklistItem.fromMap(Map<String, dynamic> map) {
    return ChecklistItem(
      id: map['id'] as String,
      text: map['text'] as String,
      isDone: map['isDone'] as bool,
      type: (map['type'] as String?) == 'counter'
          ? ChecklistItemType.counter
          : ChecklistItemType.text,
      count: (map['count'] as int?) ?? 0,
      target: (map['target'] as int?) ?? 1,
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

enum ChecklistItemType { text, counter }

enum AttachmentType { image, video, audio }

class NoteAttachment {
  final String id;
  final String path;
  final AttachmentType type;

  NoteAttachment({
    required this.id,
    required this.path,
    required this.type,
  });

  NoteAttachment copyWith({
    String? id,
    String? path,
    AttachmentType? type,
  }) {
    return NoteAttachment(
      id: id ?? this.id,
      path: path ?? this.path,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'path': path,
      'type': type.name,
    };
  }

  factory NoteAttachment.fromMap(Map<String, dynamic> map) {
    final rawType = map['type'] as String?;
    AttachmentType type;
    switch (rawType) {
      case 'video':
        type = AttachmentType.video;
        break;
      case 'audio':
        type = AttachmentType.audio;
        break;
      case 'image':
      default:
        type = AttachmentType.image;
        break;
    }

    return NoteAttachment(
      id: map['id'] as String,
      path: map['path'] as String,
      type: type,
    );
  }
}

class Note {
  final String id;
  final String title;
  final String content;
  final List<ChecklistItem> items;
  final List<NoteAttachment> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.items,
    List<NoteAttachment>? attachments,
    required this.createdAt,
    required this.updatedAt,
  }) : attachments = attachments ?? const [];

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<ChecklistItem>? items,
    List<NoteAttachment>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      items: items ?? this.items,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'items': items.map((i) => i.toMap()).toList(),
      'attachments': attachments.map((a) => a.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String? ?? '',
      items: (map['items'] as List<dynamic>)
          .map((e) => ChecklistItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      attachments: (map['attachments'] as List<dynamic>? ?? [])
          .map((e) => NoteAttachment.fromMap(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory Note.fromJson(String source) =>
      Note.fromMap(json.decode(source) as Map<String, dynamic>);
}
