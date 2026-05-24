// Enums
enum Categoria { MEDICO, ENFERMEIRO, TECNICO }

extension CategoriaLabel on Categoria {
  String get label {
    switch (this) {
      case Categoria.MEDICO:
        return 'Médico';
      case Categoria.ENFERMEIRO:
        return 'Enfermeiro';
      case Categoria.TECNICO:
        return 'Técnico';
    }
  }
}

enum Turno { MANHA, TARDE, NOITE }

extension TurnoLabel on Turno {
  String get label {
    switch (this) {
      case Turno.MANHA:
        return 'Manhã (07–13h)';
      case Turno.TARDE:
        return 'Tarde (13–19h)';
      case Turno.NOITE:
        return 'Noite (19–07h)';
    }
  }

  String get abrev {
    switch (this) {
      case Turno.MANHA:
        return 'M';
      case Turno.TARDE:
        return 'T';
      case Turno.NOITE:
        return 'N';
    }
  }
}

// Profissional
class Profissional {
  final int id;
  final String nome;
  final String registro;
  final Categoria categoria;
  final int cargaHorariaSemanal;
  final int horasAlocadasSemana;
  final bool limiteAtingido;

  Profissional({
    required this.id,
    required this.nome,
    required this.registro,
    required this.categoria,
    required this.cargaHorariaSemanal,
    required this.horasAlocadasSemana,
    required this.limiteAtingido,
  });

  factory Profissional.fromJson(Map<String, dynamic> json) {
    return Profissional(
      id: json['id'],
      nome: json['nome'],
      registro: json['registro'],
      categoria: Categoria.values.firstWhere(
        (e) => e.name == json['categoria'],
      ),
      cargaHorariaSemanal: json['cargaHorariaSemanal'],
      horasAlocadasSemana: json['horasAlocadasSemana'] ?? 0,
      limiteAtingido: json['limiteAtingido'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'registro': registro,
    'categoria': categoria.name,
    'cargaHorariaSemanal': cargaHorariaSemanal,
  };
}

// Escala Semanal
class ProfissionalEscala {
  final int id;
  final String nome;
  final String registro;
  final Categoria categoria;
  final int cargaHorariaSemanal;
  final int horasAlocadas;
  final bool limiteAtingido;
  final Map<String, Turno?> plantoesPorDia;
  final Map<String, int?> plantaoIdPorDia;

  ProfissionalEscala({
    required this.id,
    required this.nome,
    required this.registro,
    required this.categoria,
    required this.cargaHorariaSemanal,
    required this.horasAlocadas,
    required this.limiteAtingido,
    required this.plantoesPorDia,
    required this.plantaoIdPorDia,
  });

  factory ProfissionalEscala.fromJson(Map<String, dynamic> json) {
    final Map<String, Turno?> dias = {};
    final raw = json['plantoesPorDia'] as Map<String, dynamic>;
    raw.forEach((key, value) {
      dias[key] = value == null
          ? null
          : Turno.values.firstWhere((e) => e.name == value);
    });

    final Map<String, int?> ids = {};
    final rawIds = json['plantaoIdPorDia'] as Map<String, dynamic>;
    rawIds.forEach((key, value) {
      ids[key] = value == null ? null : (value as num).toInt();
    });

    return ProfissionalEscala(
      id: json['id'],
      nome: json['nome'],
      registro: json['registro'],
      categoria: Categoria.values.firstWhere(
        (e) => e.name == json['categoria'],
      ),
      cargaHorariaSemanal: json['cargaHorariaSemanal'],
      horasAlocadas: json['horasAlocadas'] ?? 0,
      limiteAtingido: json['limiteAtingido'] ?? false,
      plantoesPorDia: dias,
      plantaoIdPorDia: ids,
    );
  }
}

class EscalaSemanal {
  final String semanaInicio;
  final String semanaFim;
  final List<ProfissionalEscala> profissionais;

  EscalaSemanal({
    required this.semanaInicio,
    required this.semanaFim,
    required this.profissionais,
  });

  factory EscalaSemanal.fromJson(Map<String, dynamic> json) {
    return EscalaSemanal(
      semanaInicio: json['semanaInicio'],
      semanaFim: json['semanaFim'],
      profissionais: (json['profissionais'] as List)
          .map((p) => ProfissionalEscala.fromJson(p))
          .toList(),
    );
  }
}
