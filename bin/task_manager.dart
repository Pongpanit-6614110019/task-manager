import 'dart:io';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/task.dart';
import 'package:task_manager/storage.dart';

// Make main async to use await
Future<void> main(List<String> arguments) async {
  print('Welcome to Task Manager CLI!');
  await runApp();
}

Future<void> runApp() async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  // Load existing tasks
  print('\n--- Loading Tasks ---');
  final loadedTasks = await storage.loadTasks();
  for (var task in loadedTasks) {
    manager.addTask(task);
  }

  while (true) {
    print('\n--- Task Manager Menu ---');
    print('1. Show all tasks');
    print('2. Add task');
    print('3. Edit task');
    print('4. Search task by title');
    print('5. Delete task');
    print('0. Exit');
    stdout.write('Select menu: ');
    final input = stdin.readLineSync();
    if (input == '1') {
      print('\n--- Current Tasks ---');
      for (var task in manager.allTasks) {
        print(task);
      }
    } else if (input == '2') {
      stdout.write('Enter task id: ');
      final id = stdin.readLineSync() ?? '';
      stdout.write('Enter task title: ');
      final title = stdin.readLineSync() ?? '';
      stdout.write('Enter task description (optional): ');
      final desc = stdin.readLineSync() ?? '';
      stdout.write('Enter due date (yyyy-mm-dd, optional): ');
      final dueInput = stdin.readLineSync();
      DateTime? dueDate;
      if (dueInput != null && dueInput.trim().isNotEmpty) {
        try {
          dueDate = DateTime.parse(dueInput);
        } catch (e) {
          print('Invalid date format. Skipping due date.');
        }
      }
      final task = Task(
        id: id,
        title: title,
        description: desc,
        dueDate: dueDate,
      );
      final added = manager.addTask(task);
      if (added) {
        print('Task added successfully.');
        await storage.saveTasks(manager.allTasks);
      } else {
        print('Task ID already exists.');
      }
    } else if (input == '3') {
      stdout.write('Enter task id to edit: ');
      final id = stdin.readLineSync() ?? '';
      final task = manager.findTaskById(id);
      if (task == null) {
        print('Task not found.');
      } else {
        stdout.write('Enter new title (leave blank to keep current): ');
        final newTitle = stdin.readLineSync();
        if (newTitle != null && newTitle.trim().isNotEmpty) {
          task.title = newTitle;
        }
        stdout.write('Enter new description (leave blank to keep current): ');
        final desc = stdin.readLineSync();
        if (desc != null && desc.trim().isNotEmpty) {
          task.description = desc;
        }
        stdout.write(
          'Enter new due date (yyyy-mm-dd, leave blank to keep current): ',
        );
        final newDue = stdin.readLineSync();
        if (newDue != null && newDue.trim().isNotEmpty) {
          try {
            task.dueDate = DateTime.parse(newDue);
          } catch (e) {
            print('Invalid date format. Keeping old due date.');
          }
        }
        stdout.write('Is completed? (y/n, leave blank to keep current): ');
        final isComp = stdin.readLineSync();
        if (isComp != null && isComp.trim().isNotEmpty) {
          if (isComp.toLowerCase() == 'y') {
            task.isCompleted = true;
          } else if (isComp.toLowerCase() == 'n') {
            task.isCompleted = false;
          }
        }
        print('Task updated.');
        await storage.saveTasks(manager.allTasks);
      }
    } else if (input == '4') {
      stdout.write('Enter keyword to search in title: ');
      final keyword = stdin.readLineSync() ?? '';
      final found = manager.allTasks
          .where((t) => t.title.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
      if (found.isEmpty) {
        print('No tasks found with that keyword.');
      } else {
        print('Found tasks:');
        for (var t in found) {
          print(t);
        }
      }
    } else if (input == '5') {
      stdout.write('Enter task id to delete: ');
      final id = stdin.readLineSync() ?? '';
      final removed = manager.removeTask(id);
      if (removed) {
        print('Task deleted.');
        await storage.saveTasks(manager.allTasks);
      } else {
        print('Task not found.');
      }
    } else if (input == '0') {
      print('Exiting...');
      break;
    } else {
      print('Invalid menu.');
    }
  }

  print('\nTask Manager session complete!');
}
