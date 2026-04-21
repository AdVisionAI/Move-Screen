const logBox = document.getElementById('output-log');
const btnAnalyze = document.getElementById('btn-analyze');
const btnRescue = document.getElementById('btn-rescue');
const btnDriver = document.getElementById('btn-driver');
const btnAoa = document.getElementById('btn-aoa');

function log(msg) {
  const line = document.createElement('div');
  line.textContent = `> ${msg}`;
  logBox.appendChild(line);
  logBox.scrollTop = logBox.scrollHeight;
}

window.api.onCommandResult((result) => {
  if(result.success) {
    let out = result.output.trim();
    if (out.includes("List of devices attached")) {
      let lines = out.split("\n").filter(line => line.trim().length > 0 && !line.includes("List of"));
      if (lines.length > 0 && lines[0].includes("device")) {
        log(`Dispositivo detectado: ${lines[0]}`);
        btnRescue.disabled = false;
        btnRescue.classList.remove('btn-disabled');
      } else {
        log("No se detectaron dispositivos autorizados.");
        btnRescue.disabled = true;
        btnRescue.classList.add('btn-disabled');
      }
    } else {
      log(`Éxito: ${out}`);
    }
  } else {
    log(`Error: ${result.error}`);
  }
});

btnAnalyze.addEventListener('click', () => {
  log("Analizando dispositivos ADB conectados...");
  window.api.runCommand('adb', ['devices']);
});

btnRescue.addEventListener('click', () => {
  log("Iniciando visualización y control total...");
  // Comando scrcpy default muestra video e inyecta toques USB estándar
  window.api.runCommand('scrcpy', []);
});

btnAoa.addEventListener('click', () => {
  log("Iniciando inyección de hardware AOA (Modo OTG ciego)...");
  // Scrcpy en modo OTG no requiere ADB, emula mouse/teclado hardcodeado.
  window.api.runCommand('scrcpy', ['--otg']);
});

btnDriver.addEventListener('click', () => {
  log("Obteniendo herramienta de inyección de controlador automático...");
  window.api.runCommand('install-driver', []);
});
