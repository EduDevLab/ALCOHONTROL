import { useEffect, useState, type ReactNode } from 'react';
import { AnimatePresence, motion } from 'motion/react';
import {
  Bell,
  ChartBar,
  Database,
  MagnifyingGlass,
  MapTrifold,
  Package,
  ShoppingCart,
  SignOut,
  SquaresFour,
  Users,
  X,
  type Icon,
} from '@phosphor-icons/react';
import { CategoryIcon } from './CategoryIcon.tsx';
import { StockBadge } from './ui/StockBadge.tsx';
import { api } from '../services/api.ts';
import { esAdministrador, type Empleado, type ProductoStockBajo, type VistaId } from '../types/alcohontrol.ts';

interface NavItem {
  id: VistaId;
  label: string;
  icon: Icon;
  adminOnly?: boolean;
}

const NAV_ITEMS: NavItem[] = [
  { id: 'dashboard', label: 'Resumen Operativo', icon: SquaresFour, adminOnly: true },
  { id: 'pos', label: 'Punto de Venta', icon: ShoppingCart },
  { id: 'croquis', label: 'Croquis del Expendio', icon: MapTrifold, adminOnly: true },
  { id: 'inventario', label: 'Inventario y Catálogos', icon: Package, adminOnly: true },
  { id: 'cortes', label: 'Cortes y Reportes', icon: ChartBar, adminOnly: true },
  { id: 'empleados', label: 'Personal', icon: Users, adminOnly: true },
];

interface ShellProps {
  empleado: Empleado;
  vistaActiva: VistaId;
  onCambiarVista: (vista: VistaId) => void;
  onCerrarTurno: () => void;
  searchQuery: string;
  onSearchChange: (value: string) => void;
  stockBajo: ProductoStockBajo[];
  children: ReactNode;
}

