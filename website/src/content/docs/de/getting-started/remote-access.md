---
title: Zugriff von unterwegs
description: Wie du StashTube sicher außerhalb deines Zuhauses nutzt und wie du einen Reverse Proxy einrichtest.
sidebar:
  order: 5
---

:::caution[Nicht empfohlen: Stash offen im Internet]
Deinen Stash-Server aus dem Internet erreichbar zu machen, ist nicht empfohlen. Nutze stattdessen ein **VPN**.
:::

## Ein VPN nutzen

Am sichersten nutzt du StashTube unterwegs, indem du dein Handy über ein VPN mit deinem Heimnetz verbindest, zum Beispiel **WireGuard** oder ein Mesh-VPN wie **Tailscale**, und weiter die lokale Adresse des Servers verwendest. Stash bleibt für das Internet unsichtbar, und in StashTube musst du nichts ändern.

Gibt das VPN deinem Server eine andere Adresse (Tailscales `100.x.y.z` oder einen MagicDNS-Namen), füge sie in StashTube als zweiten Server hinzu, oder nutze diese Adresse auch zu Hause.

## Wenn du Stash trotzdem freigibst

- Nutze **`https://`**. Über einfaches `http://` geht dein API-Schlüssel oder Passwort unverschlüsselt durchs Netz. StashTube warnt, bevor es sich über HTTP mit einem Host außerhalb des Heimnetzes verbindet.
- Nutze ein starkes Passwort oder einen starken API-Schlüssel und halte Stash aktuell.
- Beim Streamen steht der API-Schlüssel immer in der Stream-URL, weil Cast-Geräte keine Header senden können. Siehe [Streamen und Hintergrundwiedergabe](../../guide/casting/).

## Reverse Proxy

Hinter einem Reverse Proxy (nginx, Caddy, Traefik, …) baut Stash die URLs von Bildern und Streams aus der Anfrage, die es erhält. Gibt der Proxy den ursprünglichen Host und das Schema nicht weiter, liefert Stash URLs wie `http://localhost:9999/...` statt deiner öffentlichen Adresse.

StashTube schickt deine Zugangsdaten nur an den eigenen Ursprung des Servers (Schema, Host und Port). Medien-URLs, die woandershin zeigen, werden **ohne** Zugangsdaten geladen und scheitern bei einem geschützten Server. Bemerkt die App das, zeigt sie einen Hinweis mit beiden Adressen.

Die Lösung: die Header weiterleiten. Für nginx:

```nginx
location / {
    proxy_pass http://127.0.0.1:9999;
    proxy_set_header Host $host;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
}
```

Caddy leitet diese Header standardmäßig weiter (`reverse_proxy 127.0.0.1:9999`).

## Benutzername und Passwort in der Adresse

Du kannst Zugangsdaten auch in die Adresse schreiben (`https://user:password@host`). StashTube bewahrt sie im sicheren Speicher des Systems auf, nicht bei den anderen Einstellungen, und zeigt die Adresse ohne sie an. Sie gehen bei jeder Anfrage mit, auch bei Bildern und Videos, aber nicht an einen Fernseher ([Streamen](../../guide/casting/)).
