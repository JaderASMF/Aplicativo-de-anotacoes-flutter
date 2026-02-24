import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import '../widgets/checklist_item_tile.dart';

class EditNoteScreen extends StatefulWidget {
  final Note? note;

  const EditNoteScreen({super.key, this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _uuid = const Uuid();
  late List<ChecklistItem> _items;
  late List<NoteAttachment> _attachments;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _items = List<ChecklistItem>.from(widget.note!.items);
      _attachments = List<NoteAttachment>.from(widget.note!.attachments);
    } else {
      _items = [];
      _attachments = [];
    }
  }

  void _addItem() {
    setState(() {
      _items.add(
        ChecklistItem(
          id: _uuid.v4(),
          text: '',
          isDone: false,
          type: ChecklistItemType.text,
        ),
      );
    });
  }

  void _addCounterItemWithTarget(int target) {
    setState(() {
      _items.add(
        ChecklistItem(
          id: _uuid.v4(),
          text: 'Contador',
          isDone: false,
          type: ChecklistItemType.counter,
          count: 0,
          target: target,
        ),
      );
    });
  }

  Future<void> _promptForCounterTarget() async {
    final controller = TextEditingController(text: '4');
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quantidade do contador'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Informe o alvo (ex: 4)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              final v = int.tryParse(controller.text) ?? 4;
              Navigator.of(context).pop(v < 1 ? 1 : v);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );

