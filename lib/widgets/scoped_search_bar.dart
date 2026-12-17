import 'package:flutter/material.dart';
import '../utils/search_query_parser.dart';

class ScopedSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String query;
  final String hintText;
  final List<String> presetWords;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onAddPresetWord;
  final ValueChanged<String> onRemovePresetWord;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? contentPadding;

  const ScopedSearchBar({
    super.key,
    required this.controller,
    required this.query,
    required this.presetWords,
    required this.onQueryChanged,
    required this.onAddPresetWord,
    required this.onRemovePresetWord,
    this.hintText = 'テキスト検索 (AND / OR / NOT 使用可)',
    this.borderRadius,
    this.contentPadding,
  });

  void _appendPresetWord(String word) {
    final cleanWord = word.trim();
    if (cleanWord.isEmpty) return;

    // 全角スペースも半角スペースに正規化してから末尾の空白を除去
    final current = controller.text.replaceAll(' ', ' ').trimRight();

    if (current.isEmpty) {
      controller.text = '$cleanWord ';
    } else {
      final tokens = current.split(RegExp(r'\s+'));
      // すでに同じ単語が含まれている場合は重複追加しない（AND/ORは複数回使えるよう許可）
      final isOperator = cleanWord == 'AND' || cleanWord == 'OR' || cleanWord == 'NOT';
      if (!isOperator && tokens.contains(cleanWord)) return;

      controller.text = '$current $cleanWord ';
    }

    controller.selection = TextSelection.fromPosition(
      TextPosition(offset: controller.text.length),
    );
    onQueryChanged(controller.text);
  }

  Future<void> _showAddWordDialog(BuildContext context) async {
    final inputController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('よく使う検索ワードを追加'),
        content: TextField(
          controller: inputController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '例: Chiarugi, Guercio, H39, H69',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (val) => Navigator.pop(context, val.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, inputController.text.trim()),
            child: const Text('追加'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      onAddPresetWord(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeTokens = query.trim().isEmpty
        ? const <String>{}
        : query.trim().split(RegExp(r'\s+')).toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    tooltip: '検索をクリア',
                    onPressed: () {
                      controller.clear();
                      onQueryChanged('');
                    },
                  )
                : Tooltip(
                    message: SearchQueryParser.helpText,
                    child: const Icon(Icons.help_outline, size: 18, color: Colors.black38),
                  ),
            isDense: true,
            contentPadding: contentPadding,
            border: OutlineInputBorder(
              borderRadius: borderRadius ?? BorderRadius.circular(8),
              borderSide: borderRadius != null ? BorderSide.none : const BorderSide(),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          onChanged: onQueryChanged,
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ...presetWords.map((word) {
                final isSelected = activeTokens.contains(word);
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: InputChip(
                    label: Text(word, style: const TextStyle(fontSize: 12)),
                    selected: isSelected,
                    selectedColor: Colors.amber.shade200,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _appendPresetWord(word),
                    onDeleted: () => onRemovePresetWord(word),
                    deleteIcon: const Icon(Icons.close, size: 14),
                    deleteButtonTooltipMessage: '候補から削除',
                  ),
                );
              }),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: const Text('候補追加', style: TextStyle(fontSize: 12)),
                visualDensity: VisualDensity.compact,
                onPressed: () => _showAddWordDialog(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}