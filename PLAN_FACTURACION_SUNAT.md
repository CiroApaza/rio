# 🏗️ Plan Maestro v2: Facturación Electrónica SUNAT — 100% PROPIO (Sin Nubefact)

**Decisión confirmada:** No usamos Nubefact ni ningún tercero. Lo construimos todo nosotros con herramientas gratuitas y open source, directo a SUNAT.

---

## ✅ TU HOSTING — PERFECTO PARA ESTO

Tu Plan Hosting Corporativo de hosting-ssd.com tiene **todo lo que necesitamos**:

| Recurso | Lo que tienes | Lo que necesitamos | ¿Cumple? |
|---------|-------------|-------------------|----------|
| PHP | v4.x – v8.x | PHP 8.x | ✅ |
| MySQL | v8 | MySQL 8 | ✅ |
| Node.js | Sí | Opcional | ✅ |
| RAM | 6 GB | Suficiente de sobra | ✅ |
| CPU | 2 CPU | Suficiente | ✅ |
| SSL | Gratis incluido | Obligatorio para HTTPS | ✅ |
| SSH | Acceso SSH | Para instalar Composer y Greenter | ✅ |
| cPanel | Multi Estilo | Para administrar la BD y archivos | ✅ |
| LiteSpeed | Sí | Servidor web rápido | ✅ |
| Frameworks | Laravel, Angular | Usaremos PHP puro o Laravel | ✅ |
| Backups | JetBackups automáticos | Respaldo de facturas | ✅ |

> **Conclusión:** No necesitas gastar un sol más. Tu hosting es más que suficiente para montar tu propio facturador electrónico.

---

## 🔧 LA HERRAMIENTA CLAVE: GREENTER (Open Source, Gratis)

En vez de Nubefact, usaremos **Greenter** — una librería PHP open source (código abierto, gratuita) creada especialmente para la facturación electrónica SUNAT:

| Característica | Detalle |
|---------------|---------|
| **¿Qué es?** | Librería PHP que genera XML, firma con tu certificado y envía directo a SUNAT |
| **Costo** | S/ 0.00 — Es gratis, código abierto |
| **Repositorio** | github.com/thegreenter/greenter |
| **Documentación** | greenter.dev |
| **Estándar** | UBL 2.1 (el que exige SUNAT) |
| **Firma digital** | Sí, usa tu archivo .pfx/.p12 directo |
| **Envío a SUNAT** | Directo por SOAP (sin intermediarios) |
| **Respuesta CDR** | Sí, recibe y procesa la respuesta de SUNAT |
| **Mantenimiento** | Comunidad activa, se actualiza con los cambios de SUNAT |

### ¿Cómo funciona internamente?

```
TU APP FLUTTER
      │
      ▼
TU HOSTING (PHP + Greenter + MySQL)
      │
      ├── 1. Recibe los datos de la venta desde la app
      ├── 2. Arma el XML en formato UBL 2.1
      ├── 3. Firma el XML con tu certificado digital (.pfx)
      ├── 4. Comprime en ZIP y codifica en Base64
      ├── 5. Envía directamente a SUNAT por SOAP
      ├── 6. Recibe la CDR (respuesta de SUNAT: "aceptado" o "rechazado")
      ├── 7. Genera el PDF profesional del comprobante
      ├── 8. Guarda todo en MySQL (XML, CDR, PDF, datos)
      └── 9. Devuelve el PDF a la app para el cliente
```

### Endpoints de SUNAT (donde va a conectar tu servidor)

| Servicio | Ambiente | URL |
|----------|---------|-----|
| Facturas/Boletas | **BETA (pruebas)** | `https://e-beta.sunat.gob.pe/ol-ti-itcpfegem-beta/billService?wsdl` |
| Facturas/Boletas | **PRODUCCIÓN (real)** | `https://e-factura.sunat.gob.pe/ol-ti-itcpfegem/billService?wsdl` |

---

## 🔄 EL FLUJO COMPLETO DE VENTA (versión final)

