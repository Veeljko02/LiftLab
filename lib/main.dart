import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


const String kApiKey = 'AIzaSyBrEXuVYkhM9JhHiknN69UdhcpW6fEi1cE';
const String kDbUrl  = 'https://liftlab-9a974-default-rtdb.europe-west1.firebasedatabase.app';


String todayIso() => DateTime.now().toIso8601String().substring(0, 10);
String isoOf(DateTime d) => d.toIso8601String().substring(0, 10);


class Exercise {
  final String name, desc, group; // group: push|pull|legs
  const Exercise(this.name, this.desc, this.group);
}

const List<Exercise> kExercises = [
  // PUSH
  Exercise('bench press','Potisak sa klupe — grudi, triceps, prednje rame.', 'push'),
  Exercise('incline bench press','Kosa klupa — fokus gornje grudi.', 'push'),
  Exercise('decline bench press','Donje grudi, kraći opseg.', 'push'),
  Exercise('dumbbell bench press','Veći opseg pokreta i stabilizatori.', 'push'),
  Exercise('overhead press','Stojeći potisak iznad glave — ramena/tri.', 'push'),
  Exercise('push press','Lagani zamah nogama za veće težine.', 'push'),
  Exercise('lateral raises','Podizanje u stranu — srednje rame.', 'push'),
  Exercise('front raises','Podizanje napred — prednje rame.', 'push'),
  Exercise('pec deck','Izolacija grudi, zadržaj kontrakciju.', 'push'),
  Exercise('cable fly','Kablovi — kontinuozna tenzija grudi.', 'push'),
  Exercise('dips','Propadanja — grudi/tri (nagib napred = više grudi).', 'push'),
  Exercise('triceps pushdown','Triceps — laktovi uz telo.', 'push'),
  Exercise('sklekovi','Telo pravo, varijacije hvata menja fokus.', 'push'),

  // PULL
  Exercise('deadlift','Mrtvo dizanje — zadnja loža, gluteus, donja leđa.', 'pull'),
  Exercise('romanian deadlift','Naglasak na zadnju ložu i gluteus.', 'pull'),
  Exercise('barbell row','Veslanje šipkom — zategni lopatice.', 'pull'),
  Exercise('t bar row','T-bar veslanje — srednja leđa.', 'pull'),
  Exercise('one-arm dumbbell row','Jednoručno veslanje — stabilizacija trupa.', 'pull'),
  Exercise('lat pulldown','Široka leđa; spuštaj do gornjih grudi.', 'pull'),
  Exercise('pull-ups','Zgibovi — širina leđa, čisti pokret.', 'pull'),
  Exercise('seated cable row','Veslanje na sajli — neutralan hvat.', 'pull'),
  Exercise('face pulls','Zadnje rame, rotatori ramena.', 'pull'),
  Exercise('reverse fly','Zadnje rame i gornja leđa.', 'pull'),
  Exercise('biceps curl','Biceps — bez zamaha.', 'pull'),
  Exercise('hammer curl','Brachialis/forearm — čekić hvat.', 'pull'),
  Exercise('preacher curl','Izolacija bicepsa na Scott klupi.', 'pull'),
  Exercise('veslanje','Bilo koja varijanta row-a; tehnika pre težine.', 'pull'),

  // LEGS
  Exercise('čučanj','Osnovna za noge i core; leđa prava.', 'legs'),
  Exercise('front squat','Kvadriceps — uspravniji trup.', 'legs'),
  Exercise('leg press','Alternativa za velike serije uz bezbednost.', 'legs'),
  Exercise('lunge','Iskorak — gluteus/kvadriceps.', 'legs'),
  Exercise('bulgarian split squat','Jednonožno; stabilizacija i balans.', 'legs'),
  Exercise('romanian deadlift (legs)','RDL varijanta — zadnja loža/gluteus.', 'legs'),
  Exercise('leg extension','Izolacija kvadricepsa.', 'legs'),
  Exercise('leg curl','Izolacija zadnje lože.', 'legs'),
  Exercise('calf raise','Listovi — pun opseg i zadržaj u vrhu.', 'legs'),
  Exercise('hip thrust','Gluteus — pauza u vrhu pokreta.', 'legs'),
];

// --------------------------- APP ---------------------------
void main() => runApp(const LiftLabApp());

class LiftLabApp extends StatelessWidget {
  const LiftLabApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LiftLab',
      themeMode: ThemeMode.dark, // forsiramo dark
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF0E4462),
      ),
      home: const AuthScreen(),
    );
  }
}

