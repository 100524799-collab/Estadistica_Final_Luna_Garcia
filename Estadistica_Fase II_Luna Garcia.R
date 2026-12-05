# 6. AMPLIACIÓN DE LOS DATOS
library(readr)
library(dplyr)
library(factoextra) 
library(ggplot2)
setwd("~/Desktop/Estadistica")
dir.create("figuras", showWarnings = FALSE)
dir.create("tablas", showWarnings = FALSE)
archivo <- function(nombre) {
  if (file.exists(paste0(nombre, ".csv"))) paste0(nombre, ".csv")
  else paste0(nombre, "(1).csv")
}
glob <- read_csv(archivo("GlobalTemperatures"), show_col_types = FALSE)
ciudades <- read_csv(archivo("GlobalLandTemperaturesByMajorCity"), show_col_types = FALSE)
ciudades <- ciudades %>% mutate(dt = as.Date(dt), anio = as.numeric(format(dt, "%Y")),
  mes = as.numeric(format(dt, "%m"))) %>% filter(anio >= 1900, anio <= 2012)
stopifnot(!anyDuplicated(ciudades[, c("dt", "City", "Country")]))
ciudades <- ciudades %>% filter(!is.na(AverageTemperature))
cobertura <- ciudades %>% group_by(City, Country) %>% summarize(n = n(), .groups = "drop")
stopifnot(nrow(cobertura) == 100, all(cobertura$n == 1356))
# 7. PREPARACIÓN DE LA REGRESIÓN
anual_global <- glob %>% mutate(dt = as.Date(dt), anio = as.numeric(format(dt, "%Y"))) %>%
  filter(anio >= 1900, anio <= 2012, !is.na(LandAverageTemperature)) %>%
  group_by(anio) %>% summarize(media_global = mean(LandAverageTemperature), n = n(), .groups = "drop")
stopifnot(nrow(anual_global) == 113, all(anual_global$n == 12))
anual_ciudad <- ciudades %>% group_by(City, Country, anio) %>%
  summarize(media = mean(AverageTemperature), .groups = "drop")
anual_ciudades <- anual_ciudad %>% group_by(anio) %>% summarize(media_ciudades = mean(media), .groups = "drop")
datos_regresion <- inner_join(anual_global, anual_ciudades, by = "anio") %>%
  arrange(anio) %>% mutate(anio_centrado = anio - 1900)
write.csv(datos_regresion, "tablas/datos_regresion.csv", row.names = FALSE)
# Figura 9: anomalías respecto a 1961-1990
ref <- with(datos_regresion, anio >= 1961 & anio <= 1990)
y <- datos_regresion$media_global - mean(datos_regresion$media_global[ref])
x <- datos_regresion$media_ciudades - mean(datos_regresion$media_ciudades[ref])
png("figuras/serie_global_ciudades.png", 1600, 1000, res = 200)
plot(datos_regresion$anio, y, type = "l", col = "steelblue", ylim = range(x,y), xlab = "Año", ylab = "Anomalía (°C)", main = "Temperatura global y de las ciudades")
lines(datos_regresion$anio, x, col = "darkred")
legend("topleft", c("Global", "Ciudades"), col = c("steelblue", "darkred"), lty = 1, bty = "n")
dev.off()
# 8. REGRESIÓN LINEAL MÚLTIPLE
modelo_simple <- lm(media_global ~ anio_centrado, data = datos_regresion)
modelo_multiple <- lm(media_global ~ anio_centrado + media_ciudades, data = datos_regresion)
summary(modelo_simple)
summary(modelo_multiple)
confint(modelo_multiple)
# Descomposición ANOVA del tema 5.5: SCT = SCM + SCR
SCT <- sum((datos_regresion$media_global - mean(datos_regresion$media_global))^2)
SCM <- sum((fitted(modelo_multiple) - mean(datos_regresion$media_global))^2)
SCR <- sum(residuals(modelo_multiple)^2)
n <- nrow(datos_regresion); k <- 2
F_modelo <- (SCM/k)/(SCR/(n-k-1))
print(c(SCT = SCT, SCM = SCM, SCR = SCR, F = F_modelo,
        p = pf(F_modelo, k, n-k-1, lower.tail = FALSE)))
