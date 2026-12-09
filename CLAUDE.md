# CLAUDE.md - Blabber (Flutter Party Game)

## Panoramica
**Blabber** è un party game mobile offline per Android sviluppato in Flutter. Due squadre si sfidano a turni da 60 secondi indovinando parole con un limite casuale di 1-5 parole per descriverle.

## Comandi Principali
- **Analisi statica:** `flutter analyze`
- **Esegui tutti i test:** `flutter test`
- **Formatta codice:** `dart format .`
- **Avvia app (debug):** `flutter run`
- **Build APK:** `flutter build apk --release`

## Struttura del Progetto (`lib/`)
- `lib/models/` — Modelli dati immutabili (es. `GameState`, `Team`, `WordCard`).
- `lib/providers/` — State management e logica di business (timer, punteggi, mazzo parole).
- `lib/screens/` — Schermate principali (`HomeScreen`, `ReadyScreen`, `GameScreen`, `TurnSummaryScreen`, `GameOverScreen`).
- `lib/widgets/` — Componenti UI riutilizzabili (es. `TimerDisplay`, `WordCardView`, `ActionButtons`).
- `lib/data/` — Repository per caricamento e mescolamento di `assets/words-ita.json`.
- `test/` — Unit test e widget test (speculare alla struttura di `lib/`).

## Convenzioni Tecniche e Architettura
- **State Management:** Usa `flutter_riverpod`. Non inserire logica di business o `Timer` dentro gli `StatefulWidget` delle schermate.
- **Immutabilità:** Usa modelli immutabili con metodi `copyWith`.
- **UI & UX:**
  - Orientamento bloccato in Portrait (`SystemChrome.setPreferredOrientations`).
  - Usa `const` constructors ovunque possibile.
  - Sfrutta `HapticFeedback` per le azioni critiche ("OK!" ed "ERRORE").
  - Mantieni i colori e gli stili centralizzati in un tema dedicato (`lib/theme/app_theme.dart`), evitando valori hardcoded ripetuti.
- **Gestione Timer & Edge Case:**
  - La penalità "ERRORE" sottrae 5 secondi: se `remainingSeconds <= 5`, il timer deve scendere a `0` e terminare immediatamente il turno (mai valori negativi).
  - Gestisci `AppLifecycleState` per mettere in pausa il timer se l'app va in background durante un turno attivo.

## Workflow e Definition of Done
Prima di considerare completato qualsiasi task di sviluppo:
1. Esegui `dart format .` sui file modificati.
2. Esegui `flutter analyze` e risolvi tutti gli eventuali warning o errori.
3. Scrivi o aggiorna gli unit test in `test/` se hai modificato la logica di gioco, ed esegui `flutter test`.
4. Non aggiungere nuove dipendenze in `pubspec.yaml` senza chiedere prima conferma.
5. Ogni volta che modifichi qualche cosa aggiungi una nota nel CHANGELOG.md per documentare il tutto.