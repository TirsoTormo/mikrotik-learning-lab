---
name: mikrotik-scripts
description: Crea, revisa o corrige scripts para RouterOS (MikroTik) — desde una sola regla de firewall o un comando suelto hasta scripts completos de automatización, backups, VPN, QoS/colas, VLANs, DHCP o monitoreo. Usa esta skill SIEMPRE que el usuario mencione MikroTik, RouterOS, Winbox, RouterBOARD, CHR, CAPsMAN, hAP/CCR/hEX u otro modelo MikroTik, archivos .rsc, reglas de firewall/mangle/NAT, colas (queue simple/tree/PCQ/CAKE), WireGuard/IPsec/L2TP/SSTP/VPN, VLANs, DHCP server, scheduler/cron de RouterOS, o backups/monitoreo automatizado de un router — incluso si no piden explícitamente un "script" o usan lenguaje coloquial ("hazme una regla para bloquear tal IP", "automatiza el backup del router", "configura una VLAN en el mikrotik").
---

# Creación de scripts para MikroTik RouterOS

## Qué cubre esta skill

Generar y depurar código en el lenguaje de scripting nativo de RouterOS (el
que se pega en Winbox → New Terminal, en un archivo `.rsc`, o en
`/system script`). Cubre cualquier área: firewall/seguridad, VPN, colas/QoS,
redes (VLANs, DHCP, routing básico) y automatización/monitoreo — desde un
comando de una línea hasta scripts de producción con manejo de errores,
logging y notificaciones.

No hay forma de ejecutar RouterOS en este entorno (no hay emulador ni
acceso a un router real), así que cada script se valida por revisión
cuidadosa contra la sintaxis real, nunca por prueba y error. Cuando algo
dependa del hardware o de paquetes instalados en el equipo del usuario,
dilo explícitamente en vez de asumir.

## Paso 0: identificar la versión de RouterOS

La sintaxis y las funciones disponibles cambian bastante entre v6 y v7
(ver `references/language-and-versions.md` para la tabla completa). Antes
de escribir nada:

- Si el usuario ya dijo la versión (o se infiere del contexto: modelo de
  router reciente, menciona WireGuard, contenedores, CAPsMAN v2, etc.),
  úsala sin preguntar.
- Si no hay ninguna pista y el script es sencillo y sintácticamente igual
  en ambas versiones (la mayoría de scripting básico: variables, `:if`,
  `:foreach`, firewall filter/nat/mangle clásico), simplemente adviértelo
  en una línea ("esto funciona igual en v6 y v7") y sigue adelante — no
  hace falta preguntar para todo.
- Si la tarea toca algo que **difiere de forma real** entre versiones
  (WireGuard, contenedores, BGP/OSPF, wireless/CAPsMAN, colas CAKE/PCQ,
  User Manager), pregunta la versión o entrega ambas variantes si es corto
  hacerlo.
- Por defecto, si de verdad no hay forma de saberlo, escribe para **v7**
  (rama activa desde 2026; v6 solo recibe parches de seguridad) y anota
  qué cambiaría en v6.

## El lenguaje de scripting de RouterOS (referencia rápida)

Lee `references/language-and-versions.md` para la guía completa de
sintaxis (variables, tipos, control de flujo, funciones, manejo de
errores, arrays/diccionarios, trampas comunes) — es la base para
cualquier script, sin importar el dominio. Consúltala siempre que:

- el script use `:local`/`:global`, bucles, condicionales o funciones
  (`:global Nombre do={...}`),
  y quieras evitar errores de sintaxis silenciosos (RouterOS es estricto
  con variables no declaradas, paréntesis en divisiones, nombres
  reservados, etc.);
- el usuario pida algo que dependa de la versión (ver tabla de
  diferencias v6/v7 en ese archivo).

## Referencias por dominio

Cada archivo cubre patrones probados y sintaxis real para esa área. Ábrelos
según lo que pida la tarea — no hace falta leerlos todos para un script
simple de una línea:

| Archivo | Cuándo leerlo |
|---|---|
| `references/language-and-versions.md` | Casi siempre — sintaxis base y diferencias v6/v7 |
| `references/firewall-security.md` | Reglas de filter/nat/mangle/raw, address-lists, FastTrack, endurecimiento de acceso remoto |
| `references/vpn.md` | WireGuard, IPsec, L2TP/IPsec, SSTP, OpenVPN, comparación y cuándo usar cada uno |
| `references/qos-queues.md` | Simple queue, queue tree, PCQ, CAKE, marcado con mangle |
| `references/networking-vlan-dhcp.md` | VLANs en bridge, DHCP server/pools, routing básico |
| `references/wireless-capsman.md` | AP wifi simple (menú legacy o nuevo según hardware), redes de invitados, CAPsMAN para varios APs |
| `references/hotspot-captive-portal.md` | Portal cautivo, walled garden, perfiles de usuario, RADIUS |
| `references/automation-monitoring.md` | Backups, monitoreo, notificaciones, scheduler, buenas prácticas de scripts de producción — con `eworm-de/routeros-scripts` como referencia principal |

## Cuando el usuario trae un script que ya tiene y no funciona

No todo pedido es "crear desde cero" — a veces pegan algo que ya
escribieron (o bajaron de un foro) y piden arreglarlo. En ese caso:

