import 'package:flutter/material.dart';

/// Una sezione del regolamento mostrato nella schermata Info.
class RuleSection {
  const RuleSection({
    required this.icon,
    required this.title,
    required this.points,
  });

  final IconData icon;
  final String title;
  final List<String> points;
}

/// Regolamento di Blabber. Descrive il comportamento reale dell'app:
/// se cambiano le regole nel codice, va aggiornato anche qui.
const gameRules = <RuleSection>[
  RuleSection(
    icon: Icons.groups_rounded,
    title: 'Le squadre',
    points: [
      'Si gioca in due squadre con un solo telefono.',
      "L'app sceglie a caso quale squadra inizia; poi le squadre si "
          'alternano a ogni turno.',
      'Chi descrive le parole è il Blabber: a ogni turno passategli il '
          'telefono.',
    ],
  ),
  RuleSection(
    icon: Icons.style_rounded,
    title: 'La carta',
    points: [
      'Ogni carta mostra una parola da far indovinare alla propria squadra.',
      'Il numero nel medaglione (da 1 a 5) è il massimo di parole che il '
          'Blabber può pronunciare per farla indovinare.',
      'Il numero cambia a ogni carta.',
    ],
  ),
  RuleSection(
    icon: Icons.timer_rounded,
    title: 'Il turno',
    points: [
      'Ogni turno dura 60 secondi e parte quando si preme VAI!.',
      'OK!: parola indovinata, +1 punto e si passa alla carta successiva.',
      'ERRORE: parola sbagliata o saltata, nessun punto, −5 secondi e si '
          'passa alla carta successiva.',
      'Il turno finisce quando il tempo arriva a zero, anche per una '
          'penalità.',
      'Le parole non si ripetono finché non sono uscite tutte.',
    ],
  ),
  RuleSection(
    icon: Icons.edit_note_rounded,
    title: 'Correggere un tocco sbagliato',
    points: [
      'A fine turno, PAROLE mostra le parole giocate: toccando OK o ERRORE '
          'si cambia il risultato.',
      'Da ERRORE a OK: +1 punto e 5 secondi in più nel prossimo turno della '
          'stessa squadra.',
      'Da OK a ERRORE: −1 punto e 5 secondi in meno nel prossimo turno '
          'della stessa squadra.',
      "L'ultima parola, interrotta dal tempo, non si può correggere.",
    ],
  ),
  RuleSection(
    icon: Icons.flag_rounded,
    title: 'Fine partita',
    points: [
      'Si sceglie nella Home, prima di iniziare:',
      'Manuale: giocate quanto volete.',
      'Punti: la partita finisce quando una squadra raggiunge i punti '
          'stabiliti.',
      'Turni: ogni squadra gioca il numero di turni stabilito.',
      'La fine si controlla sempre a fine giro, quando entrambe le squadre '
          'hanno giocato lo stesso numero di turni.',
      'A fine giro potete anche chiudere la partita con TERMINA PARTITA.',
    ],
  ),
  RuleSection(
    icon: Icons.balance_rounded,
    title: 'Pareggio',
    points: [
      'Con i punti in parità si può fare un giro supplementare: un turno per '
          'squadra.',
      'Se dopo il giro c\'è ancora parità, si può farne un altro, finché '
          'una squadra non vince.',
    ],
  ),
  RuleSection(
    icon: Icons.pause_circle_rounded,
    title: 'Pause',
    points: [
      'Se si esce dall\'app o si preme Indietro durante un turno, il tempo '
          'si ferma e riparte quando si torna a giocare.',
    ],
  ),
];
