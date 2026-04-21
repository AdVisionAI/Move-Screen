import subprocess
import time
import re
import sys

def run_command(command, wait=True):
    try:
        if wait:
            result = subprocess.run(command, shell=True, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
            return result.stdout.strip()
        else:
            process = subprocess.Popen(command, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
            return process
    except subprocess.CalledProcessError as e:
        print(f"Error al ejecutar '{command}':\n{e.stderr.strip()}")
        return None

def main():
    print("==================================================")
    print("   Screen Rescue - Flujo Técnico Automatizado     ")
    print("==================================================\n")

    # 1. Detección Inicial
    print("[1/7] Detectando dispositivo conectado por USB...")
    devices_output = run_command("adb devices")
    if not devices_output or devices_output.strip().endswith("List of devices attached"):
        print("❌ Error: No se detectó ningún dispositivo.")
        print("Asegúrate de que esté conectado por USB y con Depuración USB activa.")
        sys.exit(1)
    print("✅ Dispositivo detectado exitosamente.\n")

    # 2. Extracción de IP
    print("[2/7] Extrayendo IP local silenciosamente...")
    ip_route_output = run_command("adb shell ip route")
    if not ip_route_output:
        print("❌ Error: No se pudo obtener la ruta IP. ¿Está el dispositivo conectado a WiFi?")
        sys.exit(1)

    # Buscar patrón de IP (ej: src 192.168.1.X)
    ip_match = re.search(r"src (\d+\.\d+\.\d+\.\d+)", ip_route_output)
    if not ip_match:
        print("❌ Error: No se encontró una IP válida en la salida del comando.")
        print("Verifica la conexión WiFi del dispositivo.")
        sys.exit(1)

    device_ip = ip_match.group(1)
    print(f"✅ IP extraída: {device_ip}\n")

    # 3. Cambio de Modo
    print("[3/7] Cambiando daemon ADB al modo TCP/IP (puerto 5555)...")
    tcpip_output = run_command("adb tcpip 5555")
    if tcpip_output is None:
        print("❌ Error al cambiar al modo TCP/IP.")
        sys.exit(1)
    print("✅ Modo inalámbrico activado.")
    time.sleep(2) # Esperar a que el daemon se reinicie

    # 4. Liberación de Interfaz
    print("\n[4/7] Cerrando servidor ADB local para liberar exclusividad del puerto USB...")
    run_command("adb kill-server")
    print("✅ Servidor ADB detenido.")
    time.sleep(2)

    # 5. Apropiación de Hardware
    print("\n[5/7] Lanzando inyector por protocolo AOA (scrcpy --otg) en segundo plano...")
    # scrcpy modo OTG inyecta ratón y teclado por hardware sin requerir depuración para esta parte
    aoa_process = run_command("scrcpy --otg", wait=False)
    print("✅ Inyector AOA lanzado.")
    time.sleep(3) # Dar tiempo para que scrcpy tome el control del puerto USB

    # 6. Reconexión de Video
    print("\n[6/7] Reconectando ADB vía red local...")
    connect_output = run_command(f"adb connect {device_ip}:5555")
    if connect_output is None or "cannot connect" in connect_output.lower() or "failed to connect" in connect_output.lower():
        print(f"❌ Error: No se pudo conectar a la IP {device_ip}:5555.")
        print("Verifica que la PC y el celular estén en la misma red WiFi.")
        if aoa_process:
            aoa_process.terminate()
        sys.exit(1)
    print(f"✅ Conectado exitosamente a {device_ip}.\n")

    # 7. Proyección Final
    print("[7/7] Lanzando proyección de video integrada para interactuar en tiempo real...")
    print("⚠️  Se abrirá scrcpy. Cierra la ventana de scrcpy o presiona Ctrl+C aquí para finalizar.")
    try:
        # Aquí se lanza scrcpy apuntando a la IP para capturar el video.
        # Los controles táctiles pueden viajar por red o confiar en el inyector OTG.
        run_command(f"scrcpy -s {device_ip}:5555")
    except KeyboardInterrupt:
        print("\nProceso interrumpido por el usuario.")
    finally:
        print("\nLimpiando procesos y desconectando ADB...")
        if aoa_process:
            aoa_process.terminate()
        run_command("adb disconnect")
        print("=== Flujo Finalizado ===")

if __name__ == "__main__":
    main()