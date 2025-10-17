import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Todo List',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TodoListScreen(),
    );
  }
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final TextEditingController _taskController = TextEditingController();
  final CollectionReference _todos =
  FirebaseFirestore.instance.collection('todos');

  Future<void> _addTask() async {
    if (_taskController.text.trim().isEmpty) return;
    await _todos.add({
      'task': _taskController.text.trim(),
      'completed': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
    _taskController.clear();
  }

  Future<void> _toggleComplete(String id, bool currentStatus) async {
    await _todos.doc(id).update({'completed': !currentStatus});
  }

  Future<void> _deleteTask(String id) async {
    await _todos.doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart To-do List"),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
          children: [
      Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _taskController,
              decoration: const InputDecoration(
                hintText: "Enter a new task",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.task_alt),
              ),
              onSubmitted: (_) => _addTask(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _addTask,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(14),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
            child: const Text("Add"),
          ),
        ],
      ),
    ),
    const Divider(height: 1),
    Expanded(
    child: StreamBuilder<QuerySnapshot>(
    stream: _todos.orderBy('createdAt', descending: true).snapshots(),
    builder: (context, snapshot) {
    if (snapshot.hasError) {
    return const Center(child: Text("Something went wrong"));
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
    return const Center(child: CircularProgressIndicator());
    }

    final tasks = snapshot.data!.docs;

    if (tasks.isEmpty) {
    return const Center(
    child: Text("No tasks yet. Add one!"),
    );
    }

    return ListView.builder(
    itemCount: tasks.length,
    itemBuilder: (context, index) {
    final task = tasks[index];
    final taskId = task.id;
    final data = task.data() as Map<String, dynamic>;

    return Card(
    margin: const EdgeInsets.
