import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusFlowApp());
}

const blue = Color(0xFF173B7A);
const lightBlue = Color(0xFFEAF1FF);
const green = Color(0xFF16A34A);
const orange = Color(0xFFF59E0B);
const red = Color(0xFFDC2626);

class Store {
  static Future<List<Map<String, dynamic>>> read(String key) async {
    final p = await SharedPreferences.getInstance();
    final data = p.getString(key);
    if (data == null) return [];
    try {
      return List<Map<String, dynamic>>.from(jsonDecode(data));
    } catch (_) {
      return [];
    }
  }

  static Future<void> write(
      String key,
      List<Map<String, dynamic>> data,
      ) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(key, jsonEncode(data));
  }

  static Future<bool> theme() async {
    final p = await SharedPreferences.getInstance();
    return p.getBool('dark') ?? false;
  }

  static Future<void> saveTheme(bool value) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', value);
  }
}

class CampusFlowApp extends StatefulWidget {
  const CampusFlowApp({super.key});

  @override
  State<CampusFlowApp> createState() => _CampusFlowAppState();
}

class _CampusFlowAppState extends State<CampusFlowApp> {
  bool dark = false;

  @override
  void initState() {
    super.initState();
    loadTheme();
  }

  Future<void> loadTheme() async {
    final value = await Store.theme();
    if (mounted) setState(() => dark = value);
  }

  Future<void> changeTheme(bool value) async {
    await Store.saveTheme(value);
    if (mounted) setState(() => dark = value);
  }

  ThemeData light() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF7F9FC),
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.light,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );

  ThemeData darkTheme() => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF0D1424),
    colorScheme: ColorScheme.fromSeed(
      seedColor: blue,
      brightness: Brightness.dark,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D1424),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF172238),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusFlow',
      theme: light(),
      darkTheme: darkTheme(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: CampusHome(
        dark: dark,
        onTheme: changeTheme,
      ),
    );
  }
}

class CampusHome extends StatefulWidget {
  final bool dark;
  final Future<void> Function(bool) onTheme;

  const CampusHome({
    super.key,
    required this.dark,
    required this.onTheme,
  });

  @override
  State<CampusHome> createState() => _CampusHomeState();
}

class _CampusHomeState extends State<CampusHome> {
  int selected = 0;

  final students = <Map<String, dynamic>>[];
  final teachers = <Map<String, dynamic>>[];
  final courses = <Map<String, dynamic>>[];
  final classes = <Map<String, dynamic>>[];
  final assignments = <Map<String, dynamic>>[];
  final notices = <Map<String, dynamic>>[];

  final names = const [
    'Dashboard',
    'Students',
    'Teachers',
    'Courses',
    'Classes',
    'Assignments',
    'Notices',
    'Settings',
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    students.addAll(await Store.read('students'));
    teachers.addAll(await Store.read('teachers'));
    courses.addAll(await Store.read('courses'));
    classes.addAll(await Store.read('classes'));
    assignments.addAll(await Store.read('assignments'));
    notices.addAll(await Store.read('notices'));

    if (mounted) setState(() {});
  }

