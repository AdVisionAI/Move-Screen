# Documento Oficial de Proyecto: Screen Rescue Software

## 1. Visión General del Proyecto
Crear una solución comercial que permita a usuarios y técnicos acceder, controlar y respaldar datos de dispositivos Android (especialmente marcas con altas restricciones de seguridad como Xiaomi, POCO, Oppo) que tienen la pantalla rota y el digitalizador táctil inservible. La clave del proyecto es evadir los bloqueos de inyección de toques de software mediante inyección de hardware simulado (Protocolo AOA).

## 2. Arquitectura del Software (El Wrapper B2C/B2B)
El usuario final no interactuará con consolas, IPs, ni comandos ADB. Se desarrollará un software de escritorio (Windows/Mac) que automatice la orquestación de herramientas de bajo nivel mediante una interfaz gráfica limpia e intuitiva.

### Tecnologías Sugeridas:
* **Frontend/UI:** C# (.NET / WPF) - Ideal por su integración nativa en Windows; alternativamente Python (PyQt/Tkinter) o Electron (JS).
* **Backend (Core):** El programa actuará como un "wrapper" que ejecute silenciosamente los binarios de `adb` y `scrcpy` en segundo plano.

### Flujo Técnico Automatizado:
1. **Detección Inicial:** Escaneo automático del dispositivo conectado por USB.
2. **Extracción de IP:** Ejecución de `adb shell ip route` para recuperar la IP local silenciosamente.
3. **Cambio de Modo:** Transición del daemon ADB al modo inalámbrico (`adb tcpip 5555`).
4. **Liberación de Interfaz:** Cierre del servidor ADB local (`adb kill-server`) para que Windows libere el bloqueo de exclusividad del puerto USB.
5. **Apropiación de Hardware:** Lanzamiento del inyector por protocolo AOA (`scrcpy --keyboard=aoa --mouse=aoa` o modo `--otg`) en segundo plano.
6. **Reconexión de Video:** Conexión del ADB vía red local (`adb connect [IP]`).
7. **Proyección Final:** Lanzamiento del visor de video integrado en el software para interactuar en tiempo real.

## 3. Modelos de Monetización

### Modelo A: "Done For You" - Servicio Remoto Experto (Corto Plazo / Capitalización Rápida)
* **Concepto:** Vender el rescate como un servicio 1 a 1. Muchos usuarios no confían en software de terceros, prefieren que "un experto lo haga".
* **Ejecución:** A través de herramientas de escritorio remoto (AnyDesk / TeamViewer), ejecutas el proceso en la computadora del cliente en 5 minutos.
* **Pricing Sugerido:** $20 a $40 USD por dispositivo rescatado. Si rescatas accesos a cuentas financieras o billeteras crypto, puedes cobrar un porcentaje.
* **Captación de Clientes:** Plataformas de freelancers (Fiverr, Upwork), MercadoLibre, grupos de Facebook de soporte Xiaomi/Android, y foros técnicos (XDA).

### Modelo B: "Do It Yourself" - Software Freemium / Licenciamiento (Largo Plazo / Ingreso Pasivo)
* **Concepto:** Empaquetar tu código y vender licencias para uso personal (usuarios comunes) o comercial (tiendas de reparación celular).
* **Estrategia Freemium:**
    * **Tier Gratuito (Demo):** El software detecta el móvil y muestra un espejo de la pantalla por solo 1 minuto sin posibilidad de hacer clic. Esto demuestra al cliente potencial que *SÍ* se pueden ver sus datos, empujando emocionalmente a la compra.
    * **Tier Premium (Licencia $15 - $30 USD):** Desbloquea la inyección de toques por hardware (para meter el PIN y usar el celular) y tiempo de sesión ilimitado.
* **Consideraciones Legales Open Source:** ADB y Scrcpy usan licencias Apache/GPL. Tu software comercial está vendiendo **tu interfaz gráfica y tu automatización** (el "wrapper"). Es legal siempre y cuando incluyas los textos de atribución correspondientes y no intentes reclamar la autoría del protocolo Scrcpy.

## 4. Limitaciones Técnicas y Casos Especiales

### A. Dispositivos Apagados (Sin Botones Físicos)
Si el dispositivo está apagado y los botones físicos están rotos, el software de capa de aplicación (OS) no puede conectarse. Sin embargo, existen técnicas de bajo nivel (Hardware/Bootloader):
* **Modo Fastboot:** Si al conectar el equipo a la PC (incluso apagado) este entra en modo Fastboot, se puede enviar el comando `fastboot reboot` desde la consola para forzar el arranque del sistema operativo sin necesidad del botón físico.
* **Modo EDL (Emergency Download Mode):** En procesadores Snapdragon, es un puerto de emergencia a nivel de placa base. Requiere abrir el teléfono y hacer un "Test Point" (cortocircuito con pinzas). Permite extraer datos o flashear incluso si el equipo está totalmente "brickeado", pero los datos del usuario suelen estar encriptados. Escapa al alcance de un software de rescate común B2C.

### B. El Gran Obstáculo: Depuración USB Desactivada
El protocolo ADB (y por ende la transmisión de video a la PC) **requiere que la Depuración USB esté activa** y que la computadora haya sido "autorizada" previamente en el dispositivo.
* **Si ESTÁ activada:** El software funciona al 100%.
* **Si NO está activada:** El software no puede capturar el video. Las soluciones alternativas son:
    1. **Rescate Ciego + Monitor (MHL/HDMI):** La inyección de hardware (AOA o mouse físico) SÍ funciona sin depuración USB. El usuario puede conectar un Hub tipo C a HDMI para ver el teléfono en su TV/Monitor (compatible nativamente con Samsung DeX, Motorola ReadyFor, etc.) y usar un teclado USB para desbloquearlo. *(Nota: La mayoría de Xiaomi/POCO no soportan salida de video por USB-C).*
    2. **Navegación por Audio (TalkBack):** Forzar el encendido de TalkBack (pulsando botones de Volumen Arriba + Abajo por 3 segundos) y usar un teclado físico conectado por USB para escuchar lo que hay en pantalla, escribir el PIN a ciegas y navegar escuchando hasta hacer copias de seguridad en la nube o activar la depuración a ciegas.

## 5. Hoja de Ruta (Roadmap de Desarrollo)
- [ ] **Fase 1 (Prueba de Concepto y Backend):** Crear un script de Python o PowerShell que automatice los 7 pasos técnicos descritos, asegurando que los fallos (ej. no estar conectado al WiFi) devuelvan mensajes de error claros.
- [ ] **Fase 2 (Frontend y UX):** Construir la interfaz de usuario. Debe ser a prueba de tontos ("Plug and Play"). Solo dos botones: "Analizar Teléfono" y "Desbloquear/Rescatar".
- [ ] **Fase 3 (Empaquetado y Protección):** Implementar la lógica Freemium y un sistema de validación de claves/licencias de pago conectado a un servidor simple o Stripe.
- [ ] **Fase 4 (Lanzamiento Comercial):** Crear una Landing Page sencilla optimizada para SEO (ej. palabras clave: "Rescatar fotos Xiaomi pantalla rota", "AOA protocol tool", "Broken screen data recovery").
- [ ] **Fase 5 (Marketing):** Subir tutoriales a YouTube y TikTok mostrando cómo el software revive celulares inservibles, con enlaces directos a tu pasarela de compra.