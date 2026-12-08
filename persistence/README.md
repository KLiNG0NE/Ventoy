# Ventoy Persistence Plugin

Viele Distributionen (wie Ubuntu, MX, LinuxMint …) bieten eine *Persistenzfunktion* an. Damit lassen sich alle Änderungen, die Sie am Live-System vornehmen, speichern, sodass sie beim nächsten Start des Systems noch vorhanden sind. Normalerweise erstellen wir dafür eine separate Partition, was jedoch nicht besonders flexibel ist.

Nun bietet Ventoy hier eine neue Funktion. Sie müssen weder eine Partition erstellen noch einen Persistenz-Boot-Parameter hinzufügen. Legen Sie einfach eine Persistenz-Datendatei in der ersten Partition ab und teilen Sie Ventoy dies über die JSON-Konfiguration mit – das ist schon alles.

Sie können gleichzeitig viele verschiedene Datendateien für unterschiedliche ISO-Dateien ablegen. Sie können eine Datendatei auch für verschiedene ISO-Dateien gemeinsam nutzen, sofern dies von den Distributionen unterstützt wird. Selbst wenn Sie mehr als eine Datendatei für eine ISO-Datei angeben, stellt Ventoy vor dem Start ein Auswahlmenü bereit.

---

### Übersicht

