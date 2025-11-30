import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/cubit/todo_cubit.dart';
import '../../logic/cubit/theme_cubit.dart';
import '../widgets/add_edit_dialog.dart';
import '../../data/models/todo_item.dart';
import 'stats_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _listAnimController;

  @override
  void initState() {
    _listAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    super.initState();
  }

  @override
  void dispose() {
    _listAnimController.dispose();
    super.dispose();
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Gym':
        return Colors.blue.shade600;
      case 'Work':
        return Colors.orange.shade600;
      case 'School':
        return Colors.green.shade600;
      case 'Personal':
        return Colors.purple.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Gym':
        return Icons.fitness_center;
      case 'Work':
        return Icons.work;
      case 'School':
        return Icons.school;
      case 'Personal':
        return Icons.favorite;
      default:
        return Icons.note;
    }
  }

  Future<void> _showAdd(BuildContext context) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => const AddEditDialog(title: 'Add Todo'),
    );
    if (result != null) {
      await context.read<TodoCubit>().add(
        result['title'] as String,
        description: result['description'] as String?,
        category: result['category'] as String,
      );
      // small animation on add icon
      _listAnimController.forward(from: 0);
    }
  }

  Future<void> _showEdit(BuildContext context, TodoItem item) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (c) => AddEditDialog(item: item, title: 'Edit Todo'),
    );
    if (result != null) {
      await context.read<TodoCubit>().update(
        item.id,
        title: result['title'] as String,
        description: result['description'] as String?,
        category: result['category'] as String,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeCubit = context.watch<ThemeCubit>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Bloc Todo List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Statistics',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const StatsPage())),
          ),
          IconButton(
            icon: Icon(
              themeCubit.state.isDark ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: 'Toggle theme',
            onPressed: () => context.read<ThemeCubit>().toggle(),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<TodoCubit, TodoState>(
          builder: (context, state) {
            if (state.status == TodoStatus.loading ||
                state.status == TodoStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state.status == TodoStatus.error) {
              return Center(child: Text('Error: ${state.errorMessage}'));
            }

            final items = state.items;
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 72,
                      color: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.9),
                    ),
                    const SizedBox(height: 12),
                    const Text('No todos yet', style: TextStyle(fontSize: 18)),
                    const SizedBox(height: 6),
                    const Text(
                      'Tap the + button to add a task',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return AnimatedBuilder(
              animation: _listAnimController,
              builder: (context, child) {
                return ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final t = (_listAnimController.value).clamp(0.0, 1.0);
                    return Opacity(
                      opacity: 0.6 + 0.4 * t,
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                              begin: const Offset(0, 0.05),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: _listAnimController,
                                curve: Interval(0, 1, curve: Curves.easeOut),
                              ),
                            ),
                        child: _buildTodoCard(context, item),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _showAdd(context),
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildTodoCard(BuildContext context, TodoItem item) {
    final color = _categoryColor(item.category);
    final icon = _categoryIcon(item.category);

    return GestureDetector(
      onTap: () => _showEdit(context, item),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // this block of code represent checkbox Icon
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(icon, color: color, size: 18),
                  radius: 20,
                ),
                const SizedBox(height: 8),
                Transform.scale(
                  scale: 1.05,
                  child: Checkbox(
                    value: item.completed,
                    onChanged: (_) =>
                        context.read<TodoCubit>().toggleComplete(item.id),
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 12),

            // MIDDLE: text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      decoration: item.completed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  if (item.description != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        item.description!,
                        style: TextStyle(
                          color: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.color?.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.category,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _ago(item.createdAt),
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // this bloc of code represents for icon button delete and edit
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _showEdit(context, item),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  onPressed: () => context.read<TodoCubit>().delete(item.id),
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _ago(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'just now';
  }
}
