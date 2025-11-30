import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/cubit/todo_cubit.dart';
import '../../data/models/todo_item.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({Key? key}) : super(key: key);

  Map<String, int> _categoryCounts(List<TodoItem> items) {
    final map = <String, int>{};
    for (final i in items) {
      map[i.category] = (map[i.category] ?? 0) + 1;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: BlocBuilder<TodoCubit, TodoState>(
          builder: (context, state) {
            final items = state.items;
            final total = items.length;
            final completed = items.where((i) => i.completed).length;
            final pending = total - completed;
            final byCategory = _categoryCounts(items);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _statColumn('Total', total.toString(), context),
                        _statColumn('Completed', completed.toString(), context),
                        _statColumn('Pending', pending.toString(), context),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'By Category',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: byCategory.entries.map((e) {
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 0,
                        ),
                        leading: CircleAvatar(child: Text(e.key[0])),
                        title: Text(e.key),
                        trailing: Text(e.value.toString()),
                      );
                    }).toList(),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _statColumn(String label, String value, BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
