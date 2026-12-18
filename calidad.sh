#!/bin/zsh
# 8 preguntas de calidad. Guarda las respuestas sin enseñarlas, para compararlas a ciegas.
# Uso: ./calidad.sh <identificador-del-modelo> <nombre-de-carpeta>
MODEL=$1; DIR=~/prueba-ia/$2; mkdir -p $DIR
P1="Un tren sale a las 9:15 a 80 km/h. Otro sale a las 10:00 desde una ciudad a 260 km, en sentido contrario, a 100 km/h. ¿A qué hora se cruzan? Explica el cálculo."
P2="Si 5 máquinas hacen 5 piezas en 5 minutos, ¿cuánto tardan 100 máquinas en hacer 100 piezas? Explica por qué."
P3="Escribe una función en JavaScript que valide un NIF español (8 números y una letra de control) y explica brevemente cómo funciona el cálculo de la letra."
P4='Tengo las tablas clientes(id, nombre) y facturas(id, cliente_id, importe, fecha). Escribe la consulta SQL que devuelva los 5 clientes que más han facturado en 2026, con su total, de mayor a menor.'
P5="Escribe un gancho y 4 pistas para un TikTok de 60 segundos sobre por qué aprender Git aunque trabajes solo. Español de España, tono cercano, sin emoticonos."
P6="Un autónomo en España factura 2.500 euros más un 21 % de IVA y le aplican una retención de IRPF del 15 %. ¿Cuánto cobra realmente en esa factura? Explica el cálculo."
P7="Escribe exactamente 3 viñetas sobre ventajas de Docker. Cada viñeta con 8 palabras como máximo. No uses comas. No escribas nada más."
P8='Corrige las faltas de este texto sin cambiar el estilo y después dime cuántas has corregido: "Ayer estube configurando el servidor y me di cuenta de que haví un error en la configuracion. Haber si mañana lo arreglo antes de que se valla la luz otra vez, porque sino pierdo todo."'
for N in 1 2 3 4 5 6 7 8; do
  PROMPT=${(P)${:-P$N}}
  osascript -l JavaScript -e 'function run(a){return JSON.stringify({model:a[0],messages:[{role:"user",content:a[1]}],max_tokens:4000,temperature:0.6,stream:false})}' "$MODEL" "$PROMPT" > /tmp/body.json
  curl -s http://127.0.0.1:1234/v1/chat/completions -H "Authorization: Bearer $LM_TOKEN" -H "Content-Type: application/json" --data @/tmp/body.json > /tmp/resp.json
  osascript -l JavaScript -e 'function run(a){return JSON.parse(a[0]).choices[0].message.content}' "$(cat /tmp/resp.json)" > $DIR/p$N.txt
  echo "Pregunta $N lista"
done
