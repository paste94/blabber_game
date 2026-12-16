# Changelog

## [Non rilasciato] — 2026-12-09

### Tema "Warm Tabletop"
- Nuova palette chiara: sfondo crema, carte bianche, bordi d'inchiostro e ombre nette.
- Colori dedicati per Squadra A (corallo) e Squadra B (ciano), con varianti `base`, `strong` e `soft`.
- Font **Fredoka** tramite `google_fonts`, incluso negli asset (`assets/google_fonts/`, licenza OFL): nessun download a runtime, funziona offline.
- Stili, durate e curve delle animazioni centralizzati in `lib/theme/app_theme.dart` (`AppTextStyles`, `AppDecorations`, `AppMotion`).

### Schermata di gioco ridisegnata
- **Carta da gioco** per la parola: cornice nel colore della squadra, indici d'angolo con il limite, parola in grande.
- **Medaglione senape** con "MAX N PAROLE" (o "PAROLA" se N = 1): il limite è l'elemento più visibile dopo la parola.
- **Cambio carta animato**: la nuova carta entra da destra con una leggera rotazione, quella giocata esce a sinistra.
- **Timer** su una card con barra di avanzamento nel colore della squadra. Negli ultimi 10 secondi diventa rosso e pulsa, salvo che il sistema chieda animazioni ridotte.
- **Badge "−5s"** vicino al timer a ogni ERRORE, con una breve tinta rossa della card.
- **Badge "+1"** vicino ai punti a ogni OK!, con il numero dei punti che sale.
- I badge rimbalzano, salgono e sfumano. Con tocchi rapidi più badge si sovrappongono.
- **Pulsanti OK!/ERRORE tattili** (nuovo widget `Pressable`): circa il 27% dell'altezza dello schermo, icone grandi, il pulsante scende alla pressione.
- **Flash a tutto schermo** più morbido: opacità più bassa e dissolvenza graduale.

### Palette pastello
- Colori più tenui: giallo burro (`#FFD36E`), menta (`#8EDBAE`), corallo pastello (`#FF9B95`); squadre in corallo (`#FFA8A3`) e azzurro (`#8ED0F0`) pastello.
- Sopra i riempimenti pastello il testo è inchiostro (non più bianco): contrasto alto senza colori sparati.
- Nuove varianti scure per il testo (`successText`, `errorText`); timer d'urgenza e punti le usano.
- Barra di stato e barra di navigazione nel colore dello sfondo, con icone scure.

### Tutte le schermate nello stile "tavolo da gioco"
- `BigButton` ora è tattile (bordo, ombra netta, pressione) e accetta un'icona: vale per INIZIA, VAI!, AVANTI, TERMINA PARTITA, FATTO, GIRO SUPPLEMENTARE, NUOVA PARTITA.
- **Home** ridisegnata:
  - logo "BLABBER" in un fumetto giallo, come l'icona;
  - "tessere" delle squadre con badge A/B;
  - card "Fine partita" con selettore a pillola in inchiostro (il giallo resta riservato a INIZIA) e stepper con pulsanti tondi;
  - riga compatta per gli effetti sonori;
  - contenuto centrato in verticale, senza vuoto morto.
- **Pronti**: la squadra di turno su una carta nel suo colore; VAI! nel colore della squadra.
- **Riepilogo**:
  - pillola "TEMPO SCADUTO!";
  - risultato del turno su una carta della squadra, con il pulsante PAROLE dentro;
  - punteggi evidenziati.
- **Pannello parole**: righe a carta, chip OK/ERRORE pastello bordati, bordo d'inchiostro sul pannello.
- **Fine partita**: medaglione con coppa (o stretta di mano) che entra con un rimbalzo, nome del vincitore nel colore della squadra.
- **Scoreboard**: carte bordate con pallino della squadra; quella evidenziata ha il fondo colorato.
- Nuovi widget condivisi `InfoPill` e `TeamDot`; nessuno stile di testo scritto a mano nelle schermate (nuovi `caption`, `small`, `field`, `rowTitle`, `chip`, `segment` in `AppTextStyles`).
- Dialog "Abbandonare la partita?" con bordo d'inchiostro e testi Fredoka.

### Info: regolamento e About
- Pulsante tondo **info** in alto a destra nella Home, apre la schermata **Info** con due schede:
  - **Regolamento**: squadre, carta e limite, turno (OK!/ERRORE, −5 s), correzioni a fine turno, modalità di fine partita, pareggio e giro supplementare, pause. Il testo sta in `lib/data/game_rules.dart`.
  - **About**: nome, descrizione, versione e build reali (nuova dipendenza `package_info_plus`), sviluppatore, crediti del font e pulsante "Licenze open source".
- Dati dello sviluppatore (nome ed email) in `lib/data/developer_info.dart`; le voci vuote, come il sito, non vengono mostrate.
- Il pulsante tondo e il selettore a pillola diventano widget condivisi (`RoundIconButton`, `PillSelector`).
- Home: logo e spaziature leggermente compattati per far posto al pulsante info senza dover scorrere.

### Grammatica visiva: cosa si preme e cosa no
- Regola unica in tutta l'app:
  - **ombra netta in basso = si può premere** (pulsanti grandi, pulsanti tondi, chip OK/ERRORE correggibili);
  - **pannelli e informazioni piatti**, con bordo sottile e senza ombra (tessere squadre, card "Fine partita", timer, punti, punteggi, carte di Pronti/Riepilogo, regolamento, About);
  - i campi di testo sono piatti con fondo tenue e matita.
- Nuove decorazioni in `AppDecorations`: `raised` (pulsanti) e `panel` (contenuti), al posto della vecchia `card`.
- La carta della parola resta una "carta vera" grazie a due carte storte sotto (un mazzo), invece dell'ombra da pulsante.
- Tolte le ombre da logo, medaglioni e badge "+1"/"−5s". Il pulsante tondo ha ora l'ombra in basso come gli altri pulsanti.
- Switch "Effetti sonori" giallo e inchiostro, come le altre azioni, al posto del verde.
- Home: più spazio tra il logo e la sezione Squadre; tessere squadra leggermente più basse.

### Correzioni
- Timer: la barra di avanzamento copriva il bordo inferiore e gli angoli arrotondati della card. Ora il bordo è disegnato sopra il contenuto e la barra resta dentro la sagoma.

- `.gitignore`: esclusa la cartella `dist/` con gli APK per l'installazione manuale.

### Nuovo mazzo di parole
- `assets/words-ita.json` sostituito da un nuovo mazzo di **150 parole**:
  - 40 oggetti;
  - 30 animali;
  - 40 concetti;
  - 20 parole composte unite (es. "portachiavi", "pescespada");
  - 20 espressioni (es. "luna di miele", "colpo di fulmine").
- Nessuna parola in comune con il vecchio mazzo; tutte le voci hanno al massimo 18 caratteri, così si leggono su una riga della carta.
- Il vecchio mazzo (192 parole) resta in `assets/words-ita_old.json`, non incluso nell'app.

### Test
- Aggiornato `game_flow_test`: comparsa e scomparsa dei badge "+1" e "−5s", punti nella nuova card, stato di urgenza del timer a 10 secondi.
- Nuovo `home_screen_test`: stepper di Punti/Turni (passo e minimo) e nomi delle squadre passati alla partita.
- Nuovo `info_screen_test`: apertura di Info, schede Regolamento/About, versione mostrata, ritorno alla Home; il regolamento cita le durate reali (60 s, −5 s).