```
CLIENTE ENTRA A LA TIENDA
         │
         ▼
Vendedor abre app Rio → Selecciona "WallPanel"
         │
         ▼
Ingresa medidas: 4m ancho × 2.70m alto
         │
         ▼
Calculadora muestra:
  ✦ 12 unidades de WallPanel
  ✦ 8 perfiles de aluminio
  ✦ 1 caja de silicona
  ✦ Total estimado con precios del almacén
         │
         ▼
┌─────────────────────────────────────┐
│  EL CLIENTE DICE: "SÍ, LO LLEVO"   │
│                                      │
│  ¿Qué documento desea?              │
│                                      │
│  📄 COTIZACIÓN    (proforma, NO va   │
│                    a SUNAT)          │
│                                      │
│  🧾 BOLETA        (consumidor final, │
│                    DNI o sin doc)     │
│                                      │
│  📋 FACTURA       (empresa, con RUC) │
│                                      │
└─────────────────────────────────────┘
         │
         ▼
CASO: BOLETA o FACTURA
  1. Vendedor ingresa DNI o RUC del cliente
  2. La app consulta stock en tiempo real → ¿HAY suficiente? 
     → SI: Continúa
     → NO: Avisa "Solo hay 8 unidades, faltan 4"
  3. Confirma productos, cantidades y precios
  4. Muestra subtotal + IGV 18% + TOTAL
  5. Toca "EMITIR DOCUMENTO"
         │
         ▼
LA APP ENVÍA DATOS A TU HOSTING
         │
         ▼
TU SERVIDOR (Greenter):
  → Genera XML UBL 2.1
  → Firma con tu certificado digital
  → Envía a SUNAT (SOAP directo)
  → SUNAT responde: "ACEPTADO ✅"
  → Genera PDF profesional (con logo Rio)
  → Descuenta del almacén automáticamente
  → Guarda todo en tu base de datos
  → Devuelve PDF a la app
         │
         ▼
VENDEDOR:
  → Ve el PDF en la pantalla
  → Lo comparte por WhatsApp al cliente
  → La cajera cobra
  → LISTO ✅
```

---

## 📦 FASES DE IMPLEMENTACIÓN (Actualizado)

---

### ═══════════════════════════════════════════════
### FASE 0: PREPARACIÓN ADMINISTRATIVA (SUNAT)
### Sin tocar código — 1 a 2 días — Lo haces TÚ
### ═══════════════════════════════════════════════

Estas son cosas que solo tú puedes hacer desde tu computadora con tu Clave SOL:

**Paso 0.1 — Verificar habilitación como emisor electrónico**
- Entra a sunat.gob.pe → SUNAT Operaciones en Línea (SOL)
- Ve a: Empresas → Comprobantes de Pago → SEE desde los sistemas del contribuyente
- Si no estás habilitado, solicítalo ahí mismo (es inmediato)

**Paso 0.2 — Verificar/Registrar series de comprobantes**
- En SOL: Comprobantes de Pago → Series CPE
- Necesitas tener creadas:
  - Serie **F001** → Para facturas electrónicas
  - Serie **B001** → Para boletas electrónicas
- Si no existen, las creas ahí mismo

**Paso 0.3 — Crear un USUARIO SECUNDARIO en SUNAT**
- En SOL: Opciones de usuario → Gestión de Usuarios Secundarios
- Crea un usuario nuevo (ejemplo: `APIRIO`)
- Dale permiso para: "SEE desde los sistemas del contribuyente"
- Este usuario se usa para el envío automático (por seguridad, nunca se usa el usuario principal)

**Paso 0.4 — Tener listo tu Certificado Digital**
- Localiza tu archivo `.pfx` o `.p12` en tu computadora
- Recuerda la contraseña que le pusiste al descargarlo
- Lo vamos a subir a tu hosting en una carpeta segura

**Paso 0.5 — Confirmar tu régimen tributario**
- Si estás en RUS → NO puedes emitir facturas (solo boletas)
- Si estás en MYPE Tributario, Régimen Especial o General → Puedes emitir factura y boleta

