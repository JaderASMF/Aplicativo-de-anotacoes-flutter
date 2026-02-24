import 'dart:convert';

class ChecklistItem {
  final String id;
  final String text;
  final bool isDone;
  final ChecklistItemType type;
  final int count;
  final int target;

  ChecklistItem({
    required this.id,
    required this.text,
    required this.isDone,
    this.type = ChecklistItemType.text,
    this.count = 0,
    this.target = 1,
  });

  ChecklistItem copyWith({
    String? id,
    String? text,
    bool? isDone,
    ChecklistItemType? type,
    int? count,
    int? target,
  }) {
    return ChecklistItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
      type: type ?? this.type,
      count: count ?? this.count,
      target: target ?? this.target,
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
    );
  }
}

enum ChecklistItemType { text, counter }

class Note {
  final String id;
  final String title;
  final String content;
  final List<ChecklistItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({
    String? id,
    String? title,
    String? content,
    List<ChecklistItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      items: items ?? this.items,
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
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory Note.fromJson(String source) =>
      Note.fromMap(json.decode(source) as Map<String, dynamic>);
}