    if (result != null) {
      _addCounterItemWithTarget(result);
    }
  }

  Future<void> _pickAttachment(AttachmentType type) async {
    FileType fileType;
    List<String>? extensions;

    switch (type) {
      case AttachmentType.image:
        fileType = FileType.image;
        break;
      case AttachmentType.video:
        fileType = FileType.video;
        break;
      case AttachmentType.audio:
        fileType = FileType.audio;
        break;
    }

    final result = await FilePicker.platform.pickFiles(
      type: fileType,
      allowMultiple: false,
      allowedExtensions: extensions,
    );

    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final path = file.path;
    if (path == null) return;

    setState(() {
      _attachments.add(
        NoteAttachment(
          id: _uuid.v4(),
          path: path,
          type: type,
        ),
      );
    });
  }

  Future<void> _openAttachment(NoteAttachment attachment) async {
    await OpenFilex.open(attachment.path);
  }

  void _removeAttachment(NoteAttachment attachment) {
    setState(() {
      _attachments.removeWhere((a) => a.id == attachment.id);
    });
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text;
    if (title.isEmpty && _items.isEmpty) {
      Navigator.of(context).pop(null);
      return;
    }

    final now = DateTime.now();
    final note = (widget.note ??
            Note(
              id: _uuid.v4(),
              title: title.isEmpty ? 'Sem título' : title,
              content: content,
              items: const [],
              attachments: const [],
              createdAt: now,
              updatedAt: now,
            ))
        .copyWith(
      title: title.isEmpty ? 'Sem título' : title,
      content: content,
      items: _items,
      attachments: _attachments,
      updatedAt: now,
    );

    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.note == null ? 'Nova anotação' : 'Editar anotação'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveNote,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                hintText: 'Título da anotação',
                border: InputBorder.none,
              ),
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: const InputDecoration(
                  hintText: 'Escreva sua anotação aqui...',
                  border: InputBorder.none,
                ),
                maxLines: null,
                expands: true,
                keyboardType: TextInputType.multiline,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const SizedBox(height: 8),
            if (_attachments.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.attach_file,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Anexos (${_attachments.length})',
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _attachments.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final attachment = _attachments[index];
                        IconData icon;
                        switch (attachment.type) {
                          case AttachmentType.image:
                            icon = Icons.image;
                            break;
                          case AttachmentType.video:
                            icon = Icons.videocam;
                            break;
                          case AttachmentType.audio:
                            icon = Icons.audiotrack;
                            break;
                        }

                        final fileName = attachment.path
                            .split(RegExp(r'[\\/]'))
                            .last;

                        return InkWell(
                          onTap: () => _openAttachment(attachment),
                          onLongPress: () => _removeAttachment(attachment),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 120,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: theme.dividerColor,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  icon,
                                  size: 28,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  fileName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            Expanded(
              child: ReorderableListView.builder(
                itemCount: _items.length,
                buildDefaultDragHandles: false,
                padding: EdgeInsets.zero,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    final item = _items.removeAt(oldIndex);
                    if (newIndex > oldIndex) newIndex -= 1;
                    _items.insert(newIndex, item);
                  });
                },
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return Column(
                    key: ValueKey(item.id),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: ChecklistItemTile(
                          item: item,
                          dragHandle: ReorderableDragStartListener(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Icon(
                                Icons.drag_handle,
                                color: Theme.of(context).hintColor,
                              ),
                            ),
                          ),
                          onToggle: () {
                            setState(() {
                              _items[index] = item.copyWith(isDone: !item.isDone);
                            });
                          },
                          onRemove: () {
                            setState(() {
                              _items.removeAt(index);
                            });
                          },
                          onTextChanged: (text) {
                            setState(() {
                              _items[index] = item.copyWith(text: text);
                            });
                          },
                          onCountChanged: (newCount) {
                            setState(() {
                              _items[index] = item.copyWith(count: newCount);
                            });
                          },
                        ),
                      ),
                      if (index < _items.length - 1) const Divider(height: 1),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddOptions,
        child: const Icon(Icons.add_rounded),
      ),
    ),
  );
  }

  void _showAddOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: const Text('Adicionar item'),
              onTap: () {
                Navigator.of(context).pop();
                _addItem();
              },
            ),
            ListTile(
              leading: const Icon(Icons.exposure_plus_1_outlined),
              title: const Text('Adicionar contador'),
              onTap: () {
                Navigator.of(context).pop();
                _promptForCounterTarget();
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Anexar imagem'),
              onTap: () {
                Navigator.of(context).pop();
                _pickAttachment(AttachmentType.image);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Anexar vídeo'),
              onTap: () {
                Navigator.of(context).pop();
                _pickAttachment(AttachmentType.video);
              },
            ),
            ListTile(
              leading: const Icon(Icons.audiotrack),
              title: const Text('Anexar áudio'),
              onTap: () {
                Navigator.of(context).pop();
                _pickAttachment(AttachmentType.audio);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  bool _itemsEqual(List<ChecklistItem> a, List<ChecklistItem> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.id != y.id) return false;
      if (x.text != y.text) return false;
      if (x.isDone != y.isDone) return false;
      if (x.type != y.type) return false;
      if (x.count != y.count) return false;
      if (x.target != y.target) return false;
    }
    return true;
  }

  bool _hasUnsavedChanges() {
    final title = _titleController.text.trim();
    final content = _contentController.text;

    if (widget.note == null) {
      return title.isNotEmpty ||
          content.isNotEmpty ||
          _items.isNotEmpty ||
          _attachments.isNotEmpty;
    }

    if (title != widget.note!.title) return true;
    if (content != widget.note!.content) return true;
    if (!_itemsEqual(_items, widget.note!.items)) return true;
    if (!_attachmentsEqual(_attachments, widget.note!.attachments)) return true;
    return false;
  }

  bool _attachmentsEqual(List<NoteAttachment> a, List<NoteAttachment> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      final x = a[i];
      final y = b[i];
      if (x.id != y.id) return false;
      if (x.path != y.path) return false;
      if (x.type != y.type) return false;
    }
    return true;
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges()) return true;

    final result = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Salvar alterações?'),
        content: const Text('Você tem alterações não salvas. Deseja salvar antes de sair?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop('cancel'),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('discard'),
            child: const Text('Descartar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('save'),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (result == 'save') {
      _saveNote();
      return false;
    }

    if (result == 'discard') return true;

    return false;
  }
}
