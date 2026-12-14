import 'package:flutter/material.dart';

class AnimatedListDemo extends StatefulWidget {
  const AnimatedListDemo({super.key});

  @override
  State<AnimatedListDemo> createState() => _AnimatedListDemoState();
}

class _AnimatedListDemoState extends State<AnimatedListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _items = <int>[1, 2, 3];
  int _next = 4;

  void _add() {
    _items.insert(0, _next++);
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _remove(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildItem(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
  }

  Widget _buildItem(
    int item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: ListTile(
            title: Text('Item $item'),
            trailing: removing
                ? null
                : IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _remove(_items.indexOf(item)),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Animated list'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ShoppingListDemo()),
            ),
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Shopping list'),
          ),
        ],
      ),
      body: AnimatedList(
        key: _listKey,
        initialItemCount: _items.length,
        itemBuilder: (context, index, animation) =>
            _buildItem(_items[index], animation),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ShoppingItem {
  const _ShoppingItem(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _textController = TextEditingController();
  final _items = <_ShoppingItem>[
    const _ShoppingItem('Milk', '2 litres'),
    const _ShoppingItem('Bread', 'whole wheat'),
    const _ShoppingItem('Rice', '1 kg'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    setState(() {
      _items.insert(0, _ShoppingItem(text, 'just added'));
    });
    _listKey.currentState!.insertItem(
      0,
      duration: const Duration(milliseconds: 300),
    );
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    setState(() {});
    _listKey.currentState!.removeItem(
      index,
      (context, animation) =>
          _buildRemovedRow(removed, animation),
      duration: const Duration(milliseconds: 300),
    );
  }

  Future<void> _clearAll() async {
    if (_clearing || _items.isEmpty) return;
    _clearing = true;
    while (_items.isNotEmpty && mounted) {
      _removeItem(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _buildRow(_ShoppingItem item, Animation<double> animation) {
    final slide = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

    return SlideTransition(
      position: slide,
      child: ListTile(
        leading: const Icon(Icons.circle_outlined),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(item.note),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _removeItem(_items.indexOf(item)),
        ),
      ),
    );
  }

  Widget _buildRemovedRow(_ShoppingItem item, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: FadeTransition(
        opacity: animation,
        child: ListTile(
          leading: const Icon(Icons.circle_outlined),
          title: Text(item.name),
          subtitle: const Text('removing…'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: 'AnimatedGrid (2 columns)',
            icon: const Icon(Icons.grid_view),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ShoppingGridDemo()),
            ),
          ),
          TextButton(
            onPressed: _items.isEmpty ? null : _clearAll,
            child: const Text('Clear all'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _addItem, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _buildRow(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Your shopping list is empty.')),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _items.isEmpty
                    ? 'Nothing left to buy'
                    : '${_items.length} ${_items.length == 1 ? 'item' : 'items'}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// T14 #5: Two-column AnimatedGrid version
class ShoppingGridDemo extends StatefulWidget {
  const ShoppingGridDemo({super.key});

  @override
  State<ShoppingGridDemo> createState() => _ShoppingGridDemoState();
}

class _ShoppingGridDemoState extends State<ShoppingGridDemo> {
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _textController = TextEditingController();
  final _items = <_ShoppingItem>[
    const _ShoppingItem('Milk', '2 litres'),
    const _ShoppingItem('Bread', 'whole wheat'),
    const _ShoppingItem('Rice', '1 kg'),
    const _ShoppingItem('Coffee', 'beans'),
  ];

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    setState(() => _items.insert(0, _ShoppingItem(text, 'just added')));
    _gridKey.currentState!.insertItem(0);
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    final removed = _items.removeAt(index);
    setState(() {});
    _gridKey.currentState!.removeItem(
      index,
      (context, animation) => _buildCard(removed, animation, removing: true),
    );
  }

  Widget _buildCard(
    _ShoppingItem item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    return ScaleTransition(
      scale: animation,
      child: FadeTransition(
        opacity: animation,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (!removing)
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => _removeItem(_items.indexOf(item)),
                      ),
                  ],
                ),
                Text(removing ? 'removing…' : item.note),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping grid (2 columns)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _addItem, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: AnimatedGrid(
              key: _gridKey,
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.7,
              ),
              initialItemCount: _items.length,
              itemBuilder: (context, index, animation) =>
                  _buildCard(_items[index], animation),
            ),
          ),
        ],
      ),
    );
  }
}