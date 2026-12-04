import { Suspense, lazy, useEffect, useState } from 'react';
import { MotionConfig } from 'motion/react';
import { Shell } from './components/Shell.tsx';
import { TurnoSelector } from './components/TurnoSelector.tsx';
import { api } from './services/api.ts';
import { esAdministrador, type Empleado, type ProductoStockBajo, type VistaId } from './types/alcohontrol.ts';

const DashboardView = lazy(() =>
  import('./components/DashboardView.tsx').then((m) => ({ default: m.DashboardView })),
);
const PosView = lazy(() =>
  import('./components/PosView.tsx').then((m) => ({ default: m.PosView })),
);
const CroquisView = lazy(() =>
  import('./components/CroquisView.tsx').then((m) => ({ default: m.CroquisView })),
);
const InventarioView = lazy(() =>
  import('./components/InventarioView.tsx').then((m) => ({ default: m.InventarioView })),
);
const CortesView = lazy(() =>
  import('./components/CortesView.tsx').then((m) => ({ default: m.CortesView })),
);
const EmpleadosView = lazy(() =>
  import('./components/EmpleadosView.tsx').then((m) => ({ default: m.EmpleadosView })),
);

const STORAGE_KEY = 'alcohontrol_empleado_activo';

function readStoredEmpleado(): Empleado | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? (JSON.parse(raw) as Empleado) : null;
  } catch {
    return null;
  }
}

export function App() {
  const [empleado, setEmpleado] = useState<Empleado | null>(() => readStoredEmpleado());
  const [vistaActiva, setVistaActiva] = useState<VistaId>('dashboard');
  const [searchQuery, setSearchQuery] = useState('');
  const [stockBajo, setStockBajo] = useState<ProductoStockBajo[]>([]);
  const [alertTick, setAlertTick] = useState(0);

  useEffect(() => {
    if (!empleado) return;
    let cancelled = false;
    api.reportes
      .stockBajo()
      .then((data) => {
        if (!cancelled) {
          setStockBajo(data);
        }
      })
      .catch(() => {
        // Silencioso en barra superior si el servidor aún está iniciando
      });
    return () => {
      cancelled = true;
    };
  }, [empleado, alertTick]);

  const handleSelectEmpleado = (selected: Empleado) => {
    setEmpleado(selected);
    localStorage.setItem(STORAGE_KEY, JSON.stringify(selected));
    setVistaActiva(esAdministrador(selected.Puesto) ? 'dashboard' : 'pos');
  };

  const handleCerrarTurno = () => {
    setEmpleado(null);
    localStorage.removeItem(STORAGE_KEY);
    setSearchQuery('');
  };

  const refreshAlerts = () => setAlertTick((t) => t + 1);

  if (!empleado) {
    return <TurnoSelector onSelect={handleSelectEmpleado} />;
  }

  const isAdmin = esAdministrador(empleado.Puesto);
  const vistaEfectiva: VistaId = isAdmin ? vistaActiva : 'pos';

  return (
    <MotionConfig reducedMotion="user">
      <Shell
        empleado={empleado}
        vistaActiva={vistaEfectiva}
        onCambiarVista={setVistaActiva}
        onCerrarTurno={handleCerrarTurno}
        searchQuery={searchQuery}
        onSearchChange={setSearchQuery}
        stockBajo={stockBajo}
      >
        <Suspense fallback={null}>
          <div key={vistaEfectiva} className="view-stage view-stage-enter">
            {vistaEfectiva === 'dashboard' && (
              <DashboardView searchQuery={searchQuery} onNavigate={setVistaActiva} />
            )}
            {vistaEfectiva === 'pos' && (
              <PosView empleado={empleado} searchQuery={searchQuery} onVentaCompletada={refreshAlerts} />
            )}
            {vistaEfectiva === 'croquis' && <CroquisView searchQuery={searchQuery} />}
            {vistaEfectiva === 'inventario' && (
              <InventarioView searchQuery={searchQuery} onStockChanged={refreshAlerts} />
            )}
            {vistaEfectiva === 'cortes' && <CortesView searchQuery={searchQuery} onStockChanged={refreshAlerts} />}
            {vistaEfectiva === 'empleados' && <EmpleadosView searchQuery={searchQuery} />}
          </div>
        </Suspense>
      </Shell>
    </MotionConfig>
  );
}

export default App;