  Future<void> save(String key, List<Map<String, dynamic>> data) async {
    await Store.write(key, data);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: CampusDrawer(
        selected: selected,
        dark: widget.dark,
        onTheme: widget.onTheme,
        onSelect: (i) {
          Navigator.pop(context);
          setState(() => selected = i);
        },
      ),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Text(
          names[selected],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: IndexedStack(
          index: selected,
          children: [
            DashboardPage(
              students: students,
              teachers: teachers,
              courses: courses,
              classes: classes,
              assignments: assignments,
              notices: notices,
            ),
            SimpleDataPage(
              title: 'Students',
              icon: Icons.school_outlined,
              data: students,
              fields: ['Name', 'Program', 'Semester'],
              storageKey: 'students',
              onSave: save,
            ),
            SimpleDataPage(
              title: 'Teachers',
              icon: Icons.person_outline,
              data: teachers,
              fields: ['Name', 'Department', 'Subject'],
              storageKey: 'teachers',
              onSave: save,
            ),
            SimpleDataPage(
              title: 'Courses',
              icon: Icons.menu_book_outlined,
              data: courses,
              fields: ['Course Name', 'Code', 'Credit Hours'],
              storageKey: 'courses',
              onSave: save,
            ),
            SimpleDataPage(
              title: 'Classes',
              icon: Icons.calendar_month_outlined,
              data: classes,
              fields: ['Class Name', 'Time', 'Room'],
              storageKey: 'classes',
              onSave: save,
            ),
            SimpleDataPage(
              title: 'Assignments',
              icon: Icons.assignment_outlined,
              data: assignments,
              fields: ['Title', 'Course', 'Due Date'],
              storageKey: 'assignments',
              onSave: save,
            ),
            SimpleDataPage(
              title: 'Notices',
              icon: Icons.campaign_outlined,
              data: notices,
              fields: ['Title', 'Description'],
              storageKey: 'notices',
              onSave: save,
            ),
            SettingsPage(
              dark: widget.dark,
              onTheme: widget.onTheme,
            ),
          ],
        ),
      ),
    );
  }
}

class CampusDrawer extends StatelessWidget {
  final int selected;
  final bool dark;
  final Future<void> Function(bool) onTheme;
  final ValueChanged<int> onSelect;

