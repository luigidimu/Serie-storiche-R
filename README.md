# Progetto di Analisi Serie Storiche (ARIMA) in R

Questo progetto è un'analisi di serie storiche realizzata in R, basata sul dataset `AirPassengers` disponibile direttamente in R.

L'analisi replica e aggiorna un progetto universitario sull'implementazione di modelli autoregressivi (AR), a media mobile (MA) e ARIMA.

## Obiettivo

L'obiettivo è analizzare una serie storica non stazionaria (che infatti presenta un chiaro trend di crescita e una forte stagionalità) e costruire un modello **SARIMA (Seasonal ARIMA)** in grado di:
1.  Identificare automaticamente i parametri migliori del modello (p, d, q) (P, D, Q).
2.  Usare i criteri **AIC/BIC** per la selezione del modello .
3.  Produrre una **previsione** per i futuri 3 anni .

## Strumenti Utilizzati
* **Linguaggio:** R
* **Librerie Principali:**
    * `forecast`: Per la funzione `auto.arima()` e `forecast()`.
    * `tseries`: Per il test di stazionarietà `adf.test()`.

## Concetti Chiave

### Stazionarietà (e la "I" di ARIMA)
Un modello ARIMA, così come i modelli AR e MA, richiede che la serie sia **stazionaria**, ovvero che la sua media e la sua varianza non cambino nel tempo. I nostri dati `AirPassengers` non sono stazionari: hanno un **trend** (la media sale ogni anno).
* **Necessaria Differenziazione (la 'I' per "Integrato")**
    * Invece di modellare i valori (es. 112, 118, 132), modelliamo la *differenza* tra un punto e il precedente (es. 6, 14...).
    * Questo processo "appiattisce" il trend e rende la serie stazionaria.
    * Il parametro **d** in ARIMA(p, **d**, q) indica *quante volte* abbiamo dovuto differenziare i dati.

### Le Componenti del Modello
* **AR: AutoRegressivo (parametro p)**
    * **L'idea:** "La memoria del passato". Il valore di oggi dipende dal valore di ieri.
* **MA: Media Mobile (parametro q)**
    * **L'idea:** "Gli 'shock' del passato". Il valore di oggi dipende dall'*errore* di previsione che abbiamo commesso ieri.

---

## Le motivazioni dietro al Modello

### 1. Perché dobbiamo preoccuparci della Stagionalità?

Guardando il grafico dei dati (`plot(ts_data, ...)`), vediamo che il numero di passeggeri **non** è casuale durante l'anno. C'è un picco chiaro ogni estate e un calo ogni inverno. Questo è un **pattern stagionale**.

Se usassimo un modello ARIMA semplice, questo ignorerebbe il ciclo annuale. Il nostro modello sarebbe sistematicamente sbagliato:
* Prevederebbe *troppo pochi* passeggeri ogni estate.
* Prevederebbe *troppi* passeggeri ogni inverno.

Gli errori (i residui) non sarebbero casuali, e il nostro test di diagnostica (`checkresiduals(auto_model)`) fallirebbe. Dobbiamo "insegnare" al modello questo ritmo annuale.

Un modello **ARIMA** `(p,d,q)` è "miope": guarda solo ai mesi *immediatamente* precedenti (es. lag 1, 2, 3) per fare una previsione.

Un modello **SARIMA (Seasonal ARIMA)** `(p,d,q)(P,D,Q)[s]` è più potente. È come avere **due modelli in uno** ed è la *soluzione* al problema della stagionalità.
1.  Il primo modello, `(p,d,q)`, gestisce il pattern a breve termine (mese-su-mese).
2.  Il secondo modello, `(P,D,Q)[s]`, gestisce il pattern a lungo termine (anno-su-anno) .

Nel nostro caso, `[s=12]` (mesi). Questo secondo modello permette al valore di Luglio 1955 di essere influenzato dal valore di Luglio 1954, "saltando" i 12 mesi intermedi. Usiamo SARIMA perché i nostri dati hanno *entrambi* i pattern (a breve e lungo termine) e dobbiamo modellarli tutti e due.

