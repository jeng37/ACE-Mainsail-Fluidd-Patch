# ACE Pro Native UI Patch für Anycubic Kobra S1 Combo / KS1C

<!-- label-dev:badges:start -->
<p>
  <img alt="views" src="https://komarev.com/ghpvc/?username=jeng37-ace-mainsail-fluidd-patch&label=views&color=0e75b6&style=flat">
  <a href="https://buymeacoffee.com/jeng37"><img alt="Buy Me a Coffee" src="https://img.shields.io/badge/Buy%20me%20a%20coffee-FFDD00?style=flat&logo=buymeacoffee&logoColor=black"></a>
</p>
<!-- label-dev:badges:end -->

Diese README beschreibt die **Kobra-S1-Combo-/KS1C-Anpassung** des nativen ACE-Pro-Dashboard-Patches für **Mainsail** und **Fluidd**.

## Getestete / unterstützte Versionen

Offiziell getestet:

- ✅ Fluidd v1.37.3
- ✅ Mainsail v2.18.2

Historische Notfallstände:

- ⚠️ Fluidd v1.37.1
- ⚠️ Fluidd v1.37.0

Die historischen Fluidd-Versionen werden von der aktuellen Installation **nicht automatisch eingespielt**. Der alte Bundle-/Fallback-Patcher wurde entfernt, weil er aktuelle Frontend-Dateien durch ältere Builds ersetzen konnte.

Der aktuelle Fix verändert keine minifizierten `assets/index-*.js`- oder `Dashboard-*.js`-Bundles. Die ACE-Oberfläche wird über einen wiederholbar installierbaren Loader in die jeweilige `index.html` eingebunden.

## Grundlage und Credits

Diese Version wird im Einsatz mit dem Projekt:

- **Kobra-S1/ACEPRO**
https://github.com/Kobra-S1/ACEPRO

verwendet und wurde für die hier verwendete KS1C-Konfiguration erweitert.

Das **ursprüngliche Dashboard-Layout bzw. die UI-Vorlage**, auf der dieser native Mainsail-/Fluidd-Patch aufbaut, stammt jedoch aus:

- **swilsonnc/ACEPROK1Max**
https://github.com/swilsonnc/ACEPROK1Max


Diese Vorlage war die gestalterische und strukturelle Ausgangsbasis für das ACE-Panel. Sie wird hier ausdrücklich genannt und gewürdigt.

Darauf aufbauend enthält diese KS1C-Fassung:

- natives ACE-Panel in **Mainsail**
- natives ACE-Panel in **Fluidd**
- automatische Erkennung beliebig vieler ACE-Instanzen über `ace_inventory_0`, `ace_inventory_1`, `ace_inventory_2`, …
- KS1C-Makro-Mapping
- Dryer-Synchronisierung zwischen Mainsail und Fluidd
- Spoolman Active-Spool-Sync über die RFID-/Inventory-`sku`
- update-/restore-fester Patch-Mechanismus

---

# 1. Was diese Version kann

## Native Mainsail-/Fluidd-Integration

Der ACE-Bereich wird direkt in der jeweiligen Oberfläche angezeigt:

- Mainsail: natives ACE-Panel
- Fluidd: natives ACE-Panel
- verschiebbar wie ein normales Dashboard-Panel
- **kein iframe**, kein extern eingebettetes `ace.html`

---

## Dynamische ACE-Erkennung

Der Patch ist **nicht auf 2 ACE Pro begrenzt**.

Er erkennt alle ACE-Instanzen automatisch anhand der vorhandenen Variablen:

```ini
ace_inventory_0
ace_inventory_1
ace_inventory_2
ace_inventory_3
...
```

Daraus wird das Dropdown dynamisch aufgebaut:

```text
ACE 1
ACE 2
ACE 3
ACE 4
...
```

### Beispiel

Wenn in `saved_variables.cfg` vorhanden ist:

```ini
ace_inventory_0 = [...]
ace_inventory_1 = [...]
ace_inventory_2 = [...]
```

zeigt das Panel automatisch:

```text
ACE 1
ACE 2
ACE 3
```

---

## Tool-/Slot-Mapping

Das Mapping läuft generisch über:

```text
global_tool = ace_instance * 4 + local_slot
```

### Beispiele

| ACE | Instance | Local Slot | Global Tool |
|---|---:|---:|---:|
| ACE 1 | 0 | 0 | T0 |
| ACE 1 | 0 | 1 | T1 |
| ACE 1 | 0 | 2 | T2 |
| ACE 1 | 0 | 3 | T3 |
| ACE 2 | 1 | 0 | T4 |
| ACE 2 | 1 | 1 | T5 |
| ACE 2 | 1 | 2 | T6 |
| ACE 2 | 1 | 3 | T7 |
| ACE 3 | 2 | 0 | T8 |
| ACE 3 | 2 | 1 | T9 |
| ACE 3 | 2 | 2 | T10 |
| ACE 3 | 2 | 3 | T11 |

