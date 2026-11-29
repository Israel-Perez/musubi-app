# Google Play: ficha y guía de Play Console (02-02)

Todo lo que se escribe o se sube en Play Console para Musubi (`com.musubi.app`). La spec es [`specs/phase-02-architecture/02-02-google-play/`](../../specs/phase-02-architecture/02-02-google-play/spec.md).

## Archivos

| Archivo | Para qué | Requisito de Play |
|---|---|---|
| `icon-512.png` | Ícono de la ficha | 512 × 512, PNG de 32 bits |
| `feature-1024x500.png` | Gráfico de funciones | 1024 × 500, PNG o JPG |
| `capturas/01…05-*.png` | Capturas del teléfono | 1080 × 1920 (9:16); 4 o más permiten promocionar la app |

- Las capturas salen de `flutter test tool/screenshots_test.dart --dart-define=SHOTS=<carpeta> --dart-define=SHOT_WIDTH=360 --dart-define=SHOT_HEIGHT=640 --dart-define=ONLY=…`. Usan datos de muestra de la maqueta.
- No hay captura de Inicio con "Populares": la versión actual oculta esa sección hasta HU-11. Tampoco de Perfil, que hoy solo dice "Muy pronto".

## Ficha de la tienda (Español, Latinoamérica)

**Nombre** (≤ 30): `Musubi`

**Descripción corta** (≤ 80):

```text
Compra, vende y pide lo que necesitas entre estudiantes de tu universidad.
```

**Descripción completa** (≤ 4000):

```text
Musubi es el mercado de tu campus: compra y vende libros, calculadoras, laptops, batas y material de laboratorio con otros estudiantes de tu universidad.

Solo para tu comunidad
Te registras con tu correo institucional y confirmas que es tuyo con un código. Así, todas las personas en Musubi son de tu campus.

Vende en minutos
Toma fotos de lo que ya no usas, ponle nombre, precio y categoría, y publícalo. Musubi te muestra en qué rango se venden productos parecidos para que pongas un precio justo.

Encuentra lo que buscas
Busca por palabra y filtra por categoría, precio, estado y orden. Revisa el detalle de cada producto antes de escribirle al vendedor.

¿No lo encuentras? Pídelo en "Se busca"
Publica lo que necesitas con tu presupuesto y para cuándo lo quieres. Quien lo tenga te manda una oferta; tú las comparas por precio y reputación y eliges la que más te convenga.

Platica antes de comprar
Escríbele a la otra persona en el chat, en tiempo real, para acordar el precio y el lugar de entrega. Si alguien te incomoda, puedes reportarlo o bloquearlo.

Del chat al pedido
Cuando se pongan de acuerdo, toca "Resumir acuerdo": la IA propone producto, precio, cantidad, lugar y fecha a partir de la plática, y lo que no encuentre queda marcado para que lo completes. Los dos revisan y confirman el acuerdo, y con un toque se crea el pedido. Eliges el edificio del campus donde se ven y pagas en efectivo al recibir.

Tus pedidos, de principio a fin
Quien vende acepta o rechaza el pedido. Al entregar, los dos lo confirman y queda completado; si algo cambia, cualquiera puede cancelarlo con un motivo. En tu Perfil, "Mis pedidos" te dice en qué va cada compra.

Conoce a quien vende
Abre su perfil desde el producto o el chat: su carrera, desde cuándo está en Musubi, sus publicaciones activas y las opiniones de quienes ya le compraron.

Califica cada pedido
Al terminar un pedido, califica a la otra persona con estrellas, lo que destacas y un comentario si quieres. Así todos saben con quién tratan.

Guarda lo que te interesa
Marca con el corazón los productos que te gustan y encuéntralos después en Favoritos.

Te avisamos
Recibe una notificación cuando te escriben, cuando alguien te hace un pedido o responde a tus ofertas, cuando alguien busca algo que vendes y cuando tu solicitud está por vencer. Tú decides si activas los avisos.

Tus publicaciones, en orden
Edita, pausa o elimina lo que publicaste, cambia las piezas disponibles, márcalo como vendido y revisa tus ventas en Mis productos: quién te compró, cuántas piezas y el total.

De día o de noche
Cambia al modo noche en Ajustes; se guarda en tu cuenta.

Sin comisiones
Musubi no cobra comisiones ni procesa pagos: acuerdas directamente con la otra persona y entregan en un lugar público del campus.

Tus datos son tuyos
No vendemos tus datos ni usamos rastreo publicitario. Puedes pedir que borremos tu cuenta cuando quieras.

Musubi es un proyecto estudiantil de la Universidad Tecnológica de Tula-Tepeji (UTTT). Por ahora está disponible para la UTTT; pronto llegarán más universidades y funciones: apartados y calificaciones.

Dudas: contacto@musubiapp.com.mx
```

