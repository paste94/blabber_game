---
name: flutter-ui-polish
description: Migliora l'estetica, la tipografia, le animazioni e il feedback tattile dell'app Flutter trasformandola in un party game moderno, vivace e ad alto contrasto.
---

Quando crei o rifinisci schermate e widget in `lib/screens/`, `lib/widgets/` o `lib/theme/`:

1. **Identità Visiva "Party Game" (Niente grigi piatti):**
   - Usa una palette audace e ad alto contrasto (es. sfondo scuro profondo `#121420` con card luminose, oppure sfondo chiaro caldo `#FFF8F0` con accenti vibranti).
   - Differenzia visivamente le due squadre con due colori distinti e saturi (es. **Corallo/Arancio** `#FF5A5F` per Squadra A e **Ciano/Elettrico** `#00A8E8` per Squadra B). L'intera UI del turno (bordi, badge, accenti) deve riflettere il colore della squadra attiva.

2. **Gerarchia Tipografica Estrema:**
   - La **parola da indovinare** deve essere l'elemento dominante (`fontSize: 40-48`, `FontWeight.w900`, tracking stretto).
   - Il **numero limite (1-5)** deve essere racchiuso in un badge/pillola ad altissimo contrasto con etichetta chiara (es. `"MAX 3 PAROLE"`).
   - Usa font espressivi (es. `GoogleFonts.fredoka` o `GoogleFonts.poppins` / `Outfit` se aggiungi `google_fonts`, oppure stili bold ben calibrati).

3. **Card e Pulsanti "Tattili" (Stile Gioco da Tavolo):**
   - Dai profondità alle card con bordi arrotondati generosi (`BorderRadius.circular(24)`), bordi spessi (`BorderSide(width: 3)`) e ombre nette (stile neo-brutalismo morbido / gioco di carte).
   - I pulsanti **"OK!"** (verde smeraldo) ed **"ERRORE"** (rosso acceso) devono occupare almeno il 25-30% inferiore dello schermo, avere icone grandi (`Icons.check_rounded`, `Icons.close_rounded`) ed effetto pressione evidente (`InkWell` / animazione scale).

4. **Micro-animazioni e Feedback Sensoriale:**
   - **Cambio parola:** Usa `AnimatedSwitcher` con leggero slide/scale quando appare una nuova parola.
   - **Urgenza Timer:** Negli ultimi 10 secondi, il timer deve cambiare colore (rosso/ambra) e pulsare leggermente (`AnimatedScale`).
   - **Penalità -5s:** Quando si preme "ERRORE", mostra un feedback visivo immediato vicino al timer (es. badge flottante `"-5s"` in rosso che sfuma verso l'alto) + `HapticFeedback.heavyImpact()`.