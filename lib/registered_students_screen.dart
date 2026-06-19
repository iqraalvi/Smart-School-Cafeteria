import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_student_screen.dart';
class RegisteredStudentsScreen
    extends StatefulWidget {

  const RegisteredStudentsScreen({
    super.key,
  });

  @override
  State<RegisteredStudentsScreen>
  createState() =>
      _RegisteredStudentsScreenState();
}
class _RegisteredStudentsScreenState
    extends State<RegisteredStudentsScreen> {

  String searchText = '';

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        backgroundColor:
        Colors.blue,
        title: const Text(
          "Students",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body: Column(

        children: [

          Padding(

            padding:
            const EdgeInsets.all(15),

            child: TextField(

              onChanged: (value) {

                setState(() {

                  searchText =
                      value.toLowerCase();
                });
              },

              decoration:
              InputDecoration(

                hintText:
                "Search Student",

                prefixIcon:
                const Icon(
                  Icons.search,
                ),

                border:
                OutlineInputBorder(
                  borderRadius:
                  BorderRadius.circular(
                    15,
                  ),
                ),
              ),
            ),
          ),

          Expanded(

            child: StreamBuilder(

              stream:
              FirebaseFirestore.instance
                  .collection(
                "students",
              )
                  .snapshots(),

              builder:
                  (context, snapshot) {

                if (!snapshot.hasData) {

                  return const Center(
                    child:
                    CircularProgressIndicator(),
                  );
                }

                final students =
                    snapshot.data!.docs;

                final filtered =
                students.where((e) {

                  return e['name']
                      .toString()
                      .toLowerCase()
                      .contains(
                    searchText,
                  );

                }).toList();

                return ListView.builder(

                  itemCount:
                  filtered.length,

                  itemBuilder:
                      (context, index) {

                    final data =
                    filtered[index];

                    return Card(

                      margin:
                      const EdgeInsets.all(
                        10,
                      ),

                      child: ListTile(

                        leading:
                        CircleAvatar(

                          backgroundImage:
                          MemoryImage(

                            base64Decode(
                              data[
                              'imageBase64'],
                            ),
                          ),
                        ),

                        title:
                        Text(
                          data['name'],
                        ),

                        subtitle:
                        Text(
                          data['className'],
                        ),

                        trailing: SizedBox(
                          width: 100,
                          child: Row(

                          mainAxisSize:
                          MainAxisSize.min,

                          children: [

                            IconButton(

                              icon:
                              const Icon(
                                Icons.edit,
                                color:
                                Colors.blue,
                              ),

                              onPressed: () {

                                Navigator.push(

                                  context,

                                  MaterialPageRoute(

                                    builder: (_) =>
                                        EditStudentScreen(

                                          studentId:
                                          data.id,

                                          name:
                                          data['name'],

                                          className:
                                          data[
                                          'className'],

                                          rollNo:
                                          data[
                                          'rollNo'],
                                        ),
                                  ),
                                );
                              },
                            ),

                            IconButton(

                              icon:
                              const Icon(
                                Icons.delete,
                                color:
                                Colors.red,
                              ),

                              onPressed:
                                  () async {

                                await FirebaseFirestore
                                    .instance
                                    .collection(
                                    "students")
                                    .doc(
                                    data.id)
                                    .delete();
                              },
                            ),
                          ],
                        ),
                      ),
                      ));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}