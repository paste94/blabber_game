# Blabber - Specifiche di Progetto (Flutter / Android)

## 1. Panoramica
**Blabber** è un party game mobile per due squadre (stile Tabù) giocato passandosi un singolo smartphone. L'app deve essere veloce, leggibile da più persone e funzionare completamente offline.

## 2. Regole di Gioco e Flusso
1. **Setup Partita:**
   - Due squadre: Squadra A e Squadra B (possibilità di rinominarle opzionale, default "Squadra A" / "Squadra B").
   - L'app estrae casualmente quale squadra inizia.
   - I giocatori delle due squadre si alternano a ogni turno (A -> B -> A -> B...).

2. **Pre-Turno (Schermata di passaggio):**
   - Mostra quale squadra deve giocare (es. "Tocca alla Squadra A - Passa il telefono al Blabber!").
   - Un pulsante principale **"VAI!"** avvia il turno e il timer.

3. **Turno Attivo (60 secondi):**
   - **Timer:** Parte da `60` secondi e scala ogni secondo.
   - **Card Centrale:** Mostra:
     - La **Parola** da far indovinare (in grande).
     - Il **Limite di parole** (`1` a `5`, estratto casualmente per ogni parola): indica il numero MASSIMO di parole che il Blabber può pronunciare per farla indovinare.
   - **Azioni:**
     - **"OK!" (Indovinata):** `+1` punto alla squadra di turno, passa immediatamente alla parola successiva (con un nuovo numero da 1 a 5).
     - **"ERRORE" (Sbagliata / Passa):** `0` punti, sottrae **5 secondi** dal timer, passa immediatamente alla parola successiva.
   - **Fine Turno:** Scatta quando il timer raggiunge `0` (anche a causa di una penalità di -5s se il tempo residuo era ≤ 5s).

4. **Fine Turno / Riepilogo Intermedio:**
   - Mostra il punteggio aggiornato di entrambe le squadre e quanti punti sono stati fatti nel turno appena concluso.
   - Due opzioni:
     - **"AVANTI"**: Passa alla schermata Pre-Turno della squadra avversaria.
     - **"TERMINA PARTITA"**: Chiude la partita e va alla schermata finale.

5. **Fine Partita:**
   - Mostra il punteggio finale, proclama la squadra vincitrice (o gestisce il pareggio) e offre un pulsante **"Nuova Partita"**.

## 3. Gestione Dati (Parole)
- Includere un dataset iniziale di almeno **150-200 parole italiane** variegate (oggetti, azioni, luoghi, concetti) in un file JSON locale (`assets/words-ita.json`).
- **Regola di non ripetizione:** Le parole già uscite nella partita corrente non devono ripetersi finché non si esaurisce l'intero mazzo.

## 4. Architettura e Vincoli Tecnici
- **Framework:** Flutter (target primario Android, orientamento Portrait bloccato).
- **Dipendenze:** Mantieni il progetto leggero. Usa `flutter_riverpod` per lo state management della partita (evita over-engineering), specialmente per timer e contatori punti. 
- **Struttura cartelle:**
  - `lib/models/` (es. `game_state.dart`, `team.dart`, `word_card.dart`)
  - `lib/providers/` (logica di gioco e gestione timer)
  - `lib/screens/` (`home_screen.dart`, `ready_screen.dart`, `game_screen.dart`, `turn_summary_screen.dart`, `game_over_screen.dart`)
  - `lib/data/` (caricamento e mescolamento parole)
- **UX / UI:**
  - Design pulito, contrasto elevato, font molto grandi per la parola e il numero (1-5).
  - Feedback visivo/sonoro chiaro (es. colore rosso o flash sul timer quando si perdono 5 secondi, verde su OK).
  - I pulsanti "OK!" e "ERRORE" devono essere grandi, ben distanziati e posizionati nella metà inferiore dello schermo per evitare tocchi accidentali.
  - Gestire il tasto "Indietro" di Android durante il turno attivo (chiedere conferma prima di abbandonare la partita).

## 5. Criteri di Sviluppo (Per Claude)
- Procedi per step: prima crea la struttura e il modello dati + logica del timer, poi le schermate.
- Scrivi unit test per la logica del timer (inclusa la penalità di -5 secondi) e per l'estrazione non ripetuta delle parole.