import 'package:flutter/material.dart';
import '../models/note.dart';

class ChecklistItemTile extends StatefulWidget {
  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<int>? onCountChanged;
  final Widget? dragHandle;

  const ChecklistItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onRemove,
    required this.onTextChanged,
    this.onCountChanged,
    this.dragHandle,
  });

  @override
  State<ChecklistItemTile> createState() => _ChecklistItemTileState();
}

class _ChecklistItemTileState extends State<ChecklistItemTile> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.item.text);
  }

  @override
  void didUpdateWidget(covariant ChecklistItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.text != _textController.text) {
      _textController.text = widget.item.text;
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Render differently depending on item type
    if (widget.item.type == ChecklistItemType.counter) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (widget.dragHandle != null) Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: widget.dragHandle!,
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: () {
              final newCount = (widget.item.count - 1).clamp(0, widget.item.target);
              widget.onCountChanged?.call(newCount);
            },
          ),
          Text('${widget.item.count}/${widget.item.target}'),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () {
              final newCount = (widget.item.count + 1).clamp(0, widget.item.target);
              widget.onCountChanged?.call(newCount);
            },
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _textController,
              decoration: const InputDecoration(
                hintText: 'Descrição do contador',
                border: InputBorder.none,
              ),
              onChanged: widget.onTextChanged,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: widget.onRemove,
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.dragHandle != null) Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: widget.dragHandle!,
        ),
        Checkbox(
          value: widget.item.isDone,
          onChanged: (_) => widget.onToggle(),
        ),
        Expanded(
          child: TextField(
            controller: _textController,
            decoration: const InputDecoration(
              hintText: 'Item da lista',
              border: InputBorder.none,
            ),
            style: TextStyle(
              decoration: widget.item.isDone
                  ? TextDecoration.lineThrough
                  : TextDecoration.none,
            ),
            onChanged: widget.onTextChanged,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: widget.onRemove,
        ),
      ],
    );
  }
}
