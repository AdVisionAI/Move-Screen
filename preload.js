const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('api', {
  runCommand: (command, args) => ipcRenderer.send('run-command', command, args),
  onCommandResult: (callback) => ipcRenderer.on('command-result', (event, result) => callback(result))
});
