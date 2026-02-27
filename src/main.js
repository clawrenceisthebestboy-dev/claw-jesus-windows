const { app, BrowserWindow, ipcMain } = require('electron');
const path = require('path');
const { spawn } = require('child_process');
const Store = require('electron-store');

const store = new Store();

function createWindow() {
  const win = new BrowserWindow({
    width: 720,
    height: 520,
    minWidth: 720,
    minHeight: 520,
    backgroundColor: '#111111',
    titleBarStyle: 'hidden',
    titleBarOverlay: {
      color: '#111111',
      symbolColor: '#D4A017',
      height: 32
    },
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true,
      preload: path.join(__dirname, 'preload.js')
    },
    icon: path.join(__dirname, '../assets/icon.png')
  });

  win.loadFile(path.join(__dirname, 'index.html'));
}

// Run a PowerShell script and stream output
ipcMain.handle('run-script', async (event, scriptName) => {
  return new Promise((resolve) => {
    const scriptPath = path.join(__dirname, '../scripts', scriptName);
    const proc = spawn('powershell.exe', ['-ExecutionPolicy', 'Bypass', '-File', scriptPath]);

    proc.stdout.on('data', (data) => {
      event.sender.send('script-output', data.toString());
    });
    proc.stderr.on('data', (data) => {
      event.sender.send('script-output', data.toString());
    });
    proc.on('close', (code) => {
      resolve(code);
    });
  });
});

ipcMain.handle('is-first-run', () => {
  return !store.get('hasLaunched', false);
});

ipcMain.handle('mark-launched', () => {
  store.set('hasLaunched', true);
});

app.whenReady().then(createWindow);
app.on('window-all-closed', () => { if (process.platform !== 'darwin') app.quit(); });