- **Categoría:** Compras.
- **Etiquetas:** Compras, Mercado.
- **Correo de contacto:** `contacto@musubiapp.com.mx`.
- **Sitio web:** `https://musubiapp.com.mx`.
- **Política de privacidad:** `https://musubiapp.com.mx/privacidad`.

## Contenido de la app (respuestas para la versión 0.3.0)

Revísalas antes de enviar. Deben describir lo que **esta** versión hace, no lo que hará.

| Sección | Respuesta |
|---|---|
| Política de privacidad | `https://musubiapp.com.mx/privacidad` |
| Anuncios | No contiene anuncios |
| Acceso a la app | Algunas funciones requieren iniciar sesión. Cuenta de revisión: `revision@musubiapp.com.mx` (dominio del equipo dentro de la UTTT, SCRUM-88). La contraseña vive solo en el gestor del titular. Instrucciones en inglés: ver abajo |
| Clasificación de contenido (IARC) | Categoría: Compras/mercado. Sin violencia, sexo, lenguaje vulgar, drogas ni apuestas. **Sí**: los usuarios publican contenido que ven otros usuarios. No comparte ubicación. No vende productos digitales |
| Público objetivo | 18 años o más (pendiente de confirmar) |
| App de noticias / gubernamental / salud / préstamos | No |
| Funciones financieras | No (Musubi no procesa pagos) |
| Eliminación de cuenta | `https://musubiapp.com.mx/eliminar-cuenta` y, desde `0.3.0+4`, Perfil → Ajustes → Eliminar mi cuenta (HU-46) |

**Seguridad de los datos:**
- **Cifrado en tránsito:** sí. Todo va por HTTPS a `api.musubiapp.com.mx`.
- **Borrado de datos:** el usuario puede pedirlo, desde la URL de arriba.
- **¿Se comparten datos con terceros?** Desde `0.7.0`, **sí**: cuando una persona toca "Resumir acuerdo", los mensajes de texto de esa conversación (sin nombres ni datos de contacto) se envían a Gemini de Google. En la capa gratuita, Google puede usarlos para mejorar sus productos, así que no cuenta como un proveedor que solo procesa por cuenta de Musubi: se declara como compartido. AWS y MongoDB Atlas sí son proveedores que procesan por cuenta de Musubi (no cuentan como compartir).

Qué datos se recopilan:

| Tipo de dato (Play) | ¿Se recopila? | Para qué | ¿Opcional? |
|---|---|---|---|
| Información personal → Nombre | Sí | Funcionalidad de la app, administración de la cuenta | No |
| Información personal → Dirección de correo | Sí | Administración de la cuenta (verificación y recuperación) | No |
| Información personal → IDs de usuario | Sí (ID interno de la cuenta) | Administración de la cuenta | No |
| Fotos y videos → Fotos | Sí (fotos de los productos publicados y foto de perfil, desde `0.4.0`). **Compartido** desde la versión que lleve HU-59: con Google (Gemini) solo la portada, cuando quien publica toca "Llenar con IA" | Funcionalidad de la app | Sí (solo quien publica o quien sube su foto; la IA solo si la pide) |
| Información personal → Otra información | Sí (carrera y cuatrimestre del perfil, desde `0.4.0`) | Funcionalidad de la app | Sí |
| Actividad en la app → Otro contenido generado por el usuario | Sí (publicaciones: título, descripción y precio; desde `0.6.0` también solicitudes "Se busca", ofertas y reportes; desde `0.7.0`, pedidos y acuerdos: cantidad, lugar y fecha de entrega; desde `0.10.0`, calificaciones: estrellas, chips y comentario opcional) | Funcionalidad de la app; reportes: seguridad y cumplimiento | Sí |
| Mensajes → Otros mensajes en la app | Sí (chat entre estudiantes, desde `0.5.0`). **Compartido** desde `0.7.0`: con Google (Gemini) solo cuando alguien pide "Resumir acuerdo" | Funcionalidad de la app | Sí (solo quien escribe; la IA solo si alguien la pide) |
| Actividad en la app → Interacciones con la app | Sí (a quién bloqueaste, desde `0.6.0`; favoritos, desde `0.7.0`; desde `0.11.0`, qué publicaciones abriste, guardaste, a quién le escribiste y qué compraste, 90 días, para las recomendaciones) | Funcionalidad de la app; seguridad; **personalización** (desde `0.11.0`) | Sí (las recomendaciones se apagan en Privacidad) |
| IDs de dispositivo u otros IDs | Sí desde `0.8.0`: el ID de instalación de Firebase (FID) para los avisos push (HU-31). Se borra al cerrar sesión o a los 60 días sin usarse | Funcionalidad de la app (avisos) | Sí (solo si acepta los avisos) |
| Información financiera → Información de pago del usuario | Sí desde `0.11.0` (HU-55): la CLABE de quien quiere recibir pagos por transferencia; se guarda cifrada y quien compra la ve solo para transferir | Funcionalidad de la app | Sí (solo quien la registra en Ajustes → Cuenta para recibir pagos) |
| Actividad en la app → Historial de búsqueda en la app | Sí desde `0.11.0` (HU-12): las búsquedas que se guardan con "Avísame cuando aparezca" (30 días) | Funcionalidad de la app | Sí |
| Ubicación, contactos, correos o SMS, salud, archivos, calendario, audio | No | — | — |
| Información y rendimiento de la app → Registros de fallas y Diagnóstico | Sí desde la versión que lleve SCRUM-108 (Firebase Crashlytics): el tipo de error, dónde ocurrió, la versión de la app, el modelo y Android del teléfono. Sin nombre, correo, sesión ni textos del chat. Firebase lo procesa por cuenta de Musubi: **no** cuenta como compartir | Análisis (corregir fallos) | No (es parte de la app; solo en release) |

