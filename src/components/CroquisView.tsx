import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  ArrowsOutSimple,
  Check,
  FloppyDisk,
  MagnifyingGlassMinus,
  MagnifyingGlassPlus,
  PencilSimple,
  Plus,
} from '@phosphor-icons/react';
import { motion } from 'motion/react';
import { CroquisInspector } from './croquis/CroquisInspector.tsx';
import { CroquisZoneItem } from './croquis/CroquisZoneItem.tsx';
import {
  clampZoneMove,
  computeCanvasResize,
  computeMinCanvasSize,
  computeZoneResize,
  DEFAULT_CANVAS_H,
  DEFAULT_CANVAS_W,
  MIN_ZONE_H,
  MIN_ZONE_W,
  type CanvasResizeHandle,
  type Rect,
  type ZoneResizeHandle,
} from './croquis/croquisGeometry.ts';
import { ErrorCard } from './ui/ErrorCard.tsx';
import { useDelayedLoading } from '../hooks/useDelayedLoading.ts';
import { api } from '../services/api.ts';
import type { ReporteProducto, ZonaCroquis } from '../types/alcohontrol.ts';

interface CroquisViewProps {
  searchQuery: string;
  onStockChanged: () => void;
}

type InteractionState =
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

const MIN_ZOOM = 0.35;
const MAX_ZOOM = 1.5;
const ZOOM_STEP = 0.1;

