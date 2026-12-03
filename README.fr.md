**[:gb: English](README.md)** · **:fr: Français**

# Sample (local / distant piloté par la configuration)

Un modèle de projet C++ basé sur
[Foundation](https://github.com/pierre-quelin/Foundation).

Une application minimale. Un seul exécutable générique `sample` ; **le
comportement est défini par la configuration**. Le projet utilise
**Foundation** via [`Description.xml`](Description.xml).

## Licence

Ce projet est distribué sous **licence MIT**.

Pour consulter le texte complet de la licence :
https://opensource.org/license/mit/

## Configuration partagée

| Fichier | Rôle |
|------|------|
| [`cfg/main.json`](cfg/main.json) | Graphe d'usine **unique** — Local ou Remote via les branches `Platform` facultatives |
| [`cfg/local/main.ini`](cfg/local/main.ini) | `platformName=Local` |
| [`cfg/remote/main.ini`](cfg/remote/main.ini) | `platformName=Remote` |

La valeur de `platformName` dans le fichier `.ini` est copiée dans
`ApplicationServices::platformName` et sélectionne `Platform.<name>` lorsqu'il
est défini. Les nœuds sans `Platform` restent inchangés.

## Rôle de chaque instance

Les deux dossiers de déploiement utilisent le même exécutable `sample` et le
même fichier `cfg/main.json`. La valeur de `platformName` dans chaque
`main.ini` détermine les objets propres à la plateforme que l'exécutable crée :
Local et Remote sont deux rôles du même logiciel, et non deux implémentations
distinctes.

### Local — côté matériel

Cette instance crée l'`IOBoard` Esplora et ouvre le véritable périphérique
`Serport` défini par `Serport.DeviceName` (par défaut `/dev/ttyUSB0`). Elle
expose `IOBoard.switch1` via `InBridge` et l'interface du port série via
`SerportBridge`.

### Remote — accès au matériel de Local

Cette instance n'ouvre ni la carte physique ni le périphérique série. Elle crée
à la place `InGhost` et `SerportGhost` aux mêmes chemins d'instance. Remote peut
ainsi lire l'état partagé du commutateur et effectuer des opérations sur le
port série via l'EventBus. La configuration actuelle attend Local pendant au
plus 30 secondes.

Dans la configuration actuelle, les deux instances se connectent au broker
MQTT `tcp://127.0.0.1:1883`. Si elles s'exécutent sur des machines différentes,
configurez-les pour utiliser le même broker accessible.

## Compilation

```bat
Build.bat fetch
Build.bat gen
```

Arborescence d'installation (même binaire et même `main.json`, fichiers `.ini`
différents) :

```text
dist/<BUILD_TARGET>/local/sample.exe
dist/<BUILD_TARGET>/local/main.ini
dist/<BUILD_TARGET>/local/cfg/main.json
dist/<BUILD_TARGET>/remote/sample.exe
dist/<BUILD_TARGET>/remote/main.ini
dist/<BUILD_TARGET>/remote/cfg/main.json
```

## Exécution (laboratoire)

1. Démarrez un broker MQTT sur `tcp://127.0.0.1:1883` (ou modifiez
   `EventBus.Platform.*.Transport.Broker`).
2. Si nécessaire, définissez `Serport.DeviceName` dans `cfg/main.json`.
3. Démarrez d'abord **local**, puis **remote** :

```bat
cd dist\<BUILD_TARGET>\local
sample.exe

cd dist\<BUILD_TARGET>\remote
sample.exe
```

Logger TCP : **8023** (local) / **8024** (remote).

## Arborescence

| Chemin | Rôle |
|------|------|
| `src/main.cpp` | Démarrage générique (`platformName`, `wireEventBus`, GlobalObjects) |
| `cfg/main.json` | Configuration partagée |
| `cfg/local/`, `cfg/remote/` | Uniquement le fichier `main.ini` propre à chaque déploiement |
| `lib/Foundation` | Arborescence Foundation récupérée |