Notas:
- La API guarda el *user agent* de cada sesión para que el usuario la reconozca. No es un identificador del dispositivo.
- **`0.4.0` (HU-04) agrega la foto de perfil y la carrera:** actualiza el formulario en Play Console antes de enviar esa versión.
- **`0.6.0` (lote de HU-09 a HU-17) ya recopila mensajes del chat, solicitudes, ofertas, reportes y bloqueos:** actualiza el formulario en Play Console (filas de arriba) antes de enviar esa versión.
- **`0.7.0` (lote de HU-14, HU-53, HU-23 y HU-32/33/34) comparte mensajes con Google (Gemini) y recopila pedidos, acuerdos y favoritos:** actualiza en Play Console la pregunta "¿Se comparten datos?" y las filas de arriba antes de enviar esa versión.
- **`0.8.0` (HU-07, HU-08, HU-31 y HU-54) agrega avisos push:** recopila el ID de instalación de Firebase (fila de arriba). FCM entrega los avisos por cuenta de Musubi, así que no cuenta como compartir. El modo noche se guarda en la cuenta, pero es una preferencia de la app y no un dato que declarar. Antes de enviarla, actualiza el formulario en Play Console. El secreto `GOOGLE_SERVICES_JSON_B64` ya existe en el repositorio (11-Nov-2026); si falta, `release-play` se detiene.
- **`0.10.0` (HU-27, HU-45, HU-26, HU-19 y HU-30) agrega las calificaciones:** son "Otro contenido generado por el usuario", un tipo que ya está declarado con los mismos fines; no hay que cambiar el formulario. Tampoco se comparte nada nuevo.
- **`0.11.0` (lote del 16-Nov-2026) — actualiza el formulario en Play Console antes de enviarla:**
  - **Recomendaciones (HU-35):** en "Interacciones con la app" se marca también el fin **Personalización**. No se comparte nada: el modelo de ML corre en la API de Musubi.
  - **Información financiera → Información de pago del usuario (HU-55):** la CLABE para recibir pagos. Opcional, cifrada en tránsito y en la base, solo para la funcionalidad. Musubi no procesa pagos: "Funciones financieras" sigue en No.
  - **Historial de búsqueda en la app (HU-12):** las búsquedas guardadas. Opcional, solo para la funcionalidad.
  - **Cámara (HU-52):** el permiso `CAMERA` solo lee el QR de un apartado en el teléfono (ML Kit); la imagen no se guarda ni se envía, así que no se declara como dato. Los intereses (HU-66), los avisos de "Avísame" (HU-51) y las insignias (HU-64) caben en tipos ya declarados.