// --------------------------- AUTH ---------------------------
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _pass  = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    setState(() { _loading = true; _error = null; });

    final url = _isLogin
        ? 'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$kApiKey'
        : 'https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$kApiKey';

    try {
      final res = await http.post(
        Uri.parse(url),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({
          'email': _email.text.trim(),
          'password': _pass.text,
          'returnSecureToken': true,
        }),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode >= 400) {
        setState(() => _error = data['error']?['message'] ?? 'Auth error');
        return;
      }
      final idToken = data['idToken'] as String;
      final userId  = data['localId'] as String;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(idToken: idToken, userId: userId)),
      );
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LiftLab • Prijava/Registracija')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Lozinka'), obscureText: true),
                const SizedBox(height: 16),
                if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                FilledButton(onPressed: _loading ? null : _submit, child: Text(_isLogin ? 'Prijavi se' : 'Registruj se')),
                TextButton(
                  onPressed: _loading ? null : () => setState(() => _isLogin = !_isLogin),
                  child: Text(_isLogin ? 'Nemaš nalog? Registracija' : 'Imaš nalog? Prijava'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --------------------------- MODEL --------------------------
class Training {
  final String id;
  final String name;
  final String desc;
  final String group; // push|pull|legs
  final int reps;
  final bool done;    // precrtano
  final String notes; // slobodan tekst (setovi/ponavljanja/kilaža)
  final String date;  // YYYY-MM-DD

  Training({
    required this.id,
    required this.name,
    required this.desc,
    required this.group,
    required this.reps,
    required this.done,
    required this.notes,
    required this.date,
  });

  Training copyWith({
    String? id,
    String? name,
    String? desc,
    String? group,
    int? reps,
    bool? done,
    String? notes,
    String? date,
  }) => Training(
    id: id ?? this.id,
    name: name ?? this.name,
    desc: desc ?? this.desc,
    group: group ?? this.group,
    reps: reps ?? this.reps,
    done: done ?? this.done,
    notes: notes ?? this.notes,
    date: date ?? this.date,
  );

  factory Training.fromMap(String id, Map<String, dynamic> m) => Training(
    id: id,
    name: (m['name'] ?? '') as String,
    desc: (m['desc'] ?? '') as String,
    group: (m['group'] ?? 'push') as String,
    reps: (m['reps'] is num) ? (m['reps'] as num).toInt() : 0,
    done: (m['done'] ?? false) as bool,
    notes: (m['notes'] ?? '') as String,
    date: (m['date'] ?? todayIso()) as String,
  );

  Map<String, dynamic> toMap() => {
    'name': name, 'desc': desc, 'group': group, 'reps': reps,
    'done': done, 'notes': notes, 'date': date,
  };
}

// --------------------------- HOME / CRUD --------------------
class HomeScreen extends StatefulWidget {
  final String idToken;
  final String userId;
  const HomeScreen({super.key, required this.idToken, required this.userId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  List<Training> _all = [];
  DateTime _selectedDate = DateTime.now();

  String get _basePath =>
      '$kDbUrl/trainings/${widget.userId}.json?auth=${widget.idToken}';

  List<Training> get _items {
    final day = isoOf(_selectedDate);
    final list = _all.where((t) => t.date == day).toList()
      ..sort((a, b) => a.group.compareTo(b.group));
    return list;
  }

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    final res = await http.get(Uri.parse(_basePath));
    if (res.statusCode == 200 && res.body != 'null') {
      final map = jsonDecode(res.body) as Map<String, dynamic>;
      _all = map.entries
          .map((e) => Training.fromMap(e.key, Map<String, dynamic>.from(e.value)))
          .toList();
    } else {
      _all = [];
    }
    setState(() => _loading = false);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDate: _selectedDate,
    );
    if (d != null) setState(() => _selectedDate = d);
  }

  Future<void> _createTemplate(String type) async {
    // napravi osnovni P/P/L plan za izabrani dan
    final date = isoOf(_selectedDate);
    final candidates = kExercises.where((e) => e.group == type).toList();
    // npr. prvih 6 vežbi:
    for (final e in candidates.take(6)) {
      final body = jsonEncode({
        'name': e.name, 'desc': e.desc, 'group': e.group,
        'reps': 10, 'done': false, 'notes': '', 'date': date,
      });
      await http.post(Uri.parse(_basePath),
          headers: {'Content-Type':'application/json'}, body: body);
    }
    await _fetch();
  }

  Future<void> _addOrEdit({Training? item}) async {
    String selectedGroup = item?.group ?? 'push';
    List<Exercise> currentList =
        kExercises.where((e) => e.group == selectedGroup).toList();

    Exercise selectedExercise = item != null
        ? (kExercises.firstWhere(
            (e) => e.name == item.name && e.group == item.group,
            orElse: () => Exercise(item.name, item.desc, item.group)))
        : currentList.first;

    final repsCtrl  = TextEditingController(text: item?.reps.toString() ?? '10');
    final notesCtrl = TextEditingController(text: item?.notes ?? '');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSt) => AlertDialog(
            title: Text(item == null ? 'Dodaj vežbu' : 'Izmena vežbe'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Odabir grupe
                  DropdownButtonFormField<String>(
                    value: selectedGroup,
                    items: const [
                      DropdownMenuItem(value: 'push', child: Text('Push')),
                      DropdownMenuItem(value: 'pull', child: Text('Pull')),
                      DropdownMenuItem(value: 'legs', child: Text('Legs')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setSt(() {
                        selectedGroup = v;
                        currentList = kExercises.where((e) => e.group == selectedGroup).toList();
                        selectedExercise = currentList.first;
                      });
                    },
                    decoration: const InputDecoration(labelText: 'Grupa'),
                  ),
                  const SizedBox(height: 8),
                  // Odabir vežbe
                  DropdownButtonFormField<Exercise>(
                    value: currentList.contains(selectedExercise) ? selectedExercise : currentList.first,
                    items: currentList
                        .map((e) => DropdownMenuItem(value: e, child: Text(e.name)))
                        .toList(),
                    onChanged: (v) => setSt(() => selectedExercise = v!),
                    decoration: const InputDecoration(labelText: 'Vežba'),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      selectedExercise.desc,
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: repsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Ponavljanja (npr. 10)'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Beleške (npr. 4x8 @ 60kg, AMRAP, RPE...)',
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Otkaži')),
              FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sačuvaj')),
            ],
          ),
        );
      },
    );

    if (ok != true) return;

    final reps = int.tryParse(repsCtrl.text.trim()) ?? 0;
    final body = jsonEncode({
      'name': selectedExercise.name,
      'desc': selectedExercise.desc,
      'group': selectedExercise.group,
      'reps': reps,
      'done': item?.done ?? false,
      'notes': notesCtrl.text.trim(),
      'date': item?.date ?? isoOf(_selectedDate),
    });

    if (item == null) {
      await http.post(Uri.parse(_basePath),
          headers: {'Content-Type': 'application/json'}, body: body);
    } else {
      final url = '$kDbUrl/trainings/${widget.userId}/${item.id}.json?auth=${widget.idToken}';
      await http.patch(Uri.parse(url),
          headers: {'Content-Type': 'application/json'}, body: body);
    }

    await _fetch();
  }

  Future<void> _toggleDone(Training t, bool v) async {
    final url = '$kDbUrl/trainings/${widget.userId}/${t.id}.json?auth=${widget.idToken}';
    await http.patch(Uri.parse(url),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({'done': v}));
    await _fetch();
  }

  Future<void> _delete(Training item) async {
    final url = '$kDbUrl/trainings/${widget.userId}/${item.id}.json?auth=${widget.idToken}';
    await http.delete(Uri.parse(url));
    await _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final dayLabel = isoOf(_selectedDate);
    return Scaffold(
      appBar: AppBar(
        title: Text('LiftLab • Treninzi ($dayLabel)'),
        actions: [
          IconButton(onPressed: _pickDate, icon: const Icon(Icons.calendar_today)),
          PopupMenuButton<String>(
            tooltip: 'Kreiraj PPL plan za dan',
            onSelected: (v) => _createTemplate(v),
            itemBuilder: (ctx) => const [
              PopupMenuItem(value: 'push', child: Text('Napravi PUSH plan')),
              PopupMenuItem(value: 'pull', child: Text('Napravi PULL plan')),
              PopupMenuItem(value: 'legs', child: Text('Napravi LEGS plan')),
            ],
            icon: const Icon(Icons.article),
          ),
          IconButton(onPressed: _fetch, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEdit(),
        label: const Text('Dodaj iz menija'),
        icon: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
            ? const Center(child: Text('Nema treninga za izabrani dan. Kreiraj P/P/L plan ili „Dodaj iz menija“.'))
            : ListView.separated(
                itemCount: _items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final t = _items[i];
                  return CheckboxListTile(
                    value: t.done,
                    onChanged: (v) => _toggleDone(t, v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(
                      t.name,
                      style: TextStyle(
                        decoration: t.done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Text(
                      '${t.group.toUpperCase()} • ${t.desc}\nPonavljanja: ${t.reps}'
                      '${t.notes.isEmpty ? '' : '\nBeleške: ${t.notes}'}',
                    ),
                    isThreeLine: true,
                    secondary: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: () => _addOrEdit(item: t)),
                        IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(t)),
                      ],
                    ),
                  );
                },
              ),
    );
  }
}