> **IMPORTANTE — Necesito que me confirmes:**
> 1. ¿Ya hiciste los pasos 0.1, 0.2 y 0.3? ¿O necesitas ayuda para ubicar dónde están esas opciones en SOL?
> 2. ¿Tienes a la mano tu archivo del certificado digital (.pfx o .p12)?
> 3. ¿En qué régimen tributario estás?
> 4. ¿Cuántos documentos al mes emitirías aproximadamente?

---

### ═══════════════════════════════════════════════
### FASE 1: MONTAR EL BACKEND EN TU HOSTING
### 5 a 7 días de desarrollo — Lo hacemos JUNTOS
### ═══════════════════════════════════════════════

**¿Qué vamos a instalar en tu hosting?**

Vamos a crear un mini-sistema web (API) dentro de tu hosting que funciona como el "cerebro" de la facturación:

**1.1 — Estructura del proyecto en tu hosting**

```
tudominio.com/
├── public_html/           ← Tu página web actual
└── facturador/            ← NUEVO: nuestro sistema
    ├── api/               ← Endpoints que la app consume
    │   ├── emitir.php     ← Emitir boleta/factura
    │   ├── productos.php  ← Catálogo con precios y stock
    │   ├── stock.php      ← Consultar/actualizar inventario
    │   ├── historial.php  ← Comprobantes emitidos
    │   └── importacion.php ← Registrar entrada de mercadería
    ├── cert/              ← Tu certificado digital (protegido)
    ├── comprobantes/      ← XMLs y PDFs generados
    ├── vendor/            ← Greenter instalado via Composer
    └── config.php         ← Configuración (RUC, series, etc.)
```

**1.2 — Base de datos MySQL (tablas principales)**

| Tabla | Para qué sirve |
|-------|----------------|
| `productos` | Tus ~40 productos: nombre, precio sin IGV, precio con IGV, unidad, stock actual, stock mínimo |
| `ventas` | Cada venta: fecha, cliente, vendedor, tipo documento, serie-número, subtotal, IGV, total |
| `venta_items` | Detalle de cada venta: producto, cantidad, precio unitario, subtotal |
| `comprobantes` | El comprobante emitido: tipo, serie, número, XML, CDR, PDF, estado SUNAT, hash |
| `clientes` | Datos de clientes frecuentes: nombre, DNI/RUC, dirección |
| `movimientos_stock` | Entradas (importación) y salidas (venta) con fecha y cantidad |
| `importaciones` | Factura de proveedor: número, proveedor, fecha, lista de productos |

**1.3 — La API que va a consumir la app Flutter**

| Método | Endpoint | ¿Qué hace? |
|--------|----------|-------------|
| GET | `/api/productos.php` | Devuelve la lista de productos con precios y stock disponible |
| POST | `/api/emitir.php` | Recibe datos de la venta, genera XML, firma, envía a SUNAT, devuelve PDF |
| GET | `/api/historial.php` | Lista de comprobantes emitidos (con filtros de fecha) |
| POST | `/api/importacion.php` | Registra entrada de mercadería (suma al stock) |
| GET | `/api/stock.php` | Estado actual del inventario |
| POST | `/api/cotizacion.php` | Genera cotización/proforma (PDF sin SUNAT) |

**1.4 — Integración con SUNAT via Greenter**

El flujo técnico dentro de `emitir.php`:
1. Recibe JSON de la app con: tipo (boleta/factura), datos cliente, lista de productos
2. Valida que haya stock suficiente
3. Crea el objeto `Invoice` de Greenter con todos los datos
4. Greenter genera el XML UBL 2.1 automáticamente
5. Greenter firma el XML con tu certificado .pfx
6. Greenter comprime en ZIP, codifica en Base64
7. Greenter envía por SOAP a SUNAT
8. SUNAT responde con CDR (Constancia de Recepción)
9. Se genera el PDF con formato profesional (logo Rio, datos empresa)
10. Se guarda todo en MySQL
11. Se descuenta del stock
12. Se devuelve el PDF a la app

