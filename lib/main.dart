import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ParentPortalApp());
}

class ParentPortalApp extends StatelessWidget {
  const ParentPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parents Portal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B4332),
        useMaterial3: true,
      ),
      home: const ParentLoginScreen(),
    );
  }
}

class ParentLoginScreen extends StatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  State<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends State<ParentLoginScreen> {
  final TextEditingController _apiUrlController = TextEditingController(
    text: 'http://192.168.10.25/parent_api/get_cadet_summary.php',
  );
  final TextEditingController _collegeNoController =
      TextEditingController(text: '523');
  final TextEditingController _cnicController =
      TextEditingController(text: '21704-9452418-5');

  bool _isLoading = false;
  bool _showApiField = true;
  String? _errorMessage;

  @override
  void dispose() {
    _apiUrlController.dispose();
    _collegeNoController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  Future<void> _fetchCadetSummary() async {
    final apiUrl = _apiUrlController.text.trim();
    final collegeNo = _collegeNoController.text.trim();
    final cnic = _cnicController.text.trim();

    if (apiUrl.isEmpty) {
      setState(() {
        _errorMessage = 'Baraye meherbani API URL darj karein.';
      });
      return;
    }

    if (collegeNo.isEmpty || cnic.isEmpty) {
      setState(() {
        _errorMessage =
            'Baraye meherbani College Number aur Father CNIC dono darj karein.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final uri = Uri.parse(apiUrl).replace(queryParameters: {
        'college_no': collegeNo,
        'father_cnic': cnic,
      });

      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        setState(() {
          _errorMessage = 'Server se durust JSON jawab nahi mila.';
          _isLoading = false;
        });
        return;
      }

      if (response.statusCode == 200 && decoded['success'] == true) {
        final summaryData =
            (decoded['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};

        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CadetDashboardScreen(summaryData: summaryData),
          ),
        );
      } else {
        setState(() {
          _errorMessage = decoded['message']?.toString() ??
              'Record nahi mila ya tasdeeq nakam rahi.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'Server se rabta nahi ho saka. Laptop IP, Wi-Fi aur XAMPP check karein.\nTafseel: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parents Portal — Cadet Details'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'API URL Settings',
            icon: const Icon(Icons.link),
            onPressed: () {
              setState(() {
                _showApiField = !_showApiField;
              });
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.school,
                        size: 52, color: Color(0xFF1B4332)),
                    const SizedBox(height: 12),
                    const Text(
                      'Walidain Login (Parent Access)',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Apnay bachay ka College Number aur Father CNIC darj karein.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 20),
                    if (_showApiField) ...[
                      TextField(
                        controller: _apiUrlController,
                        decoration: const InputDecoration(
                          labelText: 'API Endpoint URL',
                          hintText:
                              'http://<LAPTOP-IP>/parent_api/get_cadet_summary.php',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.dns),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextField(
                      controller: _collegeNoController,
                      decoration: const InputDecoration(
                        labelText: 'College Number',
                        hintText: 'e.g. 523',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _cnicController,
                      decoration: const InputDecoration(
                        labelText: 'Father CNIC',
                        hintText: 'e.g. 21704-9452418-5',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red.shade800),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: _isLoading ? null : _fetchCadetSummary,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.search),
                      label: Text(_isLoading
                          ? 'Data aa raha hai...'
                          : 'Mukamal Detail Dekhein'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CadetDashboardScreen extends StatelessWidget {
  final Map<String, dynamic> summaryData;

  const CadetDashboardScreen({super.key, required this.summaryData});

  @override
  Widget build(BuildContext context) {
    final profile = (summaryData['profile'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final examsByClass =
        (summaryData['exams_by_class'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final petRecords = (summaryData['pet_records'] as List<dynamic>?) ?? [];
    final games =
        (summaryData['games'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final discipline = (summaryData['discipline'] as Map<String, dynamic>?) ??
        <String, dynamic>{};

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${profile['cadet_name'] ?? 'Cadet'} (${profile['college_no'] ?? ''})',
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(icon: Icon(Icons.menu_book), text: 'Exams'),
              Tab(icon: Icon(Icons.directions_run), text: 'PET Record'),
              Tab(icon: Icon(Icons.sports_soccer), text: 'Games'),
              Tab(icon: Icon(Icons.gavel), text: 'Discipline / ED'),
            ],
          ),
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFA5D6A7)),
              ),
              child: Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  Text('Name: ${profile['cadet_name'] ?? '-'}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('Father: ${profile['father_name'] ?? '-'}'),
                  Text('Class: ${profile['class'] ?? '-'}'),
                  Text('House: ${profile['house'] ?? '-'}'),
                  Text('Status: ${profile['status'] ?? '-'}'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ExamsClassNavigator(examsByClass: examsByClass),
                  _PetTab(petRecords: petRecords),
                  _GamesTab(games: games),
                  _DisciplineTab(discipline: discipline),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExamsClassNavigator extends StatelessWidget {
  final Map<String, dynamic> examsByClass;

  const _ExamsClassNavigator({required this.examsByClass});

  static const List<String> _classTabs = [
    '8th',
    '9th',
    '10th',
    '1st Year',
    '2nd Year',
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _classTabs.length,
      child: Column(
        children: [
          Container(
            color: const Color(0xFFF1F8E9),
            child: const TabBar(
              isScrollable: true,
              labelColor: Color(0xFF1B4332),
              indicatorColor: Color(0xFF1B4332),
              tabs: [
                Tab(text: 'Class 8th'),
                Tab(text: 'Class 9th'),
                Tab(text: 'Class 10th'),
                Tab(text: '1st Year (11th)'),
                Tab(text: '2nd Year (12th)'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: _classTabs.map((className) {
                final list =
                    (examsByClass[className] as List<dynamic>?) ?? <dynamic>[];
                return _ClassExamResultsList(
                  className: className,
                  termResults: list,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassExamResultsList extends StatelessWidget {
  final String className;
  final List<dynamic> termResults;

  const _ClassExamResultsList({
    required this.className,
    required this.termResults,
  });

  @override
  Widget build(BuildContext context) {
    if (termResults.isEmpty) {
      return Center(
        child: Text('Class $className ka koi exam record mawjood nahi hai.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: termResults.length,
      itemBuilder: (context, index) {
        final item = termResults[index] as Map<String, dynamic>;
        final subjects = item['subjects'] as Map<String, dynamic>?;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item['exam_type'] ?? 'Term'}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B4332),
                      ),
                    ),
                    Text(
                      'Session: ${item['academic_session'] ?? '-'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SummaryChip(
                      label: 'Marks',
                      value:
                          '${item['obtained_marks'] ?? '-'} / ${item['total_marks'] ?? '-'}',
                      bgColor: Colors.blue.shade50,
                      textColor: Colors.blue.shade900,
                    ),
                    _SummaryChip(
                      label: 'Percentage',
                      value: '${item['percentage'] ?? '-'}%',
                      bgColor: Colors.teal.shade50,
                      textColor: Colors.teal.shade900,
                    ),
                    _SummaryChip(
                      label: 'Grade',
                      value: '${item['grade'] ?? '-'}',
                      bgColor: Colors.green.shade50,
                      textColor: Colors.green.shade900,
                    ),
                    _SummaryChip(
                      label: 'Class Position',
                      value: '${item['class_position'] ?? '-'}',
                      bgColor: Colors.amber.shade100,
                      textColor: Colors.brown.shade900,
                    ),
                  ],
                ),
                if (subjects != null && subjects.isNotEmpty) ...[
                  const Divider(height: 22),
                  const Text(
                    'Subject-wise Marks',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ...subjects.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(e.key.toString()),
                          Text(
                            e.value.toString(),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (item['remarks'] != null &&
                    item['remarks'].toString().trim().isNotEmpty) ...[
                  const Divider(height: 18),
                  Text(
                    'Remarks: ${item['remarks']}',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;
  final Color textColor;

  const _SummaryChip({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _PetTab extends StatelessWidget {
  final List<dynamic> petRecords;
  const _PetTab({required this.petRecords});

  @override
  Widget build(BuildContext context) {
    if (petRecords.isEmpty) {
      return const Center(
          child: Text('Is cadet ka PET record mawjood nahi hai.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: petRecords.length,
      itemBuilder: (context, index) {
        final pet = petRecords[index] as Map<String, dynamic>;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              'Class: ${pet['class'] ?? '-'}  |  Date: ${pet['record_date'] ?? '-'}  |  Marks: ${pet['total_marks'] ?? '-'}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Half Mile: ${pet['half_miles'] ?? '-'}  •  Chin-ups: ${pet['chin_ups'] ?? '-'}  •  Push-ups: ${pet['push_ups'] ?? '-'}\nRemarks: ${pet['remarks'] ?? '-'}',
            ),
          ),
        );
      },
    );
  }
}

class _GamesTab extends StatelessWidget {
  final Map<String, dynamic> games;
  const _GamesTab({required this.games});

  @override
  Widget build(BuildContext context) {
    final teams = (games['teams'] as List<dynamic>?) ?? [];
    final achievements = (games['achievements'] as List<dynamic>?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          child: ListTile(
            title: const Text('Games & Sports Info',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Game: ${games['game'] ?? '-'}\nPrimary Sport: ${games['primary_sport'] ?? '-'}\nSecondary Sport: ${games['secondary_sport'] ?? '-'}',
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text('Teams',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        if (teams.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Koi team record nahi mila.'),
          )
        else
          ...teams.map((t) {
            final team = t as Map<String, dynamic>;
            return Card(
              child: ListTile(
                title: Text(team['team_name']?.toString() ?? 'Team'),
                subtitle: Text(
                  'Sport: ${team['sport_name'] ?? '-'}  |  Position: ${team['position'] ?? '-'}  |  Status: ${team['player_status'] ?? '-'}',
                ),
              ),
            );
          }),
        const SizedBox(height: 10),
        const Text('Achievements',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        if (achievements.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Koi achievement record nahi mila.'),
          )
        else
          ...achievements.map((a) {
            final ach = a as Map<String, dynamic>;
            return Card(
              child: ListTile(
                title: Text(ach['title']?.toString() ?? 'Achievement'),
                subtitle: Text(
                  'Date: ${ach['achievement_date'] ?? '-'}  |  Level: ${ach['level'] ?? '-'}  |  By: ${ach['orgnized_by'] ?? '-'}\n${ach['remarks'] ?? ''}',
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _DisciplineTab extends StatelessWidget {
  final Map<String, dynamic> discipline;
  const _DisciplineTab({required this.discipline});

  @override
  Widget build(BuildContext context) {
    final records = (discipline['records'] as List<dynamic>?) ?? [];
    final warnings = (discipline['warnings'] as List<dynamic>?) ?? [];

    if (records.isEmpty && warnings.isEmpty) {
      return const Center(
        child:
            Text('Koi discipline, punishment ya ED record mawjood nahi hai.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Punishments / ED & Discipline Record',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ...records.map((r) {
          final row = r as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: Text(
                '${row['offence'] ?? 'Offence'} (${row['offence_date'] ?? '-'})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                'Class: ${row['class'] ?? '-'}  |  Punishment / ED: ${row['punishment'] ?? '-'}\nAdjutant Remarks: ${row['adjutant_remarks'] ?? '-'}',
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        if (warnings.isNotEmpty) ...[
          const Text('Warnings',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          ...warnings.map((w) {
            final row = w as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  '${row['warning_type'] ?? 'Warning'} (${row['issue_date'] ?? '-'})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Reason: ${row['reason'] ?? '-'}\nAction: ${row['action_taken'] ?? '-'}',
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}
