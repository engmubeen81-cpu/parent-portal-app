import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ParentPortalApp());
}

class ParentPortalApp extends StatelessWidget {
  const ParentPortalApp({super.key});

  static const Color primaryGreen = Color(0xFF1B4332);
  static const Color accentGreen = Color(0xFF2D6A4F);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cadet College Spinkai Parents Portal Access',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryGreen,
          primary: primaryGreen,
          secondary: accentGreen,
        ),
        scaffoldBackgroundColor: primaryGreen,
        useMaterial3: true,
      ),
      home: const ParentLoginScreen(),
    );
  }
}

class CollegeMonogramWidget extends StatelessWidget {
  final String apiUrl;
  final double size;

  const CollegeMonogramWidget({
    super.key,
    required this.apiUrl,
    this.size = 76,
  });

  String _buildMonogramUrl() {
    final uri = Uri.tryParse(apiUrl.trim());
    if (uri == null || uri.host.isEmpty) {
      return 'http://192.168.10.25/cadet-college/assets/uploads/Manogram.png';
    }
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    return '${uri.scheme}://${uri.host}$portPart/cadet-college/assets/uploads/Manogram.png';
  }

  @override
  Widget build(BuildContext context) {
    final monogramUrl = _buildMonogramUrl();

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD4AF37), width: 2),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          monogramUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Container(
            color: ParentPortalApp.primaryGreen,
            alignment: Alignment.center,
            child: const Icon(
              Icons.shield,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
      ),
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
        _errorMessage = 'براہِ مہربانی API URL درج کریں۔';
      });
      return;
    }

    if (collegeNo.isEmpty || cnic.isEmpty) {
      setState(() {
        _errorMessage = 'اپنے بچے کا کالج نمبر اور فادر سی این آئی سی درج کریں';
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
          _errorMessage = 'سرور سے درست JSON جواب موصول نہیں ہوا۔';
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
            builder: (_) => CadetDashboardScreen(
              summaryData: summaryData,
              apiUrl: apiUrl,
            ),
          ),
        );
      } else {
        setState(() {
          _errorMessage = decoded['message']?.toString() ??
              'ریکارڈ نہیں ملا یا تصدیق مکمل نہیں ہو سکی۔';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage =
            'سرور سے رابطہ نہیں ہو سکا۔ لیپ ٹاپ IP، Wi-Fi اور XAMPP چیک کریں۔\nTafseel: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ParentPortalApp.primaryGreen,
      appBar: AppBar(
        backgroundColor: ParentPortalApp.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'CADET COLLEGE SPINKAI PARENTS PORTAL ACCESS',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'API URL Settings',
            icon: const Icon(Icons.link, color: Colors.white),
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
            constraints: const BoxConstraints(maxWidth: 480),
            child: Card(
              color: Colors.white,
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: CollegeMonogramWidget(
                        apiUrl: _apiUrlController.text,
                        size: 84,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'CADET COLLEGE SPINKAI PARENTS PORTAL ACCESS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: ParentPortalApp.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'اپنے بچے کا کالج نمبر اور فادر سی این آئی سی درج کریں',
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_showApiField) ...[
                      TextField(
                        controller: _apiUrlController,
                        onChanged: (_) => setState(() {}),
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
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _fetchCadetSummary,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ParentPortalApp.primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'LOGIN',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.1,
                              ),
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
  final String apiUrl;

  const CadetDashboardScreen({
    super.key,
    required this.summaryData,
    required this.apiUrl,
  });

  List<dynamic> _extractList(dynamic raw, List<String> nestedKeys) {
    if (raw is List<dynamic>) return raw;
    if (raw is Map<String, dynamic>) {
      for (final key in nestedKeys) {
        if (raw[key] is List<dynamic>) {
          return raw[key] as List<dynamic>;
        }
      }
    }
    return <dynamic>[];
  }

  @override
  Widget build(BuildContext context) {
    final profile =
        (summaryData['profile'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final examsByClass =
        (summaryData['exams_by_class'] as Map<String, dynamic>?) ??
            <String, dynamic>{};
    final petRecords =
        _extractList(summaryData['pet_records'], ['records', 'items', 'list']);
    final games =
        (summaryData['games'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final discipline = (summaryData['discipline'] as Map<String, dynamic>?) ??
        <String, dynamic>{};
    final feeRecords = _extractList(
      summaryData['fee_details'] ?? summaryData['fees'] ?? summaryData['fee'],
      ['records', 'challans', 'invoices', 'items', 'list'],
    );
    final leaveRecords = _extractList(
      summaryData['leaves_detail'] ??
          summaryData['leaves'] ??
          summaryData['leave'],
      ['records', 'applications', 'items', 'list'],
    );

    final headingTitle = profile['cadet_name'] != null &&
            profile['father_name'] != null
        ? '${profile['cadet_name']} S/O ${profile['father_name']}'
        : (profile['cadet_name']?.toString() ?? 'Cadet Profile');

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        backgroundColor: ParentPortalApp.primaryGreen,
        appBar: AppBar(
          backgroundColor: ParentPortalApp.primaryGreen,
          foregroundColor: Colors.white,
          title: Row(
            children: [
              CollegeMonogramWidget(apiUrl: apiUrl, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  headingTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Color(0xFFD4AF37),
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Personal Info'),
              Tab(icon: Icon(Icons.menu_book), text: 'Exams'),
              Tab(icon: Icon(Icons.directions_run), text: 'PET Record'),
              Tab(icon: Icon(Icons.sports_soccer), text: 'Games & Ach.'),
              Tab(icon: Icon(Icons.gavel), text: 'Discipline / ED'),
              Tab(icon: Icon(Icons.payments), text: 'Fee & Leaves'),
            ],
          ),
        ),
        body: Container(
          margin: const EdgeInsets.only(top: 6),
          decoration: const BoxDecoration(
            color: Color(0xFFF4F6F5),
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          child: TabBarView(
            children: [
              _PersonalInformationTab(profile: profile, apiUrl: apiUrl),
              _ExamsClassNavigator(examsByClass: examsByClass),
              _PetTab(petRecords: petRecords),
              _GamesAndAchievementsTab(games: games),
              _DisciplineTab(discipline: discipline),
              _FeeAndLeavesTab(
                feeRecords: feeRecords,
                leaveRecords: leaveRecords,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonalInformationTab extends StatelessWidget {
  final Map<String, dynamic> profile;
  final String apiUrl;

  const _PersonalInformationTab({
    required this.profile,
    required this.apiUrl,
  });

  String _pick(List<String> keys, {String fallback = 'Not Available'}) {
    final normalized = <String, dynamic>{};
    profile.forEach((k, v) {
      normalized[k
          .toString()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '')] = v;
    });

    for (final k in keys) {
      final cleanKey = k.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      final val = profile[k] ?? normalized[cleanKey];
      if (val != null &&
          val.toString().trim().isNotEmpty &&
          val.toString().trim() != '-') {
        return val.toString().trim();
      }
    }
    return fallback;
  }

  String _resolvePhotoUrl(String rawPhoto) {
    if (rawPhoto.isEmpty || rawPhoto == 'Not Available') return '';
    if (rawPhoto.startsWith('http://') || rawPhoto.startsWith('https://')) {
      return rawPhoto;
    }
    final uri = Uri.tryParse(apiUrl.trim());
    if (uri == null || uri.host.isEmpty) return rawPhoto;
    final portPart = uri.hasPort ? ':${uri.port}' : '';
    final cleanPath =
        rawPhoto.startsWith('/') ? rawPhoto.substring(1) : rawPhoto;
    return '${uri.scheme}://${uri.host}$portPart/$cleanPath';
  }

  Widget _buildInfoTile(String label, String value, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FBF9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 17, color: ParentPortalApp.primaryGreen),
            const SizedBox(width: 8),
          ],
          Expanded(
            flex: 4,
            child: Text(
              label,
              softWrap: true,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              softWrap: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: ParentPortalApp.primaryGreen, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: ParentPortalApp.primaryGreen,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            ...children.map(
              (w) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: w,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cadetName =
        _pick(['cadet_name', 'name', 'cadetname'], fallback: 'Cadet');
    final fatherName =
        _pick(['father_name', 'father', 'fathername'], fallback: '-');
    final collegeNo = _pick(['college_no', 'college_number', 'collegeno']);
    final status = _pick(['status', 'cadet_status']);
    final psyCat =
        _pick(['current_psy_cat', 'psy_cat', 'medical_cat', 'currentpsycat']);
    final age = _pick(['age']);
    final joiningDate =
        _pick(['joining_date', 'date_of_joining', 'doj', 'joiningdate']);
    final photoUrl = _resolvePhotoUrl(
      _pick([
        'photo',
        'image',
        'picture',
        'cadet_photo',
        'profile_pic',
        'cadetphoto'
      ], fallback: ''),
    );

    final classVal = _pick(['class', 'current_class', 'currentclass']);
    final groupVal = _pick(['group', 'academic_group', 'group_name']);
    final houseVal = _pick(['house', 'house_name', 'housename']);
    final initialCat = _pick(
        ['initial_category', 'initial_cat', 'entry_category', 'initialcategory']);
    final fatherEdu =
        _pick(['father_education', 'father_edu', 'fathereducation']);
    final motherEdu =
        _pick(['mother_education', 'mother_edu', 'mothereducation']);
    final fatherStatus = _pick(['father_status', 'fatherstatus']);
    final disease = _pick(['any_disease', 'disease', 'illness', 'anydisease']);
    final familyStructure =
        _pick(['family_structure', 'family_type', 'familystructure']);
    final siblings = _pick(['siblings']);
    final brothers = _pick(['brothers']);
    final sisters = _pick(['sisters']);
    final birthOrder = _pick(['birth_order', 'birthorder']);
    final province = _pick(['province']);
    final quota = _pick(['quota']);
    final contactNo = _pick(
        ['contact_no', 'phone', 'mobile', 'father_contact', 'contactno']);
    final entryType = _pick(['entry_type', 'admission_type', 'entrytype']);
    final tribe = _pick(['tribe', 'caste']);
    final address =
        _pick(['address', 'home_address', 'permanent_address']);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          color: Colors.white,
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 84,
                      height: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: ParentPortalApp.primaryGreen, width: 1.5),
                        color: Colors.grey.shade100,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: photoUrl.isNotEmpty
                          ? Image.network(
                              photoUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.person,
                                size: 46,
                                color: Colors.grey,
                              ),
                            )
                          : const Icon(
                              Icons.person,
                              size: 46,
                              color: Colors.grey,
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$cadetName S/O $fatherName',
                            softWrap: true,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: ParentPortalApp.primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F5E9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'College No: $collegeNo',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: ParentPortalApp.primaryGreen,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                  border:
                                      Border.all(color: Colors.green.shade400),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.green.shade800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildInfoTile('Current Psy Cat', psyCat,
                    icon: Icons.health_and_safety),
                const SizedBox(height: 8),
                _buildInfoTile('Age', age, icon: Icons.cake),
                const SizedBox(height: 8),
                _buildInfoTile('Joining Date', joiningDate,
                    icon: Icons.calendar_today),
              ],
            ),
          ),
        ),
        _buildSectionCard(
          title: 'Academic & House Details',
          icon: Icons.school,
          children: [
            _buildInfoTile('Class', classVal),
            _buildInfoTile('Group', groupVal),
            _buildInfoTile('House', houseVal),
            _buildInfoTile('Initial Category', initialCat),
            _buildInfoTile('Entry Type', entryType),
            _buildInfoTile('Quota', quota),
          ],
        ),
        _buildSectionCard(
          title: 'Family, Medical & Background',
          icon: Icons.family_restroom,
          children: [
            _buildInfoTile('Father Education', fatherEdu),
            _buildInfoTile('Mother Education', motherEdu),
            _buildInfoTile('Father Status', fatherStatus),
            _buildInfoTile('Any Disease', disease),
            _buildInfoTile('Family Structure', familyStructure),
            _buildInfoTile('Siblings', siblings),
            _buildInfoTile('Brothers', brothers),
            _buildInfoTile('Sisters', sisters),
            _buildInfoTile('Birth Order', birthOrder),
            _buildInfoTile('Province', province),
            _buildInfoTile('Tribe', tribe),
          ],
        ),
        _buildSectionCard(
          title: 'Contact & Residential Address',
          icon: Icons.location_on,
          children: [
            _buildInfoTile('Contact No', contactNo, icon: Icons.phone),
            _buildInfoTile('Address', address, icon: Icons.home),
          ],
        ),
      ],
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
            color: const Color(0xFFE8F5E9),
            child: const TabBar(
              isScrollable: true,
              labelColor: ParentPortalApp.primaryGreen,
              indicatorColor: ParentPortalApp.primaryGreen,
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
          color: Colors.white,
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
                        color: ParentPortalApp.primaryGreen,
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
          color: Colors.white,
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

class _GamesAndAchievementsTab extends StatelessWidget {
  final Map<String, dynamic> games;
  const _GamesAndAchievementsTab({required this.games});

  @override
  Widget build(BuildContext context) {
    final teams = (games['teams'] as List<dynamic>?) ?? [];
    final achievements = (games['achievements'] as List<dynamic>?) ?? [];

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Card(
          color: Colors.white,
          child: ListTile(
            leading: const Icon(Icons.sports,
                color: ParentPortalApp.primaryGreen, size: 30),
            title: const Text('Games & Sports Profile',
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(
              'Game: ${games['game'] ?? '-'}\nPrimary Sport: ${games['primary_sport'] ?? '-'}\nSecondary Sport: ${games['secondary_sport'] ?? '-'}',
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Achievements & Honours',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ParentPortalApp.primaryGreen)),
        const SizedBox(height: 6),
        if (achievements.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Koi achievement record mawjood nahi hai.'),
            ),
          )
        else
          ...achievements.map((a) {
            final ach = a as Map<String, dynamic>;
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.emoji_events,
                    color: Color(0xFFD4AF37), size: 28),
                title: Text(
                  ach['title']?.toString() ??
                      ach['achievement']?.toString() ??
                      'Achievement',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Date: ${ach['achievement_date'] ?? ach['date'] ?? '-'}  |  Level: ${ach['level'] ?? '-'}  |  Organized By: ${ach['orgnized_by'] ?? ach['organized_by'] ?? '-'}\nRemarks: ${ach['remarks'] ?? ach['details'] ?? '-'}',
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        const Text('Teams Representation',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ParentPortalApp.primaryGreen)),
        const SizedBox(height: 6),
        if (teams.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Koi team record mawjood nahi hai.'),
            ),
          )
        else
          ...teams.map((t) {
            final team = t as Map<String, dynamic>;
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.groups,
                    color: ParentPortalApp.accentGreen),
                title: Text(team['team_name']?.toString() ?? 'Team',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  'Sport: ${team['sport_name'] ?? '-'}  |  Position: ${team['position'] ?? '-'}  |  Status: ${team['player_status'] ?? '-'}',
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
    final explanations = (discipline['explanations'] as List<dynamic>?) ?? [];

    if (records.isEmpty && warnings.isEmpty && explanations.isEmpty) {
      return const Center(
        child: Text(
            'Koi discipline, punishment, ED, warning ya explanation record mawjood nahi hai.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('Punishments / ED & Discipline Record',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ParentPortalApp.primaryGreen)),
        const SizedBox(height: 6),
        if (records.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('Koi punishment ya ED record nahi hai.'),
            ),
          )
        else
          ...records.map((r) {
            final row = r as Map<String, dynamic>;
            final attachedWarning = row['warning'] ?? row['warning_text'];
            final attachedExplanation =
                row['explanation'] ?? row['cadet_explanation'] ?? row['reply'];
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${row['offence'] ?? 'Offence'} (${row['offence_date'] ?? '-'})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Class: ${row['class'] ?? '-'}  |  Punishment / ED: ${row['punishment'] ?? '-'}',
                    ),
                    if (row['adjutant_remarks'] != null &&
                        row['adjutant_remarks'].toString().trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                            'Adjutant Remarks: ${row['adjutant_remarks']}'),
                      ),
                    if (attachedWarning != null &&
                        attachedWarning.toString().trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text('Attached Warning: $attachedWarning'),
                      ),
                    if (attachedExplanation != null &&
                        attachedExplanation.toString().trim().isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child:
                            Text('Attached Explanation: $attachedExplanation'),
                      ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        const Text('Warnings & Explanations',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: ParentPortalApp.primaryGreen)),
        const SizedBox(height: 6),
        if (warnings.isEmpty && explanations.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('Koi warning ya explanation record nahi hai.'),
            ),
          )
        else ...[
          ...warnings.map((w) {
            final row = w as Map<String, dynamic>;
            final explanation = row['explanation'] ??
                row['cadet_explanation'] ??
                row['reply'] ??
                row['response'];
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Warning: ${row['warning_type'] ?? row['title'] ?? 'Warning'} (${row['issue_date'] ?? row['date'] ?? '-'})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                        'Reason / Details: ${row['reason'] ?? row['details'] ?? '-'}'),
                    Text('Action Taken: ${row['action_taken'] ?? '-'}'),
                    if (explanation != null &&
                        explanation.toString().trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.amber.shade200),
                        ),
                        child: Text(
                          'Explanation: $explanation',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          ...explanations.map((ex) {
            final row = ex as Map<String, dynamic>;
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(
                  'Explanation (${row['date'] ?? row['submitted_date'] ?? '-'})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Subject / Ref: ${row['subject'] ?? row['warning_type'] ?? '-'}\nExplanation: ${row['explanation'] ?? row['details'] ?? row['text'] ?? '-'}',
                ),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _FeeAndLeavesTab extends StatelessWidget {
  final List<dynamic> feeRecords;
  final List<dynamic> leaveRecords;

  const _FeeAndLeavesTab({
    required this.feeRecords,
    required this.leaveRecords,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text(
          'Fee Details',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: ParentPortalApp.primaryGreen,
          ),
        ),
        const SizedBox(height: 6),
        if (feeRecords.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Koi fee record mawjood nahi hai.'),
            ),
          )
        else
          ...feeRecords.map((f) {
            final fee = f as Map<String, dynamic>;
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.receipt_long,
                    color: ParentPortalApp.primaryGreen),
                title: Text(
                  '${fee['title'] ?? fee['fee_type'] ?? fee['term'] ?? 'Fee Challan'}  •  Amount: ${fee['amount'] ?? fee['total_amount'] ?? '-'}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Status: ${fee['status'] ?? fee['payment_status'] ?? '-'}  |  Paid: ${fee['paid_amount'] ?? '-'}  |  Due/Balance: ${fee['balance'] ?? fee['due_amount'] ?? '-'}\nDate / Due Date: ${fee['payment_date'] ?? fee['due_date'] ?? fee['created_at'] ?? '-'}',
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        const Text(
          'Leaves Detail',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: ParentPortalApp.primaryGreen,
          ),
        ),
        const SizedBox(height: 6),
        if (leaveRecords.isEmpty)
          const Card(
            color: Colors.white,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Text('Koi leave record mawjood nahi hai.'),
            ),
          )
        else
          ...leaveRecords.map((l) {
            final leave = l as Map<String, dynamic>;
            return Card(
              color: Colors.white,
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const Icon(Icons.event_available,
                    color: ParentPortalApp.accentGreen),
                title: Text(
                  '${leave['leave_type'] ?? leave['type'] ?? 'Leave'}  (${leave['status'] ?? '-'})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'From: ${leave['from_date'] ?? leave['start_date'] ?? '-'}  To: ${leave['to_date'] ?? leave['end_date'] ?? '-'}  |  Days: ${leave['days'] ?? leave['total_days'] ?? '-'}\nReason / Remarks: ${leave['reason'] ?? leave['remarks'] ?? '-'}',
                ),
              ),
            );
          }),
      ],
    );
  }
}
