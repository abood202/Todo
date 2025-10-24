import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AddTodo extends StatefulWidget {
  const AddTodo({super.key, this.todo});
  final Map? todo;
  @override
  State<AddTodo> createState() => _AddTodoState();
}

class _AddTodoState extends State<AddTodo> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  bool isComplete = false;

  bool isEdit = false;

  ///Create Todo
  Future<void> createNote() async{
    final uri = "https://68fb141794ec960660248159.mockapi.io/todos";
    final url = Uri.parse(uri);
    final body = {
      "title": titleController.text,
      "description": descriptionController.text,
      "completed": isComplete,
    };
    final response = await http.post(
      url,
      body:jsonEncode(body),
      headers: {
        "accept": "application/json",
        'Content-Type': 'application/json',
      }
    );

    if(response.statusCode == 201){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Note Created")));
      Navigator.pop(context);
    }else{
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Some Thing want wrong")));
    }
  }

  //Update Todo
  Future<void> updateNote() async{
    final id = widget.todo?['id'];
    final uri = "https://68fb141794ec960660248159.mockapi.io/todos/$id";
    final url = Uri.parse(uri);
    final body = {
      "title": titleController.text,
      "description": descriptionController.text,
      "completed": isComplete,
    };

    final response = await http.put(
      url,
      body: jsonEncode(body),
      headers: {
        "accept": "application/json",
        'Content-Type': 'application/json',
      },
    );

    if(response.statusCode == 200){
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Note Update")));
      Navigator.pop(context,true);
    }else{
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Some Thing want wrong")));
    }
  }

  @override
  void initState() {
    final todo = widget.todo;
    if(todo != null){
      isEdit = true;
      titleController.text = todo['title'];
      descriptionController.text = todo['description'];
      isComplete = todo['completed'];
    }
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ?"Edit Note":"Add Note"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: "Title"
                    ),
                  ),
                ),
                SizedBox(width: 40,),
                Switch(value: isComplete, onChanged: (value) {
                  setState(() {
                    isComplete = value;
                  });
                })
              ],
            ),
            TextField(
              controller: descriptionController,
              keyboardType: TextInputType.multiline,
              maxLines: 5,
              decoration: InputDecoration(
                  hintText: "Description"
              ),
            ),
            SizedBox(height: 20,),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                onPressed: isEdit ? updateNote : createNote,
                child: Text(isEdit ?"Update Note":"Add Note",style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
