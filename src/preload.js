const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('clawjesus', {
  runScript: (scriptName) => ipcRenderer.invoke('run-script', scriptName),
  isFirstRun: () => ipcRenderer.invoke('is-first-run'),
  markLaunched: () => ipcRenderer.invoke('mark-launched'),
  onScriptOutput: (cb) => ipcRenderer.on('script-output', (_, data) => cb(data)),
  removeOutputListener: () => ipcRenderer.removeAllListeners('script-output')
});
