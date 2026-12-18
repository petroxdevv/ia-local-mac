# Tutorial: IA local en un Mac con LM Studio, de cero a servidor

Cómo monté Qwen 4 35B en un Mac mini M6 de 32 GB para usarlo como servidor de IA en casa,
y cómo elegir la versión del modelo que mejor va en tu Mac. Todo con LM Studio.

## 1. Conceptos básicos (sin tecnicismos)

* **Modelo**: el "cerebro" de la IA. Es un archivo grande que se descarga una vez.
* **Parámetros (35B)**: las "neuronas" del modelo. 35B son 35.000 millones.
* **A3B**: es un modelo de expertos. Tiene 35B en total, pero por cada palabra solo usa unos 3B.
  Por eso va rápido para su tamaño.
* **Cuantización (4 bits, 3 bits)**: cuánto se comprime el modelo. Como una foto en más o menos calidad:
  el contenido es el mismo, con menos detalle. Menos bits ocupan menos memoria.
* **Contexto**: cuánto texto puede tener en la cabeza a la vez (instrucciones, documentos, conversación).
* **tok/s (tokens por segundo)**: velocidad. Un token es más o menos media palabra.
* **Tiempo hasta la primera palabra**: lo que tarda en leer lo que le mandas antes de empezar a contestar.

**La regla de oro en un Mac:** el modelo tiene que caber entero en la memoria, con margen para el contexto
y para macOS. Si no cabe, el Mac tira del disco y todo va mucho más lento.

## 2. Instalar LM Studio y su comando `lms`

1. Descarga LM Studio desde su web oficial y ábrelo una vez.
2. LM Studio trae un comando para la terminal, `lms`. Comprueba que funciona:

```bash
lms --help
```

Si la terminal no lo encuentra, añádelo a tu PATH y abre una terminal nueva:

```bash
echo 'export PATH="$HOME/.lmstudio/bin:$PATH"' >> ~/.zshrc
```

## 3. Elegir y descargar el modelo

1. En LM Studio, abre la lupa (**Discover**) y busca el modelo, por ejemplo `qwen4 35b a3b`.
2. Mira las versiones y lo que pesa cada una. LM Studio marca en rojo **"Likely too large"**
   las que no caben en tu Mac, y en verde **"Full GPU Offload Possible"** las que sí.
3. El icono del **ojo** al lado de una versión indica que puede leer imágenes.
4. Si las versiones oficiales no caben bien, busca versiones de la comunidad, por ejemplo `qwen4 35b a3b 3bit`.
   En mi caso usé `huawei-csl/Qwen4-35B-A3B-MACaQ-R-3bit-GGUF` (24,98 GB, sin lectura de imágenes).
5. Pulsa **Download**.

Antes de cargarlo, puedes pedirle a LM Studio que calcule cuánta memoria necesitará:

```bash
lms ls
lms load NOMBRE-DEL-MODELO --context-length 32768 --estimate-only
```

Tabla orientativa para un Mac de 32 GB con este modelo:

| Versión | Tamaño | ¿Cabe bien en 32 GB? |
|---|---|---|
| Q8 / Q6 / MLX 6 y 8 bits | 46 a 61 GB | No |
| MLX 4 bits | 32 GB | No (mismo tamaño que toda la memoria) |
| GGUF Q4_K_M | 37 GB | Carga, pero tira del disco |
| GGUF 3 bits | 25 GB | Sí, con margen |

## 4. Cargar el modelo con la configuración buena

```bash
lms load NOMBRE-DEL-MODELO \
  --context-length 32768 \
  --parallel 1 \
  --no-speculative-draft-mtp \
  --identifier mi-modelo -y
```

Qué hace cada opción:
* `--context-length 32768`: contexto de unos 32.000 tokens. Si lo dejas por defecto puede quedarse en 8.192,
  que se queda corto para agentes.
* `--parallel 1`: una conversación a la vez. Si varias personas o programas lo van a usar a la vez, súbelo.
* `--no-speculative-draft-mtp`: sin decodificación especulativa. En mis pruebas, con este modelo de expertos,
  el MTP lo hacía un 15 % más lento. Pruébalo en tu equipo con `--speculative-draft-mtp`.
