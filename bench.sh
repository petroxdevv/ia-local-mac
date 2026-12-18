#!/bin/zsh
# Mide la velocidad de un modelo de LM Studio: 3 intentos con respuesta corta y 3 con respuesta larga.
# Uso: ./bench.sh <identificador-del-modelo>
MODEL=${1:-qwen/qwen4-35b-a3b}
CORTA="Explica en tres frases qué es un NAS."
LARGA="Escribe un guion de 400 palabras para un vídeo sobre cómo montar un homelab con Proxmox, con introducción, tres partes y cierre."
echo "Modelo: $MODEL"
for NOMBRE in CORTA LARGA; do
  PROMPT=${(P)NOMBRE}
  for i in 1 2 3; do
    R=$(curl -s http://127.0.0.1:1234/api/v0/chat/completions \
      -H "Authorization: Bearer $LM_TOKEN" -H "Content-Type: application/json" \
      -d "{\"model\":\"$MODEL\",\"messages\":[{\"role\":\"user\",\"content\":\"$PROMPT\"}],\"max_tokens\":700,\"temperature\":0.7,\"stream\":false}")
    TPS=$(echo $R | grep -o '"tokens_per_second": *[0-9.]*' | grep -o '[0-9.]*$' | cut -c1-5)
    TTFT=$(echo $R | grep -o '"time_to_first_token": *[0-9.]*' | grep -o '[0-9.]*$' | cut -c1-4)
    echo "$NOMBRE | intento $i | ${TPS:-error} tok/s | primera palabra en ${TTFT:-?} s"
  done
done
echo "Memoria:"; memory_pressure | tail -1; sysctl vm.swapusage
