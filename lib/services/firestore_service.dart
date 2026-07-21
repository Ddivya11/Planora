import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';

class FirestoreService {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get tasks => FirebaseFirestore
      .instance
      .collection('users')
      .doc(uid)
      .collection('tasks');

  Future<void> addTask({
    required String title,
    required String description,
    required String category,
    required String priority,
    DateTime? dueDate,
  }) async {
    await tasks.add({
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
      'isCompleted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<TaskModel>> getTasks() {
    return tasks
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TaskModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> deleteTask(String id) async {
    await tasks.doc(id).delete();
  }

  Future<void> toggleTask(String id, bool completed) async {
    await tasks.doc(id).update({'isCompleted': !completed});
  }
}
