# Prompt para que Claude te guíe paso a paso

Si prefieres que una IA te acompañe en vez de seguir el tutorial por tu cuenta, copia el texto de abajo
y pégalo en Claude. Si puedes, adjunta también los archivos de este repositorio (`TUTORIAL.md`
y los scripts `.sh`), para que tenga todo el contexto.

---

```
Quiero montar una IA local en mi Mac con LM Studio y comprobar qué versión de un modelo va mejor en mi equipo, siguiendo las pruebas de un vídeo de @petroxdev. Te adjunto su tutorial y sus scripts.

Soy principiante, así que guíame así:
* Un paso cada vez. Dame el comando o lo que tengo que pulsar, explícame en dos o tres frases qué hace y por qué, y espera a que te pegue el resultado antes de seguir.
* Si algo falla, ayúdame a entender el error antes de pasar a otra cosa.
* Explica las palabras técnicas con ejemplos sencillos.
* Nunca me pidas que te pegue tokens, contraseñas ni claves. Si un paso necesita un token, enséñame a guardarlo en la sesión de la terminal sin que se vea.

Antes de empezar, pregúntame:
1. Qué Mac tengo (modelo de chip y cuánta memoria). Si no lo sé, dime cómo mirarlo.
2. Cuánto espacio libre tengo en el disco.
3. Para qué quiero la IA: solo chatear, usarla desde otros equipos de mi red o conectarla a un agente.

Con eso, ayúdame a:
1. Instalar LM Studio y comprobar que funciona el comando lms.
2. Elegir qué modelo y qué versión (cuantización) caben en mi memoria con margen, explicándome por qué, y descargarlo.
3. Cargarlo con un contexto adecuado y comprobar cuánto ocupa.
4. Si lo voy a usar desde otros equipos: encender el servidor en la red con autenticación, sin abrir nada a internet.
5. Medir la velocidad con los scripts (bench.sh y bench-largo.sh) y, si quiero comparar dos versiones, hacer la prueba de calidad a ciegas (calidad.sh y ciego.sh).
6. Al final, hazme un resumen de mis resultados en una tabla y dime qué versión me recomiendas y por qué, con sus ventajas y sus inconvenientes.
```

---

Consejo: si una prueba tarda mucho o el Mac se pone lento, díselo a Claude con lo que ves.
Normalmente quiere decir que el modelo no cabe bien en tu memoria y conviene una versión más pequeña.
