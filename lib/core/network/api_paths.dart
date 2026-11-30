/// Rutas de musubi-api que consume la app.
///
/// El contrato canonico vive en `musubi-api/docs/endpoints.md`: cada
/// constante cita su fila y aqui nunca se duplican DTOs ni codigos
/// (skill `api-contract`).
abstract final class ApiPaths {
  /// `GET /api/v1/ping` — fila "Plataforma" de musubi-api `docs/endpoints.md`
  /// (spec `musubi-api:01-03`). Respuesta: `{ status: "pong", version: "v1" }`.
  static const ping = '/api/v1/ping';

  /// `POST /api/v1/auth/campus` — fila "M-01" (spec `musubi-api:HU-01`).
  static const authCampus = '/api/v1/auth/campus';

  /// `POST /api/v1/auth/register` — fila "M-01" (spec `musubi-api:HU-01`).
  static const authRegister = '/api/v1/auth/register';

  /// `POST /api/v1/auth/verification/resend` — fila "M-01"
  /// (spec `musubi-api:HU-03`).
  static const authResend = '/api/v1/auth/verification/resend';

  /// `POST /api/v1/auth/verification/confirm` — fila "M-01"
  /// (spec `musubi-api:HU-03`).
  static const authConfirm = '/api/v1/auth/verification/confirm';

  /// `POST /api/v1/auth/login` — fila "M-01" (spec `musubi-api:HU-02`).
  static const authLogin = '/api/v1/auth/login';

  /// `POST /api/v1/auth/login/two-step` — fila "M-01" (SCRUM-131: segundo
  /// paso del inicio de sesion).
  static const authLoginTwoStep = '/api/v1/auth/login/two-step';

  /// `POST /api/v1/auth/refresh` — fila "M-01" (spec `musubi-api:HU-02`,
  /// contrato de 02-03).
  static const authRefresh = '/api/v1/auth/refresh';

  /// `POST /api/v1/auth/logout` — fila "M-01" (spec `musubi-api:HU-02`).
  static const authLogout = '/api/v1/auth/logout';

  /// `POST /api/v1/auth/password/forgot` — fila "M-01"
  /// (spec `musubi-api:HU-56`).
  static const authPasswordForgot = '/api/v1/auth/password/forgot';

  /// `POST /api/v1/auth/password/reset` — fila "M-01"
  /// (spec `musubi-api:HU-56`).
  static const authPasswordReset = '/api/v1/auth/password/reset';

  /// `GET /api/v1/categories` — fila "M-03" (spec `musubi-api:HU-06`).
  static const categories = '/api/v1/categories';

  /// `GET /api/v1/products` — fila 73 (vitrina publica, HU-48; busqueda,
  /// HU-09, spec `musubi-api:HU-09`) y `POST` (publicar, HU-06).
  static const products = '/api/v1/products';

  /// `GET /api/v1/products/popular` — ranking HU-49.
  static const popularProducts = '/api/v1/products/popular';

  /// `POST /api/v1/products/photos` — fila "M-03" (spec `musubi-api:HU-06`).
  static const productPhotos = '/api/v1/products/photos';

  /// `POST /api/v1/products/photo-draft` — fila "M-03" (spec
  /// `musubi-api:HU-59`): "Llenar con IA" en `Vender-1`; con sesion.
  static const photoDraft = '/api/v1/products/photo-draft';

  /// `GET /api/v1/products/mine` — fila "M-03" (specs `musubi-api:HU-06` y
  /// `musubi-api:HU-08`): `?tab=active|sold|soldOut&cursor=&limit=` con los
  /// conteos de las tres pestanas; sin `tab`, todas menos las quitadas.
  static const myProducts = '/api/v1/products/mine';

  /// `GET /api/v1/favorites` — fila 79 (spec `musubi-api:HU-53`): solo los
  /// favoritos del token, del mas reciente al mas viejo, maximo 200.
  static const favorites = '/api/v1/favorites';

  /// `PUT` y `DELETE /api/v1/favorites/{productId}` — filas 80 y 81
  /// (spec `musubi-api:HU-53`): idempotentes.
  static String favorite(String productId) =>
      '$favorites/${Uri.encodeComponent(productId)}';

  /// `POST /api/v1/account/delete` — fila "M-01" (spec `musubi-api:HU-46`).
  /// Con sesion; pide la contrasena actual.
  static const accountDelete = '/api/v1/account/delete';

