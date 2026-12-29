# Référence API Complète — SDK Dart & Flutter (`zenbase_sdk`)

> **Version couverte :** `zenbase_sdk` (plateforme Zenbase `v1.32+`)
> **Plateformes supportées :** Flutter Mobile (iOS, Android), Flutter Web (JS / Wasm), Flutter Desktop (Windows, macOS, Linux) et Dart Serveur / CLI (100 % Pure Dart).

Cette référence documente **l'intégralité des classes, méthodes, paramètres nommés, enums, modèles de données et exemples exécutables** exportés par `package:zenbase_sdk/zenbase_sdk.dart`.

---

## Sommaire

1. [Installation, Initialisation & Client Racine (`Zenbase`)](#1-installation-initialisation--client-racine-zenbase)
2. [Contrat de Réponse (`ZenbaseResponse<T>` & `ZenbaseException`)](#2-contrat-de-réponse-zenbaseresponset--zenbaseexception)
3. [Base de Données NoSQL, Relations, Agrégations & Transactions (`zb.database` / `zb.collection`)](#3-base-de-données-nosql-relations-agrégations--transactions)
   - [3.1 `DatabaseModule`](#31-databasemodule)
   - [3.2 `CollectionQueryBuilder`](#32-collectionquerybuilder)
   - [3.3 Relations (`reference`), Index SQLite (`indexed`) & Hydratation (`expand`)](#33-relations-reference-index-sqlite-indexed--hydratation-expand)
   - [3.4 Agrégations SQLite JSON1 (`groupBy`, `aggregate`, `sum`, `avg`, `min`, `max`)](#34-agrégations-sqlite-json1-groupby-aggregate-sum-avg-min-max)
   - [3.5 Transactions atomiques multi-collections (`batch` / `transaction`)](#35-transactions-atomiques-multi-collections-batch--transaction)
   - [3.6 Utilitaire Binaire `ZenbaseBlob`](#36-utilitaire-binaire-zenbaseblob)
4. [Authentification (`zb.auth`) & Persistance (`ZenbaseTokenStorage`)](#4-authentification-zbauth--persistance-zenbasetokenstorage)
5. [Stockage de Fichiers & Optimisation d'Images (`zb.storage`)](#5-stockage-de-fichiers--optimisation-dimages-zbstorage)
6. [Web Functions Serverless JS & PHP (`zb.functions`)](#6-web-functions-serverless-js--php-zbfunctions)
7. [Temps Réel WebSocket & SSE (`zb.realtime` & `ZenbaseRealtimeChannel`)](#7-temps-réel-websocket--sse-zbrealtime--zenbaserealtimechannel)
8. [Notifications Push Souveraines (`zb.push`)](#8-notifications-push-souveraines-zbpush)
9. [SMS Transactionnels, Campagnes & Suppressions (`zb.sms`)](#9-sms-transactionnels-campagnes--suppressions-zbsms)
10. [Catalogue Complet des Modèles & Enums Exportés](#10-catalogue-complet-des-modèles--enums-exportés)

---

## 1. Installation, Initialisation & Client Racine (`Zenbase`)

### Installation (`pubspec.yaml`)

```yaml
dependencies:
  zenbase_sdk: ^0.5.1
```

### Constructeur `Zenbase(ZenbaseConfig config)` (et alias `BaaSClient`)

| Propriété (`ZenbaseConfig`) | Type | Défaut | Description |
| :--- | :--- | :--- | :--- |
| `endpoint` | `String` | **Requis** | URL racine de votre instance Zenbase (ex. `https://api.votre-domaine.com`). Le suffixe `/api/v1` est ajouté automatiquement s'il est absent. |
| `apiKey` | `String` | `''` | Clé d'API (`zb_pub_...` côté Flutter/client, ou `zb_sec_...` exclusivement côté Dart serveur). Optionnelle uniquement si `pushKey` est utilisé seul. |
| `pushKey` | `String?` | `null` | Clé serveur Push dédiée (`zb_push_key_...`) pour envoyer des notifications Push depuis un backend Dart. |
| `headers` | `Map<String, String>` | `const {}` | En-têtes HTTP personnalisés envoyés avec chaque requête. |
| `httpClient` | `http.Client?` | `null` | Client HTTP personnalisé (tests unitaires, proxy, TLS spécifique). |
| `timeout` | `Duration?` | `null` | Délai maximal par requête HTTP. |
| `tokenStorage` | `ZenbaseTokenStorage?` | `InMemoryTokenStorage()` | Adaptateur de persistance du jeton utilisateur (`flutter_secure_storage`, `shared_preferences`, etc.). |

### Propriétés et méthodes de `Zenbase`

| Membre | Signature / Type | Description |
| :--- | :--- | :--- |
| `zb.database` | `DatabaseModule` | Base NoSQL, collections, schémas, `batch` / `transaction`. |
| `zb.auth` | `AuthModule` | Authentification (Password, Email OTP, SMS OTP, Password Reset, `onAuthStateChange`, `restoreSession`). |
| `zb.storage` | `StorageModule` | Upload `Uint8List`/texte, optimisation d'images à la volée/à l'upload, téléchargement, quotas. |
| `zb.functions` | `FunctionsModule` | Découverte et invocation typée de vos Web Functions JS & PHP. |
| `zb.realtime` | `RealtimeModule` | WebSocket multiplexé, SSE, Presence et Broadcast. |
| `zb.push` | `PushModule` | Notifications Push souveraines, topics, live + Store & Forward. |
| `zb.sms` | `SmsModule` | SMS transactionnels, campagnes et liste STOP (Dart serveur `zb_sec_...`). |
| `zb.collection(name)` | `CollectionQueryBuilder` | Raccourci direct pour `zb.database.collection(name)`. |
| `zb.setHeader(key, value)` | `void` | Ajoute ou met à jour un en-tête HTTP global. |
| `zb.removeHeader(key)` | `void` | Supprime un en-tête HTTP global. |
| `zb.endpoint` | `String` | URL normalisée de la passerelle `/api/v1`. |
| `zb.close()` | `Future<void>` | Libère les flux `push`, `realtime`, `auth` et ferme le client HTTP interne. |

```dart
import 'package:zenbase_sdk/zenbase_sdk.dart';

final zb = Zenbase(
  const ZenbaseConfig(
    endpoint: 'https://api.votre-domaine.com',
    apiKey: 'zb_pub_xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx',
    timeout: Duration(seconds: 15),
  ),
);
```

---

## 2. Contrat de Réponse (`ZenbaseResponse<T>` & `ZenbaseException`)

Toutes les opérations HTTP retournent un `Future<ZenbaseResponse<T>>` sans lever d'exception imprévue :

| Membre de `ZenbaseResponse<T>` | Type | Description |
| :--- | :--- | :--- |
| `data` | `T?` | Données décodées en cas de succès, ou `null` en cas d'erreur. |
| `error` | `String?` | Message d'erreur Zenbase / HTTP en cas d'échec, ou `null`. |
| `meta` | `Map<String, dynamic>?` | Métadonnées éventuelles (ex. `meta?['duration_ms']` pour les Web Functions). |
| `statusCode` | `int?` | Code HTTP retourné par le serveur (`200`, `201`, `401`, `403`, `404`, `413`, `422`, `429`, `500`). |
| `isSuccess` | `bool` | `true` lorsque `error == null`. |
| `hasError` | `bool` | `true` lorsque `error != null`. |
| `requireData()` | `T` | Retourne `data!` ou lève `ZenbaseException(message, statusCode: statusCode)`. |

---

## 3. Base de Données NoSQL, Relations, Agrégations & Transactions

### 3.1 `DatabaseModule`

Accessible via `zb.database`.

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `collection` | `collection(String name)` | `CollectionQueryBuilder` | Ouvre un constructeur de requêtes pour la collection `name`. |
| `from` | `from(String name)` | `CollectionQueryBuilder` | Alias de `collection(name)`. |
| `listCollections` | `listCollections()` | `Future<ZenbaseResponse<List<ZenbaseCollectionSummary>>>` | Liste toutes les collections avec compteur et schéma. |
| `createCollection` | `createCollection(String name, {ZenbaseCollectionSchema? schema})` | `Future<ZenbaseResponse<Map<String, dynamic>>>` | Crée explicitement une collection avec schéma et index SQLite optionnels. |
| `deleteCollection` | `deleteCollection(String name)` | `Future<ZenbaseResponse<bool>>` | Supprime définitivement une collection et tous ses documents. |
| `batch` | `batch(List<ZenbaseBatchOperation> operations)` | `Future<ZenbaseResponse<ZenbaseBatchResult>>` | Exécute jusqu'à **100 opérations** dans une transaction SQLite atomique. |
| `transaction` | `transaction(List<ZenbaseBatchOperation> operations)` | `Future<ZenbaseResponse<ZenbaseBatchResult>>` | Alias explicite de `batch(operations)`. |

---

### 3.2 `CollectionQueryBuilder`

Instancié via `zb.collection('orders')`.

#### Méthodes chaînables

| Méthode | Signature | Description |
| :--- | :--- | :--- |
| `where` | `where(String field, ZenbaseFilterOperator operator, dynamic value)` | Ajoute un filtre JSON1 (ex. `ZenbaseFilterOperator.greaterThanOrEqual`). Supporte les chemins imbriqués (`'address.city'`). |
| `whereEquals` | `whereEquals(String field, dynamic value)` | Raccourci pour `where(field, ZenbaseFilterOperator.equals, value)`. |
| `whereIn` | `whereIn(String field, List<dynamic> values)` | Raccourci pour `where(field, ZenbaseFilterOperator.inList, values)`. |
| `whereContains` | `whereContains(String field, String value)` | Raccourci pour `where(field, ZenbaseFilterOperator.contains, value)`. |
| `orderBy` | `orderBy(String field, {ZenbaseSortDirection direction = ZenbaseSortDirection.asc})` | Trie sur un champ JSON ou une colonne système (`id`, `created_at`, `updated_at`). |
| `limit` | `limit(int count)` | Limite le nombre de résultats (max 1000). |
| `offset` | `offset(int count)` | Décale les résultats de `count` entrées. |
| `expand` | `expand(Iterable<String> fields)` | Hydrate les relations `reference` jusqu'à 2 niveaux (ex. `.expand(['customer_id', 'customer_id.company_id'])`). |
| `expandField` | `expandField(String field)` | Ajoute un seul champ (ou liste séparée par virgules) à la liste `expand`. |
| `groupBy` | `groupBy(Iterable<String> fields)` | Définit jusqu'à 3 champs JSON de regroupement pour `aggregate(...)`. |
| `groupByField` | `groupByField(String field)` | Ajoute un champ (ou liste séparée par virgules) au `groupBy`. |

#### Méthodes terminales (Lecture, Agrégation, Écriture, Schéma & Realtime)

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `get` | `get()` | `Future<ZenbaseResponse<List<ZenbaseDocument>>>` | Exécute la requête avec filtres, tri, `limit`, `offset` et `expand`. |
| `select` | `select()` | `Future<ZenbaseResponse<List<ZenbaseDocument>>>` | Alias de `get()`. |
| `first` | `first()` | `Future<ZenbaseResponse<ZenbaseDocument?>>` | Retourne le premier document correspondant (ou `null`). |
| `count` | `count()` | `Future<ZenbaseResponse<int>>` | Compte les documents correspondant aux `.where(...)`. |
| `exists` | `exists({String? id})` | `Future<ZenbaseResponse<bool>>` | Vérifie l'existence d'un document par `id` ou selon les `.where(...)`. |
| `paginate` | `paginate({int page = 1, int perPage = 25, String? search, String? orderBy, ZenbaseSortDirection? direction, Iterable<String>? expand})` | `Future<ZenbaseResponse<ZenbasePaginatedResult>>` | Pagination serveur avec recherche plein-texte et `expand`. |
| `find` | `find(String id, {Iterable<String>? expand})` | `Future<ZenbaseResponse<ZenbaseDocument>>` | Récupère un document par UUID avec `expand` optionnel. |
| `aggregate` | `aggregate(Map<String, dynamic> metrics)` | `Future<ZenbaseResponse<ZenbaseAggregateResult>>` | Exécute plusieurs agrégations SQLite JSON1 (`ZenbaseAggregateMetric` ou chaîne `'sum:total'`). |
| `sum` | `sum(String field)` | `Future<ZenbaseResponse<num>>` | Somme (`SUM`) d'un champ numérique sur les documents filtrés. |
| `avg` | `avg(String field)` | `Future<ZenbaseResponse<double?>>` | Moyenne (`AVG`) d'un champ numérique (`null` si aucun document). |
| `min` | `min(String field)` | `Future<ZenbaseResponse<dynamic>>` | Valeur minimale (`MIN`) du champ. |
| `max` | `max(String field)` | `Future<ZenbaseResponse<dynamic>>` | Valeur maximale (`MAX`) du champ. |
| `create` | `create(Map<String, dynamic> document)` | `Future<ZenbaseResponse<ZenbaseDocument>>` | Crée un document JSON (valide schéma, `reference` et RLS `create`). |
| `update` | `update(String id, Map<String, dynamic> partialDocument, {bool replace = false})` | `Future<ZenbaseResponse<ZenbaseDocument>>` | Met à jour partiellement (ou remplace si `replace: true`) le document `id`. |
| `replace` | `replace(String id, Map<String, dynamic> document)` | `Future<ZenbaseResponse<ZenbaseDocument>>` | Remplace intégralement le JSON du document `id`. |
| `upsert` | `upsert(String id, Map<String, dynamic> document, {bool replace = false})` | `Future<ZenbaseResponse<ZenbaseDocument>>` | Met à jour si `id` existe, crée sinon. |
| `delete` | `delete(String id)` | `Future<ZenbaseResponse<bool>>` | Supprime le document `id`. |
| `getSchema` | `getSchema()` | `Future<ZenbaseResponse<ZenbaseCollectionSchema?>>` | Récupère le schéma optionnel de la collection (`null` si schema-less). |
| `setSchema` | `setSchema(ZenbaseCollectionSchema? schema)` | `Future<ZenbaseResponse<ZenbaseCollectionSchema?>>` | Définit ou retire (`null`) le schéma et synchronise les index SQLite `indexed: true`. |
| `subscribe` | `subscribe({String? recordId, List<String>? events, bool useSse = false})` | `Future<ZenbaseRealtimeSubscription>` | S'abonne en temps réel aux mutations en transmettant automatiquement les `.where(...)`. |
| `deleteCollection` | `deleteCollection()` | `Future<ZenbaseResponse<bool>>` | Supprime la collection entière et ses documents. |

---

### 3.3 Relations (`reference`), Index SQLite (`indexed`) & Hydratation (`expand`)

```dart
// 1. Définir un schéma relationnel + index SQLite (côté Dart serveur avec zb_sec_...)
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
        targetCollection: '_users', // Utilisateurs Auth isolés de l'app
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

// 2. Lire avec hydratation jusqu'à 2 niveaux (respecte RLS + projection sûre _users)
final res = await zb
    .collection('orders')
    .whereEquals('status', 'paid')
    .expand(['customer_id', 'customer_id.company_id', 'owner_id'])
    .orderBy('created_at', direction: ZenbaseSortDirection.desc)
    .limit(20)
    .get();

for (final order in res.data ?? const <ZenbaseDocument>[]) {
  final customer = order.expanded('customer_id'); // Map<String, dynamic>?
  final owner = order.expanded('owner_id');
  print('${order.id} -> ${customer?['name']} (${owner?['email']})');
}
```

---

### 3.4 Agrégations SQLite JSON1 (`groupBy`, `aggregate`, `sum`, `avg`, `min`, `max`)

```dart
// Raccourcis scalaires
final totalRes = await zb.collection('orders').whereEquals('status', 'paid').sum('total');
final avgRes = await zb.collection('orders').whereEquals('status', 'paid').avg('total');
final minRes = await zb.collection('orders').min('total');
final maxRes = await zb.collection('orders').max('total');

// Agrégation multi-métriques groupée (jusqu'à 3 champs groupBy)
final report = await zb
    .collection('orders')
    .whereEquals('status', 'paid')
    .groupBy(['category', 'currency'])
    .orderBy('revenue', direction: ZenbaseSortDirection.desc)
    .limit(10)
    .aggregate({
      'count': ZenbaseAggregateMetric.count(),
      'revenue': ZenbaseAggregateMetric.sum('total'),
      'avg_ticket': ZenbaseAggregateMetric.avg('total'),
      'max_order': ZenbaseAggregateMetric.max('total'),
    });

for (final row in report.data?.groups ?? const <ZenbaseAggregateGroup>[]) {
  print('${row.group['category']}: ${row.metrics['revenue']} (${row.metrics['count']} cmd)');
}
```

---

### 3.5 Transactions atomiques multi-collections (`batch` / `transaction`)

Exécute jusqu'à **100 opérations** (`create`, `update`, `upsert`, `delete`) dans une seule transaction SQLite (rollback intégral en cas d'erreur de schéma, de référence `reference` ou de règle RLS, et diffusion Realtime post-commit) :

```dart
final tx = await zb.database.transaction([
  ZenbaseBatchOperation.create(
    collection: 'orders',
    id: 'ord_2026_001',
    data: {'customer_id': 'cust_42', 'total': 199.9, 'status': 'confirmed'},
  ),
  ZenbaseBatchOperation.create(
    collection: 'order_items',
    data: {'order_id': 'ord_2026_001', 'product_id': 'prod_1', 'qty': 1},
  ),
  ZenbaseBatchOperation.update(
    collection: 'products',
    id: 'prod_1',
    data: {'stock': 14},
    replace: false,
  ),
  ZenbaseBatchOperation.upsert(
    collection: 'customer_stats',
    id: 'cust_42',
    data: {'last_order_id': 'ord_2026_001'},
  ),
  ZenbaseBatchOperation.delete(
    collection: 'cart_items',
    id: 'cart_item_9',
  ),
]);

if (tx.isSuccess && tx.data!.committed) {
  print('Validé atomiquement : ${tx.data!.count} opérations.');
}
```

---

### 3.6 Utilitaire Binaire `ZenbaseBlob`

| Constructeur / Méthode | Description |
| :--- | :--- |
| `ZenbaseBlob.fromBytes(Uint8List bytes, {String mimeType = 'application/octet-stream', String? name})` | Crée un BLOB depuis des octets. |
| `ZenbaseBlob.fromText(String text, {String mimeType = 'text/plain;charset=utf-8', String? name})` | Crée un BLOB depuis du texte UTF-8. |
| `ZenbaseBlob.fromBase64(String base64OrDataUrl, {String mimeType = 'application/octet-stream', String? name})` | Crée un BLOB depuis du Base64 ou une Data URL. |
| `ZenbaseBlob.isBlobJson(dynamic value)` | Vérifie si une valeur JSON est un champ BLOB Zenbase. |
| `ZenbaseBlob.fromJson(Map<String, dynamic> json)` | Reconstruit un `ZenbaseBlob` depuis un champ JSON. |
| `toBytes()` / `toText()` / `toDataUrl()` / `toJson()` | Conversions vers `Uint8List`, `String` UTF-8, Data URL ou JSON. |

---

## 4. Authentification (`zb.auth`) & Persistance (`ZenbaseTokenStorage`)

Accessible via `zb.auth`.

### Propriétés & flux

| Membre | Type | Description |
| :--- | :--- | :--- |
| `onAuthStateChange` | `Stream<ZenbaseAuthStateChange>` | Broadcast stream émettant `signedUp`, `signedIn`, `signedOut`, `tokenChanged`, `userUpdated` (directement utilisable avec `StreamBuilder`). |
| `isAuthenticated` | `bool` | `true` si un jeton utilisateur est actif. |
| `token` | `String?` | Jeton Bearer actif en mémoire. |
| `currentUser` | `ZenbaseUser?` | Dernier profil `ZenbaseUser` mis en cache. |

### Méthodes de `AuthModule`

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `signUp` | `signUp({required String email, required String password, String? name})` | `Future<ZenbaseAuthSession>` | Crée un compte Email + Mot de passe et persiste la session. |
| `signInWithPassword` | `signInWithPassword({required String email, required String password})` | `Future<ZenbaseAuthSession>` | Connecte par email et mot de passe. |
| `signIn` | `signIn({required String email, required String password})` | `Future<ZenbaseAuthSession>` | Alias de `signInWithPassword`. |
| `sendOtp` | `sendOtp({required String email})` | `Future<ZenbaseOtpDispatchResult>` | Envoie un code OTP 6 chiffres par e-mail (valide 10 min). |
| `verifyOtp` | `verifyOtp({required String email, required String code})` | `Future<ZenbaseAuthSession>` | Vérifie le code OTP e-mail et ouvre une session. |
| `sendSmsOtp` | `sendSmsOtp({required String phone})` | `Future<ZenbaseSmsOtpDispatchResult>` | Envoie un code OTP par SMS au numéro E.164 (ex. `'+243823783066'`). |
| `verifySmsOtp` | `verifySmsOtp({required String phone, required String code, String? name})` | `Future<ZenbaseAuthSession>` | Vérifie le code SMS OTP et ouvre une session. |
| `forgotPassword` | `forgotPassword({required String email, String? redirectUrl})` | `Future<ZenbaseForgotPasswordResult>` | Déclenche l'e-mail de réinitialisation (code 6 chiffres + lien optionnel). |
| `verifyPasswordReset` | `verifyPasswordReset({String? email, String? code, String? token})` | `Future<ZenbaseVerifyPasswordResetResult>` | Pré-valide un code ou jeton de réinitialisation sans le consommer. |
| `resetPassword` | `resetPassword({String? email, String? code, String? token, required String newPassword, bool signIn = true})` | `Future<ZenbaseResetPasswordResult>` | Applique le nouveau mot de passe, révoque les anciennes sessions et reconnecte si `signIn: true`. |
| `getUser` | `getUser()` | `Future<ZenbaseResponse<ZenbaseUser>>` | Récupère le profil serveur à jour (`GET /auth/me`). |
| `updatePassword` | `updatePassword({required String newPassword, String? currentPassword})` | `Future<ZenbaseResponse<ZenbaseUser>>` | Change le mot de passe du compte connecté. |
| `signOut` | `signOut()` | `Future<ZenbaseResponse<bool>>` | Révoque le jeton serveur, nettoie le stockage et émet `signedOut`. |
| `clearSession` | `clearSession()` | `Future<void>` | Efface la session locale et le stockage sans appel réseau. |
| `setToken` | `setToken(String? token)` | `Future<void>` | Définit manuellement le jeton et le persiste dans `ZenbaseTokenStorage`. |
| `restoreSession` | `restoreSession({bool fetchUser = true})` | `Future<ZenbaseAuthSession>` | Restaure un jeton depuis `ZenbaseTokenStorage` au lancement de l'app Flutter et valide via `getUser()` (nettoie automatiquement si HTTP 401). |
| `dispose` | `dispose()` | `Future<void>` | Ferme le `StreamController` interne (appelé par `zb.close()`). |

---

## 5. Stockage de Fichiers & Optimisation d'Images (`zb.storage`)

Accessible via `zb.storage`. Compatible iOS, Android, Web et Desktop grâce à `Uint8List`.

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `uploadBytes` | `uploadBytes(Uint8List bytes, {required String filename, String folder = '/', String? contentType, ZenbaseImageOptions? optimize})` | `Future<ZenbaseUploadResult>` | Téléverse un fichier binaire. Si `optimize` est fourni, le serveur redimensionne/compresse l'image avant stockage. |
| `uploadText` | `uploadText(String content, {required String filename, String folder = '/', String contentType = 'text/plain; charset=utf-8'})` | `Future<ZenbaseUploadResult>` | Téléverse une chaîne UTF-8 en tant que fichier. |
| `list` | `list({String? folder})` | `Future<ZenbaseResponse<List<ZenbaseStoredFile>>>` | Liste les fichiers de l'application (avec filtre dossier optionnel). |
| `getUsage` | `getUsage()` | `Future<ZenbaseResponse<ZenbaseStorageUsage>>` | Consulte l'espace utilisé et le quota restant. |
| `getPublicUrl` | `getPublicUrl(String fileId)` | `String` | URL publique directe du fichier. |
| `getImageUrl` | `getImageUrl(String fileIdOrUrl, {ZenbaseImageOptions? options})` | `String` | URL d'image transformée à la volée (`width`, `height`, `scale`, `dpr`, `fit`, `quality`, `format`, `download`). |
| `downloadImage` | `downloadImage(String fileIdOrUrl, {ZenbaseImageOptions? options})` | `Future<ZenbaseResponse<Uint8List>>` | Télécharge les octets d'une image transformée côté serveur. |
| `getDownloadUrl` | `getDownloadUrl(String fileId)` | `String` | URL de téléchargement forcé (`?download=1`). |
| `download` | `download(String fileId)` | `Future<ZenbaseResponse<Uint8List>>` | Télécharge les octets bruts du fichier. |
| `delete` | `delete(String fileIdOrPath)` | `Future<ZenbaseResponse<bool>>` | Supprime un fichier par UUID, chemin ou nom original. |
| `deleteMany` | `deleteMany(List<String> files)` | `Future<ZenbaseResponse<ZenbaseBatchDeleteResult>>` | Supprime plusieurs fichiers et retourne `{ deleted, failed }`. |

```dart
// Upload optimisé + URL miniature Retina pour Image.network()
final upload = await zb.storage.uploadBytes(
  imageBytes,
  filename: 'avatar.jpg',
  folder: '/avatars',
  optimize: const ZenbaseImageOptions(
    width: 1024,
    quality: 82,
    format: ZenbaseImageFormat.webp,
  ),
);

if (upload.isSuccess) {
  final thumbUrl = zb.storage.getImageUrl(
    upload.data!.id,
    options: const ZenbaseImageOptions(
      width: 160,
      height: 160,
      fit: ZenbaseImageFit.cover,
      dpr: 2.0,
      format: ZenbaseImageFormat.auto,
    ),
  );
  print(thumbUrl);
}
```

---

## 6. Web Functions Serverless JS & PHP (`zb.functions`)

Accessible via `zb.functions`.

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `list` | `list()` | `Future<ZenbaseResponse<List<ZenbaseFunctionSummary>>>` | Liste les Web Functions actives (`name`, `runtime`, `isJavaScript`, `description`, `isActive`). |
| `invoke<T>` | `invoke<T>(String functionName, {Map<String, dynamic> payload = const {}, Map<String, String>? headers, T Function(dynamic rawData)? parser})` | `Future<ZenbaseResponse<T>>` | Invoque une Web Function JS ou PHP avec un `parser` typé optionnel. La durée d'exécution serveur est dans `response.meta?['duration_ms']`. |

```dart
final res = await zb.functions.invoke<Map<String, dynamic>>(
  'calculate-shipping',
  payload: {'weight_kg': 2.5, 'country': 'CD'},
  parser: (raw) => Map<String, dynamic>.from(raw as Map),
);
```

---

## 7. Temps Réel WebSocket & SSE (`zb.realtime` & `ZenbaseRealtimeChannel`)

Accessible via `zb.realtime` ou `zb.collection(name).subscribe(...)`.

### `RealtimeModule` (`zb.realtime`)

| Membre | Signature / Type | Description |
| :--- | :--- | :--- |
| `status` | `ZenbaseRealtimeStatus` | État courant (`disconnected`, `connecting`, `connected`, `reconnecting`, `error`). |
| `statusStream` | `Stream<ZenbaseRealtimeStatus>` | Flux broadcast des changements d'état. |
| `requestToken` | `requestToken({String? pushToken})` | `Future<ZenbaseResponse<ZenbaseRealtimeToken>>` — ticket HMAC court terme. |
| `connect` | `connect()` | `Future<void>` — ouvre/réutilise le WebSocket multiplexé avec reconnexion exponentielle. |
| `disconnect` | `disconnect()` | `Future<void>` — ferme le WebSocket et annule les reconnexions. |
| `channel` | `channel(String name)` | `ZenbaseRealtimeChannel` — crée ou récupère `db:<col>`, `presence:<room>`, `broadcast:<room>`. |
| `subscribeCollection` | `subscribeCollection(String collection, {String? recordId, List<ZenbaseQueryFilter> filters = const [], List<String>? events, bool useSse = false})` | `Future<ZenbaseRealtimeSubscription>` — flux DB temps réel (WebSocket ou SSE). |
| `subscribeSse` | `subscribeSse(List<String> channels, {List<ZenbaseQueryFilter> filters = const [], List<String>? events})` | `Future<ZenbaseRealtimeSubscription>` — flux SSE lecture seule. |
| `broadcast` | `broadcast(String channel, String event, {Map<String, dynamic> payload = const {}})` | `Future<ZenbaseResponse<bool>>` — publie un Broadcast via REST sans WebSocket. |
| `setPushToken` | `setPushToken(String? token)` | Associe un jeton Push `zb_push_...` aux tickets Realtime. |
| `dispose` | `dispose()` | Ferme les canaux et contrôleurs de flux. |

### `ZenbaseRealtimeChannel`

| Membre | Signature / Type | Description |
| :--- | :--- | :--- |
| `dbStream` | `Stream<ZenbaseRealtimeDbEvent>` | Flux d'événements DB sur ce canal. |
| `broadcastStream` | `Stream<ZenbaseRealtimeBroadcastEvent>` | Flux d'événements Broadcast. |
| `presenceStream` | `Stream<ZenbaseRealtimePresenceEvent>` | Flux d'événements Presence (`presence.sync`, `join`, `update`, `leave`). |
| `pushStream` | `Stream<Map<String, dynamic>>` | Flux brut des notifications Push souveraines (`push:<token>`). |
| `subscribe` | `subscribe({String? recordId, List<ZenbaseQueryFilter> filters = const [], Map<String, dynamic>? state})` | Souscrit au canal sur le WebSocket partagé. |
| `unsubscribe` | `unsubscribe()` | Désabonne ce canal côté serveur. |
| `track` | `track(Map<String, dynamic> state)` | Met à jour l'état Presence de ce client. |
| `untrack` | `untrack()` | Retire ce client du salon Presence. |
| `send` | `send(String event, Map<String, dynamic> payload, {bool self = false})` | Envoie un événement Broadcast éphémère. |

---

## 8. Notifications Push Souveraines (`zb.push`)

Accessible via `zb.push`.

| Membre | Signature / Type | Description |
| :--- | :--- | :--- |
| `currentToken` | `String?` | Jeton appareil `zb_push_...` actuellement actif. |
| `onMessage` | `Stream<ZenbasePushMessage>` | Flux broadcast des notifications reçues (live + rejeu Store & Forward). |
| `setCurrentToken` | `setCurrentToken(String? token)` | Restaure un jeton persisté et le lie à `zb.realtime`. |
| `getConfig` | `getConfig()` | `Future<ZenbaseResponse<ZenbasePushConfig>>` — configuration publique Push & clé VAPID. |
| `getToken` | `getToken({String platform = 'android', String? deviceName, String? existingToken, Map<String, dynamic>? metadata})` | `Future<ZenbaseResponse<ZenbasePushDevice>>` — enregistre l'appareil (`zb_push_...`). |
| `subscribeToTopic` | `subscribeToTopic(String topic, {String? deviceToken})` | `Future<ZenbaseResponse<List<String>>>` — abonne l'appareil à un topic. |
| `unsubscribeFromTopic` | `unsubscribeFromTopic(String topic, {String? deviceToken})` | `Future<ZenbaseResponse<List<String>>>` — désabonne d'un topic. |
| `getPendingMessages` | `getPendingMessages({String? deviceToken, int? sinceSeq, int limit = 50})` | `Future<ZenbaseResponse<List<ZenbasePushMessage>>>` — récupère les messages manqués hors-ligne. |
| `ack` | `ack({List<String>? messageIds, int? upToSeq, String? deviceToken})` | `Future<ZenbaseResponse<int>>` — acquitte les messages livrés. |
| `startListening` | `startListening({String? deviceToken, bool autoAck = true, bool replayPending = true})` | Ouvre `push:<token>`, rejoue les messages hors-ligne et émet sur `onMessage`. |
| `stopListening` | `stopListening()` | Arrête l'écoute live sans désenregistrer l'appareil. |
| `send` | `send({required Map<String, dynamic> to, ZenbasePushNotification? notification, Map<String, dynamic> data = const {}, int? ttl, String priority = 'normal'})` | **Côté serveur** (`pushKey` ou `zb_sec_...`) : envoie vers `token`, `tokens`, `topic`, `user_id` ou `all: true`. |
| `unregister` | `unregister({String? deviceToken})` | Supprime l'appareil côté serveur et coupe l'écoute. |

---

## 9. SMS Transactionnels, Campagnes & Suppressions (`zb.sms`)

Accessible via `zb.sms`. **Réservé aux environnements Dart serveur avec clé secrète (`zb_sec_...`)** et Sender ID approuvé.

| Méthode | Signature | Retour | Description |
| :--- | :--- | :--- | :--- |
| `send` | `send({required ZenbaseSmsTarget to, required String message, String purpose = 'transactional', bool? autoSanitizeGsm, bool? allowMultiSegment, String? campaignName, String? scheduledAt})` | `Future<ZenbaseResponse<Map<String, dynamic>>>` | Envoie un SMS ciblé ou groupé. |
| `createCampaign` | `createCampaign({required String name, required ZenbaseSmsTarget to, required String message, String purpose = 'marketing', bool? autoSanitizeGsm, bool? allowMultiSegment, String? scheduledAt, bool dryRun = false})` | `Future<ZenbaseResponse<Map<String, dynamic>>>` | Crée (ou simule avec `dryRun: true`) une campagne SMS asynchrone. |
| `listCampaigns` | `listCampaigns()` | `Future<ZenbaseResponse<List<ZenbaseSmsCampaign>>>` | Liste les campagnes SMS de l'application. |
| `getCampaign` | `getCampaign(String campaignId)` | `Future<ZenbaseResponse<ZenbaseSmsCampaign>>` | Consulte une campagne SMS par UUID. |
| `cancelCampaign` | `cancelCampaign(String campaignId)` | `Future<ZenbaseResponse<ZenbaseSmsCampaign>>` | Annule une campagne planifiée ou active. |
| `listSuppressions` | `listSuppressions()` | `Future<ZenbaseResponse<List<ZenbaseSmsSuppression>>>` | Liste les numéros opt-out / STOP. |
| `addSuppression` | `addSuppression({required String phone, String? reason})` | `Future<ZenbaseResponse<ZenbaseSmsSuppression>>` | Ajoute un numéro à la liste STOP. |
| `removeSuppression` | `removeSuppression(String phone)` | `Future<ZenbaseResponse<bool>>` | Retire un numéro de la liste STOP. |

---

## 10. Catalogue Complet des Modèles & Enums Exportés

### Enums

| Enum | Valeurs |
| :--- | :--- |
| `ZenbaseFilterOperator` | `equals ('==')`, `notEquals ('!=')`, `greaterThan ('>')`, `greaterThanOrEqual ('>=')`, `lessThan ('<')`, `lessThanOrEqual ('<=')`, `contains ('contains')`, `like ('like')`, `inList ('in')` |
| `ZenbaseSortDirection` | `asc`, `desc` |
| `ZenbaseFieldType` | `string`, `number`, `boolean`, `object`, `array`, `blob`, `reference` |
| `ZenbaseAggregateFunction` | `count`, `sum`, `avg`, `min`, `max` |
| `ZenbaseAuthEvent` | `signedUp`, `signedIn`, `signedOut`, `tokenChanged`, `userUpdated` |
| `ZenbaseImageFit` | `inside`, `cover`, `contain`, `fill` |
| `ZenbaseImageFormat` | `auto`, `webp`, `jpeg`, `png`, `original` |
| `ZenbaseRealtimeStatus` | `disconnected`, `connecting`, `connected`, `reconnecting`, `error` |

### Modèles de données

| Domaine | Classes exportées |
| :--- | :--- |
| **Core** | `Zenbase`, `BaaSClient`, `ZenbaseConfig`, `ZenbaseResponse<T>`, `ZenbaseException`, `ZenbaseTokenStorage`, `InMemoryTokenStorage` |
| **Database** | `ZenbaseDocument` (`id`, `collection`, `data`, `expand`, `expanded(field)`, `operator []`, `createdAt`, `updatedAt`), `ZenbaseQueryFilter`, `ZenbasePaginatedResult`, `ZenbaseCollectionSummary`, `ZenbaseCollectionSchema`, `ZenbaseSchemaField` (`name`, `type`, `required`, `indexed`, `targetCollection`, `defaultValue`, `description`), `ZenbaseAggregateMetric`, `ZenbaseAggregateGroup`, `ZenbaseAggregateResult`, `ZenbaseBatchOperation`, `ZenbaseBatchItemResult`, `ZenbaseBatchResult`, `ZenbaseBlob` |
| **Auth** | `ZenbaseUser`, `ZenbaseAuthStateChange`, `ZenbaseAuthSession`, `ZenbaseOtpDispatchResult`, `ZenbaseSmsOtpDispatchResult`, `ZenbaseForgotPasswordResult`, `ZenbaseVerifyPasswordResetResult`, `ZenbaseResetPasswordResult` |
| **Storage** | `ZenbaseStoredFile`, `ZenbaseUploadResult`, `ZenbaseStorageUsage`, `ZenbaseBatchDeleteResult`, `ZenbaseBatchDeleteFailure`, `ZenbaseImageOptions` |
| **Functions** | `ZenbaseFunctionSummary` (`name`, `runtime`, `isJavaScript`, `description`, `isActive`, `createdAt`, `updatedAt`) |
| **Realtime** | `ZenbaseRealtimeSubscription`, `ZenbaseRealtimeChannel`, `ZenbaseRealtimeToken`, `ZenbaseRealtimeCapabilities`, `ZenbaseRealtimeDbEvent`, `ZenbaseRealtimeBroadcastEvent`, `ZenbasePresenceMember`, `ZenbaseRealtimePresenceEvent` |
| **Push** | `ZenbasePushConfig`, `ZenbasePushDevice`, `ZenbasePushNotification`, `ZenbasePushMessage`, `ZenbasePushSendReport` |
| **SMS** | `ZenbaseSmsTarget`, `ZenbaseSmsCampaign`, `ZenbaseSmsSuppression` |
