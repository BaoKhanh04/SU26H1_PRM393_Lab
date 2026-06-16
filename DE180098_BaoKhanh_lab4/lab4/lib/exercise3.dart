import 'package:flutter/material.dart';

class TestingItem {
  final String title;
  final int value;
  bool isFavorite;

  TestingItem({
    required this.title,
    required this.value,
    this.isFavorite = false,
  });
}

class Exercise3Screen extends StatefulWidget {
  const Exercise3Screen({super.key});

  @override
  State<Exercise3Screen> createState() => _Exercise3ScreenState();
}

class _Exercise3ScreenState extends State<Exercise3Screen> {
  // Initial list of items from the screenshot
  late List<TestingItem> _items;
  
  // To keep track of the active sorting strategy
  // 0: default, 1: alphabetical, 2: numeric value
  int _sortStrategy = 0;

  @override
  void initState() {
    super.initState();
    _items = [
      TestingItem(title: 'LidTerm', value: 3),
      TestingItem(title: 'CraftRock', value: 4),
      TestingItem(title: 'BootClay', value: 5),
      TestingItem(title: 'CheckSuit', value: 6),
      TestingItem(title: 'TeamSake', value: 7),
      TestingItem(title: 'NewLaugh', value: 8),
      TestingItem(title: 'BlueCop', value: 9),
      TestingItem(title: 'WildTent', value: 10),
    ];
  }

  void _addItem() {
    final titleController = TextEditingController();
    final valueController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Add New Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. RedCat',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: valueController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Value (Number)',
                  hintText: 'e.g. 11',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final title = titleController.text.trim();
                final valString = valueController.text.trim();
                if (title.isNotEmpty && valString.isNotEmpty) {
                  final val = int.tryParse(valString) ?? 0;
                  setState(() {
                    _items.add(TestingItem(title: title, value: val));
                  });
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added "$title" successfully!')),
                  );
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _cycleSorting() {
    setState(() {
      _sortStrategy = (_sortStrategy + 1) % 3;
    });

    String message = '';
    if (_sortStrategy == 0) {
      message = 'Sorted by: Original Order';
    } else if (_sortStrategy == 1) {
      message = 'Sorted by: Title (A-Z)';
    } else {
      message = 'Sorted by: Value (Low-High)';
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<TestingItem> get _sortedItems {
    final list = List<TestingItem>.from(_items);
    if (_sortStrategy == 1) {
      list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    } else if (_sortStrategy == 2) {
      list.sort((a, b) => a.value.compareTo(b.value));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final activeItems = _sortedItems;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Getting Started Testing'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 1,
        actions: [
          IconButton(
            icon: Icon(
              _sortStrategy == 0
                  ? Icons.list
                  : (_sortStrategy == 1 ? Icons.sort_by_alpha : Icons.filter_list),
            ),
            tooltip: 'Change sorting',
            onPressed: _cycleSorting,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Add new item',
            onPressed: _addItem,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          itemCount: activeItems.length,
          itemBuilder: (context, index) {
            final item = activeItems[index];
            return Card(
              color: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey[200]!, width: 1.5),
              ),
              margin: const EdgeInsets.only(bottom: 12.0),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                title: Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    '${item.value}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                trailing: IconButton(
                  icon: Icon(
                    item.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: item.isFavorite ? Colors.red : Colors.grey[400],
                  ),
                  onPressed: () {
                    setState(() {
                      // We toggle in the source list
                      final srcItem = _items.firstWhere((element) => element.title == item.title && element.value == item.value);
                      srcItem.isFavorite = !srcItem.isFavorite;
                    });
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
