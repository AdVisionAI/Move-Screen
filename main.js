const { app, BrowserWindow, ipcMain, shell } = require('electron');
const { exec } = require('child_process');
const path = require('path');

let mainWindow;

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 480,
    height: 700,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
    },
    title: "Move Screen",
    icon: path.join(__dirname, 'assets', 'icon.ico'),
    autoHideMenuBar: true,
  });

  mainWindow.loadFile('index.html');
}

app.whenReady().then(() => {
  createWindow();

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});

// IPC Communications para el Wrapper ADB
const binPath = app.isPackaged 
  ? path.join(process.resourcesPath, 'app.asar.unpacked', 'bin', 'scrcpy-win64-v3.0')
  : path.join(__dirname, 'bin', 'scrcpy-win64-v3.0');

ipcMain.on('run-command', (event, command, args) => {
  if (command === 'install-driver') {
    event.reply('command-result', { 
      success: true, 
      output: "Abriendo descarga. Ejecuta Zadig una vez se descargue, ve a 'Options->List All Devices', selecciona el teléfono y presiona 'Replace Driver' con WinUSB.", 
      error: null 
    });
    shell.openExternal('https://github.com/pbatard/libwdi/releases/download/v1.5.1/zadig-2.9.exe');
    return;
  }

  let executable = command;
  if(command === 'adb' || command === 'scrcpy') {
    executable = path.join(binPath, `${command}.exe`);
  }
  
  const fullCommand = `"${executable}" ${args.join(' ')}`;
  console.log(`Ejecutando: ${fullCommand}`);
  
  exec(fullCommand, (error, stdout, stderr) => {
    let result = { 
      success: !error, 
      output: stdout, 
      error: error ? error.message || stderr : null 
    };
    event.reply('command-result', result);
  });
});
