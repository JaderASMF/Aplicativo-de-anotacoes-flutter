import 'package:flutter/material.dart';
import '../models/note.dart';

class ChecklistItemTile extends StatefulWidget {
  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final ValueChanged<String> onTextChanged;
  final ValueChanged<int>? onCountChanged;
  final ValueChanged<double>? onValueChanged;
  final Widget? dragHandle;

  const ChecklistItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onRemove,
    required this.onTextChanged,
    this.onCountChanged,
    this.onValueChanged,
    this.dragHandle,
  });

  @override
  State<ChecklistItemTile> createState() => _ChecklistItemTileState();
}

class _ChecklistItemTileState extends State<ChecklistItemTile> {
  late final TextEditingController _textController;
  late final TextEditingController _valueController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.item.text);
    _valueController = TextEditingController(text: widget.item.value.toString());
  }

  @override
  void didUpdateWidget(covariant ChecklistItemTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item.text != _textController.text) {
      _textController.text = widget.item.text;
    }
    if (widget.item.value.toString() != _valueController.text) {
      _valueController.text = widget.item.value.toString();
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Render differently depending on item type
    if (widget.item.type == ChecklistItemType.counter) {
      return InkWell(
        onLongPress: () async {

            _valueController.text = widget.item.value == 0.0
              ? ''
              : widget.item.value.toStringAsFixed(2).replaceAll('.', ',');


          final result = await showDialog<double?>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Definir valor do item'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.item.value != 0.0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          'Valor atual: R\$ ${widget.item.value.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ),
                    TextField(
                      controller: _valueController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Novo valor (ex: 9,90)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      autofocus: true,
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () {
                      final parsed = double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0.0;
                      Navigator.of(context).pop(parsed);
                    },
                    child: const Text('Salvar'),
                  ),
                ],
              );
            },
          );

          if (result != null) {
            widget.onValueChanged?.call(result);
          }
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.dragHandle != null)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: widget.dragHandle!,
              ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () {
                final newCount =
                    (widget.item.count - 1).clamp(0, widget.item.target);
                widget.onCountChanged?.call(newCount);
              },
            ),
            Text('${widget.item.count}/${widget.item.target}'),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                final newCount =
                    (widget.item.count + 1).clamp(0, widget.item.target);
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
        ),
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