  /// `GET` y `PUT /api/v1/account/two-step` — filas "M-01" (SCRUM-131:
  /// verificacion en dos pasos de mi cuenta).
  static const accountTwoStep = '/api/v1/account/two-step';

  /// `GET /api/v1/products/price-range` — fila "M-03"
  /// (spec `musubi-api:HU-06`).
  static const priceRange = '/api/v1/products/price-range';

  /// `POST /api/v1/products/price-suggestion` — fila "M-11"
  /// (spec `musubi-api:HU-58`): "Precio sugerido"; con sesion.
  static const priceSuggestion = '/api/v1/products/price-suggestion';

  /// `POST /api/v1/auth/password/change` — fila "M-01"
  /// (spec `musubi-api:HU-04`). Con sesion; devuelve una sesion nueva.
  static const authPasswordChange = '/api/v1/auth/password/change';

  /// `GET` y `PUT /api/v1/profiles/me` — filas "M-02"
  /// (spec `musubi-api:HU-04`).
  static const myProfile = '/api/v1/profiles/me';

  /// `PUT /api/v1/profiles/me/visibility` — fila "M-02"
  /// (spec `musubi-api:HU-04`).
  static const myProfileVisibility = '/api/v1/profiles/me/visibility';

  /// `PUT` y `DELETE /api/v1/profiles/me/photo` — filas "M-02"
  /// (spec `musubi-api:HU-04`).
  static const myProfilePhoto = '/api/v1/profiles/me/photo';

  /// `GET` y `PUT /api/v1/profiles/me/preferences` — filas M-02
  /// (spec `musubi-api:HU-54`).
  static const myPreferences = '/api/v1/profiles/me/preferences';

  /// `GET` y `PUT /api/v1/profiles/me/interests` — filas M-02
  /// (spec `musubi-api:HU-66`).
  static const myInterests = '/api/v1/profiles/me/interests';

  /// `GET /api/v1/careers` — fila "M-02" (spec `musubi-api:HU-04`).
  static const careers = '/api/v1/careers';

  /// `GET /api/v1/conversations` (bandeja, HU-22) y `POST` (iniciar desde una
  /// publicacion, HU-20) — filas "M-07" (specs `musubi-api:HU-20`, `HU-22`).
  static const conversations = '/api/v1/conversations';

  /// `GET /api/v1/conversations/{id}` — fila "M-07" (spec `musubi-api:HU-20`).
  static String conversation(String id) =>
      '$conversations/${Uri.encodeComponent(id)}';

  /// `GET` y `POST /api/v1/conversations/{id}/messages` — filas "M-07"
  /// (spec `musubi-api:HU-20`).
  static String conversationMessages(String id) =>
      '${conversation(id)}/messages';

  /// `POST /api/v1/conversations/{id}/read` — fila "M-07"
  /// (spec `musubi-api:HU-22`).
  static String conversationRead(String id) => '${conversation(id)}/read';

  /// `WS /hubs/chat` — fila "M-07" (spec `musubi-api:HU-20`): solo
  /// WebSockets, sin negociar, con el token en `?access_token=`.
  static const chatHub = '/hubs/chat';

  /// `GET /api/v1/products/{id}` — fila "M-03" (spec `musubi-api:HU-11`):
  /// publico; el vendedor solo viene con sesion. `PUT` (editar) y `DELETE`
  /// (eliminar) — filas "M-03" (spec `musubi-api:HU-07`): solo el dueno; a
  /// cualquier otra persona, 404 `listings.product_not_found`.
  static String product(String id) => '$products/${Uri.encodeComponent(id)}';

  /// `GET /api/v1/products/{id}/similar` — fila "M-11" (spec
  /// `musubi-api:HU-35`): "Ver parecidos"; publico, el vendedor solo con
  /// sesion.
  static String productSimilar(String id) => '${product(id)}/similar';

  /// `GET /api/v1/products/{id}/compare` — fila "M-03" (spec
  /// `musubi-api:HU-51`): "Compara antes de comprar"; con sesion.
  static String productCompare(String id) => '${product(id)}/compare';

  /// `POST /api/v1/conversations/{id}/photos` — fila "M-07" (spec
  /// `musubi-api:HU-65`): enviar una foto. La descarga usa la ruta `photo`
  /// que trae el mensaje (`GET …/photos/{name}`, con sesion).
  static String conversationPhotos(String id) =>
      '$conversations/${Uri.encodeComponent(id)}/photos';