- **`1.0.0` (lote del 26-Nov-2026, a producción) — actualiza el formulario en Play Console antes de enviarla:**
  - **Fotos y videos → Fotos:** marca también **Compartido** (con Google, Gemini en la capa gratuita) con el fin "Funcionalidad de la app". "Llenar con IA" (HU-59) envía la portada cuando la persona lo pide.
  - **Actividad en la app → Otro contenido generado por el usuario:** marca también **Compartido** (con Google) con el fin "Funcionalidad de la app". Las coincidencias por significado (HU-60) envían el nombre y la descripción de las publicaciones y lo que dicen las solicitudes, sin datos de contacto.
  - **Información y rendimiento de la app:** "Registros de fallas" y "Diagnóstico" como recopilados (no compartidos), con el fin "Análisis" (Crashlytics, SCRUM-108). El identificador de instalación de Crashlytics cabe en "IDs de dispositivo u otros IDs", que ya está declarado.
  - El calendario (HU-62) abre la app del sistema sin permiso, y las fotos del chat (HU-65) son contenido que ya está declarado. No hay que agregar nada por ellos.
  - El aviso de privacidad ya lo dice todo (secciones "Inteligencia artificial" y "Fallos de la app").
  - **Producción:** con cuenta personal, Play pide 12 testers durante 14 días seguidos en la prueba cerrada antes de abrir la pista de producción. Si todavía no está abierta, sube esta versión a `alpha` y pide el acceso a producción.

### Acceso a la app: texto para Play (en inglés)

- **Nombre:** `Reviewer account (student)`.
- **Usuario:** `revision@musubiapp.com.mx`.
- **Contraseña:** la del gestor del titular. No se escribe aquí.
- **Otra información:**

```text
Musubi is a marketplace for students of Universidad Tecnologica de Tula-Tepeji. Tap "Iniciar sesion" (Sign in) on the Profile tab and use these credentials. No two-step verification or one-time code is required to sign in: the email of this account is already verified. Without signing in, the app can also be browsed as a visitor.
```

## Pasos en Play Console (primera vez)

1. **Crear app:**
   - nombre "Musubi";
   - idioma predeterminado: Español (Latinoamérica);
   - tipo: App;
   - gratuita;
   - aceptar las declaraciones.
2. **Probar y lanzar → Pruebas → Prueba interna → Crear versión:**
   - acepta **Play App Signing** (Google guarda la llave de la app; nosotros solo usamos la llave de subida);
   - sube `app-release.aab`;
   - nombre de la versión: `0.3.0 (3)`;
   - notas: "Primera versión de prueba: registro con correo institucional, publicar productos y vitrina del campus".
3. **Testers de la prueba interna:** crea una lista de correo (Gmail del equipo), guárdala y copia el **enlace de inscripción** para que se unan.
4. **Panel → Configura tu app:** completa la ficha y cada sección de "Contenido de la app" con las respuestas de arriba.
5. **Prueba cerrada** (la que cuenta los 14 días):
   - cuando todo lo anterior esté completo y HU-46 en la app, crea la pista;
   - agrega a los 12 o más testers;
   - envíala a revisión.

## Llave de subida

- **Dónde está:** `C:\Users\adani\.musubi-play\musubi-upload.jks`, alias `upload`, con su contraseña en `contrasena-llave-subida.txt` en la misma carpeta. **Nunca entra al repo.**
- **Uso local:** `android/key.properties` (ignorado por Git) apunta a ella.
- **Respaldo:** la carpeta completa debe copiarse a un lugar seguro (Drive personal y gestor de contraseñas). Si se pierde, Google puede cambiarla, pero el trámite tarda días.
- **Huella SHA-256 del certificado de subida:** `98:BB:B0:9E:CD:93:5E:6E:6A:06:94:40:68:2C:9E:B5:E9:64:7B:7D:42:4A:30:10:92:3B:95:73:CF:CD:61:93`.

## Publicar desde GitHub Actions (`release-play.yml`, L-16a)

**Qué hace:** se lanza a mano y solo desde `main`.
1. Revisa que la etiqueta `app-v<version>` no exista.
2. Corre `flutter analyze` y `flutter test`.
3. Escanea las dependencias (`pubspec.lock`) con Trivy: deja un SBOM en CycloneDX como artefacto y se detiene con una vulnerabilidad CRITICAL que tenga arreglo (SCRUM-128).
4. Compila el AAB firmado con la llave de subida, con el código Dart **ofuscado** (`--obfuscate --split-debug-info`, SCRUM-125).
5. Sube los símbolos de Dart a Crashlytics si existe `FIREBASE_CRASHLYTICS_SA_JSON`; si no, los descarta.
6. Lo sube a la pista elegida con la API de Google Play.
7. Crea la etiqueta.

