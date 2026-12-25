# Prevedere una serie stagionale con un SARIMA

I passeggeri aerei mensili dal 1949 al 1960 sono un classico della statistica: crescono ogni anno e hanno un picco ogni estate. Lo script sceglie un modello, lo mette alla prova su due anni che non ha visto e poi prevede i tre successivi.

**[Prova la versione nel browser](https://progetti.luigidimuzio.it/strumenti/arima-airpassengers)**, dove si possono cambiare gli ordini del modello.

![Previsione 1959-1960 a confronto con i dati reali](grafici/prova-fuori-campione.png)

Stimato sui dati fino al 1958, il modello sbaglia in media del **6,5%** sui due anni dopo. Ripetere l'ultimo anno visto sbaglia del 15,5%. Il SARIMA resta però quasi sempre un po' sotto il valore vero.

## Il percorso

1. **Quante differenze servono.** Una stagionale e una semplice (`nsdiffs`, `ndiffs`, conferma con il test KPSS).
2. **Scelta del modello.** `auto.arima()` confronta gli ordini e tiene l'AICc più basso: ARIMA(0,1,1)(0,1,1)[12], con trasformazione di Box-Cox perché i picchi crescono insieme al livello.
3. **Residui.** Nessuna autocorrelazione rimasta (Ljung-Box, p = 0,16).
4. **Prova fuori campione** sul 1959 e 1960.
5. **Previsione** 1961-1963 con bande all'80% e 95%.

![Previsione 1961-1963 con le bande](grafici/previsione.png)

## Un errore che ho corretto

La prima versione diceva che il test ADF confermava la non stazionarietà. Non è così: su questa serie dà p = 0,01. `adf.test()` include un trend lineare, quindi dice soltanto che la serie oscilla attorno a una retta. Il test giusto per questa domanda è il KPSS sul livello, che rifiuta la media costante.

## Come si usa

Serve R con i pacchetti `forecast` e `tseries`. I dati sono già dentro R.

```
Rscript analisi-arima-airpassengers.R
```

Il progetto è del 2025; a dicembre 2026 l'ho rivisto con un agente AI (Claude). Licenza MIT.