  const CampusDrawer({
    super.key,
    required this.selected,
    required this.dark,
    required this.onTheme,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Dashboard', Icons.dashboard_outlined),
      ('Students', Icons.school_outlined),
      ('Teachers', Icons.person_outline),
      ('Courses', Icons.menu_book_outlined),
      ('Classes', Icons.calendar_month_outlined),
      ('Assignments', Icons.assignment_outlined),
      ('Notices', Icons.campaign_outlined),
      ('Settings', Icons.settings_outlined),
    ];

    return Drawer(
      width: MediaQuery.sizeOf(context).width * .82,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              color: blue,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CampusFlow',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'University Dashboard',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final active = selected == i;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: ListTile(
                      selected: active,
                      selectedTileColor: blue.withOpacity(.10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                      leading: Icon(
                        items[i].$2,
                        color: active ? blue : Colors.grey,
                      ),
                      title: Text(
                        items[i].$1,
                        style: TextStyle(
                          color: active ? blue : null,
                          fontWeight:
                          active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                      onTap: () => onSelect(i),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: blue,
                    child: Icon(
                      Icons.person_outline,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Administrator',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Switch(
                    value: dark,
                    activeColor: blue,
                    onChanged: onTheme,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  final List<Map<String, dynamic>> students;
  final List<Map<String, dynamic>> teachers;
  final List<Map<String, dynamic>> courses;
  final List<Map<String, dynamic>> classes;
  final List<Map<String, dynamic>> assignments;
  final List<Map<String, dynamic>> notices;

  const DashboardPage({
    super.key,
    required this.students,
    required this.teachers,
    required this.courses,
    required this.classes,
    required this.assignments,
    required this.notices,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      children: [
        Text(
          'Welcome back 👋',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'University Overview',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (_, c) {
            final two = c.maxWidth >= 390;

            final cards = [
              StatCard(
                icon: Icons.school_outlined,
                title: 'Students',
                value: '${students.length}',
                color: blue,
              ),
              StatCard(
                icon: Icons.person_outline,
                title: 'Teachers',
                value: '${teachers.length}',
                color: green,
              ),
              StatCard(
                icon: Icons.menu_book_outlined,
                title: 'Courses',
                value: '${courses.length}',
                color: orange,
              ),
              StatCard(
                icon: Icons.assignment_outlined,
                title: 'Assignments',
                value: '${assignments.length}',
                color: red,
              ),
            ];

            if (!two) {
              return Column(
                children: cards
                    .map(
                      (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: e,
                  ),
                )
                    .toList(),
              );
            }

            return GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.5,
              children: cards,
            );
          },
        ),
        const SizedBox(height: 24),
        const SectionTitle(title: 'Campus Summary'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SummaryRow(
                  icon: Icons.calendar_month_outlined,
                  title: 'Scheduled Classes',
                  value: '${classes.length}',
                ),
                const Divider(height: 22),
                SummaryRow(
                  icon: Icons.campaign_outlined,
                  title: 'Active Notices',
                  value: '${notices.length}',
                ),
                const Divider(height: 22),
                SummaryRow(
                  icon: Icons.assignment_outlined,
                  title: 'Pending Assignments',
                  value: '${assignments.length}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const SectionTitle(title: 'Quick Information'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              students.isEmpty &&
                  teachers.isEmpty &&
                  courses.isEmpty &&
                  classes.isEmpty &&
                  assignments.isEmpty &&
                  notices.isEmpty
                  ? 'No records added yet. Use the side menu to add your university data.'
                  : 'Your dashboard is showing the records you have added.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SimpleDataPage extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<Map<String, dynamic>> data;
  final List<String> fields;
  final String storageKey;
  final Future<void> Function(String, List<Map<String, dynamic>>) onSave;

  const SimpleDataPage({
    super.key,
    required this.title,
    required this.icon,
    required this.data,
    required this.fields,
    required this.storageKey,
    required this.onSave,
  });

  @override
  State<SimpleDataPage> createState() => _SimpleDataPageState();
}

class _SimpleDataPageState extends State<SimpleDataPage> {
  void addItem() {
    final controllers =
    widget.fields.map((_) => TextEditingController()).toList();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Add ${widget.title.substring(0, widget.title.length - 1)}'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  widget.fields.length,
                      (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: controllers[i],
                      decoration: InputDecoration(
                        labelText: widget.fields[i],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: blue),
              onPressed: () async {
                if (controllers.first.text.trim().isEmpty) return;

                final item = <String, dynamic>{};

                for (int i = 0; i < widget.fields.length; i++) {
                  item[widget.fields[i]] = controllers[i].text.trim();
                }

                widget.data.add(item);
                await widget.onSave(widget.storageKey, widget.data);

                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }

                setState(() {});
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> deleteItem(Map<String, dynamic> item) async {
    widget.data.remove(item);
    await widget.onSave(widget.storageKey, widget.data);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        onPressed: addItem,
        icon: const Icon(Icons.add),
        label: Text('Add ${widget.title.substring(0, widget.title.length - 1)}'),
      ),
      body: widget.data.isEmpty
          ? EmptyState(
        icon: widget.icon,
        text: 'No ${widget.title.toLowerCase()} added yet',
      )
          : ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: widget.data.length,
        itemBuilder: (_, index) {
          final item = widget.data[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  backgroundColor: lightBlue,
                  child: Icon(widget.icon, color: blue),
                ),
                title: Text(
                  item.values.first.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: Text(
                  item.entries
                      .skip(1)
                      .map((e) => '${e.key}: ${e.value}')
                      .join(' • '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  onPressed: () => deleteItem(item),
                  icon: const Icon(Icons.delete_outline),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class SettingsPage extends StatelessWidget {
  final bool dark;
  final Future<void> Function(bool) onTheme;

  const SettingsPage({
    super.key,
    required this.dark,
    required this.onTheme,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: lightBlue,
              child: Icon(
                dark ? Icons.dark_mode : Icons.light_mode,
                color: blue,
              ),
            ),
            title: const Text(
              'Dark Mode',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              dark ? 'Dark theme enabled' : 'Light theme enabled',
            ),
            trailing: Switch(
              value: dark,
              activeColor: blue,
              onChanged: onTheme,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: const ListTile(
            leading: CircleAvatar(
              backgroundColor: lightBlue,
              child: Icon(
                Icons.storage_outlined,
                color: blue,
              ),
            ),
            title: Text(
              'Local Storage',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Your added records are saved on this device.',
            ),
          ),
        ),
        const SizedBox(height: 30),
        const Center(
          child: Column(
            children: [
              Icon(
                Icons.account_balance_rounded,
                color: blue,
                size: 40,
              ),
              SizedBox(height: 8),
              Text(
                'CampusFlow',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'University Dashboard',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: color.withOpacity(.10),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const SummaryRow({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(width: 2),
        Icon(icon, color: blue),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: blue,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String text;

  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(35),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.grey),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}