1. Lee el script completo antes de tocar nada; no asumas que el problema
   está donde el usuario cree que está.
2. Los errores de compilación de RouterOS suelen ser específicos
   (variable no declarada, paréntesis faltante, nombre reservado — ver
   "Trampas comunes" en `references/language-and-versions.md`); si el
   usuario pegó el mensaje de error exacto, úsalo para ir directo a la
   línea, no revises todo el script línea por línea sin necesidad.
3. Si el script nunca lanza error pero "no hace nada", sospecha primero
   de: orden de reglas de firewall (una regla anterior ya aceptó/descartó
   el paquete), FastTrack activo saltándose firewall/queues, o una
   variable `:global` usada dentro de una función sin redeclararla ahí
   (ver el mismo archivo de referencia).
4. Corrige el mínimo necesario y explica qué cambiaste y por qué en una
   o dos líneas — no reescribas el estilo completo del usuario si no lo
   pidió.

## Convenciones de escritura

Independientemente del tamaño del script:

- **Comentarios mínimos y útiles.** El usuario pidió scripts limpios,
  listos para pegar — no anotes línea por línea. Un comentario por bloque
  lógico (qué hace y por qué) es suficiente; evita explicar lo obvio
  (`# suma uno` sobre `:set x ($x+1)`).
- **Nombres de variables descriptivos**, en el mismo estilo que usa
  RouterOS en su propia documentación y en el ecosistema de scripts real
  (PascalCase para variables globales tipo `$ScriptName`, `$Identity` es
  común y ayuda a distinguirlas de las propiedades nativas).
- **Envuelve en `:onerror` o `:do {} on-error={}`** cualquier acción que
  pueda fallar en producción (fetch a una URL, parseo de datos externos,
  cambios de configuración que dependan de que algo ya exista). Un script
  de una sola regla de firewall no lo necesita; un script programado que
  toca red o hace fetch, sí.
- **Nunca generes un bucle sin condición de salida clara** ni acciones que
  puedan sobrecargar el equipo (por ejemplo, `:while (true)` sin `:delay`
  dentro de un script disparado por scheduler).
- Si el script cambia firewall, NAT o el acceso remoto (Winbox/SSH/API) en
  un router al que el usuario se conecta remotamente, dilo: un error ahí
  puede dejarlos fuera. Sugiere probar primero con una regla que expire
  (`/system scheduler` con revert, o probar en un CHR/lab) cuando el
  cambio sea arriesgado — sin ser pesado al respecto en cada script trivial.

## Formato de entrega

El usuario prefiere **scripts limpios listos para pegar**: por defecto
entrega el código en un bloque de código (` ``` `) dentro del chat, en el
formato exacto que se pega en Winbox → New Terminal o en el editor de
`/system script`. No lo conviertas en archivo descargable a menos que:

- el usuario pida explícitamente guardarlo/descargarlo,
- sea un conjunto de varios scripts relacionados (por ejemplo, un
  `global-functions` con módulos), o
- sea muy largo (varios cientos de líneas) y un archivo `.rsc` facilite
  importarlo directo con `/import file=nombre.rsc`.

Cuando entregues varias variantes (p. ej. v6 y v7, o "básico" vs
"con manejo de errores"), sepáralas con encabezados cortos, no las mezcles
en un solo bloque.

## Antes de entregar: autorevisión rápida

Como no hay forma de ejecutar el script para comprobarlo, esta skill
incluye `scripts/check_routeros_syntax.py`: un verificador estático (no
un compilador, no otra IA — un chequeo mecánico) que detecta llaves/
paréntesis desbalanceados, variables usadas sin declarar en todo el
archivo, bucles `:while` sin `:delay`, y falta de `:convert to=url` al
armar una petición HTTP. Si tienes acceso a una terminal (`bash_tool`),
**córrelo sobre cualquier script de más de unas pocas líneas** antes de
presentarlo:

```
python3 scripts/check_routeros_syntax.py archivo.rsc
```

Los "ERRORES" que reporta son de alta confianza (corrígelos siempre); los
"AVISOS" pueden ser falsos positivos (por ejemplo, una variable que en
realidad viene de un contexto externo como un DHCP lease-script) — revísalos
con criterio, no los ignores ni los trates como errores ciegamente. Si no
tienes `bash_tool` disponible, haz el mismo repaso a ojo:

- ¿Toda variable se declaró con `:local`/`:global` antes de usarse?
- ¿Alguna función (`:global Nombre do={}`) usa una variable global externa
  sin redeclararla dentro del bloque?
- Si hay reglas de firewall nuevas, ¿el orden tiene sentido (no quedan
  detrás de un `accept`/`drop` general que ya las vuelve inútiles)?
- Si el script arma una URL o `http-data` con texto variable, ¿usé
  `:convert to=url`?
- Si es un script programado (scheduler), ¿tiene manejo de errores y
  ninguna espera activa sin `:delay`?

## Después de entregar el script

Cierra con una línea (no un párrafo) señalando cualquier supuesto que
hiciste (interfaz `ether1`, rango de IP de ejemplo, etc.) para que el
usuario lo ajuste a su topología real — eso evita que copien y peguen algo
con datos de ejemplo sin darse cuenta.