  /// `GET /api/v1/products/{id}/price-estimate` — fila "M-11" (spec
  /// `musubi-api:HU-58`): lo que estima el modelo de ML; con sesion.
  static String productPriceEstimate(String id) =>
      '${product(id)}/price-estimate';

  /// `GET`, `PUT` y `DELETE /api/v1/products/{id}/stock-alert` — filas "M-03"
  /// (spec `musubi-api:HU-51`): "Avísame" de una agotada; con sesion.
  static String productStockAlert(String id) => '${product(id)}/stock-alert';

  /// `GET /api/v1/products/mine/slow` — fila "M-12" (specs `musubi-api:HU-36`,
  /// `HU-37` y `HU-38`): "Llevan tiempo sin venderse", con sesion.
  static const slowProducts = '/api/v1/products/mine/slow';

  /// `GET /api/v1/products/{id}/demand` — fila "M-12" (spec
  /// `musubi-api:HU-38`): "Quienes la buscan"; solo el dueno (404 para otra
  /// persona).
  static String productDemand(String id) => '${product(id)}/demand';

  /// `POST /api/v1/products/{id}/ideas` — fila "M-12" (spec
  /// `musubi-api:HU-37`): un nombre y una descripcion que propone la IA; no
  /// guarda nada. Sin IA, `seller_support.ideas_unavailable`.
  static String productIdeas(String id) => '${product(id)}/ideas';

  /// `GET /api/v1/recommendations` — fila "M-11" (spec `musubi-api:HU-35`):
  /// "Recomendado para ti", con sesion.
  static const recommendations = '/api/v1/recommendations';

  /// `POST /api/v1/products/{id}/pause` — fila "M-03"
  /// (spec `musubi-api:HU-07`): idempotente.
  static String productPause(String id) => '${product(id)}/pause';

  /// `POST /api/v1/products/{id}/resume` — fila "M-03"
  /// (spec `musubi-api:HU-07`): idempotente; sin piezas queda agotada.
  static String productResume(String id) => '${product(id)}/resume';

  /// `POST /api/v1/products/{id}/sold` — fila "M-03"
  /// (spec `musubi-api:HU-08`): "Marcar como vendido"; idempotente.
  static String productSold(String id) => '${product(id)}/sold';

  /// `PUT /api/v1/products/{id}/stock` — fila "M-03"
  /// (spec `musubi-api:HU-50`): `{ stock }` de 0 a 10; una pausada sigue
  /// pausada y una vendida responde `409 listings.product_sold`.
  static String productStock(String id) => '${product(id)}/stock';

  /// `GET /api/v1/profiles/{id}` — fila "M-02" (spec `musubi-api:HU-04`;
  /// HU-05 lo amplia): perfil publico, con sesion.
  static String publicProfile(String id) =>
      '/api/v1/profiles/${Uri.encodeComponent(id)}';

  /// `POST /api/v1/wanted` — fila "M-05" (spec `musubi-api:HU-13`); con
  /// `GET`, el tablero "Se busca" (spec `musubi-api:HU-15`).
  static const wanted = '/api/v1/wanted';

  /// `GET` y `PUT /api/v1/wanted/{requestId}/offers/mine` — filas "M-05"
  /// (spec `musubi-api:HU-16`).
  static String myOffer(String requestId) => '$wanted/$requestId/offers/mine';

  /// `GET /api/v1/wanted/{requestId}/offers` — fila "M-05" (spec
  /// `musubi-api:HU-17`).
  static String receivedOffers(String requestId) => '$wanted/$requestId/offers';

  /// `POST /api/v1/wanted/{requestId}/offers/{offerId}/reject`, `accept` y
  /// `chat` — filas "M-05" (spec `musubi-api:HU-17`).
  static String offerAction(String requestId, String offerId, String action) =>
      '$wanted/$requestId/offers/$offerId/$action';

  /// `GET /api/v1/wanted/{id}` y `PUT` — filas "M-05" (specs `musubi-api:HU-13`
  /// y `HU-14`).
  static String wantedById(String id) => '$wanted/$id';

  /// `POST /api/v1/wanted/{id}/close` y `cancel` — filas "M-05" (spec
  /// `musubi-api:HU-14`).
  static String wantedAction(String id, String action) => '$wanted/$id/$action';

  /// `POST` y `GET /api/v1/saved-searches` — filas "M-04" (spec
  /// `musubi-api:HU-12`).
  static const savedSearches = '/api/v1/saved-searches';

