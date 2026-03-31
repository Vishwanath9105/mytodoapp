import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:todo_firebase_yt/feature/authentication/data/auth_repository.dart';
import 'package:todo_firebase_yt/feature/task_managment/data/firestore_repository.dart';
import 'package:todo_firebase_yt/feature/task_managment/presentation/widgets/firestore_controller.dart';
import 'package:todo_firebase_yt/utilis/appstyles.dart';
import 'package:todo_firebase_yt/utilis/size_config.dart';
import '../../domain/task.dart';
import 'package:intl/intl.dart';

String formattedDate(String date) {
  DateTime dateTime = DateTime.parse(date);
  return DateFormat('dd-MM-yyyy').format(dateTime);
}

class TaskItem extends ConsumerStatefulWidget {
  const TaskItem(this.task, {super.key});
  final Task task;

  @override
  ConsumerState createState() => _TaskItemState();
}

class _TaskItemState extends ConsumerState<TaskItem> {

  void _deleteTask(String taskId) {
    final userId = ref.watch(currentUserProvider)!.uid;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Are you sure", style: AppStyles.titleTextStyle),
        icon: const Icon(Icons.delete, size: 60, color: Colors.red),
        content: const Text('Tap to delete the task!'),
        actions: [
          ElevatedButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: AppStyles.normalTextStyle),
          ),
          ElevatedButton(
            onPressed: () async {
              await ref
                  .read(firestoreControllerProvider.notifier)
                  .deleteTask(userId: userId, taskId: taskId);

              if (mounted) context.pop();
            },
            child: Text('Delete', style: AppStyles.normalTextStyle),
          ),
        ],
      ),
    );
  }

  void _updateTask() {
    TextEditingController titleController =
        TextEditingController(text: widget.task.title);
    TextEditingController descriptionController =
        TextEditingController(text: widget.task.description);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.edit, color: Colors.green),
        title: Text('Update Task', style: AppStyles.normalTextStyle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => context.pop(),
            child: Text('Cancel', style: AppStyles.normalTextStyle),
          ),
          ElevatedButton(
            onPressed: () {
              final userId = ref.read(currentUserProvider)!.uid;

              final newTask = Task(
                title: titleController.text,
                description: descriptionController.text,
                priority: widget.task.priority,
                id: widget.task.id,
                isComplete: widget.task.isComplete,
                date: DateTime.now().toString(),
              );

              ref.read(firestoreControllerProvider.notifier).updateTask(
                    task: newTask,
                    userId: userId,
                    taskId: widget.task.id,
                  );

              context.pop();
            },
            child: Text('Update', style: AppStyles.normalTextStyle),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    return Container(
      margin: const EdgeInsets.all(18),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.black,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// LEFT SIDE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.task.title,
                  style: AppStyles.headingTextStyle.copyWith(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),

                SizedBox(height: SizeConfig.getProportionateHeight(10)),

                Text(
                  widget.task.description,
                  style: AppStyles.normalTextStyle.copyWith(
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                SizedBox(height: SizeConfig.getProportionateHeight(20)),

                /// PRIORITY + DATE ROW
                Row(
                  children: [
                    /// PRIORITY
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.deepOrange,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        widget.task.priority.toUpperCase(),
                        style: AppStyles.normalTextStyle.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),

                    SizedBox(width: 10),

                    /// DATE
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month,
                              color: Colors.black,
                              size: 18,
                            ),
                            SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                formattedDate(widget.task.date),
                                style: AppStyles.normalTextStyle.copyWith(
                                  color: Colors.white,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(width: 10),

          /// RIGHT SIDE (NO Flexible here)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// CHECKBOX
              Transform.scale(
                scale: 1.4,
                child: Checkbox(
                  value: widget.task.isComplete,
                  onChanged: (value) {
                    if (value == null) return;

                    final userId = ref.watch(currentUserProvider)!.uid;

                    ref.read(firestoreRepositoryProvider).updateTaskCompletion(
                          userId: userId,
                          taskId: widget.task.id,
                          isComplete: value,
                        );
                  },
                ),
              ),

              SizedBox(height: 8),

              /// EDIT
              GestureDetector(
                onTap: _updateTask,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.pink,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.edit, color: Colors.white),
                ),
              ),

              SizedBox(height: 8),

              /// DELETE
              GestureDetector(
                onTap: () => _deleteTask(widget.task.id),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}