1. [Unterstützte Distributionen](#1-unterstützte-distributionen)
2. [JSON-Konfiguration](#2-json-konfiguration)
3. [Multi-Mode](#3-multi-mode)
4. [Backend-Image-Datei](#4-backend-image-datei)
5. [Persistente DAT-Datei erweitern](#5-persistente-dat-datei-erweitern)
6. [Persistente DAT-Datei verkleinern](#6-persistente-dat-datei-verkleinern-1053) (1.0.53+)
7. [Abfrage vor dem Start](#7-abfrage-vor-dem-start-1012) (1.0.12+)

---

## 1. Unterstützte Distributionen

| Distro        | Getestete ISO                        | Bezeichnung | Anmerkungen                                                             |
|---------------|--------------------------------------|-------------|-------------------------------------------------------------------------|
| Arch Linux    | archlinux-2021.03.01-x86_64.iso      | vtoycow     | Arch/ArchMan/ArchBang/ArchLabs/BlackArch … werden ebenfalls unterstützt |
| Ubuntu        | ubuntu-20.04-desktop-amd64.iso       | casper-rw   ||
| MX Linux      | MX-19.1_x64.iso                      | MX-Persist  ||
| Linux Mint    | linuxmint-19.3-xfce-64bit.iso        | casper-rw   ||
| elementary OS | elementaryos-5.1-stable.20200405.iso | casper-rw   ||
| Zorin OS      | Zorin-OS-15.1-Core-64-bit-r2.iso     | casper-rw   ||
| Kaspersky Rescue Disk | krd18.iso                    | casper-rw   ||
| Kali Linux    | kali-linux-2020.2-live-amd64.iso     | persistence | Benötigt ``-c persistence.conf`` Option. Nutzt ``Live USB Persistence`` Boot-Option. |
| CloneZilla    | clonezilla-live-20200703-focal-amd64.iso | persistence | Benötigt ``-c persistence.conf`` Option |
| Fedora        | Fedora-Workstation-Live-x86_64-33-1.2.iso | vtoycow    | Benötigt, dass ``selinux=0`` zu Boot-Option zugefügt wird. |

## 2. JSON-Konfiguration

Es wird empfohlen, **VentoyPlugson** zu verwenden, einen GUI-Konfigurator für die Datei „ventoy.json“. Siehe VentoyPlugson
Ein ``persistence``-Array wird definiert, um die Konfiguration in ``/ventoy/ventoy.json`` zu bezeichnen.

```json
{
    "persistence": [
        {
            "image": "/ISO/MX-19.1_x64.iso",
            "backend": "/persistence/MX-19.1_x64.dat"
        },
        {
            "image": "/ISO/ubuntu-20.04-desktop-amd64.iso",
            "backend": [
                "/persistence/ubuntu_20.04_1.dat",
                "/persistence/ubuntu_20.04_2.dat",
                "/persistence/ubuntu_20.04_3.dat"
            ],
            "autosel": 2
        },
        {
            "image": "/ISO/kali-linux-2020.2-live-amd64.iso",
            "backend": [
                "/persistence/kali-linux-1.dat",
                "/persistence/kali-linux-2.dat",
                "/persistence/kali-linux-3.dat",
                "/persistence/kali-linux-4.dat"
            ],
            "autosel": 2,
            "timeout": 10
        },
        {
            "image": "/linuxmint-19.3-xfce-64bit.iso",
            "backend": "/persistence/linuxmint_19.03.dat",
            "autosel": 1
        }
    ]
}
```

| Schlüssel | Typ               | Beschreibung |
|-----------|-------------------|--------------|
| image     | STRING            | Der vollständige Pfad der ISO-Datei. Diese Option unterstützt unscharfe Übereinstimmungen; weitere Informationen finden Sie unter „Über den Pfadabgleich“. |
| backend   | STRING oder ARRAY | Der Pfad zur Image-Datei des Persistence-Backends für die ISO-Datei. Kann eine einzelne Zeichenkette oder ein Zeichenketten-Array sein. |
| autosel   | INTEGER           |  	Optional. Wenn Sie diesen Wert festlegen, wird die entsprechende Option im Eingabeaufforderungsmenü automatisch ausgewählt. Ist kein Wert festgelegt, ist der Standardwert 1.<br>0: Booten ohne Persistenz-Backend-Image-Datei<br>1: Booten mit der ersten Persistenz-Backend-Image-Datei<br>2: Booten mit der zweiten Persistenz-Backend-Image-Datei<br>3: Booten mit der dritten Persistenz-Backend-Image-Datei<br>… |
| timeout   | INTEGER           | Zeitlimit für das Eingabeaufforderungsmenü. Optional; falls festgelegt, muss der Wert größer oder gleich 0 sein.<br><br>Bei einem Wert größer als 0:<br>Das Eingabeaufforderungsmenü wird eingeblendet; der standardmäßig ausgewählte Menüpunkt entspricht der obigen Beschreibung. Nach Ablauf des Zeitlimits wird der entsprechende Menüpunkt ausgewählt.<br><br>Bei einem Wert von 0:<br>Das Eingabeaufforderungsmenü wird eingeblendet, der standardmäßig ausgewählte Menüpunkt entspricht der obigen Beschreibung; es gibt keine Zeitüberschreitung, es wird ständig auf eine Auswahl des Benutzers gewartet.<br><br>Wenn nicht festgelegt:<br>Wenn „autosel“ vorhanden ist, wird der entsprechende Menüpunkt verwendet und das Eingabeaufforderungsmenü wird NICHT mehr eingeblendet.<br>Wenn „autosel“ nicht vorhanden ist, entspricht dies der Einstellung mit dem Wert 0. |

## 3. Multi-Mode

Unterstützt. Sie können für verschiedene BIOS-Modi unterschiedliche Konfigurationen festlegen. Weitere Informationen finden Sie unter „Multi-Mode-Option“.

## 4. Backend-Image-Datei

Die Backend-Image-Datei ist ein Festplatten-Image mit einer Bezeichnung. Sie können die vorgefertigten Image-Dateien direkt herunterladen oder selbst erstellen.

### Vorgefertigte Dateien herunterladen

Sie können vorgefertigte Image-Dateien unter https://github.com/ventoy/backend/releases herunterladen.

### Selbst erstellen
Wenn Sie die vorgefertigte Datei nicht verwenden und das Image selbst erstellen möchten, wurde hier ein Skript namens [CreatePersistentImg.sh](https://www.ventoy.net/download/CreatePersistentImg.sh) bereitgestellt.

Laden Sie es herunter und führen Sie einfach ``sudo bash CreatePersistentImg.sh`` in der Linux-Shell aus. Standardmäßig wird eine Datei namens ``persistence.dat`` mit den folgenden Parametern erstellt: Größe = 1 GB, Dateisystem = ext4, Bezeichnung = casper-rw.

```bash
sh CreatePersistentImg.sh  [ -s SIZE_IN_MB ] [ -t FSTYPE ] [ -l LABEL ] [ -c CFG ] zum Beispiel:

sh CreatePersistentImg.sh                 ---->  persistence.dat mit 1GB Größe und ext4-Dateisystem sowie Bezeichnung 'casper-rw'
sh CreatePersistentImg.sh -l MX-Persist   ---->  persistence.dat mit 1GB Größe und ext4-Dateisystem sowie Bezeichnung 'MX-Persist'
sh CreatePersistentImg.sh -s 2048         ---->  persistence.dat mit 2GB Größe und ext4-Dateisystem sowie Bezeichnung 'casper-rw'
sh CreatePersistentImg.sh -s 4096 -t xfs  ---->  persistence.dat mit 4GB Größe und xfs-Dateisystem (ext2/3/4 xfs werden unterstützt) sowie Bezeichnung 'casper-rw'

sh CreatePersistentImg.sh -l persistence -c persistence.conf  ---->  persistence.dat mit 1GB Größe und ext4-Dateisystem sowie Bezeichnung 'persistence'.
Abschließend wird eine Datei namens 'persistence.conf' in der Datei 'persistence.dat' erstellt. Die Datei enthält nur eine Zeile: '/ union'. Bei einigen Distributionen ist dies erforderlich (z. B. Debian, Kali Linux, CloneZilla …).
```

1. Achten Sie beim Erstellen der Image-Datei und beim Kopieren auf den USB-Stick auf den Puffer. (Verwenden Sie den Befehl „sync“, um die Daten auf die Festplatte zu schreiben.)

1. Verschiedene Distributionen verwenden standardmäßig unterschiedliche Labels; Ubuntu verwendet beispielsweise „casper-rw“ und MX Linux „MX-Persist“. Sie können diese mit dem Befehl „-l“ festlegen.

1. Die Backend-Image-Datei muss in der ersten Partition abgelegt werden. Sie kann sich im Stammverzeichnis oder in einem beliebigen Unterverzeichnis befinden.

1. Sobald Sie eine Backend-Image-Datei erstellt haben, können Sie diese komprimieren und als Vorlage auf Ihrem Computer speichern (nach der Komprimierung ist sie sehr klein).

## 5. Persistente DAT-Datei erweitern

Manchmal kann es vorkommen, dass der Speicherplatz für persistente Daten nach einer gewissen Nutzungsdauer nicht mehr ausreicht.
Natürlich können Sie eine neue, größere persistente DAT-Datei verwenden, müssen dann aber Ihre alten Daten sichern und wiederherstellen.
Es wird Ihnen das Skript [ExtendPersistentImg.sh](https://www.ventoy.net/download/ExtendPersistentImg.sh) zur Verfügung gestellt, mit dem Sie die persistente DAT-Datei verlustfrei erweitern können. Laden Sie es einfach herunter und führen Sie es wie folgt in einer Linux-Shell aus:

```bash
sudo bash ExtendPersistentImg.sh  datfile extend_size_mb
Zum Beispiel:
sudo bash ExtendPersistentImg.sh  persistent.dat 2048
Das bedeutet, dass die Datei 'persistent.dat' um 2048 MB (+2 GB) erweitert wird. Wenn die ursprüngliche Größe 1 GB beträgt, wächst sie nach der Erweiterung auf 3 GB an.
```

## 6. Persistente DAT-Datei verkleinern (1.0.53+)

Dieser Fall kommt nicht sehr häufig vor. Angenommen, Sie haben zunächst eine sehr große persistente DAT-Datei erstellt und möchten diese nun verlustfrei verkleinern.  
Sie können dem Skript ``ExtendPersistentImg.sh`` wie folgt einen negativen Wert übergeben:

```bash
sudo bash ExtendPersistentImg.sh  persistent.dat -2048
Das bedeutet, dass die Datei 'persistent.dat' um 2048 MB (-2 GB) verkleinert wird. Wenn die ursprüngliche Größe 8 GB beträgt, wird sie nach der Verkleinerung auf 6 GB reduziert.
```

## 7. Abfrage vor dem Start (1.0.12+)

Wenn Sie eine ISO-Datei mit Persistenzkonfiguration starten, wird eine Abfrage angezeigt. Sie können wählen, ob Sie das Persistenz-Image verwenden und welches Image Sie dieses Mal verwenden möchten.
