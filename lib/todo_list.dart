import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:todo/add_todo.dart';
import 'package:http/http.dart' as http;

class TodoList extends StatefulWidget {
  const TodoList({super.key});

  @override
  State<TodoList> createState() => _TodoListState();
}

class _TodoListState extends State<TodoList> {
  List items =[];
  bool isLoading = false;

  //get todo
  Future<void> getNotes()async{
    setState(() {
      isLoading = true;
    });
    final uri = "https://68fb141794ec960660248159.mockapi.io/todos";
    final url = Uri.parse(uri);
    final response = await http.get(url);

    final jsonList = jsonDecode(response.body) as List;

    setState(() {
      items = jsonList;
      isLoading = false;
    });

    print("Refresching");
  }


  //delete
  Future<void> deleteNote(String id) async{
    final uri = "https://68fb141794ec960660248159.mockapi.io/todos/$id";
    final url = Uri.parse(uri);
    final response = await http.delete(url);

    if(response.statusCode == 200){
      getNotes();
    }
  }


  //Navigate to add Note
  Future<void> navigateToAddNote() async{
    final route = MaterialPageRoute(builder: (context) => AddTodo(),);
    await Navigator.push(context, route);

    getNotes();
  }

  //Navigate to edit Note
  Future<void> navigateToEdite(Map item) async{
    final route = MaterialPageRoute(builder: (context) => AddTodo(todo: item,),);
    final result = await Navigator.push(context, route);
    if(result != null && result){
      getNotes();
    }
  }

  @override
  void initState() {
    getNotes();
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Notes"),centerTitle: true,),
      body: RefreshIndicator(
        onRefresh: getNotes,
        child: isLoading ?  Center(child: CircularProgressIndicator()) :ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ListTile(
              leading: CircleAvatar(
                  child: Text("${index + 1}"),
              ),
              title: Text(item['title']),
              trailing: PopupMenuButton(
                onSelected: (value) {
                  if(value == 'Edit'){
                    navigateToEdite(item);
                  }else if (value == 'Delete'){
                    deleteNote(item['id']);
                  }
                },
                itemBuilder: (context) {
                  return [
                    PopupMenuItem(value: 'Edit',child: Text("Edit")),
                    PopupMenuItem(value: 'Delete',child: Text("Delete")),
                  ];
                }
              ),
            );
          },
        ) ,
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: navigateToAddNote,
        child: Icon(Icons.add),
      ),
    );
  }
}