**Símbolos de la ofuscación (SCRUM-125):** con ellos se deshace la ofuscación y el repo es público, así que nunca se guardan como artefacto ni en un release. Sin el secreto, la versión sale igual, pero sus trazas en Crashlytics se ven ofuscadas. Las clases de Java/Kotlin las encoge R8 y Play usa el mapa que trae el AAB.

Las notas de la versión salen de `whatsnew/whatsnew-es-419` (máximo 500 caracteres): cámbialas antes de cada publicación.

### Configuración (una sola vez)

1. **Google Cloud** (con la cuenta del desarrollador: `desarrollomusubi@gmail.com` en Google Cloud y Play Console; `desarrollo@musubiapp.com.mx` es el correo del dominio que llega al mismo buzón del equipo):
   - crea un proyecto (por ejemplo, `musubi-play`);
   - en **APIs y servicios → Biblioteca**, activa **Google Play Android Developer API**;
   - en **IAM → Cuentas de servicio**, crea `github-release` **sin roles**;
   - en **Claves → Agregar clave → JSON**, descarga el archivo. Es un secreto: no lo subas al repo ni lo compartas.
2. **Play Console → Usuarios y permisos → Invitar a usuarios:**
   - escribe el correo de la cuenta de servicio (`github-release@<proyecto>.iam.gserviceaccount.com`);
   - en **Permisos de la app → Musubi**, marca "Lanzar a producción, excluir dispositivos y usar Play App Signing" y "Lanzar versiones en pistas de prueba".
   - El permiso puede tardar unos minutos en aplicarse.
3. **GitHub → musubi-app → Settings → Environments → `google-play`:**
   - rama permitida: `main`;
   - secretos:

     | Secreto | Valor |
     |---|---|
     | `PLAY_UPLOAD_KEYSTORE_B64` | `musubi-upload.jks` en base64 (`[Convert]::ToBase64String([IO.File]::ReadAllBytes("$env:USERPROFILE\.musubi-play\musubi-upload.jks"))`) |
     | `PLAY_UPLOAD_KEYSTORE_PASSWORD` | La de `contrasena-llave-subida.txt` |
     | `PLAY_UPLOAD_KEY_ALIAS` | `upload` |
     | `PLAY_UPLOAD_KEY_PASSWORD` | La misma de `contrasena-llave-subida.txt` (PKCS12 usa una sola) |
     | `PLAY_SERVICE_ACCOUNT_JSON` | El contenido completo del JSON de la cuenta de servicio |
     | `FIREBASE_CRASHLYTICS_SA_JSON` (opcional, SCRUM-125) | El JSON de una cuenta de servicio del proyecto de Firebase `musubi-2a78e` con el rol **Firebase Crashlytics Admin**, solo para subir los símbolos. Créala en Google Cloud → IAM → Cuentas de servicio (proyecto de Firebase), descarga su llave JSON y guárdala con `gh secret set FIREBASE_CRASHLYTICS_SA_JSON --env google-play < llave.json`; luego borra el archivo |

**Cuenta de servicio creada:** `github-release@sodium-cat-513606-s7.iam.gserviceaccount.com` (proyecto `sodium-cat-513606-s7`). Su llave JSON solo vive en el secreto `PLAY_SERVICE_ACCOUNT_JSON`. Si una llave se expone (por ejemplo, pegada en un chat), bórrala en Google Cloud → Cuentas de servicio → Claves y crea otra.

### Publicar una versión

1. Sube `version` en `pubspec.yaml`. El `+N` es el versionCode de Play y debe ser mayor que el último subido.
2. Agrega su fila en `docs/versionado.md` y actualiza `whatsnew/whatsnew-es-419`.
3. Fusiona a `main`. Si la versión depende de cambios en la API, **despliega antes la API** (`infra-up` en musubi-api).
4. **Actions → release-play → Run workflow:**
   - pista `alpha` (prueba cerrada), `internal` o `production`;
   - estado `completed`.
5. Google revisa la versión (de minutos a horas) y la publica en esa pista.

**Pistas:** `alpha` es el id de la prueba cerrada predeterminada de Play Console. Si creaste otra con un nombre propio, su id es ese nombre.

### Probar la reseña de la app (HU-67)

La In-App Review **no aparece** con `flutter run` ni en un APK instalado a mano: Google solo la muestra en una versión instalada desde una pista de Play (interna o cerrada) y con la cuenta en la lista de testers. Si la cuota de Google la omite, la app sigue sin avisar; el aviso se puede volver a intentar después de 90 días.
