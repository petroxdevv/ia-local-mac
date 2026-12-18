#!/bin/zsh
# Velocidad y comprensión con un texto largo (el registro de genera-log.sh).
# Uso: ./bench-largo.sh <identificador-del-modelo> <nombre-de-carpeta>
# Recarga el modelo antes de cada prueba para que no aproveche lo leído en la anterior.
MODEL=$1; DIR=~/prueba-ia/$2; mkdir -p $DIR
PROMPT="Este es el registro de un servidor. ¿Cuántas líneas ERROR hay y en qué número de petición aparece cada una? Responde solo con el total y la lista de números.

$(cat ~/prueba-ia/log.txt)"
osascript -l JavaScript -e 'function run(a){return JSON.stringify({model:a[0],messages:[{role:"user",content:a[1]}],max_tokens:4000,temperature:0.6,stream:false})}' "$MODEL" "$PROMPT" > /tmp/body.json
curl -s http://127.0.0.1:1234/api/v0/chat/completions -H "Authorization: Bearer $LM_TOKEN" -H "Content-Type: application/json" --data @/tmp/body.json > /tmp/resp.json
osascript -l JavaScript -e 'function run(a){var r=JSON.parse(a[0]);return "Tokens leídos: "+r.usage.prompt_tokens+"\nTiempo hasta la primera palabra: "+r.stats.time_to_first_token.toFixed(1)+" s\nVelocidad escribiendo: "+r.stats.tokens_per_second.toFixed(1)+" tok/s"}' "$(cat /tmp/resp.json)"
osascript -l JavaScript -e 'function run(a){return JSON.parse(a[0]).choices[0].message.content}' "$(cat /tmp/resp.json)" > $DIR/p9.txt
echo "Respuesta guardada (sin enseñar)"
