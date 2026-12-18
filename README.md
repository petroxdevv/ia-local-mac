# Prueba de velocidad y calidad de IA local en Mac

Scripts y resultados del vídeo de @petroxdev en el que intento que Qwen 4 35B vaya más rápido
en un Mac mini M6 de 32 GB con LM Studio.

## Qué hay aquí

* `TUTORIAL.md`: cómo descargar, cargar y servir el modelo en un Mac con LM Studio, paso a paso y con comandos.
* `PROMPT-CLAUDE.md`: un texto para pegar en Claude y que te guíe paso a paso, si prefieres hacerlo acompañado.

* `bench.sh`: mide la velocidad con una pregunta corta y otra larga (3 intentos de cada).
* `genera-log.sh`: crea un registro de servidor de 400 líneas con 6 errores escondidos.
* `bench-largo.sh`: mide cuánto tarda el modelo en leer ese texto largo y si encuentra los errores.
* `calidad.sh`: hace 8 preguntas (razonamiento, código, SQL, escritura, cálculo, formato y ortografía)
  y guarda las respuestas sin enseñarlas.
* `ciego.sh`: mezcla al azar las respuestas de dos modelos como A y B para compararlas sin saber cuál es cuál.
* `resultados/`: la tabla con mis números y los documentos de las dos pruebas a ciegas.

## Qué necesitas

* Un Mac (los scripts usan zsh y osascript, que vienen con macOS).
* LM Studio con el servidor encendido en el puerto 1234.
* Si tu servidor pide autenticación, guarda el token en la sesión antes de empezar
  (no queda escrito en ningún archivo):

```bash
read -s "LM_TOKEN?Token de LM Studio: " && export LM_TOKEN
```

## Cómo repetir la prueba

```bash
chmod +x *.sh
./genera-log.sh

# Carga el primer modelo en LM Studio con un identificador, por ejemplo "modelo-a", y luego:
./bench.sh modelo-a
./bench-largo.sh modelo-a a
./calidad.sh modelo-a a

# Descarga el primero, carga el segundo como "modelo-b" y repite:
./bench.sh modelo-b
./bench-largo.sh modelo-b b
./calidad.sh modelo-b b

# Compara a ciegas y, cuando hayas puntuado, mira la clave:
./ciego.sh a b
cat ~/prueba-ia/.clave
```

Consejos para que la comparación sea justa:
* Carga los dos modelos con la misma configuración (contexto, PARALLEL, sin otros modelos cargados).
* Recarga el modelo antes de `bench-largo.sh`, para que no aproveche lo que ya leyó.
* No uses el Mac para otra cosa mientras mides.

## Respuestas correctas

1. Trenes: se cruzan a las 11:06:40.
2. Máquinas: 5 minutos.
3. NIF: la letra es la posición (número % 23) de TRWAGMYFPDXBNJZSQVHLCKE. 12345678 da resto 14, letra Z.
4. SQL: suma de importes por cliente en 2026, ordenada de mayor a menor, con LIMIT 5.
5. Guion: no tiene respuesta única, se valora a gusto.
6. Factura: 2.500 + 525 de IVA, menos 375 de IRPF = 2.650 euros.
7. Formato: 3 viñetas, máximo 8 palabras, sin comas y sin texto extra.
8. Ortografía: 6 faltas (estuve, había, configuración, a ver, vaya, si no).
9. Registro largo: 6 errores, en las peticiones 61, 122, 183, 244, 305 y 366.