export function CroquisView({ searchQuery, onStockChanged }: CroquisViewProps) {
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
  const [stageSize, setStageSize] = useState({ width: DEFAULT_CANVAS_W + 40, height: DEFAULT_CANVAS_H + 40 });
  const [zoomMode, setZoomMode] = useState<'fit' | number>('fit');

  const stageRef = useRef<HTMLDivElement | null>(null);

  const cargarCroquis = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const [croq, prods] = await Promise.all([api.croquis.obtener(), api.reportes.productos()]);
      setZonas(croq.zonas);
      setCanvasWidth(croq.canvasWidth || DEFAULT_CANVAS_W);
      setCanvasHeight(croq.canvasHeight || DEFAULT_CANVAS_H);
      setCatalogo(prods);
      setZonaActivaId((prev) => prev ?? croq.zonas[0]?.id ?? null);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error al cargar el croquis.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    let cancelled = false;
    Promise.all([api.croquis.obtener(), api.reportes.productos()])
      .then(([croq, prods]) => {
        if (!cancelled) {
          setZonas(croq.zonas);
          setCanvasWidth(croq.canvasWidth || DEFAULT_CANVAS_W);
          setCanvasHeight(croq.canvasHeight || DEFAULT_CANVAS_H);
          setCatalogo(prods);
          setZonaActivaId((prev) => prev ?? croq.zonas[0]?.id ?? null);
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
    const el = stageRef.current;
    if (!el) return;

    const updateSize = (width: number, height: number) => {
      if (width > 0 && height > 0) {
        setStageSize((prev) =>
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
  }, [loading]);

  // Ajusta automáticamente el croquis completo dentro del ancho y alto disponibles del panel
  const fitZoom = useMemo(() => {
    const padding = modoEdicion ? 48 : 36;
    const usableW = Math.max(260, stageSize.width - padding);
    const usableH = Math.max(220, stageSize.height - padding);
    const scaleW = usableW / Math.max(1, canvasWidth);
    const scaleH = usableH / Math.max(1, canvasHeight);
    return Math.max(MIN_ZOOM, Math.min(1, scaleW, scaleH));
  }, [stageSize.width, stageSize.height, canvasWidth, canvasHeight, modoEdicion]);

  const isResizingCanvas = interaction?.type === 'resize-canvas';
  const zoom =
    isResizingCanvas && interaction
      ? interaction.lockedZoom
      : zoomMode === 'fit'
        ? fitZoom
        : zoomMode;

  const canvasMetricsRef = useRef({ canvasWidth, canvasHeight, zoom });
  useEffect(() => {
    canvasMetricsRef.current = { canvasWidth, canvasHeight, zoom };
  }, [canvasWidth, canvasHeight, zoom]);

  useEffect(() => {
    if (!interaction || !modoEdicion) return;

    const handleMove = (ev: PointerEvent) => {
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

    const handleEnd = () => {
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
        zonas: zonas.map(({ id, nombre, x, y, width, height, color, productos }) => ({
          id,
          nombre,
          x,
          y,
          width,
          height,
          color,
          productos,
        })),
      });
      setZonas(res.zonas);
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

  const handleResizeZonaManual = (id: string, dimension: 'width' | 'height', value: number) => {
    setZonas((prev) =>
      prev.map((z) => {
        if (z.id !== id) return z;
        if (dimension === 'width') {
          const clamped = Math.max(MIN_ZONE_W, Math.min(canvasWidth - z.x, Math.round(value)));
          return { ...z, width: clamped };
        }
        const clamped = Math.max(MIN_ZONE_H, Math.min(canvasHeight - z.y, Math.round(value)));
        return { ...z, height: clamped };
      }),
    );
  };

  const toggleProductoEnZona = (idProducto: number) => {
    if (!zonaActiva) return;
    setZonas((prev) =>
      prev.map((z) => {
        if (z.id !== zonaActiva.id) return z;
        const exists = z.productos.includes(idProducto);
        const productos = exists
          ? z.productos.filter((p) => p !== idProducto)
          : [...z.productos, idProducto];
        return { ...z, productos };
      }),
    );
  };

  const handleAjusteRapido = async (idProducto: number, delta: number) => {
    try {
      await api.productos.ajustarExistencias(idProducto, { delta });
      await cargarCroquis();
      onStockChanged();
    } catch (err) {
      setError(err instanceof Error ? err.message : 'No se pudo ajustar el stock.');
    }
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
      lockedZoom: zoom,
    });
  };

  const adjustZoom = (delta: number) => {
    setZoomMode((prev) => {
      const current = prev === 'fit' ? fitZoom : prev;
      const next = Math.round((current + delta) * 100) / 100;
      return Math.max(MIN_ZOOM, Math.min(MAX_ZOOM, next));
    });
  };

  const q = searchQuery.trim().toLowerCase();
  const scaledWidth = Math.round(canvasWidth * zoom);
  const scaledHeight = Math.round(canvasHeight * zoom);

  return (
    <div style={{ display: 'flex', flexDirection: 'column', flex: 1, minHeight: 0 }}>
      <div className="view-header">
        <h1 className="view-title">Croquis del Expendio</h1>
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

      {mensaje && (
        <div className="badge badge-ok" style={{ alignSelf: 'flex-start', marginBottom: 12 }}>
          <Check size={13} />
          {mensaje}
        </div>
      )}

      {loading ? (
        showSkeleton ? (
          <div className="croquis-layout">
            <section className="surface-card" style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div className="skeleton" style={{ width: '50%', height: 20 }} />
              <div className="skeleton" style={{ width: '100%', flex: 1, minHeight: 340 }} />
            </section>
            <aside className="surface-card" style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
              <div className="skeleton" style={{ width: '60%', height: 24 }} />
              {[0, 1, 2, 3].map((idx) => (
                <div key={idx} className="skeleton" style={{ width: '100%', height: 46 }} />
              ))}
            </aside>
          </div>
        ) : null
      ) : error ? (
        <ErrorCard title="Error" message={error} onRetry={() => void cargarCroquis()} />
      ) : (
        <div className="croquis-layout">
          {/* Lienzo interactivo */}
          <motion.section
            className="surface-card"
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.28, ease: [0.22, 1, 0.36, 1] }}
            style={{ display: 'flex', flexDirection: 'column', gap: 12, minHeight: 0, overflow: 'hidden' }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 12, flexWrap: 'wrap' }}>
              <span style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
                {modoEdicion
                  ? 'Arrastra las zonas para moverlas o usa las manijas en sus bordes y en el contenedor para reescalar.'
                  : 'Haz clic en una zona para inspeccionar productos y ajustar existencias en tiempo real.'}
              </span>
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
                <div className="croquis-zoom-controls" role="group" aria-label="Controles de zoom">
                  <button
                    type="button"
                    className="btn-ghost croquis-zoom-btn"
                    onClick={() => adjustZoom(-ZOOM_STEP)}
                    disabled={zoom <= MIN_ZOOM}
                    title="Alejar"
                    aria-label="Alejar croquis"
                  >
                    <MagnifyingGlassMinus size={14} />
                  </button>
                  <button
                    type="button"
                    className={`btn-ghost croquis-zoom-label num-tabular ${zoomMode === 'fit' ? 'is-fit' : ''}`}
                    onClick={() => setZoomMode('fit')}
                    title="Ajustar croquis completo a la pantalla"
                  >
                    <ArrowsOutSimple size={12} />
                    {Math.round(zoom * 100)}%
                  </button>
                  <button
                    type="button"
                    className="btn-ghost croquis-zoom-btn"
                    onClick={() => adjustZoom(ZOOM_STEP)}
                    disabled={zoom >= MAX_ZOOM}
                    title="Acercar"
                    aria-label="Acercar croquis"
                  >
                    <MagnifyingGlassPlus size={14} />
                  </button>
                </div>
                <span className="badge badge-neutral num-tabular">
                  {canvasWidth} × {canvasHeight}
                </span>
                <span className="badge badge-neutral num-tabular">{zonas.length} zonas</span>
              </div>
            </div>

            <div ref={stageRef} className="croquis-stage scroll-area">
              <div
                className="croquis-canvas-frame"
                style={{
                  width: scaledWidth,
                  height: scaledHeight,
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
                    transform: `scale(${zoom})`,
                    transformOrigin: 'top left',
                  }}
                >
                  {zonas.map((z, index) => {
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
                        index={index}
                        isSelected={zonaActiva?.id === z.id}
                        isEditing={modoEdicion}
                        isInteracting={isInteracting}
                        matchSearch={matchSearch}
                        productosZona={productosZona}
                        onSelect={setZonaActivaId}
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
                        aria-label="Reescalar ancho del contenedor"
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
                        aria-label="Reescalar alto del contenedor"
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
                        aria-label="Reescalar contenedor completo"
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

                  {isResizingCanvas && (
                    <span className="croquis-dim-badge" data-testid="canvas-dim-badge">
                      {canvasWidth} × {canvasHeight}
                    </span>
                  )}
                </div>
              </div>
            </div>
          </motion.section>

          {/* Inspector lateral */}
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.28, delay: 0.06, ease: [0.22, 1, 0.36, 1] }}
            style={{ display: 'flex', flexDirection: 'column', minHeight: 0 }}
          >
            <CroquisInspector
              zonaActiva={zonaActiva}
              modoEdicion={modoEdicion}
              canvasWidth={canvasWidth}
              canvasHeight={canvasHeight}
              catalogo={catalogo}
              catalogoPorId={catalogoPorId}
              onRenameZona={handleRenameZona}
              onResizeZonaManual={handleResizeZonaManual}
              onEliminarZona={handleEliminarZona}
              onToggleProducto={toggleProductoEnZona}
              onAjusteRapido={handleAjusteRapido}
              onResetCanvasSize={handleResetCanvasSize}
            />
          </motion.div>
        </div>
      )}
    </div>
  );
}
