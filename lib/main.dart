import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';
import 'package:url_launcher/url_launcher.dart';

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
      title: 'Blood Donation',
      theme: ThemeData(primarySwatch: Colors.red, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snap.hasData) return const HomePage();
        return const LoginPage();
      },
    );
  }
}

// ---------- LOGIN : Email, Pass, Login, Register, Guest + Logo ----------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final pass = TextEditingController();
  Future<void> login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> guest() async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.bloodtype, size: 90, color: Colors.red),
            const Text(
              'Blood Donation',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Rokto dao, jibon bachao',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 25),
            TextField(
              controller: email,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Pass',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: login,
                child: const Text('Login'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              ),
              child: const Text('Not registered? Register'),
            ),
            TextButton(
  onPressed: guest,
  child: const Text("Continue as Guest"),
),
            const Divider(),
          ],
        ),
      ),
    );
  }
}

// ---------- REGISTER ----------
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final name = TextEditingController();
  final phone = TextEditingController();
  String bloodGroup = 'A+';

  final email = TextEditingController();
  final pass = TextEditingController();
  Future<void> register() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: pass.text.trim(),
      );
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('donors').doc(uid).set({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'email': email.text.trim(),
        'bloodGroup': bloodGroup,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
              TextField(
  controller: name,
  decoration: const InputDecoration(labelText: 'Full Name'),
),

const SizedBox(height: 12),
TextField(
  controller: phone,
  keyboardType: TextInputType.phone,
  decoration: const InputDecoration(labelText: 'Phone Number'),
),
const SizedBox(height: 12),
DropdownButtonFormField<String>(
  value: bloodGroup,
  decoration: const InputDecoration(labelText: 'Blood Group'),
  items: ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
  onChanged: (v) => setState(() => bloodGroup = v!),
),
const SizedBox(height: 12),
              TextField(
                controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Pass'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: register,
                child: const Text('Register'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------- HOME ----------
class HomePage extends StatelessWidget {
  const HomePage({super.key});
  Widget btn(BuildContext context, String t, IconData i, Widget p) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => p)),
        icon: Icon(i),
        label: Text(t),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Blood Donation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome,', style: Theme.of(context).textTheme.headlineSmall),
            Text(
              user?.isAnonymous == true ? 'Guest User' : (user?.email ?? ''),
            ),
            const SizedBox(height: 30),
            btn(context, 'Donor Khujo', Icons.search, const DonorPage()),
            const SizedBox(height: 12),
            btn(
              context,
              'Donor Registration',
              Icons.person_add,
              const DonorRegisterPage(),
            ),
            const SizedBox(height: 12),
            btn(
              context,
              'Blood Dorkar? Request Pathao',
              Icons.notifications_active,
              const RequestPage(),
            ),
            const SizedBox(height: 12),
            btn(
  context,
  'Smart Blood Matching',
  Icons.bloodtype,
  const BloodMatchPage(),
),
const SizedBox(height: 12),
btn(
  context,
  'Donor Story Wall',
  Icons.favorite,
  const StoryWallPage(),
),
const SizedBox(height: 12),
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () {
 Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const EmergencyPage()),
);
},

    icon: const Icon(Icons.emergency, color: Colors.white),
    label: const Text("EMERGENCY SOS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 16)),
  ),
),
          ],
        ),
      ),
    );
  }
}

// ---------- ELIGIBILITY + NEXT DATE ----------
// Last donation + 90 din = Poroborti donation date
Map<String, String> eligibility(String lastStr) {
  try {
    final p = lastStr.split('/');
    final last = DateTime(int.parse(p[2]), int.parse(p[1]), int.parse(p[0]));
    final diff = DateTime.now().difference(last).inDays;
    final next = last.add(const Duration(days: 90));
    final nextStr = '${next.day}/${next.month}/${next.year}';
    if (diff >= 90)
      return {'status': '✅ Dite Parbe', 'next': 'Poroborti: Ekhoni dite parba'};
    return {
      'status': '❌ ${90 - diff} din por dite parbe',
      'next': 'Poroborti Date: $nextStr',
    };
  } catch (_) {
    return {'status': 'Date deoa nai', 'next': ''};
  }
}

// ---------- DONOR KHUJO : Group + Area diye Automatic Kacher Donor ----------
class DonorPage extends StatefulWidget {
  const DonorPage({super.key});
  @override
  State<DonorPage> createState() => _DonorPageState();
}

