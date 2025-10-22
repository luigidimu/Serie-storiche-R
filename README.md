# Progetto di Analisi Serie Storiche (ARIMA) in R

Questo progetto è un'analisi di serie storiche realizzata in R, basata sul dataset classico `AirPassengers` disponibilie direttamente su R.

L'analisi replica e aggiorna un progetto universitario sull'implementazione di modelli autoregressivi (AR), a media mobile (MA) e ARIMA .

## Obiettivo

L'obiettivo è analizzare una serie storica non stazionaria (con trend e stagionalità) e costruire un modello SARIMA (Seasonal ARIMA) in grado di:
1.  Identificare automaticamente i parametri migliori del modello (p, d, q) (P, D, Q).
2.  Usare i criteri **AIC/BIC** per la selezione del modello .
3.  Produrre una **previsione** per i futuri 3 anni.

## Strumenti Utilizzati
* **Linguaggio:** R
* **Librerie Principali:**
    * `forecast`: Per la funzione `auto.arima()` e `forecast()`.
    * `tseries`: Per il test di stazionarietà `adf.test()`.

## Metodologia
1.  **Caricamento Dati:** Utilizzo del dataset `AirPassengers` pre-caricato in R.
2.  **Selezione Modello:** Applicazione della funzione `auto.arima()` per trovare il modello SARIMA ottimale.
3.  **Diagnostica:** Uso di `checkresiduals()` per validare il modello, assicurando che i residui si comportino come rumore bianco (p-value del test Ljung-Box > 0.05).
4.  **Previsione:** Creazione di una previsione a 36 mesi (3 anni) con la funzione `forecast()`.

## Risultati
Il modello selezionato (`ARIMA(0,1,1)(0,1,1)[12]`) si è dimostrato efficace nel catturare sia il trend di crescita che la forte stagionalità dei dati. I grafici di diagnostica e previsione sono inclusi nell'analisi dello script R.
