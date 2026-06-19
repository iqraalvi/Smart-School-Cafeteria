import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() =>
      _ReportsScreenState();
}

class _ReportsScreenState
    extends State<ReportsScreen> {

  int totalStudents = 0;
  int totalOrders = 0;
  int monthOrders = 0;
  int revenue = 0;

  String topFood = "N/A";
  int topFoodCount = 0;

  String monthTopFood = "N/A";
  int monthTopFoodCount = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {

    try {

      final studentsSnapshot =
      await FirebaseFirestore.instance
          .collection("students")
          .get();

      final ordersSnapshot =
      await FirebaseFirestore.instance
          .collection("orders")
          .get();

      totalStudents =
          studentsSnapshot.docs.length;

      totalOrders =
          ordersSnapshot.docs.length;

      final now = DateTime.now();

      Map<String, int> foodCount = {};

      Map<String, int>
      monthlyFoodCount = {};

      for (var doc
      in ordersSnapshot.docs) {

        final data = doc.data();

        revenue +=
        ((data["totalPrice"] ?? 0)
        as int);

        final createdAt =
        data["createdAt"];

        bool isCurrentMonth =
        false;

        if (createdAt != null) {

          final date =
          createdAt.toDate();

          if (date.month ==
              now.month &&
              date.year ==
                  now.year) {

            monthOrders++;

            isCurrentMonth =
            true;
          }
        }

        final items =
            data["items"] ?? [];

        for (var item
        in items) {

          String foodName = "";

          if (item is String) {

            foodName = item;
          } else if (item is Map) {

            foodName =
                item["name"] ?? "";
          }

          if (foodName.isEmpty)
            continue;

          foodCount[foodName] =
              (foodCount[
              foodName] ??
                  0) +
                  1;

          if (isCurrentMonth) {

            monthlyFoodCount[
            foodName] =
                (monthlyFoodCount[
                foodName] ??
                    0) +
                    1;
          }
        }
      }
      foodCount.forEach(
            (food, count) {

          if (count >
              topFoodCount) {

            topFoodCount =
                count;

            topFood =
                food;
          }
        },
      );

      monthlyFoodCount.forEach(
            (food, count) {

          if (count >
              monthTopFoodCount) {

            monthTopFoodCount =
                count;

            monthTopFood =
                food;
          }
        },
      );

      if (mounted) {

        setState(() {

          isLoading = false;
        });
      }

    } catch (e) {

      debugPrint(
        e.toString(),
      );
    }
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
        Colors.deepPurple,

        title: const Text(
          "Reports Dashboard",
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),

      body:
      isLoading

          ? const Center(
        child:
        CircularProgressIndicator(),
      )

          : SingleChildScrollView(

        padding:
        const EdgeInsets.all(
            15),

        child: Column(

          children: [

        Row(

        children: [

        Expanded(
        child: reportCard(
          "Students",
          totalStudents
              .toString(),
          Icons.people,
          Colors.blue,
        ),
      ),

      const SizedBox(
          width: 12),

      Expanded(
        child: reportCard(
          "Orders",
          totalOrders
              .toString(),
          Icons.shopping_bag,
          Colors.orange,
        ),
      ),
      ],
    ),

    const SizedBox(
    height: 12),

    Row(

    children: [

    Expanded(
    child: reportCard(
    "This Month",
    monthOrders
        .toString(),
    Icons.calendar_month,
    Colors.green,
    ),
    ),

    const SizedBox(
    width: 12),

    Expanded(
    child: reportCard(
    "Revenue",
    "Rs $revenue",
    Icons.payments,
    Colors.purple,
    ),
    ),
    ],
    ),

    const SizedBox(
    height: 20),

    Container(

    width:
    double.infinity,

    padding:
    const EdgeInsets.all(
    20),

    decoration:
    BoxDecoration(

    color:
    Colors.white,

    borderRadius:
    BorderRadius.circular(
    20),

    boxShadow: [

    BoxShadow(
    color: Colors
        .grey
        .shade200,
    blurRadius: 10,
    ),
    ],
    ),

    child: Column(

    children: [

    const Icon(
    Icons.emoji_events,
    color:
    Colors.amber,
    size: 60,
    ),

    const SizedBox(
    height: 10),

    const Text(
    "Most Ordered Food",
    style: TextStyle(
    fontSize: 18,
    fontWeight:
    FontWeight.bold,
    ),
    ),

    const SizedBox(
    height: 10),

    Text(
    topFood,
    style:
    const TextStyle(
    fontSize: 28,
    fontWeight:
    FontWeight.bold,
    color:
    Colors.deepPurple,
    ),
    ),

    Text(
    "$topFoodCount Orders",
    ),
    ],
    ),
    ),
            const SizedBox(
                height: 20),

            Container(

              width:
              double.infinity,

              padding:
              const EdgeInsets.all(
                  20),

              decoration:
              BoxDecoration(

                color:
                Colors.white,

                borderRadius:
                BorderRadius.circular(
                    20),

                boxShadow: [

                  BoxShadow(
                    color: Colors
                        .grey
                        .shade200,
                    blurRadius: 10,
                  ),
                ],
              ),

              child: Column(

                children: [

                  const Icon(
                    Icons.local_fire_department,
                    color: Colors.red,
                    size: 60,
                  ),

                  const SizedBox(
                      height: 10),

                  const Text(
                    "This Month Favourite",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  Text(

                    monthTopFood,

                    style:
                    const TextStyle(

                      fontSize: 28,

                      fontWeight:
                      FontWeight.bold,

                      color:
                      Colors.red,
                    ),
                  ),

                  Text(
                    "$monthTopFoodCount Orders",
                  ),
                ],
              ),
            ),

            const SizedBox(
                height: 20),

            Container(

              width:
              double.infinity,

              padding:
              const EdgeInsets.all(
                  20),

              decoration:
              BoxDecoration(

                color:
                Colors.white,

                borderRadius:
                BorderRadius.circular(
                    20),

                boxShadow: [

                  BoxShadow(
                    color: Colors
                        .grey
                        .shade200,
                    blurRadius: 10,
                  ),
                ],
              ),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const Text(

                    "Today's Menu",

                    style: TextStyle(

                      fontSize: 20,

                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                      height: 15),

                  StreamBuilder<
                      QuerySnapshot>(

                    stream:
                    FirebaseFirestore
                        .instance
                        .collection(
                        "menu")
                        .snapshots(),

                    builder:
                        (context,
                        snapshot) {

                      if (!snapshot
                          .hasData) {

                        return const Center(
                          child:
                          CircularProgressIndicator(),
                        );
                      }

                      final menu =
                          snapshot
                              .data!
                              .docs;

                      return ListView
                          .builder(

                        shrinkWrap:
                        true,

                        physics:
                        const NeverScrollableScrollPhysics(),

                        itemCount:
                        menu.length,

                        itemBuilder:
                            (context,
                            index) {

                          final item =
                          menu[index];

                          return ListTile(

                            leading:
                            const CircleAvatar(

                              backgroundColor:
                              Colors.deepPurple,

                              child: Icon(
                                Icons.fastfood,
                                color:
                                Colors.white,
                              ),
                            ),

                            title: Text(
                              item["name"] ??
                                  "",
                            ),

                            trailing:
                            Text(

                              "Rs ${item["price"] ?? 0}",

                              style:
                              const TextStyle(

                                color:
                                Colors.green,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(
                height: 20),
          ],
        ),
      ),
    );
  }

  Widget reportCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {

    return Container(

      height: 130,

      decoration:
      BoxDecoration(

        color: color,

        borderRadius:
        BorderRadius.circular(
            20),
      ),

      child: Column(

        mainAxisAlignment:
        MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            color: Colors.white,
            size: 35,
          ),

          const SizedBox(
              height: 10),

          Text(

            value,

            textAlign:
            TextAlign.center,

            style:
            const TextStyle(

              color:
              Colors.white,

              fontSize: 22,

              fontWeight:
              FontWeight.bold,
            ),
          ),

          const SizedBox(
              height: 5),

          Text(

            title,

            style:
            const TextStyle(
              color:
              Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}