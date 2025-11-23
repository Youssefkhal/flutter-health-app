import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressEntry {
  final DateTime date;
  final double weight;

  ProgressEntry({required this.date, required this.weight});

  factory ProgressEntry.fromJson(Map<String, dynamic> json) {
    return ProgressEntry(
      date: DateTime.parse(json['date']),
      weight: json['weight'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'weight': weight,
    };
  }
}

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  _ProgressScreenState createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final List<ProgressEntry> _progressEntries = [];
  static const String _progressEntriesKey = 'progress_entries';

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final progressData = prefs.getStringList(_progressEntriesKey) ?? [];
    setState(() {
      _progressEntries.clear();
      for (final entryData in progressData) {
        _progressEntries.add(ProgressEntry.fromJson(jsonDecode(entryData)));
      }
      _progressEntries.sort((a, b) => a.date.compareTo(b.date));
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final progressData = _progressEntries.map((entry) => jsonEncode(entry.toJson())).toList();
    await prefs.setStringList(_progressEntriesKey, progressData);
  }

  Future<void> _addProgressEntry() async {
    final weightController = TextEditingController();
    final weight = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Progress'),
        content: TextField(
          controller: weightController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final weight = double.tryParse(weightController.text);
              if (weight != null) {
                Navigator.of(context).pop(weight);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (weight != null) {
      setState(() {
        _progressEntries.add(ProgressEntry(date: DateTime.now(), weight: weight));
        _progressEntries.sort((a, b) => a.date.compareTo(b.date));
      });
      await _saveProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Tracker'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: _progressEntries.isEmpty
          ? const Center(
              child: Text('No progress yet. Add your first entry!'),
            )
          : Column(
              children: [
                if (_progressEntries.length > 1) _buildChart(),
                Expanded(
                  child: ListView.builder(
                    itemCount: _progressEntries.length,
                    itemBuilder: (context, index) {
                      final entry = _progressEntries[index];
                      return ListTile(
                        title: Text('${entry.weight} kg'),
                        subtitle: Text(entry.date.toString().substring(0, 10)),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addProgressEntry,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: _progressEntries
                      .asMap()
                      .entries
                      .map((e) => FlSpot(e.key.toDouble(), e.value.weight))
                      .toList(),
                  isCurved: true,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: false),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

