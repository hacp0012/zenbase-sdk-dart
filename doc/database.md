# Base de Données NoSQL, Relations, Agrégations & Transactions (`zb.collection` / `zb.database`)

Chaque application Zenbase dispose de sa propre base **SQLite isolée** exploitant les fonctions natives **JSON1**. Avec `zenbase_sdk`, vous bénéficiez d'un CRUD fluide, de **schémas typés**, de **relations `reference` vérifiées**, d'**index d'expression SQLite (`indexed: true`)**, d'**hydratation `expand`** (jusqu'à 2 niveaux), d'**agrégations serveur** (`groupBy`, `aggregate`, `sum`, `avg`, `min`, `max`) et de **transactions atomiques multi-collections** (`batch` / `transaction`).

---

## 1. CRUD de Base

```dart
// 1. Créer un document
final created = await zb.collection('products').create({
  'name': 'Casque Audio Pro',
  'price': 89.9,
  'category': 'audio',
  'inStock': true,
});

final doc = created.requireData();
print('ID: ${doc.id}, Nom: ${doc['name']}');

// 2. Récupérer par UUID
final found = await zb.collection('products').find(doc.id);

// 3. Mise à jour partielle (PATCH)
await zb.collection('products').update(doc.id, {'price': 79.9});

// 4. Remplacement intégral
await zb.collection('products').replace(doc.id, {
  'name': 'Casque Audio Pro v2',
  'price': 99.9,
  'category': 'audio',
  'inStock': true,
});

// 5. Upsert (met à jour si l'ID existe, crée sinon)
await zb.collection('products').upsert('prod-casque-01', {
  'name': 'Casque Audio Pro v2',
  'price': 99.9,
  'category': 'audio',
  'inStock': true,
});

// 6. Supprimer
await zb.collection('products').delete(doc.id);
```

---

## 2. Filtres avancés, Tri, Comptage & Pagination

```dart
final result = await zb
    .collection('products')
    .whereEquals('inStock', true)
    .where('price', ZenbaseFilterOperator.lessThanOrEqual, 150)
    .whereIn('category', ['audio', 'hardware'])
    .whereContains('name', 'Casque')
    .orderBy('price', direction: ZenbaseSortDirection.asc)
    .limit(20)
    .offset(0)
    .get();

for (final item in result.data ?? const <ZenbaseDocument>[]) {
  print('${item.id}: ${item['name']} (${item['price']})');
}

// Premier document, comptage et existence
final firstDoc = await zb.collection('products').whereEquals('inStock', true).first();
final totalCount = await zb.collection('products').whereEquals('inStock', true).count();
final hasAny = await zb.collection('products').whereEquals('category', 'audio').exists();

// Pagination serveur
final page = await zb.collection('products').paginate(
  page: 1,
  perPage: 25,
  search: 'Casque',
  orderBy: 'created_at',
  direction: ZenbaseSortDirection.desc,
);
print('Page ${page.data!.page}/${page.data!.lastPage} (${page.data!.total} éléments)');
```

---

## 3. Schémas, Relations (`reference`) & Index SQLite (`indexed`)

Déclarez des champs typés (`string`, `number`, `boolean`, `object`, `array`, `blob`, `reference`) avec `indexed: true` pour créer automatiquement un **index d'expression partiel SQLite** et `targetCollection` (collection cible ou `'_users'`) pour activer l'intégrité référentielle stricte :

```dart
// Côté Dart serveur (clé secrète zb_sec_...)
await zbAdmin.database.createCollection(
  'orders',
  schema: const ZenbaseCollectionSchema(
    strict: true,
    fields: [
      ZenbaseSchemaField(
        name: 'customer_id',
        type: ZenbaseFieldType.reference,
        targetCollection: 'customers',
        required: true,
        indexed: true,
      ),
      ZenbaseSchemaField(
        name: 'owner_id',
        type: ZenbaseFieldType.reference,
        targetCollection: '_users',
        required: true,
        indexed: true,
      ),
      ZenbaseSchemaField(
        name: 'status',
        type: ZenbaseFieldType.string,
        required: true,
        indexed: true,
        defaultValue: 'pending',
      ),
      ZenbaseSchemaField(name: 'total', type: ZenbaseFieldType.number, required: true),
    ],
  ),
);
```

---

## 4. Hydratation Relationnelle (`.expand()`)

Chargez les documents référencés en un seul appel (jusqu'à **2 niveaux** de profondeur, sans requête N+1, en respectant les règles RLS de chaque collection cible et la projection sécurisée sur `_users`) :

```dart
final ordersRes = await zb
    .collection('orders')
    .whereEquals('status', 'paid')
    .expand(['customer_id', 'customer_id.company_id', 'owner_id'])
    .orderBy('created_at', direction: ZenbaseSortDirection.desc)
    .limit(20)
    .get();

for (final order in ordersRes.data ?? const <ZenbaseDocument>[]) {
  final customer = order.expanded('customer_id');
  final owner = order.expanded('owner_id');
  print('Commande ${order.id} — Client: ${customer?['name']} — Créée par: ${owner?['email']}');
}

// Également disponible sur find() et paginate()
final oneOrder = await zb.collection('orders').find('ord_uuid', expand: ['customer_id']);
final paged = await zb.collection('orders').paginate(page: 1, perPage: 20, expand: ['customer_id']);
```

---

## 5. Agrégations SQLite JSON1 (`groupBy`, `aggregate`, `sum`, `avg`, `min`, `max`)

```dart
// Raccourcis scalaires
final revenue = await zb.collection('orders').whereEquals('status', 'paid').sum('total');
final avgTicket = await zb.collection('orders').whereEquals('status', 'paid').avg('total');
final minTotal = await zb.collection('orders').min('total');
final maxTotal = await zb.collection('orders').max('total');

// Agrégation groupée multi-métriques (max 3 champs dans groupBy)
final grouped = await zb
    .collection('orders')
    .whereEquals('status', 'paid')
    .groupBy(['category', 'currency'])
    .orderBy('revenue', direction: ZenbaseSortDirection.desc)
    .limit(10)
    .aggregate({
      'count': ZenbaseAggregateMetric.count(),
      'revenue': ZenbaseAggregateMetric.sum('total'),
      'average': ZenbaseAggregateMetric.avg('total'),
    });

for (final row in grouped.data?.groups ?? const <ZenbaseAggregateGroup>[]) {
  print('${row.group['category']} (${row.group['currency']}): ${row.metrics['revenue']}');
}
```

---

## 6. Transactions Atomiques Multi-Collections (`batch` / `transaction`)

Exécutez de **1 à 100 opérations** (`create`, `update`, `upsert`, `delete`) dans une transaction SQLite atomique (rollback intégral en cas d'erreur de schéma, référence ou RLS) :

```dart
final tx = await zb.database.transaction([
  ZenbaseBatchOperation.create(
    collection: 'orders',
    id: 'ord_2026_001',
    data: {'customer_id': 'cust_42', 'total': 250, 'status': 'confirmed'},
  ),
  ZenbaseBatchOperation.create(
    collection: 'order_items',
    data: {'order_id': 'ord_2026_001', 'product_id': 'prod_9', 'qty': 2},
  ),
  ZenbaseBatchOperation.update(
    collection: 'products',
    id: 'prod_9',
    data: {'stock': 18},
  ),
  ZenbaseBatchOperation.delete(
    collection: 'cart_items',
    id: 'cart_item_1',
  ),
]);

if (tx.hasError) {
  print('Rollback automatique : ${tx.error}');
} else {
  print('${tx.data!.count} opérations validées.');
}
```

---

## 7. Abonnement Temps Réel (`.subscribe()`)

```dart
final sub = await zb
    .collection('orders')
    .whereEquals('status', 'pending')
    .subscribe(events: ['record.created', 'record.updated']);

sub.stream.listen((event) {
  print('${event.event}: ${event.recordId} -> ${event.record?.data}');
});

// Pour couper l'écoute :
await sub.cancel();
```

---

## 8. Champs Binaires `ZenbaseBlob`

```dart
final signature = ZenbaseBlob.fromText('Signature client #42', name: 'sig.txt');

await zb.collection('contracts').create({
  'client': 'Alice',
  'signature': signature.toJson(),
});
```

> Pour la liste complète des signatures, options, modèles et enums, consultez la **[Référence API Complète](./reference.md)**.