function getInitials(nombre: string): string {
  const parts = nombre.trim().split(/\s+/);
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0] ?? ''}${parts[1][0] ?? ''}`.toUpperCase();
}

export function Shell({
  empleado,
  vistaActiva,
  onCambiarVista,
  onCerrarTurno,
  searchQuery,
  onSearchChange,
  stockBajo,
  children,
}: ShellProps) {
  const [alertsOpen, setAlertsOpen] = useState(false);
  const [backupLoading, setBackupLoading] = useState(false);
  const [backupNotice, setBackupNotice] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const isAdmin = esAdministrador(empleado.Puesto);
  const visibleNav = NAV_ITEMS.filter((item) => !item.adminOnly || isAdmin);

  useEffect(() => {
    if (!backupNotice) return;
    const timer = window.setTimeout(() => setBackupNotice(null), 6000);
    return () => window.clearTimeout(timer);
  }, [backupNotice]);

  async function handleAbrirRespaldos() {
    if (backupLoading) return;
    setBackupLoading(true);
    setBackupNotice(null);
    try {
      const res = await api.respaldos.abrir();
      setBackupNotice({
        type: 'success',
        text: res.mensaje || 'Aplicación de respaldos abierta correctamente.',
      });
    } catch (err) {
      const text = err instanceof Error ? err.message : 'No se pudo abrir la aplicación de respaldos.';
      setBackupNotice({ type: 'error', text });
    } finally {
      setBackupLoading(false);
    }
  }

  useEffect(() => {
    if (!alertsOpen) return;
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setAlertsOpen(false);
    };
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [alertsOpen]);

  return (
    <div className="app-shell">
      <div className="app-ambient-glow" aria-hidden="true" />

      <aside className="app-sidebar" aria-label="Navegación principal">
        <div className="sidebar-brand" title="Alcohontrol · Expendio Pacífico">
          AC
        </div>

        <nav className="sidebar-rail">
          {visibleNav.map((item) => {
            const IconComponent = item.icon;
            const active = item.id === vistaActiva;
            return (
              <button
                key={item.id}
                type="button"
                className={`nav-icon-btn ${active ? 'is-active' : ''}`}
                onClick={() => onCambiarVista(item.id)}
                title={item.label}
                aria-label={item.label}
                aria-current={active ? 'page' : undefined}
              >
                {active && (
                  <motion.span
                    layoutId="nav-active-pill"
                    className="nav-active-pill"
                    transition={{ type: 'spring', stiffness: 380, damping: 30 }}
                  />
                )}
                <IconComponent
                  size={20}
                  weight={active ? 'bold' : 'regular'}
                  style={{ position: 'relative', zIndex: 1 }}
                />
              </button>
            );
          })}
        </nav>
      </aside>

      <header className="app-topbar">
        <div className="topbar-search">
          <MagnifyingGlass size={16} />
          <input
            type="search"
            className="input"
            placeholder="Buscar producto, venta o zona…"
            value={searchQuery}
            onChange={(e) => onSearchChange(e.target.value)}
            aria-label="Buscador contextual"
          />
        </div>

        <div className="topbar-actions">
          {isAdmin && (
            <button
              type="button"
              className="btn topbar-backup-btn"
              onClick={() => void handleAbrirRespaldos()}
              disabled={backupLoading}
              title="Abrir herramienta de respaldos SQL (respaldoSQL.exe)"
              aria-label="Abrir respaldos SQL"
            >
              <Database size={16} weight="duotone" />
              <span>{backupLoading ? 'Abriendo…' : 'Respaldos'}</span>
            </button>
          )}

          <button
            type="button"
            className="btn-circle"
            onClick={onCerrarTurno}
            title="Cambiar de empleado / Cerrar turno"
            aria-label="Cambiar de empleado"
          >
            <SignOut size={17} />
          </button>

          <div className="alerts-wrapper">
            <button
              type="button"
              className="btn-circle"
              onClick={() => setAlertsOpen((prev) => !prev)}
              aria-label="Alertas de stock bajo"
              title="Productos con stock bajo"
            >
              <Bell size={17} />
              {stockBajo.length > 0 && <span className="alerts-dot" />}
            </button>

            <AnimatePresence>
              {alertsOpen && (
                <motion.div
                  key="alerts-backdrop"
                  className="alerts-backdrop"
                  initial={{ opacity: 0 }}
                  animate={{ opacity: 1 }}
                  exit={{ opacity: 0, pointerEvents: 'none' }}
                  transition={{ duration: 0.14, ease: [0.23, 1, 0.32, 1] }}
                  onClick={() => setAlertsOpen(false)}
                  aria-hidden="true"
                />
              )}
              {alertsOpen && (
                <motion.div
                  key="alerts-popover"
                  className="alerts-popover"
                  role="dialog"
                  aria-label="Alertas de stock mínimo"
                  initial={{ opacity: 0, scale: 0.96, y: -4 }}
                  animate={{ opacity: 1, scale: 1, y: 0 }}
                  exit={{ opacity: 0, scale: 0.96, y: -4, pointerEvents: 'none' }}
                  transition={{ duration: 0.16, ease: [0.23, 1, 0.32, 1] }}
                >
                    <div
                      style={{
                        padding: '12px 14px',
                        borderBottom: '1px solid var(--border-subtle)',
                        display: 'flex',
                        alignItems: 'center',
                        justifyContent: 'space-between',
                      }}
                    >
                      <span style={{ fontWeight: 600, fontSize: 13 }}>Stock bajo</span>
                      <span className="badge badge-warn num-tabular">{stockBajo.length}</span>
                    </div>

                    {stockBajo.length === 0 ? (
                      <div style={{ padding: 16, fontSize: 12, color: 'var(--text-secondary)' }}>
                        Todo el inventario está por encima del mínimo.
                      </div>
                    ) : (
                      <div>
                        {stockBajo.map((item) => (
                          <div
                            key={item.IdProducto}
                            style={{
                              padding: '10px 14px',
                              borderBottom: '1px solid var(--border-subtle)',
                              display: 'flex',
                              alignItems: 'center',
                              justifyContent: 'space-between',
                              gap: 10,
                            }}
                          >
                            <div style={{ display: 'flex', alignItems: 'center', gap: 10, minWidth: 0 }}>
                              <span
                                style={{
                                  width: 28,
                                  height: 28,
                                  borderRadius: 8,
                                  background: 'var(--bg-elevated)',
                                  border: '1px solid var(--border-subtle)',
                                  display: 'inline-flex',
                                  alignItems: 'center',
                                  justifyContent: 'center',
                                  color: item.Existencias === 0 ? 'var(--status-danger)' : 'var(--status-warn)',
                                  flexShrink: 0,
                                }}
                              >
                                <CategoryIcon categoria={item.Categoria} size={16} />
                              </span>
                              <div style={{ minWidth: 0 }}>
                                <div
                                  style={{
                                    fontSize: 13,
                                    fontWeight: 500,
                                    whiteSpace: 'nowrap',
                                    overflow: 'hidden',
                                    textOverflow: 'ellipsis',
                                  }}
                                >
                                  {item.Producto}
                                </div>
                                <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>{item.Categoria}</div>
                              </div>
                            </div>
                            <StockBadge existencias={item.Existencias} />
                          </div>
                        ))}
                        {isAdmin && (
                          <div style={{ padding: 10 }}>
                            <button
                              type="button"
                              className="btn"
                              style={{ width: '100%' }}
                              onClick={() => {
                                setAlertsOpen(false);
                                onCambiarVista('inventario');
                              }}
                            >
                              Ir a Inventario
                            </button>
                          </div>
                        )}
                      </div>
                    )}
                </motion.div>
              )}
            </AnimatePresence>
          </div>

          <div className="topbar-user">
            <div className="topbar-avatar">{getInitials(empleado.Nombre)}</div>
            <div style={{ lineHeight: 1.25 }}>
              <div style={{ fontSize: 13, fontWeight: 500, color: 'var(--text-primary)' }}>{empleado.Nombre}</div>
              <div style={{ fontSize: 11, color: 'var(--text-muted)' }}>{empleado.Puesto}</div>
            </div>
          </div>
        </div>
      </header>

      <main className="app-main">{children}</main>

      <AnimatePresence>
        {backupNotice && (
          <motion.div
            key="backup-toast"
            className={`backup-toast inv-feedback-banner ${backupNotice.type === 'success' ? 'is-success' : 'is-error'}`}
            role="status"
            initial={{ opacity: 0, y: 12, scale: 0.98 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 8, scale: 0.98 }}
            transition={{ duration: 0.18, ease: [0.23, 1, 0.32, 1] }}
          >
            <span>{backupNotice.text}</span>
            <button
              type="button"
              className="btn-ghost backup-toast-close"
              onClick={() => setBackupNotice(null)}
              aria-label="Cerrar aviso"
            >
              <X size={14} />
            </button>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
