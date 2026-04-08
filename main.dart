import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const HabitApp());
}

class HabitApp extends StatelessWidget {
  const HabitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const HabitHome(),
    );
  }
}

class HabitHome extends StatefulWidget {
  const HabitHome({super.key});

  @override
  State<HabitHome> createState() => _HabitHomeState();
}

class _HabitHomeState extends State<HabitHome> {
  final TextEditingController controller = TextEditingController();

  List<Map<String, dynamic>> habits = [];

  List<double> weeklyData = [0, 0, 0, 0, 0, 0, 0];

  double calculateProgress() {
    if (habits.isEmpty) return 0.0;
    int completed = habits.where((h) => h['done'] == true).length;
    return completed / habits.length;
  }

  void updateWeeklyProgress() {
    int today = DateTime.now().weekday - 1;

    setState(() {
      weeklyData[today] = calculateProgress();
    });
  }

  void addHabit() {
    if (controller.text.isEmpty) return;

    setState(() {
      habits.add({
        'title': controller.text,
        'done': false,
      });
      controller.clear();
    });
  }

  void toggleHabit(int index) {
    setState(() {
      habits[index]['done'] = !habits[index]['done'];
    });

    updateWeeklyProgress();
  }

  void deleteHabit(int index) {
    setState(() {
      habits.removeAt(index);
    });

    updateWeeklyProgress();
  }

  // 📊 GRAPH
  Widget buildBarChart() {
    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          borderData: FlBorderData(show: false),
          gridData: FlGridData(show: false),

          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      days[value.toInt()],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),

          barGroups: List.generate(7, (index) {
            return BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: weeklyData[index],
                  color: Colors.indigo,
                  width: 16,
                  borderRadius: BorderRadius.circular(6),
                )
              ],
            );
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = calculateProgress();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text("Habit Tracker"),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),

      body: SingleChildScrollView( // 🔥 FIX SCROLL
        child: Column(
          children: [
            const SizedBox(height: 20),

            const Text(
              "Today's Progress",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              "${(progress * 100).toInt()}% Completed",
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 10),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: LinearPercentIndicator(
                lineHeight: 14,
                percent: progress,
                backgroundColor: Colors.grey.shade300,
                progressColor: Colors.orange,
                barRadius: const Radius.circular(10),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Weekly Progress",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            buildBarChart(),

            const SizedBox(height: 20),

            // 🔥 INPUT BOX FIX
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: "Enter Habit",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: addHabit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 62, 198, 98),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
              child: const Text("Add Habit"),
            ),

            const SizedBox(height: 10),

            // 🔥 LIST FIX
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: habits.length,
              itemBuilder: (context, index) {
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(
                      horizontal: 15, vertical: 5),
                  child: ListTile(
                    leading: Checkbox(
                      activeColor: Colors.indigo,
                      value: habits[index]['done'],
                      onChanged: (value) => toggleHabit(index),
                    ),
                    title: Text(
                      habits[index]['title'],
                      style: TextStyle(
                        fontSize: 16,
                        decoration: habits[index]['done']
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    trailing: IconButton(
                      icon:
                          const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteHabit(index),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}