### 2. Processo Manuale SENZA utilizzare la funzione `auto.arima()` 

La funzione `auto.arima()` è un incredibile risparmio di tempo. Se non l'avessimo usata, avremmo dovuto seguire il **processo manuale Box-Jenkins**, che è un ciclo di "indovina-controlla-ripeti":

**Passo 1: Identificazione (I Grafici ACF e PACF)**
* Dovremmo plottare l'**ACF (Autocorrelation Function)** e la **PACF (Partial Autocorrelation Function)** dei nostri dati (dopo averli resi stazionari con la differenziazione).
* L'**ACF** ci mostra la correlazione *totale* (diretta e indiretta) con i lag passati.
* La **PACF** ci mostra solo la correlazione *diretta* (rimuovendo l'effetto dei lag intermedi).

**Passo 2: Indovinare i Parametri (p, q, P, Q)**
* Avremmo dovuto interpretare le forme di questi due grafici (un compito molto difficile!) per *indovinare* gli ordini dei modelli AR e MA .
* *Regola generale:*
    * Se la PACF "taglia" bruscamente al lag `p` e l'ACF "muore" lentamente -> Usiamo un modello **AR(p)**.
    * Se l'ACF "taglia" bruscamente al lag `q` e la PACF "muore" lentamente -> Usiamo un modello **MA(q)**.
    * (E lo stesso vale per i lag stagionali 12, 24, 36... per indovinare P e Q).

**Passo 3: Stima e Diagnostica (Il Loop)**
* Avremmo dovuto stimare il nostro modello "indovinato" (es. `ARIMA(1,1,1)(0,1,1)[12]`).
* Poi, avremmo dovuto eseguire `checkresiduals()` su quel modello.
* Se il p-value del Ljung-Box fosse stato basso (< 0.05), il nostro modello sarebbe stato sbagliato.
* Avremmo dovuto **tornare al Passo 2** e provare una combinazione diversa (es. `ARIMA(0,1,2)(1,1,1)[12]`).

**Passo 4: Confronto**
* Se avessimo trovato *più* modelli validi (con p-value alti), avremmo dovuto confrontare manualmente i loro criteri **AIC/BIC** per trovare il migliore.

**Conclusione:** La funzione `auto.arima()` fa tutti questi passaggi (1, 2, 3 e 4) per noi. Testa automaticamente decine di combinazioni, le valida e ci restituisce direttamente il modello con l'AICc più basso .

---

## Metodologia
L'analisi segue 4 passaggi chiari:

1.  **Caricamento e Analisi:** Utilizzo del dataset `AirPassengers`. L'analisi visiva e il test `adf.test()` confermano che la serie non è stazionaria (ha trend e stagionalità).
2.  **Selezione Modello:** Applicazione della funzione `auto.arima()`. Questa funzione fa tutto il lavoro manuale (descritto sopra) per noi, testando molteplici modelli SARIMA e selezionando il migliore in base al criterio **AICc** .
3.  **Diagnostica:** Uso di `checkresiduals()` per validare il modello scelto. Per essere un buon modello, i suoi errori (residui) devono essere indistinguibili da "rumore bianco". Controlliamo questo con il **Test Ljung-Box**: un p-value alto (> 0.05) è un buon segno!
4.  **Previsione:** Creazione di una previsione a 36 mesi (3 anni) con la funzione `forecast()`.

## Risultati
Il modello selezionato automaticamente è `ARIMA(0,1,1)(0,1,1)[12]`.
* `(0,1,1)`: Per gestire il trend, il modello usa 1 differenziazione (`d=1`) e 1 componente di Media Mobile (`q=1`).
* `(0,1,1)[12]`: Per gestire la stagionalità, il modello usa 1 differenziazione stagionale (`D=1`) e 1 componente di Media Mobile stagionale (`Q=1`).

Questo modello si è dimostrato efficace nel catturare sia il trend di crescita che la forte stagionalità dei dati, producendo una previsione visivamente realistica.
