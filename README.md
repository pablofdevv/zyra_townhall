# zyra_townhall

NPC del Ayuntamiento para FiveM. Un ciudadano puede acercarse al NPC, pulsar E y abrir un menú NUI para recuperar los papeles de un vehículo, consultar la bolsa de empleo y comprar documentos.

## Características

- NPC y blip en las coordenadas definidas en `config.lua` (`Config.NPC`, `Config.Blip`).
- Punto de interacción a 2.0 m del NPC; se muestra el texto `[E] - Ayuntamiento`.
- Recuperar papeles de un vehículo: lista los vehículos del jugador y cobra `Config.PaperRecoveryPrice`.
- Bolsa de empleo: lista los trabajos del framework, excepto los de `Config.ExcludedJobs`, y permite cambiar de trabajo.
- Compra de documentos (`Config.Licenses`): se entrega el ítem con los datos del jugador como metadatos.
- Interfaz NUI en `html/`.

## Dependencias

El `fxmanifest.lua` no declara dependencias. El código usa:

- `ox_lib`: `shared_scripts` (`@ox_lib/init.lua`), `lib.callback`, `lib.notify`, `lib.points`, `lib.showTextUI`.
- `oxmysql`: `server_scripts` (`@oxmysql/lib/MySQL.lua`) y `MySQL.query.await`.
- Framework: `qb-core` (también usado con `qbx_core`) o `es_extended`. Se detecta al arrancar en `server.lua`.

## Requisitos previos

- QBCore, Qbox o ESX.
- Base de datos MySQL.
- Los ítems `id_card`, `driver_license` y `weaponlicense` deben existir en tu inventario, porque el recurso los entrega con `AddItem` o `addInventoryItem`.

## Instalación

1. Copia la carpeta `zyra_townhall` en tu carpeta `resources`.
2. En `server.cfg`:

```
ensure ox_lib
ensure oxmysql
ensure <tu_framework>
ensure zyra_townhall
```

3. No hay archivo SQL. El recurso solo lee las tablas de vehículos existentes (`player_vehicles` en QB/Qbox, `owned_vehicles` en ESX).

## Configuración

En `config.lua`:

- `Config.PaperRecoveryPrice`: precio por recuperar los papeles (500 por defecto).
- `Config.NPC`: modelo y coordenadas del NPC.
- `Config.Blip`: icono, color, escala y texto del blip.
- `Config.ExcludedJobs`: trabajos que no aparecen en la bolsa de empleo.
- `Config.Licenses`: documentos en venta, con `name`, `price` y `description`.

## Uso

- Acércate al NPC y pulsa E.
- En el menú elige recuperar papeles, bolsa de empleo o documentos.

Eventos y callbacks principales:

- Callbacks: `zyra_townhall:getAvailableJobs`, `zyra_townhall:getPlayerVehicles`, `zyra_townhall:recoverPapers`.
- Eventos de servidor: `zyra_townhall:server:changeJob`, `zyra_townhall:server:buyLicense`.

## Estructura

```
zyra_townhall/
├── config.lua      Configuración (NPC, blip, precios, trabajos excluidos, documentos)
├── client.lua      NPC, blip, punto de interacción y menús NUI
├── server.lua      Callbacks y eventos: trabajos, vehículos, cobro, cambio de trabajo y documentos
├── fxmanifest.lua
└── html/           Interfaz NUI (index.html, css/, js/, assets/)
```

## Limitaciones y estado

- No se ha probado en un servidor FiveM. La instalación no está verificada.
- Estado del código (pendiente de revisar):
  - `changeJob` (`server.lua`): no comprueba precio ni distancia con el NPC. Solo valida `Config.ExcludedJobs`.
  - `buyLicense` (`server.lua`): no comprueba la distancia con el NPC.
  - `recoverPapers` (`server.lua`): cobra `Config.PaperRecoveryPrice`, pero no valida la matrícula recibida (`plate` no se usa).
  - `Config.AvailableJobs` no está definido en `config.lua`. La función `OpenJobMenu` de `client.lua` lo referencia.
- La rama de Qbox usa `exports['qb-core']:GetCoreObject()`. Si tu servidor no tiene el puente de qb-core, hay que revisarlo.

## Licencia

El propietario todavía no ha definido la licencia de este recurso.
