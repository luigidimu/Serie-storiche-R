# Time-Series Forecasting (R): da AR/MA ad ARIMA con Rolling-Origin
Questo progetto nasce dall’esigenza di approfondire e rendere applicabile in contesti più reali un lavoro svolto all’università, in cui analizzavo i modelli AR e MA evidenziandone peculiarità, punti di forza e debolezze. Qui trasformo quella base teorica in una pipeline pratica e riutilizzabile in R per la previsione mensile, introducendo ARIMA e una valutazione Rolling-Origin (walk-forward) per ottenere metriche realistiche.

---
## recap su AR e MA
- AR(p): il valore attuale dipende linearmente dai p valori passati (autodipendenza).
  - Pro: interpreta bene persistenze/inerzia; parsimonioso.
  - Contro: può faticare su shock improvvisi o stagionalità marcate senza estensioni.

- MA(q): il valore attuale dipende da q shock (errori) passati.
  - Pro: gestisce bene errori serialmente correlati; utile per “ripulire” rumore strutturato.
  - Contro: meno intuitivo da spiegare al business; può richiedere più dati per stimare bene i parametri.

- ARIMA(p,d,q): combina AR e MA dopo d differenziazioni (per rendere la serie stazionaria).
  - Pro: flessibile, adatto a molte serie economiche reali; selezione automatica con auto.arima().
  - Contro: la scelta di differenziazioni e stagionalità va validata facendo attenzione a non sovra-adattare.