Das Panel selbst bleibt damit auch für weitere ACE-Einheiten nutzbar, sofern die zugrunde liegende ACEPRO-/Klipper-Konfiguration diese Instanzen bereitstellt.

---

# 2. Voraussetzungen

## Moonraker

In `moonraker.cfg` muss die ACE-Status-Komponente vorhanden sein:

```ini
[ace_status]
```

## Spoolman

Spoolman muss in Moonraker eingebunden sein, z. B.:

```ini
[spoolman]
server: http://192.168.x.xxx:7912
sync_rate: 5
```

## ACEPRO-Kobra-S1-Basis

Diese Anpassung setzt die Kobra-S1-ACEPRO-Struktur voraus, bei der ACE-Daten und Status über das Kobra-S1/ACEPRO-Projekt bereitgestellt werden.

---

# 3. Datenbasis in `saved_variables.cfg`

Das Panel liest die Slot-/Inventardaten aus:

```ini
ace_inventory_0
ace_inventory_1
ace_inventory_2
...
```

Beispiel:

```ini
[Variables]
ace_current_index = 1
ace_filament_pos = 'nozzle'

ace_inventory_0 = [
  {'status': 'ready', 'sku': '15', 'material': 'PETG', 'temp': 205, 'color': [255,255,255]},
  {'status': 'ready', 'sku': '11', 'material': 'PETG', 'temp': 250, 'color': [1,1,1]}
]

ace_inventory_1 = [
  {'status': 'ready', 'sku': '2', 'material': 'PLA+', 'temp': 210, 'color': [250,124,12]},
  {'status': 'ready', 'sku': '17', 'material': 'PLA', 'temp': 200, 'color': [177,190,198]}
]
```

---

# 4. ACE-Temperaturanzeige

Damit die ACE-/Chamber-Temperaturen im UI angezeigt werden, werden die ACE-Temperatursensoren verwendet:

```ini
[temperature_ace]

[temperature_sensor ace_temp_0]
sensor_type: temperature_ace
ace_instance: 0
min_temp: 0
max_temp: 70

[temperature_sensor ace_temp_1]
sensor_type: temperature_ace
ace_instance: 1
min_temp: 0
max_temp: 70
```

Für weitere ACEs entsprechend:

```ini
[temperature_sensor ace_temp_2]
sensor_type: temperature_ace
ace_instance: 2
min_temp: 0
max_temp: 70
```

---

# 5. Dryer-Funktionen

Der Dryer-Bereich liest den echten ACE-Status pro Instanz über:

```text
/server/ace/status?instance=<N>
```

Dadurch werden korrekt synchronisiert:

- Chamber-/ACE-Temperatur
- Dryer-Status
- Target-Temperatur
- Duration
- Remaining Time

## Remaining Time

Die Restzeit wird korrekt lesbar dargestellt, z. B.:

```text
3h 15m
```

---

## Cross-UI-Sync Mainsail ↔ Fluidd

Wenn in Mainsail ein Dryer gestartet wird, zeigt Fluidd denselben laufenden Zustand an.  
Wenn in Fluidd gestartet wird, zeigt Mainsail denselben Zustand an.

Synchronisiert werden bei laufendem Dryer:

- Target
- Duration
- Remaining
- Chamber-/ACE-Temperatur
- Drying-/Idle-Status

---

# 6. KS1C-Makro-Mapping

Die nativen UI-Buttons verwenden die in der KS1C-Konfiguration vorhandenen ACEPRO-Befehle.

## Tool laden

```gcode
ACE_CHANGE_TOOL TOOL=<global_tool>
```

## Park / Smart Unload

```gcode
ACE_SMART_UNLOAD TOOL=<global_tool>
```

## Spule vollständig entladen

```gcode
ACE_FULL_UNLOAD TOOL=<global_tool>
```

## Feed Assist aktivieren

```gcode
ACE_ENABLE_FEED_ASSIST INSTANCE=<ace_instance> INDEX=<local_slot>
```

## Feed Assist deaktivieren

```gcode
ACE_DISABLE_FEED_ASSIST INSTANCE=<ace_instance> INDEX=<local_slot>
```

## Feed

```gcode
ACE_FEED INSTANCE=<ace_instance> INDEX=<local_slot> LENGTH=<mm> SPEED=<mm_s>
```

