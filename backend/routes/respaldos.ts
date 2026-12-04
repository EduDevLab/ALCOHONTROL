import { Router } from 'express';
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const respaldosRouter = Router();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const BIN_DIR = path.resolve(__dirname, '../../bin');
const RESPALDO_EXE = path.join(BIN_DIR, 'respaldoSQL.exe');

respaldosRouter.post('/respaldos/abrir', (_req, res) => {
  if (!fs.existsSync(RESPALDO_EXE)) {
    res.status(404).json({
      ok: false,
      error: 'No se encontró el binario bin/respaldoSQL.exe.',
    });
    return;
  }

  let settled = false;
  let stderrOutput = '';

  const child = spawn(RESPALDO_EXE, [], {
    cwd: BIN_DIR,
    detached: true,
    windowsHide: false,
    stdio: ['ignore', 'ignore', 'pipe'],
  });

  child.stderr?.on('data', (chunk: Buffer) => {
    stderrOutput += chunk.toString('utf-8');
  });

  const finish = (status: number, body: Record<string, unknown>) => {
    if (settled) return;
    settled = true;
    clearTimeout(timer);
    res.status(status).json(body);
  };

  child.once('error', (err) => {
    finish(500, {
      ok: false,
      error: `No se pudo ejecutar respaldoSQL.exe: ${err.message}`,
    });
  });

  child.once('exit', (code) => {
    const detalle = stderrOutput.trim();
    if (code === 0 && !detalle) {
      finish(200, {
        ok: true,
        mensaje: 'Aplicación de respaldos ejecutada.',
      });
      return;
    }

    finish(500, {
      ok: false,
      error: detalle
        ? `respaldoSQL.exe cerró al iniciar: ${detalle}`
        : `respaldoSQL.exe cerró inesperadamente (código ${code ?? 'desconocido'}).`,
    });
  });

  // Si sigue corriendo tras 600ms, la ventana GUI abrió correctamente y liberamos el proceso hijo
  const timer = setTimeout(() => {
    if (settled) return;
    child.stderr?.destroy();
    child.unref();
    finish(200, {
      ok: true,
      mensaje: 'Aplicación de respaldos abierta correctamente.',
      pid: child.pid,
    });
  }, 600);
});
