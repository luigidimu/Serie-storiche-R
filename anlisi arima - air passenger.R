# ==========================================================
# Progetto: Analisi Serie Storiche ARIMA
# Dataset: AirPassengers (incluso in R)
# Obiettivo: Replicare il progetto di analisi modelli AR, MA, ARIMA
#            con selezione del modello e previsione.
# ==========================================================

# 1. Installazione (esegui solo la prima volta)
# install.packages("forecast")
# install.packages("tseries")

# 2. Caricamento delle librerie
library(forecast)
library(tseries)

# 3. Caricare ed Esplorare il Dataset
data(AirPassengers)
ts_data <- AirPassengers

# Visualizziamo la serie storica
plot(ts_data, 
     main = "Numero di Passeggeri Aerei Mensili (1949-1960)",
     ylab = "Numero di Passeggeri",
     xlab = "Anno")

# 4. Analisi di Stazionarietà (Opzionale per verifica)
# Eseguiamo il test di Dickey-Fuller Aumentato (ADF)
# H0: La serie non è stazionaria
print(adf.test(ts_data))
# Il p-value alto conferma che la serie NON è stazionaria

# 5. Creazione e Selezione Automatica del Modello (ARIMA)
# Usiamo auto.arima() per trovare il modello migliore
# confrontando i criteri AIC/BIC 
auto_model <- auto.arima(ts_data, 
                         lambda = "auto",    # Applica trasformazione Box-Cox per stabilizzare la varianza
                         stepwise = TRUE,    # Ricerca veloce
                         trace = TRUE,       # Mostra i modelli confrontati
                         seasonal = TRUE)   # Cerca un modello stagionale

# Stampa un riepilogo del modello migliore
print(summary(auto_model))
cat("AICc:", auto_model$aicc, "\n")

# 6. Diagnostica dei Residui
# Controlliamo se i residui sono casuali (rumore bianco)
# Un buon modello ha residui casuali
checkresiduals(auto_model)
# Note: Un p-value alto nel test Ljung-Box (es. > 0.05) è un buon segno!

# 7. Previsione (Forecasting)
# Calcola la previsione per i prossimi 36 mesi (3 anni)
forecast_values <- forecast(auto_model, h = 36)

# Disegna il grafico della previsione 
plot(forecast_values,
     main = "Previsione Passeggeri Aerei (Prossimi 3 Anni)",
     ylab = "Numero di Passeggeri",
     xlab = "Anno")

# Stampa i valori previsti
print(forecast_values$mean)