---

### ═══════════════════════════════════════════════
### FASE 2: MÓDULO DE ALMACÉN E INVENTARIO
### 3 a 4 días de desarrollo
### ═══════════════════════════════════════════════

**2.1 — Catálogo de Productos (tus ~40 productos)**

Para cada producto se registra:
- Código interno (ej: `RIO-WP-001`)
- Nombre (ej: "WallPanel Decorativo Blanco")
- Categoría (Baldosas, PVC, WallPanel, etc.)
- Precio sin IGV
- Precio con IGV (se calcula automáticamente: precio × 1.18)
- Unidad de medida (m², unidad, plancha, paquete, caja)
- Stock actual
- Stock mínimo (para alertas)

**2.2 — Entrada de mercadería (Importaciones / Compras)**

Cuando llega una importación o compra de proveedor:
- Pantalla en la app: "📦 REGISTRAR ENTRADA"
- Campos: Proveedor, Nº Factura de compra, Fecha
- Lista de productos con la cantidad que llegó
- Al guardar → Se SUMA al stock de cada producto
- Se guarda registro para contabilidad

**2.3 — Salida automática (por cada venta)**

- Cada vez que se emite una boleta o factura → Se RESTA del stock automáticamente
- Si no hay stock suficiente → La app bloquea la emisión y avisa

**2.4 — Panel de stock**

- Lista de todos los productos con su stock actual
- Los que están debajo del mínimo aparecen en ROJO
- Historial de movimientos por producto (quién vendió qué, cuándo llegó más)

---

### ═══════════════════════════════════════════════
### FASE 3: NUEVAS PANTALLAS EN LA APP FLUTTER
### 7 a 10 días de desarrollo
### ═══════════════════════════════════════════════

**3.1 — Nueva carpeta:** `lib/facturacion/`

Archivos que vamos a crear:

| Archivo | Función |
|---------|---------|
| `facturacion_service.dart` | Comunicación HTTP con tu API del hosting |
| `emitir_documento_screen.dart` | Pantalla principal: elegir Cotización/Boleta/Factura |
| `datos_cliente_screen.dart` | Formulario para DNI/RUC del cliente |
| `confirmar_venta_screen.dart` | Resumen con subtotal, IGV y total antes de emitir |
| `documento_emitido_screen.dart` | Muestra el PDF y opciones (WhatsApp, email, imprimir) |
| `historial_documentos_screen.dart` | Lista de todos los comprobantes emitidos |
| `almacen_screen.dart` | Vista del inventario con filtros |
| `registrar_entrada_screen.dart` | Registrar importación/compra |
| `catalogo_productos_screen.dart` | Administrar precios de los ~40 productos |

**3.2 — Modificación del flujo de calculadoras actuales**

Cada calculadora (Baldosas, WallPanel, PVC, etc.) va a tener un nuevo botón al final del resultado:

```
╔══════════════════════════════════╗
║   RESULTADO DEL CÁLCULO          ║
║                                  ║
║   12 unidades de WallPanel       ║
║   8 perfiles de aluminio         ║
║   1 caja de silicona             ║
║                                  ║
║   ┌────────────────────────────┐ ║
║   │  📄 GENERAR DOCUMENTO      │ ║
║   │  (Cotización/Boleta/Factura)│ ║
║   └────────────────────────────┘ ║
╚══════════════════════════════════╝
```

Al tocar "GENERAR DOCUMENTO" pasa los productos calculados a la pantalla de emisión.

**3.3 — Nuevo acceso en el menú principal**

En la home de Rio o en el menú de perfil, agregar:
- 📦 **Almacén** → Ver stock, registrar entradas
- 📋 **Facturador** → Emitir directamente (sin pasar por calculadora)
- 📁 **Historial** → Todos los documentos emitidos

---

### ═══════════════════════════════════════════════
### FASE 4: SINCRONIZACIÓN APP ↔ HOSTING
### 2 a 3 días de desarrollo
### ═══════════════════════════════════════════════

