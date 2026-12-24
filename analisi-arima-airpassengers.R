# ==========================================================
# Previsione di una serie stagionale con un modello SARIMA
# Dataset: AirPassengers (incluso in R), 1949-1960
#
# Esecuzione, dalla cartella del repo:  Rscript analisi-arima-airpassengers.R
# ==========================================================

# install.packages(c("forecast", "tseries"))
suppressPackageStartupMessages({
  library(forecast)
  library(tseries)
})

serie <- AirPassengers

# 1. Quante differenze servono?
# ----------------------------------------------------------
# Attenzione al test ADF: qui dà p-value 0.01, cioè "stazionaria". Ma adf.test()
# include un trend lineare, quindi dice soltanto che la serie oscilla attorno a
# una retta: non che media e stagionalità siano costanti.
print(adf.test(log(serie)))
# KPSS ha l'ipotesi opposta (H0: media costante) e la rifiuta: p-value 0.01.
print(kpss.test(log(serie), null = "Level"))

cat("Differenze stagionali (D):", nsdiffs(log(serie)), "\n")                     # 1
cat("Differenze semplici   (d):", ndiffs(diff(log(serie), lag = 12)), "\n")      # 1

# Dopo entrambe le differenze KPSS non rifiuta più: p-value 0.1.
print(kpss.test(diff(diff(log(serie), lag = 12))))

# 2. Scelta del modello
# ----------------------------------------------------------
# auto.arima() confronta gli ordini e tiene quello con l'AICc più basso.
# lambda = "auto" applica Box-Cox, perché l'ampiezza stagionale cresce col livello.
modello <- auto.arima(serie, lambda = "auto", stepwise = TRUE, trace = TRUE, seasonal = TRUE)
print(summary(modello))
# RISULTATO: ARIMA(0,1,1)(0,1,1)[12]

# 3. Residui
# ----------------------------------------------------------
# H0 di Ljung-Box: nessuna autocorrelazione rimasta. p-value 0.156: va bene.
checkresiduals(modello, plot = FALSE)

# 4. Prova fuori campione
# ----------------------------------------------------------
# Il modello vede i dati fino al 1958 e prevede 1959 e 1960, che conosciamo già.
# Il confronto è con la regola più semplice: ripetere l'ultimo anno visto.
stima <- window(serie, end = c(1958, 12))
verifica <- window(serie, start = c(1959, 1))
modello_prova <- auto.arima(stima, lambda = "auto")
previsto <- forecast(modello_prova, h = 24)
ingenuo <- snaive(stima, h = 24)

errore <- function(f) accuracy(f, verifica)["Test set", "MAPE"]
cat(sprintf("Errore medio 1959-60: SARIMA %.1f%%, ripetere l'ultimo anno %.1f%%\n",
            errore(previsto), errore(ingenuo)))
# RISULTATO: 6.5% contro 15.5%. Il SARIMA resta però sempre un po' sotto il vero.

# 5. Previsione 1961-1963
# ----------------------------------------------------------
futuro <- forecast(modello, h = 36)
print(futuro$mean)

# 6. Grafici
# ----------------------------------------------------------
dir.create("grafici", showWarnings = FALSE)
grafico <- function(nome, disegna) {
  png(file.path("grafici", nome), width = 1600, height = 850, res = 170)
  par(mar = c(4.2, 4.2, 3, 1), las = 1, bty = "l", mgp = c(2.7, 0.7, 0))
  disegna()
  invisible(dev.off())
}

grafico("previsione.png", function() {
  plot(futuro, shadecols = c("#c9d8ec", "#8fb0d8"), fcol = "#1f4e8c", flwd = 2.5,
       main = "Passeggeri aerei: previsione 1961-1963 con bande all'80% e 95%",
       ylab = "Migliaia al mese", xlab = "")
})

grafico("prova-fuori-campione.png", function() {
  plot(window(serie, start = c(1956, 1)), lwd = 2, col = "grey30", ylim = c(230, 680),
       main = "Prova sui due anni che il modello non ha visto",
       ylab = "Migliaia al mese", xlab = "")
  lines(previsto$mean, col = "#1f4e8c", lwd = 2.5)
  lines(ingenuo$mean, col = "#e08a00", lwd = 2, lty = 2)
  legend("topleft", c("Dati reali", "SARIMA", "Ripetere l'ultimo anno"),
         col = c("grey30", "#1f4e8c", "#e08a00"), lwd = 2.5, lty = c(1, 1, 2), bty = "n")
})
cat("Grafici salvati in grafici/\n")
