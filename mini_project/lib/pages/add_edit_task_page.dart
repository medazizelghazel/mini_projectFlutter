import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';

class AddEditTaskPage extends StatefulWidget {
  final Task? task;
  const AddEditTaskPage({Key? key, this.task}) : super(key: key);

  @override
  State<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends State<AddEditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final ApiService api = ApiService();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  String _status = 'TODO';
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task?.title ?? '');
    _descController = TextEditingController(text: widget.task?.description ?? '');
    _status = widget.task?.status ?? 'TODO';
    _dueDate = widget.task?.dueDate;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final task = Task(
      id: widget.task?.id,
      title: _titleController.text,
      description: _descController.text,
      dueDate: _dueDate,
      status: _status,
    );
    if (widget.task == null) {
      await api.createTask(task);
    } else {
      await api.updateTask(widget.task!.id!, task);
    }
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dueDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _dueDate != null ? DateFormat.yMd().format(_dueDate!) : 'No date';
    return Scaffold(
      appBar: AppBar(title: Text(widget.task == null ? 'Add Task' : 'Edit Task')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text('Due: $dateText'),
                  const SizedBox(width: 10),
                  ElevatedButton(onPressed: _pickDate, child: const Text('Pick')),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _status,
                items: ['TODO', 'IN_PROGRESS', 'DONE'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _status = v ?? 'TODO'),
                decoration: const InputDecoration(labelText: 'Status'),
              ),
              const SizedBox(height: 18),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