**4.1 — ¿Qué se guarda en tu hosting?**
- Todos los XMLs firmados
- Todas las CDR de SUNAT
- Todos los PDFs generados
- Historial completo de ventas
- Movimientos de inventario
- Datos de clientes

**4.2 — ¿Qué pasa si no hay internet?**
- La app guarda la venta localmente
- Cuando vuelve el internet, sincroniza automáticamente
- Se emite el comprobante desde el servidor en ese momento
- La fecha del comprobante es la fecha de la venta (no la de emisión)

**4.3 — Panel web (opcional pero recomendado)**
- En tu hosting, crear una página web simple: `riodecoration.com/facturador`
- Desde ahí puedes ver tus ventas, reimprimir PDFs, consultar stock
- Funciona como respaldo si la app no está disponible

---

### ═══════════════════════════════════════════════
### FASE 5: PRUEBAS Y PRODUCCIÓN
### 3 a 5 días
### ═══════════════════════════════════════════════

**5.1 — Pruebas en ambiente BETA de SUNAT**
- Primero conectamos todo al endpoint BETA de SUNAT
- Se emiten facturas y boletas de prueba (no tienen validez legal)
- Se verifica que el XML sea correcto, la firma válida o rechazada y la CDR aceptada

**5.2 — Cambio a PRODUCCIÓN**
- Solo se cambia la URL del endpoint a producción
- Se emite la primera boleta real
- Se verifica en el Portal de SUNAT que aparezca el comprobante

**5.3 — Capacitación**
- Enseñar al vendedor a usar la app para facturar
- Enseñar al encargado a registrar importaciones
- Procedimiento de contingencia si falla el internet

---

## ⏱️ RESUMEN DE TIEMPOS Y COSTOS

### Tiempos:

| Fase | Descripción | Tiempo |
|------|-------------|--------|
| 0 | Trámites SUNAT (tú) | 1-2 días |
| 1 | Backend en hosting (Greenter + MySQL + API) | 5-7 días |
| 2 | Módulo de almacén | 3-4 días |
| 3 | Pantallas Flutter | 7-10 días |
| 4 | Sincronización | 2-3 días |
| 5 | Pruebas y producción | 3-5 días |
| **TOTAL** | **Sistema completo** | **~21-31 días** |

### Costos:

| Concepto | Costo |
|----------|-------|
| Greenter (librería PHP) | **S/ 0** (open source) |
| PHP, MySQL (tu hosting) | **S/ 0** (ya lo tienes) |
| Certificado Digital SUNAT | **S/ 0** (ya lo tienes) |
| Nubefact u otro PSE | **S/ 0** (NO lo usamos) |
| Envío a SUNAT | **S/ 0** (es gratis, SUNAT no cobra) |
| **TOTAL ADICIONAL** | **S/ 0.00** |

---

## ❓ LO QUE NECESITO QUE ME CONFIRMES PARA ARRANCAR

> **IMPORTANTE — Solo necesito estas respuestas y arrancamos con la Fase 1.**

1. ¿Tu archivo del certificado digital es `.pfx` o `.p12`? ¿Tienes la contraseña a la mano?
2. ¿En qué régimen tributario estás? (MYPE Tributario / Régimen Especial / Régimen General)
3. ¿Los precios de tus productos ya incluyen IGV o están sin IGV?
4. ¿Tienes acceso al cPanel de tu hosting? ¿Puedes entrar por SSH?
5. ¿Tu dominio actual es riodecoration.com? ¿Lo usamos para la API del facturador?
6. ¿Cuántos vendedores van a usar la app para facturar al mismo tiempo?
7. ¿Quieres que la app funcione sin internet (modo offline) o siempre tendrá conexión?

---

> **SIGUIENTE PASO:** Mientras tú haces la Fase 0 (verificar en SUNAT y crear el usuario secundario APIRIO), yo puedo empezar a preparar la estructura de la base de datos MySQL y la API PHP con Greenter. Así vamos en paralelo y no perdemos tiempo.
