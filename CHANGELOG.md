## 0.5.1

- Rewrote `doc/reference.md` and `doc/database.md` into an exhaustive API reference covering every module, method signature, enum, and model (Database relations/`expand`, SQLite indexes, aggregations, atomic `batch`/`transaction`, Auth Email/SMS OTP & Password Reset, Storage image optimization, Functions JS/PHP, Realtime, Push, and SMS).

## 0.5.0

- Added server-side SQLite JSON1 aggregations: `groupBy()`, `groupByField()`, `aggregate()`, `sum()`, `avg()`, `min()`, `max()` plus `ZenbaseAggregateMetric`, `ZenbaseAggregateGroup`, `ZenbaseAggregateResult`, and `ZenbaseAggregateFunction`.
- Added atomic multi-collection transactions: `zb.database.batch()` and `zb.database.transaction()` with `ZenbaseBatchOperation`, `ZenbaseBatchItemResult`, and `ZenbaseBatchResult`.

## 0.4.0

- Added `ZenbaseFieldType.reference`, `targetCollection`, and `indexed` support on `ZenbaseSchemaField` for strict referential integrity and SQLite partial expression indexes.
- Added relational hydration via `.expand()` / `.expandField()` on `get()`, `first()`, `find()`, and `paginate()`, plus `ZenbaseDocument.expand` and `expanded(field)`.

## 0.3.0

- Added SMS OTP (`sendSmsOtp`, `verifySmsOtp`) and server-side `SmsModule` (`send`, `createCampaign`, `listCampaigns`, `getCampaign`, `cancelCampaign`, `listSuppressions`, `addSuppression`, `removeSuppression`).
- Added server-side image transformation & upload optimization (`ZenbaseImageOptions`, `getImageUrl`, `downloadImage`, `uploadBytes(..., optimize: ...)`).

## 0.2.0

- Added `RealtimeModule` (WebSocket & SSE DB subscriptions, Presence, Broadcast), `PushModule` (sovereign Push, topics, Store & Forward, `pushKey`), Password Reset flow (`forgotPassword`, `verifyPasswordReset`, `resetPassword`), and JS/PHP runtime metadata on `ZenbaseFunctionSummary`.

## 0.1.0

- Initial release of the Pure Dart `zenbase_sdk` package (Flutter Mobile, Desktop, Web, and Dart Server/CLI).
- Added NoSQL Database module (`collection`, `from`, `where`, `whereEquals`, `whereIn`, `whereContains`, `orderBy`, `limit`, `offset`, `get`, `first`, `count`, `exists`, `paginate`, `find`, `create`, `update`, `replace`, `upsert`, `delete`, collection CRUD, optional validation schemas, and `ZenbaseBlob` binary helper).
- Added Authentication module (`signUp`, `signInWithPassword`, `signIn`, `sendOtp`, `verifyOtp`, `getUser`, `updatePassword`, `signOut`, `restoreSession`, `onAuthStateChange` broadcast `Stream`, and pluggable `ZenbaseTokenStorage`).
- Added Storage module (`uploadBytes`, `uploadText`, `list`, `getUsage`, `getPublicUrl`, `getDownloadUrl`, `download`, `delete`, `deleteMany`).
- Added Serverless PHP Web Functions module (`list`, `invoke`).
