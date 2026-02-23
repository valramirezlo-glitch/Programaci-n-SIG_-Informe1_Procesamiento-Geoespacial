##llamar librerías 
library (stars)

##Establecer ruta, anteriormente creada
s2_path <- "SENTINEL2_L1C:/vsizip//usr/local/lib/R/site-library/starsdata/sentinel/S2A_MSIL1C_20180220T105051_N0206_R051_T32ULE_20180221T134037.zip/S2A_MSIL1C_20180220T105051_N0206_R051_T32ULE_20180221T134037.SAFE/MTD_MSIL1C.xml:10m:EPSG_32632"

##BENCHMARK
##Timepo de ejecucióm 
# Iniciar cronómetro 
t_inicio<- Sys.time()

#Leer raster como proxy (NO RAM)
s<- read_stars(s2_path, proxy=TRUE)

#Seleccionar la banda 4. Selecionar sola primera banda del objeto proxy 
b4<- s[,,,1]
print("Número de bandas:") 

#Operación aritmética (lazy). No se calcula nada, se crea un nuevo objeto proxy
#Recuerda que se debe multiplicar por 1.5 cuando sea necesario
res_stars<- b4*1.5

#Materializa la banda resultante. Leer datos del disco/zip 
res_mem<- st_as_stars (res_stars)

#Media ecalar (ya numérica)
media_stars<- mean(as.vector(res_mem[[1]]), na.rm=TRUE)

#Tiempo total
t_stars<- as.numeric(Sys.time()- t_inicio)

cat("🌟 Stars:", round (t_stars, 3), "seg |", "mean=", round(media_stars,6), "/n")

#Plot (grafica el resultado lazy, fuera del benchmark)
plot(res_stars, col=terrain.colors (100), main="Stars: Bmada 4 x 1.5")

#limpieza, para liberar memoria
rm(s, b4, res_stars)
gc()

# Archivo para que t_satrs aparezca en el notebook de terra
write(t_stars, file = "t_stars.txt")
