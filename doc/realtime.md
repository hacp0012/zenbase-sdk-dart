# Realtime (`zb.realtime` & `.subscribe()`)

Le module Realtime du SDK `zenbase_sdk` (Dart / Flutter) fournit une connexion multiplexée **WebSocket** (avec option **SSE** lecture seule) vers le serveur Zenbase Realtime.

Il couvre **3 usages distincts** (seul le premier est lié à la base de données) :
1. **Événements DB (`db:<collection>`)** : suivre en direct `record.created`, `record.updated`, `record.deleted`, `collection.deleted`.
2. **Presence (`presence:<room>`)** : suivi des utilisateurs/appareils en ligne (éphémère, sans DB).
3. **Broadcast (`broadcast:<room>`)** : événements personnalisés à faible latence entre clients ou depuis le serveur/Web Functions (sans DB).

> **Différence avec `zb.push` :** Realtime s'utilise lorsque l'application est **ouverte**. Pour livrer une notification lorsque l'application est **fermée** (Store & Forward, Topics, Web Push / UnifiedPush), utilisez [Notifications Push (`zb.push`)](./push.md).

---

## 1. Événements Base de données (`db:<collection>`)

Chargez d'abord l'état initial (`getAll()` / `paginate()`), puis écoutez `sub.stream` en dédupliquant par `id` :

```dart
final sub = await zb.collection('tasks').subscribe(
  // recordId: 'rec_123',
  // events: ['record.created', 'record.updated'],
  // useSse: false, // true pour forcer SSE lecture seule
);

final listener = sub.stream.listen((event) {
  print('${event.event} sur ${event.collection} (${event.recordId})');
  print(event.record);
});

// Dans dispose() :
await listener.cancel();
await sub.cancel();
```

Équivalent via `zb.realtime.subscribeCollection('tasks', recordId: ..., filters: ..., events: ..., useSse: ...)`.

---

## 2. Presence (`presence:<room>`)

Indépendant de la base de données :

```dart
final room = zb.realtime.channel('presence:doc-42');

final presenceSub = room.presenceStream.listen((event) {
  print('Type: ${event.type}, membres: ${event.members}');
});

await room.subscribe(
  state: {'name': 'Alice', 'status': 'online'},
);

// Mettre à jour l'état local :
room.track({'name': 'Alice', 'status': 'typing'});

// Quitter le salon proprement :
room.untrack();
room.unsubscribe();
await presenceSub.cancel();
```

---

## 3. Broadcast (`broadcast:<room>`)

Indépendant de la base de données :

```dart
// A. Via WebSocket (client connecté)
final chat = zb.realtime.channel('broadcast:room-1');

final broadcastSub = chat.broadcastStream.listen((msg) {
  print('${msg.event}: ${msg.payload}');
});

await chat.subscribe();
chat.send('typing', {'user': 'Alice'}); // self: true pour recevoir aussi son propre envoi

// Nettoyage :
chat.unsubscribe();
await broadcastSub.cancel();

// B. Via REST (POST /api/v1/realtime/broadcast — sans connexion WS persistante)
final res = await zb.realtime.broadcast(
  'room-1',
  'announcement',
  payload: {'message': 'Maintenance prévue à 22h00.'},
);
```

---

## 4. Flux SSE lecture seule (`subscribeSse`)

```dart
final sseSub = await zb.realtime.subscribeSse(
  ['db:tasks'],
  events: ['record.created', 'record.updated'],
);

final listener = sseSub.stream.listen((event) {
  print('${event.event}: ${event.record}');
});

// Nettoyage :
await listener.cancel();
await sseSub.cancel();
```

---

## 5. État de connexion & cycle de vie

```dart
final statusSub = zb.realtime.statusStream.listen((status) {
  // ZenbaseRealtimeStatus: disconnected, connecting, connected, reconnecting, error
  print('Realtime status: $status');
});

print(zb.realtime.status);

// Libération complète (dans dispose() de l'app) :
await statusSub.cancel();
await zb.realtime.dispose();
```

- Si `require_auth` est activé côté dashboard, authentifiez d'abord l'utilisateur (`zb.auth`) avant d'appeler `subscribe()`.
- Les champs binaires `ZenbaseBlob` sont remplacés par leurs métadonnées (`omitted: true`) dans les événements DB.
