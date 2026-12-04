import {
  useCallback,
  useEffect,
  useMemo,
  useRef,
  useState,
  type PointerEvent as ReactPointerEvent,
} from 'react';
import {
  ArrowsInSimple,
  Check,
  FloppyDisk,
  PencilSimple,
  Plus,
  X,
} from '@phosphor-icons/react';
import { AnimatePresence, motion } from 'motion/react';
import { CroquisInspector } from './croquis/CroquisInspector.tsx';
import { CroquisZoneItem } from './croquis/CroquisZoneItem.tsx';
import {
  clampZoneMove,
  computeCanvasResize,
  computeMinCanvasSize,
  computeZoneResize,
  DEFAULT_CANVAS_H,
  DEFAULT_CANVAS_W,
  type CanvasResizeHandle,
  type Rect,
  type ZoneResizeHandle,
} from './croquis/croquisGeometry.ts';
import {
  createDefaultEmptyRejillas,
  normalizeZonaRejillas,
  syncProductosFromRejillas,
} from './croquis/croquisShelfUtils.ts';
import { ErrorCard } from './ui/ErrorCard.tsx';
import { useDelayedLoading } from '../hooks/useDelayedLoading.ts';
import { api } from '../services/api.ts';
import type { RejillaCroquis, ReporteProducto, ZonaCroquis } from '../types/alcohontrol.ts';

interface CroquisViewProps {
  searchQuery: string;
}

interface CameraState {
  x: number;
  y: number;
  zoom: number;
}

type InteractionState =
  | {
      type: 'pan';
      startX: number;
      startY: number;
      origCamX: number;
      origCamY: number;
      origZoom: number;
      pendingSelectZoneId?: string;
    }
  | {
      type: 'drag-zone';
      id: string;
      startX: number;
      startY: number;
      orig: Rect;
    }
  | {
      type: 'resize-zone';
      id: string;
      handle: ZoneResizeHandle;
      startX: number;
      startY: number;
      orig: Rect;
    }
  | {
      type: 'resize-canvas';
      handle: CanvasResizeHandle;
      startX: number;
      startY: number;
      origW: number;
      origH: number;
      minW: number;
      minH: number;
      lockedZoom: number;
    };

const MIN_ZOOM = 0.4;
const MAX_ZOOM = 1.85;

function normalizeZonasList(rawZonas: ZonaCroquis[]): ZonaCroquis[] {
  return rawZonas.map((z) => {
    const rejillas = normalizeZonaRejillas(z);
    return {
      ...z,
      rejillas,
      productos: syncProductosFromRejillas(rejillas),
    };
  });
}

