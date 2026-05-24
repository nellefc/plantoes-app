import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class ProfissionaisScreen extends StatefulWidget {
  const ProfissionaisScreen({super.key});

  @override
  State<ProfissionaisScreen> createState() => _ProfissionaisScreenState();
}

class _ProfissionaisScreenState extends State<ProfissionaisScreen> {
  final ApiService _api = ApiService();
  List<Profissional> _profissionais = [];
  Categoria? _filtroCategoria;
  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() => _carregando = true);
    try {
      final lista = await _api.listarProfissionais(categoria: _filtroCategoria);
      setState(() => _profissionais = lista);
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

  void _mostrarSucesso(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  Future<void> _abrirFormulario({Profissional? profissional}) async {
    final nomeCtrl = TextEditingController(text: profissional?.nome ?? '');
    final registroCtrl = TextEditingController(
      text: profissional?.registro ?? '',
    );
    Categoria? categoriaSel = profissional?.categoria;
    int? cargaSel = profissional?.cargaHorariaSemanal;

    final resultado = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text(
            profissional == null ? 'Novo Profissional' : 'Editar Profissional',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nomeCtrl,
                  decoration: const InputDecoration(labelText: 'Nome'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: registroCtrl,
                  decoration: const InputDecoration(labelText: 'CRM/COREN'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Categoria>(
                  value: categoriaSel,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                  items: Categoria.values
                      .map(
                        (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => categoriaSel = v),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  value: cargaSel,
                  decoration: const InputDecoration(
                    labelText: 'Carga Horária Semanal',
                  ),
                  items: [20, 30, 40]
                      .map(
                        (h) => DropdownMenuItem(value: h, child: Text('${h}h')),
                      )
                      .toList(),
                  onChanged: (v) => setS(() => cargaSel = v),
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
                if (nomeCtrl.text.isEmpty ||
                    registroCtrl.text.isEmpty ||
                    categoriaSel == null ||
                    cargaSel == null) {
                  return;
                }
                try {
                  final dados = {
                    'nome': nomeCtrl.text,
                    'registro': registroCtrl.text,
                    'categoria': categoriaSel!.name,
                    'cargaHorariaSemanal': cargaSel,
                  };
                  if (profissional == null) {
                    await _api.criarProfissional(dados);
                  } else {
                    await _api.atualizarProfissional(profissional.id, dados);
                  }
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
    if (resultado == true) {
      _mostrarSucesso(
        profissional == null
            ? 'Profissional cadastrado!'
            : 'Profissional atualizado!',
      );
      _carregar();
    }
  }

  Future<void> _excluir(Profissional p) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: Text('Deseja excluir ${p.nome}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      try {
        await _api.excluirProfissional(p.id);
        _mostrarSucesso('Profissional excluído!');
        _carregar();
      } catch (e) {
        _mostrarErro(e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profissionais'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _carregar),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Text('Filtrar: '),
                const SizedBox(width: 8),
                DropdownButton<Categoria?>(
                  value: _filtroCategoria,
                  hint: const Text('Todos'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todos')),
                    ...Categoria.values.map(
                      (c) => DropdownMenuItem(value: c, child: Text(c.label)),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _filtroCategoria = val);
                    _carregar();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _profissionais.isEmpty
                ? const Center(child: Text('Nenhum profissional cadastrado.'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _profissionais.length,
                    itemBuilder: (context, index) {
                      final p = _profissionais[index];
                      return Card(
                        color: p.limiteAtingido ? Colors.orange.shade50 : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: p.limiteAtingido
                                ? Colors.orange
                                : Colors.blue,
                            child: Text(
                              p.categoria.name[0],
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(p.nome),
                              if (p.limiteAtingido) ...[
                                const SizedBox(width: 8),
                                const Tooltip(
                                  message: 'Limite de horas atingido',
                                  child: Icon(
                                    Icons.warning,
                                    color: Colors.orange,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${p.registro} • ${p.categoria.label} • ${p.cargaHorariaSemanal}h/sem • Alocado: ${p.horasAlocadasSemana}h',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                                onPressed: () =>
                                    _abrirFormulario(profissional: p),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _excluir(p),
                              ),
                            ],
                          ),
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
