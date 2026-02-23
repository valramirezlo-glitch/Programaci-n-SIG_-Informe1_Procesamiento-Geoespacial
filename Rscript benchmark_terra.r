# Código en R

# Lectura del raster 
#Llamar librerías 
library(starsdata) ##Datos ejemplo 
library (terra)
library (stars)
library (reticulate) ##permite llamar Python desde R

## Ubicar archivo .zip de los datos de ejemplo dentro del paquete starsdata
d<- "sentinel/S2A_MSIL1C_20180220T105051_N0206_R051_T32ULE_20180221T134037.zip"
## Función system.file() busca el paquete instalado y devuelve la ruta del archivo .zip a mi disco
granule<- system.file(file=d, package= "starsdata")
granule
##granule es la ruta al .zip en mi disco

## Construcción de la ruta virtual de GDAL (/vsizip/)
##Extraer solo el nombre del archivo, sin la ruta. strsplit, quita la extensión .zip
base_name <- strsplit(basename(granule), ".zip")[[1]]
base_name

##Leer los datos sin descomprimir el archivo .zip
##s2_path <- paste0("SENTINEL2_L1C:/vsizip/", granule, "/", base_name, ".SAFE/MTD_MSIL1C.xml:10m:EPSG_32632")

#SENTINEL2_L1C= Sentinel-2 nivel 1C de GDAL 
#/viszip/ lee el archivo sin descomprimir 
#MTD_MSIL1C.xml archivo principal de metadatos. 10m es las bandas a 10m de resolución.
# EPSG_32632 = sistema de coordenadas UTM 32N
s2_path <- paste0("SENTINEL2_L1C:/vsizip/", granule, "/", base_name, ".SAFE/MTD_MSIL1C.xml:10m:EPSG_32632")
s2_path

##Mostrar el resultado 
##Imprimir ruta sin comillas
cat("Ruta generada:", s2_path, fill= TRUE)

##Guardar ruta en un archivo de texto para que Python y Julia lo lean 
writeLines (s2_path, "s2_shared_path.txt")

##Para abrir resultado del Benchmark de rasterio en R:
library(jsonlite)
tiempos <- read_json("tiempos_benchmark.json")

t_rasterio <- as.numeric(tiempos$rasterio)   

cat("🐍 Tiempo rasterio (Python):", round(t_rasterio, 3), "segundos\n")

# Forzar conversión segura (No funcionó de esta alternativa, así que opté por la de arriba)
t_python <- as.numeric(py$t_python)

# Verificación inmediata ***
cat("🐍 Tiempo capturado de Python:", round(t_python, 3), "segundos\n")
print(class(t_python))   # debe decir "numeric"

##BENCHMARK

#Medir tiempo de ejecución 
t_inicio<- Sys.time()

#Leer la imágen ráster (resolución a 10m)
r<- rast(s2_path)

#Seleccionar una banda 4 (rojo-B04)
#Banda 1=B02; 2=B03; 3=B04; 4=B08
b4<- r[[1]]

# Después de: r <- rast(s2_path) (Comprobar)

print("Número de bandas:") 
print(nlyr(r))           # debería decir 4

# Aplicar operación matemática 
res_terra<- b4*1.5

#Calcular media global (promedio para todos los píxeles). Extraer valor numérico
media_terra<- global (res_terra, fun= "mean", na.rm=TRUE) [1,1]

#Calcular tiempo total
t_terra<- as.numeric(Sys.time() - t_inicio)

cat("🟤 Terra:",
    round(t_terra, 3), "seg |",
    "mean =", round(media_terra, 6), "\n")

# Plot fuera del Benchmark, proxy)
plot(res_terra, col = terrain.colors(100),
     main = "Terra: Banda 4 × 1.5")

# Limpieza
rm(r, b4, res_terra)
gc()

##Resultados finales 
library(knitr)
library(kableExtra)

# Opción txt (simple) de t_satrs 
t_stars <- as.numeric(readLines("t_stars.txt"))

##**Proceso para que aparezca el resultado de t_julia, en el notebook de terra 
## (NO SE PUDO REALIZAR)
# Cargar la librería 
library(jsonlite)

# Ruta al archivo JSON
ruta_json <- "t_julia.json"

# Leer el JSON
datos_julia <- read_json(ruta_json)

# Extraer el valor y convertirlo a número
t_julia <- as.numeric(datos_julia$julia)

# Verificación rápida
cat("Tiempo de Julia cargado:", round(t_julia, 3), "segundos\n")
print(t_julia)   # para debug
##**

# Imprimir el rsultado de cada motor
print(t_terra)
print(t_stars)
print(t_rasterio)    

# Crea el data.frame 
resultados <- data.frame(
  Motor       = c("R: terra", "R: stars", "Python: rasterio"),
  Lenguaje    = c("R (C++)", "R", "Python (C++/NumPy)"),
  Paralelismo = c("Monohilo", "Monohilo", "SIMD (Vectorizado)"),
  Tiempo_Seg  = c(t_terra, t_stars, t_rasterio)   # ← corrige aquí t_rasterio en vez de t_python
)
# Muestra la tabla
print(resultados)