export function CroquisView({ searchQuery }: CroquisViewProps) {
  const [zonas, setZonas] = useState<ZonaCroquis[]>([]);
  const [canvasWidth, setCanvasWidth] = useState(DEFAULT_CANVAS_W);
  const [canvasHeight, setCanvasHeight] = useState(DEFAULT_CANVAS_H);
  const [catalogo, setCatalogo] = useState<ReporteProducto[]>([]);
  const [zonaActivaId, setZonaActivaId] = useState<string | null>(null);
  const [modoEdicion, setModoEdicion] = useState(false);
  const [loading, setLoading] = useState(true);
  const showSkeleton = useDelayedLoading(loading);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [mensaje, setMensaje] = useState<string | null>(null);
  const [interaction, setInteraction] = useState<InteractionState | null>(null);
  const [viewportSize, setViewportSize] = useState({
    width: DEFAULT_CANVAS_W + 88,
    height: DEFAULT_CANVAS_H + 88,
  });
  const [camera, setCamera] = useState<CameraState>({ x: 0, y: 0, zoom: 1 });
  const [hasCustomView, setHasCustomView] = useState(false);

  const viewportRef = useRef<HTMLElement | null>(null);

  const cargarCroquis = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [croq, prods] = await Promise.all([api.croquis.obtener(), api.reportes.productos()]);
      const normalizadas = normalizeZonasList(croq.zonas);
      setZonas(normalizadas);
      setCanvasWidth(croq.canvasWidth || DEFAULT_CANVAS_W);
      setCanvasHeight(croq.canvasHeight || DEFAULT_CANVAS_H);
      setCatalogo(prods);
      setZonaActivaId((prev) => prev ?? normalizadas[0]?.id ?? null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error al cargar el croquis.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    if (!mensaje) return;
    const timer = window.setTimeout(() => setMensaje(null), 3500);
    return () => window.clearTimeout(timer);
  }, [mensaje]);

  useEffect(() => {
    let cancelled = false;
    Promise.all([api.croquis.obtener(), api.reportes.productos()])
      .then(([croq, prods]) => {
        if (!cancelled) {
          const normalizadas = normalizeZonasList(croq.zonas);
          setZonas(normalizadas);
          setCanvasWidth(croq.canvasWidth || DEFAULT_CANVAS_W);
          setCanvasHeight(croq.canvasHeight || DEFAULT_CANVAS_H);
          setCatalogo(prods);
          setZonaActivaId((prev) => prev ?? normalizadas[0]?.id ?? null);
          setError(null);
        }
      })
      .catch((err) => {
        if (!cancelled) {
          setError(err instanceof Error ? err.message : 'Error al cargar el croquis.');
        }
      })
      .finally(() => {
        if (!cancelled) {
          setLoading(false);
        }
      });
    return () => {
      cancelled = true;
    };
  }, []);

  useEffect(() => {
    const el = viewportRef.current;
    if (!el) return;

    const updateSize = (width: number, height: number) => {
      if (width > 0 && height > 0) {
        setViewportSize((prev) =>
          Math.abs(prev.width - width) < 1 && Math.abs(prev.height - height) < 1
            ? prev
            : { width, height },
        );
      }
    };

    updateSize(el.clientWidth, el.clientHeight);

    const observer = new ResizeObserver((entries) => {
      for (const entry of entries) {
        updateSize(entry.contentRect.width, entry.contentRect.height);
      }
    });
    observer.observe(el);
    return () => observer.disconnect();
  }, [loading, error]);

  // Ajusta automáticamente el croquis completo dentro del viewport disponible
  const fitCamera = useMemo<CameraState>(() => {
    const pad = 44;
    const usableW = Math.max(200, viewportSize.width - pad * 2);
    const usableH = Math.max(200, viewportSize.height - pad * 2);
    const scaleW = usableW / Math.max(1, canvasWidth);
    const scaleH = usableH / Math.max(1, canvasHeight);
    const fitZoom = Math.max(MIN_ZOOM, Math.min(1.15, scaleW, scaleH));
    return {
      x: Math.round((viewportSize.width - canvasWidth * fitZoom) / 2),
      y: Math.round((viewportSize.height - canvasHeight * fitZoom) / 2),
      zoom: fitZoom,
    };
  }, [viewportSize.width, viewportSize.height, canvasWidth, canvasHeight]);

  const isResizingCanvas = interaction?.type === 'resize-canvas';
  const activeCamera = useMemo<CameraState>(() => {
    const base = hasCustomView ? camera : fitCamera;
    if (isResizingCanvas && interaction) {
      return { ...base, zoom: interaction.lockedZoom };
    }
    return base;
  }, [hasCustomView, camera, fitCamera, isResizingCanvas, interaction]);

  const cameraRef = useRef<CameraState>(activeCamera);
  useEffect(() => {
    cameraRef.current = activeCamera;
  }, [activeCamera]);

  const canvasMetricsRef = useRef({
    canvasWidth,
    canvasHeight,
    zoom: activeCamera.zoom,
  });
  useEffect(() => {
    canvasMetricsRef.current = {
      canvasWidth,
      canvasHeight,
      zoom: activeCamera.zoom,
    };
  }, [canvasWidth, canvasHeight, activeCamera.zoom]);

  // Zoom suave con rueda del ratón centrado en la posición del cursor
  useEffect(() => {
    const el = viewportRef.current;
    if (!el) return;

    const handleWheel = (e: WheelEvent) => {
      e.preventDefault();
      const rect = el.getBoundingClientRect();
      const cursorX = e.clientX - rect.left;
      const cursorY = e.clientY - rect.top;
      const prev = cameraRef.current;

      const clampedDelta = Math.max(-120, Math.min(120, e.deltaY));
      const factor = Math.exp(-clampedDelta * 0.0022);
      const nextZoom = Math.max(MIN_ZOOM, Math.min(MAX_ZOOM, prev.zoom * factor));
      const ratio = nextZoom / prev.zoom;

      const nextX = cursorX - (cursorX - prev.x) * ratio;
      const nextY = cursorY - (cursorY - prev.y) * ratio;

      setHasCustomView(true);
      setCamera({ x: nextX, y: nextY, zoom: nextZoom });
    };

    el.addEventListener('wheel', handleWheel, { passive: false });
    return () => el.removeEventListener('wheel', handleWheel);
  }, [loading, error]);

  // Paneo con el cursor (siempre activo) y edición de zonas/contenedor (en modo edición)
  useEffect(() => {
    if (!interaction) return;

    const handleMove = (ev: PointerEvent) => {
      if (interaction.type === 'pan') {
        const dxScreen = ev.clientX - interaction.startX;
        const dyScreen = ev.clientY - interaction.startY;
        if (Math.hypot(dxScreen, dyScreen) <= 4) return;

        setHasCustomView(true);
        setCamera({
          x: interaction.origCamX + dxScreen,
          y: interaction.origCamY + dyScreen,
          zoom: interaction.origZoom,
        });
        return;
      }

      if (!modoEdicion) return;

      const { canvasWidth: cw, canvasHeight: ch, zoom: currentZoom } = canvasMetricsRef.current;
      const dx = (ev.clientX - interaction.startX) / currentZoom;
      const dy = (ev.clientY - interaction.startY) / currentZoom;

      if (interaction.type === 'drag-zone') {
        const pos = clampZoneMove(interaction.orig, dx, dy, cw, ch);
        setZonas((prev) =>
          prev.map((z) => (z.id === interaction.id ? { ...z, x: pos.x, y: pos.y } : z)),
        );
        return;
      }

      if (interaction.type === 'resize-zone') {
        const nextRect = computeZoneResize(interaction.orig, interaction.handle, dx, dy, cw, ch);
        setZonas((prev) =>
          prev.map((z) => (z.id === interaction.id ? { ...z, ...nextRect } : z)),
        );
        return;
      }

      const nextSize = computeCanvasResize(
        interaction.origW,
        interaction.origH,
        interaction.handle,
        dx,
        dy,
        interaction.minW,
        interaction.minH,
      );
      setCanvasWidth(nextSize.width);
      setCanvasHeight(nextSize.height);
    };

    const handleEnd = (ev: PointerEvent) => {
      if (interaction.type === 'pan' && interaction.pendingSelectZoneId) {
        const moved = Math.hypot(ev.clientX - interaction.startX, ev.clientY - interaction.startY);
        if (moved <= 5) {
          setZonaActivaId(interaction.pendingSelectZoneId);
        }
      }
      setInteraction(null);
    };

    window.addEventListener('pointermove', handleMove);
    window.addEventListener('pointerup', handleEnd);
    window.addEventListener('pointercancel', handleEnd);
    return () => {
      window.removeEventListener('pointermove', handleMove);
      window.removeEventListener('pointerup', handleEnd);
      window.removeEventListener('pointercancel', handleEnd);
    };
  }, [interaction, modoEdicion]);

  const catalogoPorId = useMemo(() => {
    const map = new Map<number, ReporteProducto>();
    for (const p of catalogo) map.set(p.IdProducto, p);
    return map;
  }, [catalogo]);

  const zonaActiva = useMemo(
    () => zonas.find((z) => z.id === zonaActivaId) ?? zonas[0] ?? null,
    [zonas, zonaActivaId],
  );

  const handleGuardarCroquis = async () => {
    setSaving(true);
    setError(null);
    setMensaje(null);
    try {
      const res = await api.croquis.guardar({
        canvasWidth,
        canvasHeight,
        zonas: zonas.map(({ id, nombre, x, y, width, height, color, productos, rejillas }) => ({
          id,
          nombre,
          x,
          y,
          width,
          height,
          color,
          productos,
          rejillas,
        })),
      });
      setZonas(normalizeZonasList(res.zonas));
      setCanvasWidth(res.canvasWidth || DEFAULT_CANVAS_W);
      setCanvasHeight(res.canvasHeight || DEFAULT_CANVAS_H);
      setModoEdicion(false);
      setInteraction(null);
      setMensaje('Croquis guardado correctamente.');
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudo guardar el croquis.');
    } finally {
      setSaving(false);
    }
  };

  const handleAgregarZona = () => {
    const id = `zona-${Date.now().toString(36)}`;
    const width = Math.min(220, canvasWidth);
    const height = Math.min(150, canvasHeight);
    const nueva: ZonaCroquis = {
      id,
      nombre: `Zona ${zonas.length + 1}`,
      x: Math.min(60, Math.max(0, canvasWidth - width)),
      y: Math.min(60, Math.max(0, canvasHeight - height)),
      width,
      height,
      productos: [],
      rejillas: createDefaultEmptyRejillas(3),
    };
    setZonas((prev) => [...prev, nueva]);
    setZonaActivaId(id);
  };

  const handleEliminarZona = (id: string) => {
    setZonas((prev) => prev.filter((z) => z.id !== id));
    if (zonaActivaId === id) {
      setZonaActivaId(null);
    }
  };

  const handleRenameZona = (id: string, nombre: string) => {
    setZonas((prev) => prev.map((z) => (z.id === id ? { ...z, nombre } : z)));
  };

  const handleUpdateRejillas = (zonaId: string, nextRejillas: RejillaCroquis[]) => {
    const nextProductos = syncProductosFromRejillas(nextRejillas);
    setZonas((prev) =>
      prev.map((z) =>
        z.id === zonaId ? { ...z, rejillas: nextRejillas, productos: nextProductos } : z,
      ),
    );
  };

  const handleResetCanvasSize = () => {
    const { minW, minH } = computeMinCanvasSize(zonas);
    setCanvasWidth(Math.max(DEFAULT_CANVAS_W, minW));
    setCanvasHeight(Math.max(DEFAULT_CANVAS_H, minH));
  };

  const startCanvasResize = (handle: CanvasResizeHandle, clientX: number, clientY: number) => {
    const { minW, minH } = computeMinCanvasSize(zonas);
    setInteraction({
      type: 'resize-canvas',
      handle,
      startX: clientX,
      startY: clientY,
      origW: canvasWidth,
      origH: canvasHeight,
      minW,
      minH,
      lockedZoom: activeCamera.zoom,
    });
  };

  const startPan = (clientX: number, clientY: number, pendingSelectZoneId?: string) => {
    const cam = cameraRef.current;
    setInteraction({
      type: 'pan',
      startX: clientX,
      startY: clientY,
      origCamX: cam.x,
      origCamY: cam.y,
      origZoom: cam.zoom,
      pendingSelectZoneId,
    });
  };

  const handleViewportPointerDown = (e: ReactPointerEvent<HTMLElement>) => {
    if (e.button !== 0 && e.button !== 1) return;
    startPan(e.clientX, e.clientY);
  };

  const q = searchQuery.trim().toLowerCase();
  const isPanning = interaction?.type === 'pan';
  const isCustomCanvas = canvasWidth !== DEFAULT_CANVAS_W || canvasHeight !== DEFAULT_CANVAS_H;
  const gridStep = Math.max(12, Math.round(24 * activeCamera.zoom));

  return (
    <div style={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 }}>
      <div className="view-header">
        <div style={{ display: 'flex', alignItems: 'center', gap: 12 }}>
          <h1 className="view-title">Croquis del Expendio</h1>
          <span className="badge badge-neutral num-tabular">{zonas.length} zonas</span>
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
          {modoEdicion ? (
            <>
              <button type="button" className="btn btn-pill" onClick={handleAgregarZona}>
                <Plus size={14} />
                Nueva zona
              </button>
              <button
                type="button"
                className="btn btn-pill btn-gold"
                disabled={saving}
                onClick={() => void handleGuardarCroquis()}
              >
                <FloppyDisk size={14} weight="bold" />
                {saving ? 'Guardando…' : 'Guardar diseño'}
              </button>
              <button
                type="button"
                className="btn btn-pill"
                onClick={() => {
                  setModoEdicion(false);
                  setInteraction(null);
                  void cargarCroquis();
                }}
              >
                Cancelar
              </button>
            </>
          ) : (
            <button
              type="button"
              className="btn btn-pill"
              onClick={() => {
                setMensaje(null);
                setModoEdicion(true);
              }}
            >
              <PencilSimple size={14} />
              Editar croquis
            </button>
          )}
        </div>
      </div>

      {loading ? (
        showSkeleton ? (
          <div className="croquis-layout">
            <div className="skeleton" style={{ width: '100%', height: '100%', minHeight: 420, borderRadius: 24 }} />
            <aside className="surface-card" style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div className="skeleton" style={{ width: '60%', height: 24 }} />
              {[0, 1, 2, 3].map((idx) => (
                <div key={idx} className="skeleton" style={{ width: '100%', height: 52 }} />
              ))}
            </aside>
          </div>
        ) : null
      ) : error ? (
        <ErrorCard title="Error" message={error} onRetry={() => void cargarCroquis()} />
      ) : (
        <div className="croquis-layout">
          {/* Viewport único interactivo sin cajas anidadas */}
          <section
            ref={viewportRef}
            className={`croquis-viewport view-card-enter ${isPanning ? 'is-panning' : ''}`}
            onPointerDown={handleViewportPointerDown}
            onDoubleClick={() => {
              if (!modoEdicion) setHasCustomView(false);
            }}
            style={{
              backgroundPosition: `${activeCamera.x}px ${activeCamera.y}px`,
              backgroundSize: `${gridStep}px ${gridStep}px`,
            }}
          >
            <div
              data-testid="croquis-canvas"
              className={[
                'croquis-canvas',
                modoEdicion ? 'is-editing' : '',
                isResizingCanvas ? 'is-resizing-canvas' : '',
              ]
                .filter(Boolean)
                .join(' ')}
              style={{
                width: canvasWidth,
                height: canvasHeight,
                transform: isPanning
                  ? `translate3d(${activeCamera.x}px, ${activeCamera.y}px, 0) scale(${activeCamera.zoom})`
                  : `translate(${activeCamera.x}px, ${activeCamera.y}px) scale(${activeCamera.zoom})`,
                transformOrigin: '0 0',
              }}
            >
              {zonas.map((z) => {
                const productosZona = z.productos
                  .map((id) => catalogoPorId.get(id))
                  .filter((p): p is ReporteProducto => Boolean(p));
                const matchSearch =
                  q.length > 0 &&
                  (z.nombre.toLowerCase().includes(q) ||
                    productosZona.some((p) => p.Producto.toLowerCase().includes(q)));
                const isInteracting =
                  interaction !== null &&
                  (interaction.type === 'drag-zone' || interaction.type === 'resize-zone') &&
                  interaction.id === z.id;

                return (
                  <CroquisZoneItem
                    key={z.id}
                    zona={z}
                    isSelected={zonaActiva?.id === z.id}
                    isEditing={modoEdicion}
                    isInteracting={isInteracting}
                    hasActiveSearch={q.length > 0}
                    matchSearch={matchSearch}
                    productosZona={productosZona}
                    onSelect={setZonaActivaId}
                    onStartPanOrSelect={(zonaId, e) => startPan(e.clientX, e.clientY, zonaId)}
                    onStartDrag={(targetZona, e) =>
                      setInteraction({
                        type: 'drag-zone',
                        id: targetZona.id,
                        startX: e.clientX,
                        startY: e.clientY,
                        orig: {
                          x: targetZona.x,
                          y: targetZona.y,
                          width: targetZona.width,
                          height: targetZona.height,
                        },
                      })
                    }
                    onStartResize={(targetZona, handle, e) =>
                      setInteraction({
                        type: 'resize-zone',
                        id: targetZona.id,
                        handle,
                        startX: e.clientX,
                        startY: e.clientY,
                        orig: {
                          x: targetZona.x,
                          y: targetZona.y,
                          width: targetZona.width,
                          height: targetZona.height,
                        },
                      })
                    }
                  />
                );
              })}

              {modoEdicion && (
                <>
                  <div
                    role="separator"
                    aria-label="Reescalar ancho del plano"
                    data-canvas-handle="e"
                    className="croquis-canvas-handle croquis-canvas-handle-e"
                    onPointerDown={(e) => {
                      if (e.button !== 0) return;
                      e.stopPropagation();
                      startCanvasResize('e', e.clientX, e.clientY);
                    }}
                  />
                  <div
                    role="separator"
                    aria-label="Reescalar alto del plano"
                    data-canvas-handle="s"
                    className="croquis-canvas-handle croquis-canvas-handle-s"
                    onPointerDown={(e) => {
                      if (e.button !== 0) return;
                      e.stopPropagation();
                      startCanvasResize('s', e.clientX, e.clientY);
                    }}
                  />
                  <div
                    role="separator"
                    aria-label="Reescalar plano completo"
                    data-canvas-handle="se"
                    className="croquis-canvas-handle croquis-canvas-handle-se"
                    onPointerDown={(e) => {
                      if (e.button !== 0) return;
                      e.stopPropagation();
                      startCanvasResize('se', e.clientX, e.clientY);
                    }}
                  />
                </>
              )}
            </div>

            <div className="croquis-hint-pill" aria-hidden="true">
              {modoEdicion
                ? 'Arrastra zonas o bordes para ajustar · Rueda para acercar'
                : 'Arrastra para mover · Rueda para acercar'}
            </div>

            <AnimatePresence>
              {mensaje && (
                <div className="croquis-saved-toast-wrap" role="status" aria-live="polite">
                  <motion.div
                    className="croquis-saved-toast"
                    initial={{ opacity: 0, y: -10, scale: 0.96 }}
                    animate={{ opacity: 1, y: 0, scale: 1 }}
                    exit={{ opacity: 0, y: -8, scale: 0.96 }}
                    transition={{ duration: 0.2, ease: [0.22, 1, 0.36, 1] }}
                  >
                    <Check size={14} weight="bold" />
                    <span>{mensaje}</span>
                    <button
                      type="button"
                      className="croquis-saved-toast-close"
                      onPointerDown={(e) => e.stopPropagation()}
                      onClick={() => setMensaje(null)}
                      aria-label="Cerrar notificación"
                    >
                      <X size={12} weight="bold" />
                    </button>
                  </motion.div>
                </div>
              )}
            </AnimatePresence>

            {hasCustomView && (
              <button
                type="button"
                className="croquis-recenter-btn"
                onPointerDown={(e) => e.stopPropagation()}
                onClick={() => setHasCustomView(false)}
              >
                <ArrowsInSimple size={14} />
                Centrar vista
              </button>
            )}
          </section>

          {/* Inspector lateral con gráfico modular de estante/refrigerador */}
          <div className="view-card-enter view-card-delay-1" style={{ display: 'flex', flexDirection: 'column', minHeight: 0 }}>
            <CroquisInspector
              zonaActiva={zonaActiva}
              modoEdicion={modoEdicion}
              isCustomCanvas={isCustomCanvas}
              searchQuery={searchQuery}
              catalogo={catalogo}
              catalogoPorId={catalogoPorId}
              onRenameZona={handleRenameZona}
              onEliminarZona={handleEliminarZona}
              onUpdateRejillas={handleUpdateRejillas}
              onResetCanvasSize={handleResetCanvasSize}
            />
          </div>
        </div>
      )}
    </div>
  );
}
