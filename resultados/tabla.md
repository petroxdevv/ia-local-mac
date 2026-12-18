# Resultados: Qwen 4 35B A3B en un Mac mini M6 de 32 GB

Equipo: Mac mini M6 (32 GB de memoria unificada), LM Studio 0.4.31.
Modelos:
* 4 bits: GGUF Q4_K_M oficial (36,98 GB)
* 3 bits: huawei-csl/Qwen4-35B-A3B-MACaQ-R-3bit-GGUF (24,98 GB)

## Velocidad con preguntas cortas (bench.sh)

| Prueba | Velocidad escribiendo | Memoria libre del Mac |
|---|---|---|
| 4 bits, configuración inicial (PARALLEL 4) | ~40,4 tok/s | 21 % |
| 4 bits con decodificación especulativa MTP | ~34,3 tok/s | 26 % |
| 4 bits, recarga limpia sin MTP | ~40,6 tok/s | 28 % |
| 4 bits con PARALLEL 1 | ~40,8 tok/s | 29 % |
| **3 bits con PARALLEL 1** | **~46,7 tok/s** | **48 %** |

## Velocidad con un texto largo de 14.357 tokens (bench-largo.sh)

| | 4 bits | 3 bits |
|---|---|---|
| Tiempo hasta la primera palabra | 51,8 s | **21,9 s** |
| Velocidad leyendo (aprox.) | ~277 tok/s | **~655 tok/s** |
| Velocidad escribiendo | 41,0 tok/s | **44,6 tok/s** |
| Encuentra los 6 errores del registro | Sí | Sí |

## Calidad, a ciegas

Dos rondas (4 y 9 preguntas), respuestas mezcladas al azar como A y B.
Resultado: prácticamente iguales. Aciertan las mismas preguntas y fallan en el mismo tipo de cosas
(detalles de las explicaciones, algún dato fiscal inventado, algún giro poco natural en español).
En cada ronda la escritura creativa salió algo mejor en un modelo distinto, así que lo atribuimos al azar.
Los documentos completos están en esta carpeta, con la clave al principio.

## Conclusiones

1. La decodificación especulativa (MTP) hace este modelo un 15 % más lento en este Mac:
   es un modelo de expertos y comprobar varias palabras a la vez obliga a leer más trozos del modelo.
2. PARALLEL no cambia la velocidad cuando solo hay una conversación.
3. Lo que más cuenta es que el modelo quepa entero en la memoria. A 3 bits escribe un 15 % más rápido,
   lee textos largos 2,4 veces más rápido y deja casi el doble de memoria libre, sin pérdida de calidad
   apreciable en estas pruebas.
4. El modelo de 3 bits de esta prueba no lee imágenes; el de 4 bits oficial sí.

Son pruebas en un solo equipo y con pocas preguntas: tómalas como orientación, no como verdad absoluta.
