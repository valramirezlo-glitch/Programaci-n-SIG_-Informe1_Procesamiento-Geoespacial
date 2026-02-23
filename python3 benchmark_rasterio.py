import rasterio
import numpy as np
import matplotlib.pyplot as plt
import time
import gc
with open("s2_shared_path.txt", "r") as f:
    s2_path = f.read().strip()
    
with rasterio.open(s2_path) as src:
    _ = (src.read(1) * 1.5).mean()

gc.collect()

t0 = time.perf_counter()

with rasterio.open(s2_path) as src:
    b4 = src.read(1)          # lectura banda 4
    res = b4 * 1.5            # operación
    m_py = res.mean()         # FORZADO REAL

t_python = time.perf_counter() - t0


print(f"🐍 Python: {t_python:.3f} seg | mean = {m_py:.6f}")
print("Tipo:", type(t_python))
print("Valor:", t_python)
print("¿Es escalar numérico?", isinstance(t_python, (int, float)))
plt.imshow(res, cmap="terrain")
plt.title("Python: Banda 4 × 1.5")
plt.axis("off")
plt.show()
#Limpieza
del b4, res
#gc.collect()

import json
resultado = {
    "rasterio": float(t_python),           # o el nombre exacto que uses
    # "otras libs": ... si quieres agregar más después
}
with open("tiempos_benchmark.json", "w", encoding="utf-8") as f:
    json.dump(resultado, f, indent=2)

print("→ Guardado tiempos en tiempos_benchmark.json")