## Retract

```gcode
ACE_RETRACT INSTANCE=<ace_instance> INDEX=<local_slot> LENGTH=<mm> SPEED=<mm_s>
```

## Slot-Daten setzen

```gcode
ACE_SET_SLOT INSTANCE=<ace_instance> INDEX=<local_slot> MATERIAL=<material> TEMP=<°C> COLOR=<R,G,B>
```

## Dryer starten

```gcode
ACE_START_DRYING INSTANCE=<ace_instance> TEMP=<°C> DURATION=<minutes>
```

## Dryer stoppen

```gcode
ACE_STOP_DRYING INSTANCE=<ace_instance>
```

---

# 7. Spoolman Active-Spool-Sync

Diese Version synchronisiert die aktive Spule in Spoolman automatisch mit dem aktuell geladenen ACE-Tool.

## Datenquelle

Der Patch beobachtet:

```ini
ace_current_index
```

und liest dazu die passende `sku` aus dem entsprechenden `ace_inventory_N`.

## Beispiel 1

```ini
ace_current_index = 1
ace_inventory_0[1].sku = '11'
```

Dann wird gesendet:

```gcode
SET_ACTIVE_SPOOL ID=11
```

## Beispiel 2

```ini
ace_current_index = 6
ace_inventory_1[2].sku = '20'
```

Dann wird gesendet:

```gcode
SET_ACTIVE_SPOOL ID=20
```

## Bei Unload

Wenn kein Tool aktiv ist:

```ini
ace_current_index = -1
```

wird:

```gcode
CLEAR_ACTIVE_SPOOL
```

gesendet.

## Wichtige Hinweise

- Die `sku` muss numerisch sein, weil sie direkt als Spoolman-Spulen-ID verwendet wird.
- Der Sync wird nur bei einer erkannten Änderung des aktiven Tools ausgelöst, nicht bei jedem Status-Poll erneut.
- Da der Sync im nativen UI-Patch läuft, muss mindestens **Mainsail oder Fluidd mit sichtbarem ACE-Panel geöffnet** sein.

---

# 8. Fluidd Dropdown Dark Fix

In Fluidd waren die ACE-Dropdown-Optionen zeitweise hell hinterlegt und schlecht lesbar.  
Diese Version enthält nur für Fluidd einen kleinen Style-Fix:

- dunkler Dropdown-Hintergrund
- gut lesbare helle Schrift
- optisch passend zum Dark Theme

---

# 9. Installation

## Altes Patch-Paket entfernen

Der frühere Bundle-/Fallback-Patcher darf für Fluidd v1.37.3 und Mainsail v2.18.2 nicht mehr verwendet werden.

Falls er noch auf dem Drucker liegt, wird nur sein alter Programmordner entfernt:

```bash
rm -rf ~/ACE-Mainsail-Fluidd-Patch
```

Die aktuell funktionierenden Frontends unter `/home/pi/fluidd` und `/home/pi/mainsail` dabei **nicht löschen**.

## Neues ZIP entpacken

Das aktuelle Paket heißt:

```text
ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2.zip
```

Installation:

```bash
cd ~

rm -rf ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2

unzip ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2.zip

cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2

chmod +x install.sh
chmod +x uninstall.sh

./install.sh
```

Erwartete Ausgabe:

```text
[OK] Fluidd gepatcht: /home/pi/fluidd/index.html
[OK] Mainsail gepatcht: /home/pi/mainsail/index.html
[FERTIG] Browser komplett schließen und mit Strg+Umschalt+R neu laden.
```

## Browser hart neu laden

Nach der Installation alle Mainsail-/Fluidd-Tabs schließen, den Browser vollständig beenden und anschließend neu öffnen.

Danach:

```text
Strg + Shift + R
```

## Installation kontrollieren

```bash
grep -n "ACE_UI_SAFE_FIX" /home/pi/fluidd/index.html
grep -n "ACE_UI_SAFE_FIX" /home/pi/mainsail/index.html
```

Beide Oberflächen müssen die Marker enthalten:

```text
ACE_UI_SAFE_FIX_BEGIN
ACE_UI_SAFE_FIX_END
```

Die kopierten Dateien kontrollieren:

```bash
ls -la /home/pi/fluidd/ace-ui/
ls -la /home/pi/mainsail/ace-ui/
```

---

# 10. Verhalten nach Mainsail-/Fluidd-Update oder Neuinstallation

Ein normales Update kann die jeweilige `index.html` ersetzen. Die minifizierten Original-Bundles bleiben vom ACE-Fix unangetastet.

Nach einem Update den Fix erneut ausführen:

