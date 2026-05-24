import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class EscalaScreen extends StatefulWidget {
  const EscalaScreen({super.key});

  @override
  State<EscalaScreen> createState() => _EscalaScreenState();
}

class _EscalaScreenState extends State<EscalaScreen> {
  final ApiService _api = ApiService();
  EscalaSemanal? _escala;
  bool _carregando = true;
  late DateTime _semanaAtual;

  @override
  void initState() {
    super.initState();
    final hoje = DateTime.now();
    _semanaAtual = hoje.subtract(Duration(days: hoje.weekday - 1));
    _carregar();
  }

  String get _dataInicioFormatada =>
      DateFormat('yyyy-MM-dd').format(_semanaAtual);

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    try {
      final escala = await _api.buscarEscalaSemanal(_dataInicioFormatada);
      setState(() => _escala = escala);
    } catch (e) {
      _mostrarErro(e.toString());
    } finally {
      setState(() => _carregando = false);
    }
  }

  void _mostrarErro(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  void _semanaAnterior() {
    setState(
      () => _semanaAtual = _semanaAtual.subtract(const Duration(days: 7)),
    );
    _carregar();
  }

  void _proximaSemana() {
    setState(() => _semanaAtual = _semanaAtual.add(const Duration(days: 7)));
    _carregar();
  }

  Future<void> _adicionarPlantao() async {
    if (_escala == null || _escala!.profissionais.isEmpty) {
      _mostrarErro('Cadastre profissionais primeiro!');
      return;
    }

    ProfissionalEscala? profSel;
    DateTime? dataSel;
    Turno? turnoSel;
    final dias = List.generate(7, (i) => _semanaAtual.add(Duration(days: i)));

    final resultado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Novo Plantão'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<ProfissionalEscala>(
                  decoration: const InputDecoration(labelText: 'Profissional'),
                  items: _escala!.profissionais
                      .map(
                        (p) => DropdownMenuItem(value: p, child: Text(p.nome)),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => profSel = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<DateTime>(
                  decoration: const InputDecoration(labelText: 'Data'),
                  items: dias
                      .map(
                        (d) => DropdownMenuItem(
                          value: d,
                          child: Text(DateFormat('dd/MM/yyyy').format(d)),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => dataSel = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Turno>(
                  decoration: const InputDecoration(labelText: 'Turno'),
                  items: Turno.values
                      .map(
                        (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => turnoSel = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (profSel == null || dataSel == null || turnoSel == null)
                  return;
                try {
                  await _api.criarPlantao(
                    profSel!.id,
                    DateFormat('yyyy-MM-dd').format(dataSel!),
                    turnoSel!.name,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
    if (resultado == true) _carregar();
  }

  List<DateTime> get _diasDaSemana =>
      List.generate(7, (i) => _semanaAtual.add(Duration(days: i)));

  @override
  Widget build(BuildContext context) {
    final diasNomes = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    final dias = _diasDaSemana;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Escala Semanal'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _carregar),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarPlantao,
        icon: const Icon(Icons.add),
        label: const Text('Plantão'),
      ),
      body: Column(
        children: [
          // Navegação de semana
          Container(
            color: Colors.blue.shade50,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _semanaAnterior,
                ),
                Text(
                  '${DateFormat('dd/MM').format(dias.first)} – ${DateFormat('dd/MM/yyyy').format(dias.last)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _proximaSemana,
                ),
              ],
            ),
          ),
          // Grade semanal
          if (_carregando)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_escala == null || _escala!.profissionais.isEmpty)
            const Expanded(
              child: Center(child: Text('Nenhum profissional cadastrado.')),
            )
          else
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      Colors.blue.shade100,
                    ),
                    columns: [
                      const DataColumn(
                        label: Text(
                          'Profissional',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const DataColumn(
                        label: Text(
                          'Horas',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      ...List.generate(
                        7,
                        (i) => DataColumn(
                          label: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                diasNomes[i],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                DateFormat('dd/MM').format(dias[i]),
                                style: const TextStyle(fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    rows: _escala!.profissionais.map((prof) {
                      return DataRow(
                        color: prof.limiteAtingido
                            ? WidgetStateProperty.all(Colors.orange.shade50)
                            : null,
                        cells: [
                          DataCell(
                            Row(
                              children: [
                                Text(prof.nome),
                                if (prof.limiteAtingido) ...[
                                  const SizedBox(width: 4),
                                  const Tooltip(
                                    message: 'Limite atingido',
                                    child: Icon(
                                      Icons.warning,
                                      color: Colors.orange,
                                      size: 16,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          DataCell(
                            Text(
                              '${prof.horasAlocadas}/${prof.cargaHorariaSemanal}h',
                              style: TextStyle(
                                color: prof.limiteAtingido
                                    ? Colors.orange
                                    : Colors.black,
                                fontWeight: prof.limiteAtingido
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                          ...dias.map((dia) {
                            final key = DateFormat('yyyy-MM-dd').format(dia);
                            final turno = prof.plantoesPorDia[key];
                            return DataCell(
                              turno == null
                                  ? const Text(
                                      '–',
                                      style: TextStyle(color: Colors.grey),
                                    )
                                  : GestureDetector(
                                      onTap: () async {
                                        final plantaoId =
                                            prof.plantaoIdPorDia[key];
                                        if (plantaoId == null) return;
                                        final confirmar = await showDialog<bool>(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            title: const Text(
                                              'Excluir plantão',
                                            ),
                                            content: Text(
                                              'Deseja excluir o plantão de ${prof.nome} - ${turno.label}?',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  false,
                                                ),
                                                child: const Text('Cancelar'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  true,
                                                ),
                                                child: const Text(
                                                  'Excluir',
                                                  style: TextStyle(
                                                    color: Colors.red,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmar == true) {
                                          try {
                                            await _api.excluirPlantao(
                                              plantaoId,
                                            );
                                            _carregar();
                                          } catch (e) {
                                            _mostrarErro(e.toString());
                                          }
                                        }
                                      },
                                      child: _TurnoChip(turno: turno),
                                    ),
                            );
                          }),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          // Legenda
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 16,
              children: [
                _LegendaItem(cor: Colors.blue.shade200, label: 'Manhã (M)'),
                _LegendaItem(cor: Colors.green.shade200, label: 'Tarde (T)'),
                _LegendaItem(cor: Colors.purple.shade200, label: 'Noite (N)'),
                _LegendaItem(
                  cor: Colors.orange.shade100,
                  label: 'Limite atingido',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TurnoChip extends StatelessWidget {
  final Turno turno;
  const _TurnoChip({required this.turno});

  Color get _cor {
    switch (turno) {
      case Turno.MANHA:
        return Colors.blue.shade200;
      case Turno.TARDE:
        return Colors.green.shade200;
      case Turno.NOITE:
        return Colors.purple.shade200;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _cor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        turno.abrev,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _LegendaItem extends StatelessWidget {
  final Color cor;
  final String label;
  const _LegendaItem({required this.cor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