  /// `DELETE /api/v1/saved-searches/{id}` — fila "M-04" (spec
  /// `musubi-api:HU-12`).
  static String savedSearch(String id) => '$savedSearches/$id';

  /// `GET /api/v1/wanted/{id}/matches` — fila "M-06" (spec
  /// `musubi-api:HU-18`).
  static String wantedMatches(String id) => '$wanted/$id/matches';

  /// `GET /api/v1/wanted/mine` — fila "M-05" (spec `musubi-api:HU-13`).
  static const myWanted = '$wanted/mine';

  /// `POST /api/v1/orders` y `GET /api/v1/orders?conversationId=` — filas
  /// "M-08" (spec `musubi-api:HU-23`).
  static const orders = '/api/v1/orders';

  /// `GET /api/v1/orders/meeting-points` — fila "M-08"
  /// (spec `musubi-api:HU-23`).
  static const meetingPoints = '$orders/meeting-points';

  /// `GET /api/v1/orders/mine` — fila "M-08" (spec `musubi-api:HU-25`):
  /// mis compras por pestana (`active`, `completed`, `cancelled`), con
  /// `counts` y cursor.
  static const myOrders = '$orders/mine';

  /// `GET /api/v1/orders/sales` — fila "M-08" (spec `musubi-api:HU-26`):
  /// mis ventas completadas con `count`, `totalCents` y cursor.
  static const orderSales = '$orders/sales';

  /// `GET /api/v1/orders/{id}` — fila "M-08" (spec `musubi-api:HU-23`).
  static String order(String id) => '$orders/$id';

  /// `PUT /api/v1/orders/{id}/payment` — fila "M-08"
  /// (spec `musubi-api:HU-23`).
  static String orderPayment(String id) => '$orders/$id/payment';

  /// `POST /api/v1/orders/{id}/accept` — fila "M-08"
  /// (spec `musubi-api:HU-24`).
  static String orderAccept(String id) => '$orders/$id/accept';

  /// `POST /api/v1/orders/{id}/cancel` — fila "M-08"
  /// (spec `musubi-api:HU-24`).
  static String orderCancel(String id) => '$orders/$id/cancel';

  /// `POST /api/v1/orders/{id}/handover` — fila "M-08"
  /// (spec `musubi-api:HU-24`).
  static String orderHandover(String id) => '$orders/$id/handover';

  /// `POST /api/v1/orders/{id}/arrived` — fila "M-08"
  /// (spec `musubi-api:HU-62`): "Ya llegué".
  static String orderArrived(String id) => '$orders/$id/arrived';

  /// `GET` y `POST /api/v1/orders/{id}/transfer` — filas "M-08" (spec
  /// `musubi-api:HU-55`): la cuenta para transferir y "Enviar referencia".
  static String orderTransfer(String id) => '$orders/$id/transfer';

  /// `POST /api/v1/orders/{id}/transfer/not-received` — fila "M-08" (spec
  /// `musubi-api:HU-55`): "Todavía no me llega".
  static String orderTransferNotReceived(String id) =>
      '$orders/$id/transfer/not-received';

  /// `POST /api/v1/orders/{id}/delivery-code` — fila "M-08" (spec
  /// `musubi-api:HU-55`): el codigo de entrega del pago en efectivo.
  static String orderDeliveryCode(String id) => '$orders/$id/delivery-code';

  /// `GET /api/v1/payouts/banks` — "Cuenta para recibir pagos" (spec
  /// `musubi-api:HU-55`).
  static const payoutBanks = '/api/v1/payouts/banks';

  /// `GET`, `PUT` y `DELETE /api/v1/payouts/account` — "Cuenta para recibir
  /// pagos" (spec `musubi-api:HU-55`): nunca trae la CLABE completa.
  static const payoutAccount = '/api/v1/payouts/account';

  /// `POST /api/v1/reservations` — "Apartados (HU-52)" (spec
  /// `musubi-api:HU-52`): apartar 24 h.
  static const reservations = '/api/v1/reservations';

  /// `GET /api/v1/reservations/mine?tab=` — "Apartados (HU-52)".
  static const myReservations = '$reservations/mine';

  /// `GET /api/v1/reservations/{id}` — "Apartados (HU-52)".
  static String reservation(String id) => '$reservations/$id';

  /// `POST /api/v1/reservations/{id}/cancel` — "Apartados (HU-52)".
  static String reservationCancel(String id) => '$reservations/$id/cancel';

