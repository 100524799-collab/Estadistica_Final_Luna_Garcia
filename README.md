# Evolución de la temperatura terrestre (1750-2015)

Proyecto de la asignatura **Análisis Estadístico Avanzado** de la Universidad Carlos III de Madrid (UC3M).

## Descripción del proyecto

El objetivo de este proyecto es estudiar la evolución de la temperatura terrestre mediante técnicas de estadística descriptiva y análisis multivariante, utilizando los datos históricos de Berkeley Earth.

El estudio se divide en dos fases complementarias. La primera se centra en el análisis exploratorio de la serie global mensual de temperaturas terrestres entre 1750 y 2015. La segunda amplía el estudio mediante la incorporación de las temperaturas de 100 grandes ciudades del mundo durante el periodo 1900-2012.

## Metodología

### Fase I. Análisis exploratorio de los datos

- Importación, limpieza y transformación de los datos.
- Evaluación de la calidad de los datos: valores ausentes, duplicados, inconsistencias y valores atípicos.
- Análisis estadístico univariante.
- Análisis estadístico bivariante.
- Estudio de las correlaciones entre variables.
- Regresión lineal simple y análisis de la evolución temporal de la temperatura.

### Fase II. Análisis estadístico multivariante

- Integración de los datos globales y urbanos.
- Cálculo de anomalías térmicas.
- Regresión lineal múltiple para estudiar la relación entre la temperatura global, la evolución temporal y la temperatura media de las ciudades.
- Evaluación del ajuste y diagnóstico del modelo de regresión.
- Análisis de Componentes Principales (ACP) para identificar los principales patrones térmicos y las diferencias entre ciudades.
- Interpretación de los resultados mediante tablas y representaciones gráficas.

## Contenido del repositorio

| Archivo o carpeta | Descripción |
|---|---|
| `Estadistica_Fase I__Luna_Garcia.R` | Script correspondiente al análisis exploratorio de la primera fase. |
| `Modelizacion_Estadistica_Definitiva.R` | Script de regresión lineal múltiple y Análisis de Componentes Principales. |
| `GlobalTemperatures.csv` | Datos mensuales de temperatura terrestre global. |
| `GlobalLandTemperaturesByMajorCity.csv` | Datos mensuales de temperatura de las principales ciudades del mundo. |
| `figuras/` | Representaciones gráficas generadas durante el análisis. |
| `tablas/` | Resultados estadísticos exportados en formato CSV y TXT. |

## Datos

Los datos utilizados proceden de Berkeley Earth y están disponibles públicamente en Kaggle:

[Climate Change: Earth Surface Temperature Data](https://www.kaggle.com/datasets/berkeleyearth/climate-change-earth-surface-temperature-data)

Se utilizan dos conjuntos de datos:

- **GlobalTemperatures.csv:** 3.192 registros mensuales de temperaturas globales correspondientes al periodo 1750-2015.
- **GlobalLandTemperaturesByMajorCity.csv:** 239.177 registros mensuales correspondientes a 100 ciudades de 49 países, entre 1743 y 2013.

Para el análisis multivariante se selecciona el periodo común 1900-2012, garantizando una cobertura temporal completa y homogénea de las ciudades estudiadas.

## Software y herramientas

El análisis se ha desarrollado en R mediante el entorno RStudio, utilizando las siguientes librerías:

- `readr`: importación de datos.
- `dplyr`: limpieza, transformación y agrupación de datos.
- `DescTools`: análisis descriptivo y evaluación de la calidad de los datos.
- `factoextra`: visualización e interpretación del ACP.
- `ggplot2`: representación gráfica de los resultados.

## Principales resultados

El análisis exploratorio identifica una tendencia creciente de la temperatura terrestre, así como una marcada influencia de la estacionalidad sobre las temperaturas mensuales.

La regresión lineal múltiple alcanza un coeficiente de determinación (R²) de aproximadamente 0,91, mostrando que la incorporación de las temperaturas urbanas mejora la capacidad explicativa del modelo respecto a la regresión basada únicamente en el año.

Por su parte, el Análisis de Componentes Principales permite sintetizar cinco indicadores climáticos en dos componentes que conservan el 86,95 % de la variabilidad original. Estas componentes permiten identificar diferencias entre las ciudades relacionadas con su nivel térmico, estacionalidad, variabilidad y evolución temporal.

Los resultados muestran asociaciones estadísticas y no deben interpretarse como relaciones causales.

## Reproducción del análisis

1. Descargar o clonar el repositorio.
2. Instalar las librerías de R necesarias.
3. Adaptar la ruta del directorio de trabajo a la ubicación local de los archivos.
4. Ejecutar el script de la primera fase.
5. Ejecutar el script de modelización estadística.

Las tablas y figuras se exportan automáticamente a sus respectivas carpetas.

## Autora

**Luna García Gómez**

Universidad Carlos III de Madrid (UC3M).

Asignatura: Análisis Estadístico Avanzado.
