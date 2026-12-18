#!/bin/zsh
# Crea un registro de servidor de 400 líneas (unos 14.000 tokens) con 6 líneas ERROR escondidas.
# Respuesta correcta: 6 errores, en las peticiones 61, 122, 183, 244, 305 y 366.
mkdir -p ~/prueba-ia
for i in {1..400}; do
  if (( i % 61 == 0 )); then echo "2026-12-10 10:$(printf %02d $((i/60))):$(printf %02d $((i%60))) ERROR nodo servidor1: disco sin espacio en peticion $i"
  else echo "2026-12-10 10:$(printf %02d $((i/60))):$(printf %02d $((i%60))) INFO peticion $i atendida en $((RANDOM%900+100)) ms"; fi
done > ~/prueba-ia/log.txt
wc -l ~/prueba-ia/log.txt
