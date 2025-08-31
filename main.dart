import 'package:flutter/material.dart';

void main() {
  runApp(CampXStudentApp());
}

class CampXStudentApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampX Digital Campus',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _passwordVisible = false;

  void _login() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: _usernameCtrl.text)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('login — CampX Campus')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            TextFormField(
              controller: _usernameCtrl,
              decoration: InputDecoration(labelText: 'Username'),
              validator: (v) => v == null || v.isEmpty ? 'Enter username' : null,
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _passwordCtrl,
              obscureText: !_passwordVisible,
              decoration: InputDecoration(
                labelText: 'Password',
                suffixIcon: IconButton(
                  icon: Icon(_passwordVisible ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                ),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Enter password' : null,
            ),
            SizedBox(height: 24),
            ElevatedButton(onPressed: _login, child: Text('Login'))
          ]),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  final String user;
  HomeScreen({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $user'),
        actions: [
          IconButton(
              icon: Icon(Icons.logout),
              onPressed: () => Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => LoginScreen()))),
        ],
      ),
      body: Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton(
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AttendanceCalculator())),
              child: Text('Overall Attendance')),
          ElevatedButton(
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute(builder: (_) => SubjectAttendanceScreen())),
              child: Text('Subject-wise Attendance')),
        ]),
      ),
    );
  }
}

class AttendanceCalculator extends StatefulWidget {
  @override
  State<AttendanceCalculator> createState() => _AttendanceCalculatorState();
}

class _AttendanceCalculatorState extends State<AttendanceCalculator> {
  final _attendedCtrl = TextEditingController();
  final _totalCtrl = TextEditingController();
  String _result = '';

  void _calc() {
    final a = int.tryParse(_attendedCtrl.text) ?? 0;
    final t = int.tryParse(_totalCtrl.text) ?? 0;
    setState(() {
      if (a > 0 && t > 0) {
        final pct = (a / t) * 100;
        _result = 'Overall Attendance: ${pct.toStringAsFixed(2)}%';
      } else {
        _result = 'Enter positive numbers';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Overall Attendance')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextField(
            controller: _attendedCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Classes Attended'),
          ),
          SizedBox(height: 12),
          TextField(
            controller: _totalCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: 'Total Classes'),
          ),
          SizedBox(height: 24),
          ElevatedButton(onPressed: _calc, child: Text('Calculate')),
          SizedBox(height: 24),
          Text(_result, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

class SubjectData {
  String name;
  int attended;
  int total;
  SubjectData(this.name, {this.attended = 0, this.total = 0});
}

class SubjectAttendanceScreen extends StatefulWidget {
  @override
  State<SubjectAttendanceScreen> createState() => _SubjectAttendanceScreenState();
}

class _SubjectAttendanceScreenState extends State<SubjectAttendanceScreen> {
  final List<SubjectData> subjects = [
    SubjectData('PPL', attended: 12, total: 15),
    SubjectData('DAA', attended: 15, total: 21),
    SubjectData('DEVOPS', attended: 18, total: 30),
    SubjectData('DDB', attended: 15, total: 25),
  ];

  void _update(int i, bool present) {
    setState(() {
      subjects[i].total++;
      if (present) subjects[i].attended++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Subject-wise Attendance')),
      body: ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: subjects.length,
        itemBuilder: (context, idx) {
          final s = subjects[idx];
          final pct = s.total > 0 ? (s.attended / s.total) * 100 : 0.0;
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(s.name),
              subtitle: Text(
                  '${s.attended}/${s.total} — ${pct.toStringAsFixed(2)}%'),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                    icon: Icon(Icons.check, color: Colors.green),
                    onPressed: () => _update(idx, true)),
                IconButton(
                    icon: Icon(Icons.close, color: Colors.red),
                    onPressed: () => _update(idx, false)),
              ]),
            ),
          );
        },
      ),
    );
  }
}