* `--identifier mi-modelo`: el nombre con el que lo llamarán tus programas.

Comprueba que está cargado y cuánto ocupa:

```bash
lms ps
```

## 5. Encender el servidor para usarlo desde otros equipos

Por defecto, el servidor de LM Studio solo escucha en tu propio Mac. Para usarlo desde otro equipo
de tu red (un NAS, un agente, otro ordenador):

```bash
lms server start --port 1234 --bind 0.0.0.0
```

**Seguridad, muy importante:**
1. En LM Studio, pestaña **Developer**, entra en **Server Settings** y activa **Require Authentication**.
2. Crea un token en **Manage Tokens** y guárdalo en un sitio seguro. No lo pegues en chats ni en archivos públicos.
3. Nunca abras el puerto 1234 a internet en tu router. Para entrar desde fuera de casa, usa una VPN.

Prueba que responde (el token se guarda solo en la sesión, sin que se vea):

```bash
read -s "LM_TOKEN?Token de LM Studio: " && export LM_TOKEN
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:1234/v1/models -H "Authorization: Bearer $LM_TOKEN"
```

Tiene que salir `200`. Desde otro equipo, sin token, debería salir `401`: eso quiere decir que llega,
pero que pide la clave, que es justo lo que queremos.

## 6. Que el Mac funcione como servidor sin tocarlo

Que no se duerma nunca y que se encienda solo tras un corte de luz:

```bash
sudo pmset -a sleep 0 disksleep 0 displaysleep 10 womp 1 autorestart 1
```

Que al iniciar sesión arranque el servidor y cargue el modelo solo. Primero el script
(cambia NOMBRE-DEL-MODELO por el tuyo):

```bash
mkdir -p ~/bin ~/Library/Logs && cat > ~/bin/arranque-ia.sh <<'EOF'
#!/bin/zsh
LMS=$HOME/.lmstudio/bin/lms
LOG=$HOME/Library/Logs/arranque-ia.log
echo "$(date) arrancando" >> $LOG
sleep 20
$LMS server stop >> $LOG 2>&1
$LMS server start --port 1234 --bind 0.0.0.0 >> $LOG 2>&1
if ! $LMS ps | grep -q "mi-modelo"; then
  $LMS load NOMBRE-DEL-MODELO --context-length 32768 --parallel 1 --no-speculative-draft-mtp --identifier mi-modelo -y >> $LOG 2>&1
fi
echo "$(date) listo" >> $LOG
EOF
chmod +x ~/bin/arranque-ia.sh
```

Y después le dices a macOS que lo lance al iniciar sesión:

```bash
cat > ~/Library/LaunchAgents/local.arranque-ia.plist <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>local.arranque-ia</string>
  <key>ProgramArguments</key>
  <array><string>/bin/zsh</string><string>$HOME/bin/arranque-ia.sh</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
EOF
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.arranque-ia.plist
```

Si algo falla, mira el registro:

```bash
cat ~/Library/Logs/arranque-ia.log
```

Para que funcione también tras un corte de luz, el Mac tiene que entrar solo en tu usuario
(Ajustes del Sistema, Usuarios y grupos, Iniciar sesión automáticamente). Valora si te compensa:
cualquiera que encienda el Mac delante de la pantalla entraría en tu sesión.

## 7. Medir y comparar versiones

Con los scripts de este repositorio puedes repetir mis pruebas. Los pasos están en el LÉEME.
Mis resultados están en `resultados/tabla.md`.

Lo que aprendí:
1. Que el modelo quepa entero en la memoria es lo que más se nota, sobre todo con textos largos.
2. El truco más recomendado (decodificación especulativa) no siempre acelera: mídelo en tu equipo.
3. Compara la calidad a ciegas antes de decidir. En mis pruebas, 3 bits y 4 bits salieron iguales.
4. Ninguno de los dos acertó siempre con datos fiscales: comprueba lo importante.
