import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/note.dart';
import 'edit_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _storageKey = 'notes_v1';
  List<Note> _notes = [];
  bool _isLoading = true;
  final _uuid = const Uuid();
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    setState(() {
      _isLoading = true;
    });

    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];

    setState(() {
      _notes = stored.map((s) => Note.fromJson(s)).toList();
      _isLoading = false;
    });
  }

  Future<void> _saveNotes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _storageKey,
      _notes.map((n) => n.toJson()).toList(),
    );
  }

  Future<void> _openNewNote() async {
    final result = await Navigator.of(context).push<Note>(
      MaterialPageRoute(
        builder: (_) => const EditNoteScreen(),
      ),
    );

    if (result != null) {
      setState(() {
        _notes.insert(0, result);
      });
      await _saveNotes();
    }
  }

  Future<void> _openEdit(Note note) async {
    final result = await Navigator.of(context).push<Note?>(
      MaterialPageRoute(
        builder: (_) => EditNoteScreen(note: note),
      ),
    );

    if (result == null) {
      return;
    }

    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index != -1) {
        _notes[index] = result;
      }
    });
    await _saveNotes();
  }

  Future<void> _deleteNote(Note note) async {
    setState(() {
      _notes.removeWhere((n) => n.id == note.id);
    });
    await _saveNotes();
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selected.contains(id)) {
        _selected.remove(id);
      } else {
        _selected.add(id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selected.clear();
    });
  }

  Future<void> _deleteSelected() async {
    setState(() {
      _notes.removeWhere((n) => _selected.contains(n.id));
      _selected.clear();
    });
    await _saveNotes();
  }

  Future<void> _duplicateSelected() async {
    final now = DateTime.now();
    setState(() {
      final toDuplicate =
          _notes.where((n) => _selected.contains(n.id)).toList();
      for (final n in toDuplicate.reversed) {
        final copy = n.copyWith(
          id: _uuid.v4(),
          createdAt: now,
          updatedAt: now,
        );
        _notes.insert(0, copy);
      }
      _selected.clear();
    });
    await _saveNotes();
  }

  Future<void> _resetNoteState(Note note) async {
    final now = DateTime.now();
    setState(() {
      final index = _notes.indexWhere((n) => n.id == note.id);
      if (index == -1) return;

      final updatedItems = _notes[index]
          .items
          .map(
            (item) => item.copyWith(
              isDone: false,
              count: item.type == ChecklistItemType.counter ? 0 : item.count,
            ),
          )
          .toList();

      _notes[index] = _notes[index].copyWith(
        items: updatedItems,
        updatedAt: now,
      );
    });

    await _saveNotes();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: _selected.isNotEmpty
            ? Text(
                '${_selected.length} selecionada${_selected.length > 1 ? 's' : ''}')
            : const Text('Minhas anotações'),
        centerTitle: false,
        leading: _selected.isNotEmpty
            ? PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (v) {
                  if (v == 'delete') {
                    _deleteSelected();
                  } else if (v == 'duplicate') {
                    _duplicateSelected();
                  } else if (v == 'select_all') {
                    setState(() {
                      _selected.clear();
                      _selected.addAll(_notes.map((n) => n.id));
                    });
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'delete', child: Text('Excluir')),
                  PopupMenuItem(value: 'duplicate', child: Text('Duplicar')),
                  PopupMenuItem(
                      value: 'select_all', child: Text('Selecionar tudo')),
                ],
              )
            : null,
        actions: _selected.isNotEmpty
            ? [
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clearSelection,
                ),
              ]
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 64,
                          color: theme.colorScheme.primary
                              .withAlpha((0.3 * 255).round()),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Comece criando sua primeira anotação',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Use o botão + para adicionar listas com checks e tarefas rápidas.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: theme.hintColor),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final note = _notes[index];
                    final total = note.items.length;
                    final done = note.items.where((i) => i.isDone).length;
                    String subtitle;
                    if (total == 0) {
                      subtitle = 'Sem itens ainda';
                    } else {
                      subtitle = '$done de $total concluídos';
                    }

                    if (note.attachments.isNotEmpty) {
                      final attCount = note.attachments.length;
                      subtitle +=
                          ' • $attCount anexo${attCount > 1 ? 's' : ''}';
                    }

                    // Soma dos gastos baseados em contadores (count * value)
                    final spendTotal = note.items
                      .where((i) => i.type == ChecklistItemType.counter)
                      .fold<double>(0.0,
                        (sum, i) => sum + (i.count * i.value));

                    return Dismissible(
                      key: ValueKey(note.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_rounded,
                          color: Colors.white,
                        ),
                      ),
                      onDismissed: (_) => _deleteNote(note),
                      child: Material(
                        color: _selected.contains(note.id)
                            ? theme.colorScheme.primary
                                .withAlpha((0.08 * 255).round())
                            : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        elevation: 1,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (_selected.isNotEmpty) {
                              _toggleSelection(note.id);
                            } else {
                              _openEdit(note);
                            }
                          },
                          onLongPress: () => _toggleSelection(note.id),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_selected.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(
                                      _selected.contains(note.id)
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        note.title,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        subtitle,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme.hintColor,
                                        ),
                                      ),
                                      if (spendTotal > 0)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            'Gasto: ${spendTotal.toStringAsFixed(2)}',
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Atualizado em '
                                        '${note.updatedAt.day.toString().padLeft(2, '0')}/'
                                        '${note.updatedAt.month.toString().padLeft(2, '0')}',
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme.hintColor
                                              .withAlpha((0.9 * 255).round()),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Reiniciar marcadores e contadores',
                                  icon: const Icon(Icons.restart_alt_rounded),
                                  onPressed: () => _resetNoteState(note),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openNewNote,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