```bash
cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2
./install.sh
```

Der Installer:

1. prüft `/home/pi/fluidd/index.html` und `/home/pi/mainsail/index.html`
2. entfernt einen eventuell bereits vorhandenen ACE-Loader-Block
3. kopiert die aktuellen ACE-Dateien nach `ace-ui/`
4. setzt den Loader genau einmal neu ein
5. überspringt eine nicht installierte Oberfläche sauber

Es erfolgt **kein automatisches Downgrade** und kein Restore eines älteren kompletten Frontends.

---

# 11. Sicheres UI-Update

Fluidd und Mainsail können weiterhin über Moonraker beziehungsweise die normale Update-Funktion aktualisiert werden.

Danach muss lediglich der ACE-Loader erneut installiert werden:

```bash
cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2
./install.sh
```

Vor einem größeren Systemupdate ist ein vollständiges System- oder SD-Karten-Backup empfehlenswert.

## ACE-Fix deinstallieren

```bash
cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2
./uninstall.sh
```

Die Deinstallation entfernt ausschließlich:

- den ACE-Loader-Block aus der jeweiligen `index.html`
- `/home/pi/fluidd/ace-ui`
- `/home/pi/mainsail/ace-ui`

Fluidd, Mainsail, Klipper, Moonraker und die Druckerkonfiguration bleiben erhalten.

---

# 12. Troubleshooting

## ACE-Panel fehlt nach Update

```bash
cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2
./install.sh
```

Danach Browser vollständig schließen und hart neu laden:

```text
Strg + Shift + R
```

## Nur eine Oberfläche wurde gepatcht

Installationspfade prüfen:

```bash
ls -l /home/pi/fluidd/index.html
ls -l /home/pi/mainsail/index.html
```

Danach den Installer erneut starten:

```bash
cd ~/ACE_UI_FIX_FLUIDD_1.37.3_MAINSAIL_2.18.2
./install.sh
```

## Loader kontrollieren

```bash
grep -n "ACE_UI_SAFE_FIX" /home/pi/fluidd/index.html
grep -n "ACE_UI_SAFE_FIX" /home/pi/mainsail/index.html
```

## Keine sichtbare Änderung

1. Alle Tabs der Oberfläche schließen.
2. Browser vollständig beenden.
3. Browser neu öffnen.
4. `Strg + Shift + R` ausführen.

## Spoolman schaltet nicht um

Prüfen:

1. `ace_current_index` ändert sich wirklich
2. passende `sku` ist numerisch vorhanden
3. mindestens ein Dashboard mit ACE-Panel ist geöffnet
4. `SET_ACTIVE_SPOOL ID=<ID>` existiert im System

---
# 13. Bezug zu den Projekten / Credits

Diese KS1C-Version wird zusammen mit:

- **Kobra-S1/ACEPRO**

verwendet und ist auf dessen Kobra-S1-/KS1C-Umgebung abgestimmt.

Für das **Panel-Layout und die ursprüngliche Dashboard-Vorlage** wurde:

- **swilsonnc/ACEPROK1Max**

als Ausgangsbasis genutzt. Das dortige UI-Konzept war die Vorlage, aus der dieser native Mainsail-/Fluidd-Patch weiterentwickelt wurde.

Diese Fassung erweitert und verändert die Vorlage unter anderem um:

- KS1C-spezifisches Makro-Mapping
- dynamische Erkennung mehrerer ACE-Instanzen
- nativen Mainsail-/Fluidd-Patch ohne iframe
- Dryer-Cross-UI-Sync
- Remaining-Time-/Dryer-State-Fixes
- Spoolman Active-Spool-Sync per SKU
- Restore-/Update-Mechanismus
- Fluidd Dropdown Dark Fix

---

## 🕹️ Live bOX BBS

Want to see this project in action? Connect to my live old-school **PCBoard bOX BBS** over SSH.

```text
Host:     mybbs.duckdns.org
Port:     2222
Protocol: SSH
Login:    bbs
Password: bbs
```

Example:

```bash
ssh bbs@mybbs.duckdns.org -p 2222
```

For the best ANSI/PCBoard experience, use the preconfigured SyncTERM package included in this repository:

```text
syncterm/syncterm_v1.9.rc3_bOX_ALL_BUILDS.zip
```

Included builds:

```text
Win_x86
Win_x64
Linux_x86
Linux_x64
```

The SyncTERM package is already configured for the bOX BBS. You can also connect with any ANSI-capable terminal such as SyncTERM, ZOC, NetRunner, PuTTY, or another classic Telnet/ANSI client.

> Nostalgia mode: real old-school PCBoard BBS experience.