  /// `POST /api/v1/reservations/{id}/verify` — "Apartados (HU-52)": el codigo
  /// del QR o escrito (solo quien vende).
  static String reservationVerify(String id) => '$reservations/$id/verify';

  /// `POST /api/v1/reservations/{id}/complete` — "Apartados (HU-52)":
  /// "Confirmar entrega".
  static String reservationComplete(String id) => '$reservations/$id/complete';

  /// `POST /api/v1/agreements` y `GET /api/v1/agreements?conversationId=` —
  /// filas "M-10" (specs `musubi-api:HU-32`, `HU-33` y `HU-34`).
  static const agreements = '/api/v1/agreements';

  /// `PUT` y `DELETE /api/v1/agreements/{id}` — filas "M-10"
  /// (spec `musubi-api:HU-34`).
  static String agreement(String id) => '$agreements/$id';

  /// `POST /api/v1/agreements/{id}/confirm` — fila "M-10"
  /// (spec `musubi-api:HU-34`).
  static String agreementConfirm(String id) => '$agreements/$id/confirm';

  /// `GET /api/v1/notifications` — fila "M-09" (spec `musubi-api:HU-31`).
  static const notifications = '/api/v1/notifications';

  /// `POST /api/v1/notifications/read` ("Marcar leidas") — fila "M-09".
  static const notificationsRead = '$notifications/read';

  /// `POST /api/v1/notifications/{id}/read` — fila "M-09".
  static String notificationRead(String id) => '$notifications/$id/read';

  /// `PUT /api/v1/notifications/devices` — fila "M-09".
  static const notificationDevices = '$notifications/devices';

  /// `POST /api/v1/orders/{id}/rating` — fila "M-13" (specs
  /// `musubi-api:HU-27` y `HU-45`): "Enviar calificacion".
  static String orderRating(String id) => '$orders/$id/rating';

  /// `GET /api/v1/profiles/{id}/ratings` — fila "M-13" (spec
  /// `musubi-api:HU-27`): "Opiniones" de `Perfil-vendedor`.
  static String profileRatings(String id) =>
      '/api/v1/profiles/${Uri.encodeComponent(id)}/ratings';

  /// `POST /api/v1/reports` — fila "M-13" (spec `musubi-api:HU-28`).
  static const reports = '/api/v1/reports';

  /// `GET` y `POST /api/v1/blocks` — filas "M-13" (spec `musubi-api:HU-57`).
  static const blocks = '/api/v1/blocks';

  /// `DELETE /api/v1/blocks/{userId}` — fila "M-13"
  /// (spec `musubi-api:HU-57`).
  static String block(String userId) =>
      '$blocks/${Uri.encodeComponent(userId)}';

  /// `GET /api/v1/admin/reports?status=open|closed` — fila "M-14"
  /// (spec `musubi-api:HU-39`).
  static const adminReports = '/api/v1/admin/reports';

  /// `POST /api/v1/admin/reports/{id}/resolution` — fila "M-14"
  /// (spec `musubi-api:HU-39`).
  static String adminReportResolution(String id) =>
      '$adminReports/${Uri.encodeComponent(id)}/resolution';

  /// `GET /api/v1/admin/accounts/suspended` — fila "M-14"
  /// (spec `musubi-api:HU-40`).
  static const adminSuspendedAccounts = '/api/v1/admin/accounts/suspended';

  /// `GET /api/v1/admin/accounts/{id}` — fila "M-14"
  /// (spec `musubi-api:HU-40`).
  static String adminAccount(String id) =>
      '/api/v1/admin/accounts/${Uri.encodeComponent(id)}';

  /// `POST` y `DELETE /api/v1/admin/accounts/{id}/suspension` — filas "M-14"
  /// (spec `musubi-api:HU-40`).
  static String adminSuspension(String id) => '${adminAccount(id)}/suspension';

  /// `GET` y `POST /api/v1/admin/categories` — filas "M-14"
  /// (spec `musubi-api:HU-41`).
  static const adminCategories = '/api/v1/admin/categories';

  /// `GET /api/v1/admin/indicators` — fila "M-14" (spec `musubi-api:HU-42`):
  /// los indicadores de uso del campus; solo el rol `admin`.
  static const adminIndicators = '/api/v1/admin/indicators';

  /// `PATCH /api/v1/admin/categories/{slug}` — fila "M-14"
  /// (spec `musubi-api:HU-41`).
  static String adminCategory(String slug) =>
      '$adminCategories/${Uri.encodeComponent(slug)}';
}
