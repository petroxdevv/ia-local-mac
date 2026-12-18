#!/bin/zsh
# Mezcla al azar las respuestas de dos modelos como A y B, sin decir cuál es cuál.
# Uso: ./ciego.sh <carpeta-modelo-1> <carpeta-modelo-2>
D=~/prueba-ia; M1=$1; M2=$2
if (( RANDOM % 2 )); then A=$M1; B=$M2; else A=$M2; B=$M1; fi
echo "A = $A, B = $B" > $D/.clave
: > $D/ciego.txt
for N in 1 2 3 4 5 6 7 8 9; do
  { echo "===== PREGUNTA $N ====="; echo "--- Respuesta A ---"; cat $D/$A/p$N.txt; echo; echo "--- Respuesta B ---"; cat $D/$B/p$N.txt; echo; } >> $D/ciego.txt
done
open -e $D/ciego.txt
echo "Listo. Cuando hayas puntuado, mira la clave con: cat ~/prueba-ia/.clave"
