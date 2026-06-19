import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() =>
      _MenuManagementScreenState();
}

class _MenuManagementScreenState
    extends State<MenuManagementScreen> {

  final nameController =
  TextEditingController();

  final priceController =
  TextEditingController();

  final ImagePicker picker =
  ImagePicker();

  File? selectedImage;

  String imageBase64 = "";

  bool isUploading = false;

  Future<void> pickImage() async {

    final XFile? image =
    await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (image == null) return;

    final bytes =
    await File(image.path)
        .readAsBytes();

    imageBase64 =
        base64Encode(bytes);

    setState(() {
      selectedImage =
          File(image.path);
    });
  }

  Future<void> addFood() async {

    if (nameController.text.isEmpty ||
        priceController.text.isEmpty) {
      return;
    }

    try {

      setState(() {
        isUploading = true;
      });

      await FirebaseFirestore.instance
          .collection("menu")
          .add({

        "name":
        nameController.text.trim(),

        "price":
        int.parse(
          priceController.text,
        ),

        "imageBase64":
        imageBase64,
      });

      nameController.clear();
      priceController.clear();

      imageBase64 = "";

      selectedImage = null;

      setState(() {
        isUploading = false;
      });

    } catch (e) {

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content:
          Text(e.toString()),
        ),
      );
    }
  }

  Future<void> deleteFood(
      String id,
      ) async {

    await FirebaseFirestore.instance
        .collection("menu")
        .doc(id)
        .delete();
  }
  Future<void> editFood(
      DocumentSnapshot food,
      ) async {

    final editNameController =
    TextEditingController(
      text: food["name"],
    );

    final editPriceController =
    TextEditingController(
      text:
      food["price"].toString(),
    );

    await showDialog(
      context: context,
      builder: (_) {

        return AlertDialog(

          title: const Text(
            "Edit Food",
          ),

          content: Column(
            mainAxisSize:
            MainAxisSize.min,

            children: [

              TextField(
                controller:
                editNameController,
                decoration:
                const InputDecoration(
                  labelText:
                  "Food Name",
                ),
              ),

              const SizedBox(
                height: 10,
              ),

              TextField(
                controller:
                editPriceController,
                keyboardType:
                TextInputType.number,
                decoration:
                const InputDecoration(
                  labelText:
                  "Price",
                ),
              ),
            ],
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(
                    context);
              },
              child:
              const Text("Cancel"),
            ),

            ElevatedButton(
              onPressed:
                  () async {

                await FirebaseFirestore
                    .instance
                    .collection("menu")
                    .doc(food.id)
                    .update({

                  "name":
                  editNameController
                      .text
                      .trim(),

                  "price":
                  int.parse(
                    editPriceController
                        .text,
                  ),
                });

                if (!mounted) return;

                Navigator.pop(
                    context);
              },
              child:
              const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(
      BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(
          0xffF5F7FB),

      appBar: AppBar(
        backgroundColor:
        Colors.orange,

        title: const Text(
          "Menu Management",
          style: TextStyle(
            color:
            Colors.white,
          ),
        ),
      ),

      body: Column(

          children: [

      Padding(
      padding:
      const EdgeInsets.all(
          15),

      child: Container(

        padding:
        const EdgeInsets.all(
            15),

        decoration:
        BoxDecoration(

          color: Colors.white,

          borderRadius:
          BorderRadius.circular(
              20),

          boxShadow: [
            BoxShadow(
              color: Colors
                  .grey.shade200,
              blurRadius: 10,
            ),
          ],
        ),

        child: Column(

          children: [

            TextField(
              controller:
              nameController,

              decoration:
              const InputDecoration(
                labelText:
                "Food Name",
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            TextField(
              controller:
              priceController,

              keyboardType:
              TextInputType.number,

              decoration:
              const InputDecoration(
                labelText:
                "Price",
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            GestureDetector(
              onTap:
              pickImage,

              child:
              Container(

                height: 120,

                width:
                double.infinity,

                decoration:
                BoxDecoration(
                  border:
                  Border.all(
                    color:
                    Colors.orange,
                  ),
                  borderRadius:
                  BorderRadius.circular(
                      15),
                ),

                child:
                selectedImage ==
                    null

                    ? const Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [

                    Icon(
                      Icons.image,
                      size: 40,
                    ),

                    Text(
                      "Select Food Image",
                    ),
                  ],
                )

                    : ClipRRect(
                  borderRadius:
                  BorderRadius.circular(
                      15),

                  child:
                  Image.file(
                    selectedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 15,
            ),

            SizedBox(
              width:
              double.infinity,

              child:
              ElevatedButton(

                onPressed:
                isUploading
                    ? null
                    : addFood,

                style:
                ElevatedButton.styleFrom(
                  backgroundColor:
                  Colors.orange,
                ),

                child:
                isUploading

                    ? const CircularProgressIndicator(
                  color:
                  Colors.white,
                )

                    : const Text(
                  "ADD FOOD",
                  style:
                  TextStyle(
                    color:
                    Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection("menu")
                    .snapshots(),
                builder: (context, snapshot) {

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child:
                      CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No Food Added Yet",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    );
                  }

                  final foods =
                      snapshot.data!.docs;

                  return ListView.builder(
                    padding:
                    const EdgeInsets.all(12),
                    itemCount:
                    foods.length,
                    itemBuilder:
                        (context, index) {

                      final food =
                      foods[index];

                      final data =
                      food.data()
                      as Map<String, dynamic>;

                      return Card(
                        elevation: 3,
                        margin:
                        const EdgeInsets.only(
                          bottom: 12,
                        ),
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              18),
                        ),
                        child: Padding(
                          padding:
                          const EdgeInsets.all(
                              12),
                          child: Row(
                            children: [

                              Container(
                                height: 80,
                                width: 80,
                                decoration:
                                BoxDecoration(
                                  borderRadius:
                                  BorderRadius.circular(
                                      15),
                                  color: Colors
                                      .grey.shade100,
                                ),

                                child:
                                data["imageBase64"] !=
                                    null &&
                                    data["imageBase64"]
                                        .toString()
                                        .isNotEmpty

                                    ? ClipRRect(
                                  borderRadius:
                                  BorderRadius.circular(
                                      15),
                                  child:
                                  Image.memory(
                                    base64Decode(
                                      data["imageBase64"],
                                    ),
                                    fit: BoxFit
                                        .cover,
                                  ),
                                )

                                    : const Icon(
                                  Icons.fastfood,
                                  size: 40,
                                  color:
                                  Colors.orange,
                                ),
                              ),

                              const SizedBox(
                                width: 12,
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                                  children: [

                                    Text(
                                      data["name"] ??
                                          "",
                                      style:
                                      const TextStyle(
                                        fontSize:
                                        18,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 5,
                                    ),

                                    Text(
                                      "Rs ${data["price"]}",
                                      style:
                                      const TextStyle(
                                        color:
                                        Colors.green,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              IconButton(
                                icon:
                                const Icon(
                                  Icons.edit,
                                  color:
                                  Colors.blue,
                                ),
                                onPressed: () {
                                  editFood(food);
                                },
                              ),

                              IconButton(
                                icon:
                                const Icon(
                                  Icons.delete,
                                  color:
                                  Colors.red,
                                ),
                                onPressed: () async {
                                  await deleteFood(
                                    food.id,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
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