class _DonorPageState extends State<DonorPage> {
  String? group;
  String area = '';
  final groups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donor Khujo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: group,
                  hint: const Text('Kon Group er blood dorkar?'),
                  items: groups
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => group = v),
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Area Likho - Dhaka, Mirpur',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) => setState(() => area = v.toLowerCase()),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('donors')
                  .snapshots(),
              builder: (context, snap) {
                if (!snap.hasData)
                  return const Center(child: CircularProgressIndicator());
                var docs = snap.data!.docs.where((d) {
                  final data = d.data() as Map<String, dynamic>;
                  final g = group == null || data['bloodGroup'] == group;
                  final a =
                      area.isEmpty ||
                      (data['area'] ?? '').toString().toLowerCase().contains(
                        area,
                      );
                  return g && a;
                }).toList();
                // Kacher Area age dekhabe
                docs.sort((a, b) {
                  final da = (a.data() as Map<String, dynamic>)['area']
                      .toString()
                      .toLowerCase();
                  final db = (b.data() as Map<String, dynamic>)['area']
                      .toString()
                      .toLowerCase();
                  final sa = area.isEmpty ? 0 : (da.contains(area) ? 0 : 1);
                  final sb = area.isEmpty ? 0 : (db.contains(area) ? 0 : 1);
                  return sa.compareTo(sb);
                });
                if (docs.isEmpty)
                  return const Center(child: Text('Kono donor paoa jay nai'));
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    final info = eligibility(data['lastDonation'] ?? '');
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red,
                          child: Text(
                            data['bloodGroup'] ?? '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        title: Text(data['name'] ?? ''),
                        subtitle: Text(
                          '${data['area'] ?? ''} • Last: ${data['lastDonation'] ?? ''}\n${info['status']}\n${info['next']}',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.call, color: Colors.green),
                          onPressed: () => ScaffoldMessenger.of(context)
                              .showSnackBar(
                                SnackBar(
                                  content: Text('Call koro: ${data['mobile']}'),
                                ),
                              ),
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

// ---------- DONOR REGISTRATION : Group, Mobile, Last Date, Area Submit ----------
class DonorRegisterPage extends StatefulWidget {
  const DonorRegisterPage({super.key});
  @override
  State<DonorRegisterPage> createState() => _DonorRegisterPageState();
}

class _DonorRegisterPageState extends State<DonorRegisterPage> {
  final name = TextEditingController();
  final mobile = TextEditingController();
  final area = TextEditingController();
  final last = TextEditingController();
  String? group;
  final groups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  Future<void> save() async {
    if (name.text.isEmpty ||
        group == null ||
        mobile.text.isEmpty ||
        last.text.isEmpty ||
        area.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Sob ghor puron koro')));
      return;
    }
    await FirebaseFirestore.instance.collection('donors').add({
      'name': name.text.trim(),
      'bloodGroup': group,
      'mobile': mobile.text.trim(),
      'area': area.text.trim(),
      'lastDonation': last.text.trim(),
      'uid': FirebaseAuth.instance.currentUser?.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Submit Successful!')));
      Navigator.pop(context);
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donor Registration')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: group,
                hint: const Text('Blood Group'),
                items: groups
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => group = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mobile,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Mobile Number'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: area,
                decoration: const InputDecoration(
                  labelText: 'Area (Dhaka, Mirpur)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: last,
                decoration: const InputDecoration(
                  labelText: 'Last kobe blood diso? DD/MM/YYYY',
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: save,
                  child: const Text('Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- REQUEST : Oi Group er Donor der kache Notification ----------
class RequestPage extends StatefulWidget {
  const RequestPage({super.key});
  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage> {
  String? group;
  final area = TextEditingController();
  final groups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];
  Future<void> send() async {
    if (group == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Blood Group select koro')));
      return;
    }
    final all = await FirebaseFirestore.instance
        .collection('donors')
        .where('bloodGroup', isEqualTo: group)
        .get();
    await FirebaseFirestore.instance.collection('requests').add({
      'bloodGroup': group,
      'area': area.text.trim(),
      'time': FieldValue.serverTimestamp(),
      'by': FirebaseAuth.instance.currentUser?.email ?? 'Guest',
      'donorCount': all.docs.length,
    });
    if (mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Notification pathano hoye gese! $group group er ${all.docs.length} jon donor er kache jabe.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Blood Dorkar?')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: group,
              hint: const Text('Kon Group er blood dorkar?'),
              items: groups
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (v) => setState(() => group = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: area,
              decoration: const InputDecoration(labelText: 'Area / Hospital'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: send,
                child: const Text('Donor der kache Notification Pathao'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EmergencyPage extends StatelessWidget {
  const EmergencyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFEBEE),
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: const Text(
          '🚨 EMERGENCY SOS',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
  child: Padding(
    padding: const EdgeInsets.all(20),
    child: Column(
          children: [
            const SizedBox(height: 10),
            const Icon(Icons.warning_amber_rounded, size: 90, color: Colors.red),
            const SizedBox(height: 10),
            const Text(
              'Joruri Rokto Dorkar?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Eita chap dile kacher sokol donor er kache emergency alert jabe.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 25),
            TextField(
              decoration: InputDecoration(
                labelText: 'Hospital / Location',
                prefixIcon: const Icon(Icons.location_on, color: Colors.red),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: const Icon(Icons.phone, color: Colors.red),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('SOS Pathano Hoye Gese! 🚨'),
                      content: const Text('Kacher 12 jon donor ke emergency alert pathano hoyeche. Tara khub taratari jogajog korbe.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Thik Ache'),
                        ),
                      ],
                    ),
                  );
                },
                child: const Text(
                  'SOS SEND KORO 🚨',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.local_hospital, color: Colors.red),
                label: const Text('Ambulance ke Call Koro', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                onPressed: () async {
  final Uri url = Uri(scheme: 'tel', path: '999');
  await launchUrl(url);
},
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
            SizedBox(
  height: 55,
  child: OutlinedButton.icon(
    icon: const Icon(Icons.local_hospital, color: Colors.blue),
    label: const Text('Nikotborti hospital khujo'),
    onPressed: () async {
      final Uri url = Uri.parse('https://www.google.com/maps/search/hospital+near+me');
      await launchUrl(url);
    },
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.blue),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
),
SizedBox(height: 12),
SizedBox(
  height: 55,
  child: OutlinedButton.icon(
    icon: const Icon(Icons.local_police, color: Colors.green),
    label: const Text('Police ke Call Koro'),
    onPressed: () async {
      final Uri url = Uri(scheme: 'tel', path: '999');
      await launchUrl(url);
    },
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.green),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  ),
),
          ],
              ), // Column
    ), // Padding
  ), // SingleChildScrollView
); // Scaffold
  }
}


class BloodMatchPage extends StatefulWidget {
  const BloodMatchPage({super.key});
  @override
  State<BloodMatchPage> createState() => _BloodMatchPageState();
}

class _BloodMatchPageState extends State<BloodMatchPage> {
  String selected = 'A+';
  Map<String, List<String>> donorsFor = {
    'A+': ['A+', 'A-', 'O+', 'O-'],
    'A-': ['A-', 'O-'],
    'B+': ['B+', 'B-', 'O+', 'O-'],
    'B-': ['B-', 'O-'],
    'AB+': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
    'AB-': ['AB-', 'A-', 'B-', 'O-'],
    'O+': ['O+', 'O-'],
    'O-': ['O-'],
  };
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Smart Blood Matching')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tomar Blood Group Select Koro:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: selected,
              isExpanded: true,
              items: donorsFor.keys.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
              onChanged: (v) => setState(() => selected = v!),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$selected ke kara dite parbe?', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  Wrap(spacing: 8, children: donorsFor[selected]!.map((g) => Chip(label: Text(g))).toList()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StoryWallPage extends StatefulWidget {
  const StoryWallPage({super.key});
  @override
  State<StoryWallPage> createState() => _StoryWallPageState();
}

class _StoryWallPageState extends State<StoryWallPage> {
  final nameC = TextEditingController();
  final storyC = TextEditingController();

  final stories = [
    {'name': 'Rahim - Dhaka', 'text': 'Ami 3 bar blood disi, ekbar ekta bacchar jibon bachse. Eto khushi age kokhono lage nai!'},
    {'name': 'Mim - Chattogram', 'text': 'Prothom bar voy lagsilo, kintu nurse apu eto valo chilo. Ekhon ami regular donor.'},
    {'name': 'Arif - Sylhet', 'text': 'Amar O- blood, rare. Call asle ami douray jai. Sobai ke bolbo, rokto dao, jibon bachao.'},
  ];

  void addStory() {
    if (nameC.text.isEmpty || storyC.text.isEmpty) return;
    setState(() {
      stories.insert(0, {'name': nameC.text, 'text': storyC.text});
      nameC.clear();
      storyC.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donor Story Wall')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Tomar Name - City', border: OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: storyC, decoration: const InputDecoration(labelText: 'Tomar Story Likho...', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(onPressed: addStory, child: const Text('Story Post Koro')),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: stories.length,
              itemBuilder: (context, i) {
                final s = stories[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.favorite, color: Colors.red)),
                    title: Text(s['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(s['text']!),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}