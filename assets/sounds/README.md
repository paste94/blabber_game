# Effetti sonori

Mettere qui i file audio (licenza CC0), con questi nomi esatti:

| File | Quando suona |
|---|---|
| `ok.<ext>` | Parola indovinata ("OK!") |
| `error.<ext>` | Errore / passo (-5 secondi) |
| `turn_end.<ext>` | Fine del turno (tempo scaduto) |

`<ext>` può essere `mp3`, `wav`, `ogg` o `m4a`. Consigliati suoni brevi (meno di 1 secondo).
Se un file manca, l'app funziona lo stesso: quell'effetto è muto.
Dopo aver aggiunto i file serve un nuovo `flutter run` (un hot reload non basta).
