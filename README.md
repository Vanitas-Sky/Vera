# Vera — Sistema Integral de Gestión Financiera, Fiscal y Nómina para PyMEs

**Vera** es una plataforma empresarial multi-tenant diseñada para automatizar la operación contable, fiscal y administrativa de pequeñas y medianas empresas en México. Combina una aplicación web principal, una API RESTful para cliente móvil (*Vera Pocket*) y un consultor financiero asistido por Inteligencia Artificial (**Vera AI**) con inyección de contexto en tiempo real y controles estrictos de seguridad.

🌐 **Demo en vivo:** [https://vera.sarl](https://vera.sarl)

---

## ✨ Capacidades Principales

* **Bóveda y Validación CFDI 4.0:** Carga individual y masiva (`.xml` / `.zip`), extracción automática de conceptos, validación estructural de RFC y auditoría de deducibilidad mediante semáforo fiscal (🟢 Deducible, 🟡 Riesgo / Materialidad Art. 69-B CFF, 🔴 No Deducible Art. 28 LISR).
* **Consultor Fiscal y Financiero con IA (Vera AI):** Agente conversacional con enrutamiento dinámico por intención (auditoría de egresos, dictamen unitario por UUID, nómina, gastos fijos y balance mensual) conectado a datos reales de la empresa en sesión.
* **Control de Nómina y Capital Humano:** Gestión de expedientes laborales, períodos de pago, cálculo de retenciones (ISR, IMSS obrero/patronal) e inversión acumulada por colaborador.
* **Tesorería, OpEx y Conciliación Bancaria:** Seguimiento de contratos recurrentes (rentas y servicios) e importación de estados de cuenta bancarios (`.csv` / `.xlsx`) para cruce automático contra comprobantes fiscales.
* **Gobernanza Multi-Empresa y Roles:** Aislamiento de datos por organización con acceso diferenciado para **Administradores / Contadores** y **Auditores Externos** (modo fiscalizador de solo lectura).
* **Ecosistema Web + Móvil:** API REST v1 autenticada para consulta ejecutiva en dispositivos Android (*Vera Pocket*) con adaptación automática de formato para pantallas móviles.

---

## 🏗️ Arquitectura y Stack Tecnológico

| Capa | Tecnologías | Propósito |
| :--- | :--- | :--- |
| **Backend & Core** | PHP 8.2+, Laravel 10, Eloquent ORM | Lógica de negocio multi-tenant, enrutadores de contexto y servicios de auditoría fiscal. |
| **Base de Datos** | MySQL / MariaDB | Persistencia relacional de empresas, comprobantes CFDI, nóminas, gastos fijos y movimientos bancarios. |
| **Frontend Web** | Blade, Tailwind CSS, Alpine.js, Bootstrap | Interfaz administrativa responsiva en modo oscuro e integración de visualización ejecutiva. |
| **API & Móvil** | Laravel Sanctum / REST API v1, Android (Kotlin / Jetpack Compose) | Endpoints seguros para consulta financiera y chat ejecutivo desde *Vera Pocket*. |
| **Agente de IA** | Anthropic Claude API (Sonnet) | Procesamiento de lenguaje natural con pre-cálculo determinista en PHP para evitar alucinaciones matemáticas. |

---

## 🛡️ Seguridad y Cumplimiento

* **Defensa en profundidad contra Prompt Injection:**
  * Detección temprana mediante expresiones regulares contra intentos de *jailbreak*, cambio de rol o sondeo de infraestructura.
  * Sanitización de datos no confiables provenientes de archivos CFDI XML externos (*Indirect Prompt Injection*).
  * Aislamiento de historial y encapsulamiento de consultas mediante delimitadores XML (`<consulta_usuario>`).
* **Cálculos Deterministas:** Las sumatorias fiscales, retenciones y semáforos de deducibilidad se calculan previamente en el servidor antes de pasar al modelo de lenguaje.
* **Cumplimiento Legal (LFPDPPP):** Aviso de Privacidad Integral, Términos de Servicio SaaS y política de mínimo privilegio en permisos móviles.

---

## ⚙️ Instalación y Despliegue Local

1. **Clonar el repositorio e instalar dependencias:**
   ```bash
   git clone [https://github.com/Vanitas-Sky/Vera.git](https://github.com/Vanitas-Sky/Vera.git)
   cd Vera
   composer install
   npm install && npm run build

2. Equipo de Desarrollo

José Alberto Gómez Vázquez — Desarrollador Principal (Arquitectura Backend, Motor CFDI, Integración Vera AI y API)

Sergio Armando López Hernández — Colaborador de Desarrollo y Pruebas

Jesús Efren Espinoza Perez — Colaboradora de Desarrollo y Pruebas
