import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Song App',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: '🎵 Song Library'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _songNameCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _songTypeCtrl = TextEditingController();
  String _search = "";

  Future<void> addSong() async {
    if (_songNameCtrl.text.isEmpty || _nameCtrl.text.isEmpty || _songTypeCtrl.text.isEmpty) return;

    await FirebaseFirestore.instance.collection("songs").add({
      "songName": _songNameCtrl.text,
      "artist": _nameCtrl.text,
      "songType": _songTypeCtrl.text,
    });

    _songNameCtrl.clear();
    _nameCtrl.clear();
    _songTypeCtrl.clear();
  }

  Widget _buildTextField(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white.withOpacity(0.85),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(120),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.deepPurple, Colors.purpleAccent]),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: Column(
              children: [
                Text(widget.title, style: const TextStyle(fontSize: 22)),
                const SizedBox(height: 6),
                const Text("Your personal music library 🎧", style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Glass Form
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: Colors.white.withOpacity(0.65),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20)],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                _buildTextField("ชื่อเพลง", _songNameCtrl),
                _buildTextField("ศิลปิน", _nameCtrl),
                _buildTextField("แนวเพลง", _songTypeCtrl),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: addSong,
                    icon: const Icon(Icons.save),
                    label: const Text("บันทึกเพลง"),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),

          // Search
          TextField(
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: "ค้นหาเพลง / ศิลปิน / แนวเพลง...",
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 12),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection("songs").snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                final docs = snapshot.data!.docs.where((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return d["songName"].toLowerCase().contains(_search) ||
                      d["artist"].toLowerCase().contains(_search) ||
                      d["songType"].toLowerCase().contains(_search);
                }).toList();

                return GridView.builder(
                  itemCount: docs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemBuilder: (context, i) {
                    final raw = docs[i].data() as Map<String, dynamic>;

                    final song = {
                      "songName": raw["songName"] ?? "ไม่มีชื่อเพลง",
                      "artist": raw["artist"] ?? "ไม่ระบุศิลปิน",
                      "songType": raw["songType"] ?? "ไม่ระบุแนวเพลง",
                    };
                    return InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SongDetail(song: song))),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: LinearGradient(colors: [Colors.deepPurple.withOpacity(0.15), Colors.purple.withOpacity(0.05)]),
                          boxShadow: [BoxShadow(color: Colors.deepPurple.withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 6))],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Hero(
                              tag: song["songName"],
                              child: const CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.deepPurple,
                                child: Icon(Icons.music_note, color: Colors.white, size: 28),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(song["songName"], textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(song["artist"], style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                            const SizedBox(height: 6),
                            Chip(label: Text(song["songType"]), backgroundColor: Colors.deepPurple.shade50),
                          ]),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}

class SongDetail extends StatelessWidget {
  final Map<String, dynamic> song;
  const SongDetail({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("รายละเอียดเพลง"), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Hero(tag: song["songName"], child: const Icon(Icons.music_note, size: 90, color: Colors.deepPurple)),
                const SizedBox(height: 20),
                Text(song['songName'], style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text("🎤 ศิลปิน: ${song['artist']}", style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 8),
                Text("🎧 แนวเพลง: ${song['songType']}", style: const TextStyle(fontSize: 18)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