anova(modelo_multiple) # ANOVA secuencial por variable
anova(modelo_simple, modelo_multiple) # Contraste de la aportación de las ciudades
correlaciones <- cor(datos_regresion[, c("media_global", "anio_centrado", "media_ciudades")])
write.csv(correlaciones, "tablas/regresion_correlaciones.csv")
write.csv(cbind(coef(summary(modelo_multiple)), confint(modelo_multiple)), "tablas/regresion_coeficientes.csv")
# ANOVA global frente al modelo con solo intercepto
write.csv(anova(lm(media_global ~ 1, data = datos_regresion), modelo_multiple), "tablas/regresion_anova.csv")
entrena <- filter(datos_regresion, anio <= 1989)
prueba <- filter(datos_regresion, anio >= 1990)
ajuste <- function(m) {
  pred <- predict(lm(formula(m), data = entrena), newdata = prueba)
  c(R2 = summary(m)$r.squared, R2_ajustado = summary(m)$adj.r.squared,
    Error_residual = summary(m)$sigma, RMSE_prueba = sqrt(mean((prueba$media_global - pred)^2)))
}
write.csv(rbind(Simple = ajuste(modelo_simple), Multiple = ajuste(modelo_multiple)), "tablas/regresion_ajuste.csv")
png("figuras/regresion_observados_ajustados.png", 1600, 1000, res = 200)
plot(datos_regresion$media_global, fitted(modelo_multiple), pch = 16, col = "steelblue", xlab = "Observados (°C)", ylab = "Ajustados (°C)", main = "Temperaturas observadas y ajustadas")
abline(0, 1, col = "darkred")
dev.off()
# 9. DIAGNÓSTICO DE LOS SUPUESTOS
# Los contrastes numéricos siguientes son complementarios al temario.
r <- residuals(modelo_multiple)
vif <- 1/(1-cor(datos_regresion$anio_centrado, datos_regresion$media_ciudades)^2)
bp <- nrow(datos_regresion)*summary(lm(I(r^2) ~ anio_centrado + media_ciudades, data = datos_regresion))$r.squared
print(c(VIF = vif, Shapiro_p = shapiro.test(r)$p.value, BP_p = pchisq(bp, 2, lower.tail = FALSE), DW = sum(diff(r)^2)/sum(r^2)))
print(sort(cooks.distance(modelo_multiple), decreasing = TRUE)[1:5])
png("figuras/regresion_diagnostico.png", 2000, 1600, res = 200)
par(mfrow = c(2,2)); plot(modelo_multiple, which = c(1,2,3,5)); dev.off()
png("figuras/regresion_acf.png", 1600, 1000, res = 200)
acf(r, main = "Autocorrelación de los residuos"); dev.off()
# 10. INDICADORES PARA EL ACP
mensual <- ciudades %>% group_by(City, Country, mes) %>% summarize(media_mes = mean(AverageTemperature), .groups = "drop") %>%
  group_by(City, Country) %>% summarize(amplitud_estacional = max(media_mes)-min(media_mes), .groups = "drop")
ciudad_global <- inner_join(anual_ciudad, anual_global, by = "anio") %>% group_by(City, Country) %>%
  mutate(anomalia = media - mean(media[anio >= 1961 & anio <= 1990]),
         anomalia_global = media_global - mean(media_global[anio >= 1961 & anio <= 1990]))
indicadores <- ciudad_global %>% summarize(media_termica = mean(media), variabilidad_anual = sd(media),
  tendencia_siglo = 100*coef(lm(media ~ anio))[2], correlacion_global = cor(anomalia, anomalia_global), .groups = "drop") %>%
  inner_join(mensual, by = c("City", "Country"))
variables_acp <- as.data.frame(indicadores[, c("media_termica", "amplitud_estacional", "variabilidad_anual", "tendencia_siglo", "correlacion_global")])
rownames(variables_acp) <- paste(indicadores$City, indicadores$Country, sep = ", ")
stopifnot(all(complete.cases(variables_acp)), all(sapply(variables_acp, sd) > 0))
write.csv(indicadores, "tablas/indicadores_ciudades.csv", row.names = FALSE)
# 11. ANÁLISIS DE COMPONENTES PRINCIPALES
acp_ciudades <- prcomp(variables_acp, scale = TRUE) 
ciudades.scaled <- scale(variables_acp)

if (acp_ciudades$rotation["variabilidad_anual", 1] < 0) {
  acp_ciudades$rotation[, 1] <- -acp_ciudades$rotation[, 1]
  acp_ciudades$x[, 1] <- -acp_ciudades$x[, 1]
}
if (acp_ciudades$rotation["correlacion_global", 2] < 0) {
  acp_ciudades$rotation[, 2] <- -acp_ciudades$rotation[, 2]
  acp_ciudades$x[, 2] <- -acp_ciudades$x[, 2]
}
summary(acp_ciudades)
acp_ciudades$rotation
head(acp_ciudades$x)
cor(variables_acp)
varianza <- acp_ciudades$sdev^2
write.csv(data.frame(Autovalor = varianza, Proporcion = varianza/sum(varianza), Acumulada = cumsum(varianza)/sum(varianza)), "tablas/acp_varianza.csv")
write.csv(acp_ciudades$rotation, "tablas/acp_cargas.csv")
write.csv(acp_ciudades$x, "tablas/acp_puntuaciones.csv")
png("figuras/acp_varianza.png", 1600, 1000, res = 200)
plot(acp_ciudades, main = "Varianza de las componentes principales"); dev.off()
png("figuras/acp_biplot.png", 2200, 1600, res = 200)
biplot(acp_ciudades); dev.off()
png("figuras/acp_ciudades.png", 2000, 1400, res = 200)

acp_grafico <- prcomp(ciudades.scaled)

for (j in 1:2) {
  if (sum(acp_grafico$rotation[,j]*acp_ciudades$rotation[,j]) < 0) {
    acp_grafico$rotation[,j] <- -acp_grafico$rotation[,j]
    acp_grafico$x[,j] <- -acp_grafico$x[,j]
  }
}
print(fviz_pca_ind(acp_grafico, title = "ACP - datos de ciudades",
                   ggtheme = theme_classic(), legend = "bottom"))
dev.off()

# 12. ACP: interpretación complementaria
variables <- get_pca_var(acp_ciudades)
print(variables$contrib)
write.csv(variables$contrib, "tablas/acp_contribuciones_variables.csv")
png("figuras/acp_circulo_correlaciones.png", 1600, 1200, res = 200)
print(fviz_pca_var(acp_ciudades)); dev.off()
png("figuras/acp_contribucion_pc1.png", 1600, 1000, res = 200)
print(fviz_contrib(acp_ciudades, choice = "var", axes = 1)); dev.off()
png("figuras/acp_contribucion_pc2.png", 1600, 1000, res = 200)
print(fviz_contrib(acp_ciudades, choice = "var", axes = 2)); dev.off()

