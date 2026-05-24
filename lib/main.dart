import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/profissionais_screen.dart';
import 'screens/escala_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  runApp(const PlantoesApp());
}

class PlantoesApp extends StatelessWidget {
  const PlantoesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestão de Plantões',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceAtual = 0;

  final List<Widget> _telas = const [ProfissionaisScreen(), EscalaScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_indiceAtual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceAtual,
        onDestinationSelected: (i) => setState(() => _indiceAtual = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.people),
            label: 'Profissionais',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Escala',
          ),
        ],
      ),
    );
  }
}
