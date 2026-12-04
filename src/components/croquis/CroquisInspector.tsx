import { useRef, useState } from 'react';
import {
  ArrowCounterClockwise,
  CaretDown,
  CaretUp,
  Check,
  DotsSixVertical,
  MagnifyingGlass,
  Plus,
  Trash,
  X,
} from '@phosphor-icons/react';
import { AnimatePresence, motion } from 'motion/react';
import { CategoryIcon } from '../CategoryIcon.tsx';
import { StockBadge } from '../ui/StockBadge.tsx';
import type { RejillaCroquis, ReporteProducto, ZonaCroquis } from '../../types/alcohontrol.ts';
import {
  createNextRejilla,
  moveProductBetweenRejillas,
  moveRejillaByStep,
  normalizeZonaRejillas,
  reorderRejillas,
} from './croquisShelfUtils.ts';

interface CroquisInspectorProps {
  zonaActiva: ZonaCroquis | null;
  modoEdicion: boolean;
  isCustomCanvas: boolean;
  searchQuery: string;
  catalogo: ReporteProducto[];
  catalogoPorId: Map<number, ReporteProducto>;
  onRenameZona: (id: string, nombre: string) => void;
  onEliminarZona: (id: string) => void;
  onUpdateRejillas: (zonaId: string, nextRejillas: RejillaCroquis[]) => void;
  onResetCanvasSize: () => void;
}

type DragPayload =
  | { kind: 'shelf'; shelfId: string }
  | { kind: 'product'; fromShelfId: string; productId: number };

type DropTarget =
  | { kind: 'shelf'; shelfId: string }
  | { kind: 'product'; shelfId: string; productId: number };

export function CroquisInspector({
  zonaActiva,
  modoEdicion,
  isCustomCanvas,
  searchQuery,
  catalogo,
  catalogoPorId,
  onRenameZona,
  onEliminarZona,
  onUpdateRejillas,
  onResetCanvasSize,
}: CroquisInspectorProps) {
  const [pickerState, setPickerState] = useState<{
    zoneId: string;
    shelfId: string;
    search: string;
  } | null>(null);
  const [dropTarget, setDropTarget] = useState<DropTarget | null>(null);

  const dragPayloadRef = useRef<DragPayload | null>(null);

  const panelKey = `${modoEdicion ? 'edit' : 'live'}-${zonaActiva?.id ?? 'none'}`;
  const rejillas = zonaActiva ? normalizeZonaRejillas(zonaActiva) : [];
  const activePickerShelfId =
    modoEdicion && zonaActiva && pickerState?.zoneId === zonaActiva.id
      ? pickerState.shelfId
      : null;
  const pickerSearch =
    modoEdicion && zonaActiva && pickerState?.zoneId === zonaActiva.id
      ? pickerState.search
      : '';

  const qGlobal = searchQuery.trim().toLowerCase();
  const qPicker = pickerSearch.trim().toLowerCase();

  const catalogoFiltrado =
    qPicker.length === 0
      ? catalogo
      : catalogo.filter(
          (p) =>
            p.Producto.toLowerCase().includes(qPicker) ||
            p.Categoria.toLowerCase().includes(qPicker),
        );

  const togglePickerForShelf = (shelfId: string) => {
    if (!zonaActiva) return;
    setPickerState((prev) =>
      prev?.zoneId === zonaActiva.id && prev.shelfId === shelfId
        ? null
        : { zoneId: zonaActiva.id, shelfId, search: '' },
    );
  };

  const handleRenameRejilla = (shelfId: string, nombre: string) => {
    if (!zonaActiva) return;
    const next = rejillas.map((r) => (r.id === shelfId ? { ...r, nombre } : r));
    onUpdateRejillas(zonaActiva.id, next);
  };

  const handleAddRejilla = () => {
    if (!zonaActiva) return;
    const nueva = createNextRejilla(rejillas);
    onUpdateRejillas(zonaActiva.id, [...rejillas, nueva]);
  };

  const handleRemoveRejilla = (shelfId: string) => {
    if (!zonaActiva) return;
    if (activePickerShelfId === shelfId) {
      setPickerState(null);
    }
    onUpdateRejillas(
      zonaActiva.id,
      rejillas.filter((r) => r.id !== shelfId),
    );
  };

  const handleToggleProductInShelf = (shelfId: string, idProducto: number) => {
    if (!zonaActiva) return;
    const next = rejillas.map((r) => {
      if (r.id !== shelfId) return r;
      const exists = r.productos.includes(idProducto);
      return {
        ...r,
        productos: exists
          ? r.productos.filter((id) => id !== idProducto)
          : [...r.productos, idProducto],
      };
    });
    onUpdateRejillas(zonaActiva.id, next);
  };

  const handleRemoveProductFromShelf = (shelfId: string, idProducto: number) => {
    if (!zonaActiva) return;
    const next = rejillas.map((r) =>
      r.id === shelfId
        ? { ...r, productos: r.productos.filter((id) => id !== idProducto) }
        : r,
    );
    onUpdateRejillas(zonaActiva.id, next);
  };

  const clearDragState = () => {
    dragPayloadRef.current = null;
    setDropTarget(null);
  };

  return (
    <aside
      className="surface-card"
      style={{ display: 'flex', flexDirection: 'column', flex: 1, gap: 14, minHeight: 0, overflow: 'hidden' }}
    >
      <AnimatePresence mode="wait">
        <motion.div
          key={panelKey}
          initial={{ opacity: 0, y: 6 }}
          animate={{ opacity: 1, y: 0 }}
          exit={{ opacity: 0, y: -4 }}
          transition={{ duration: 0.16, ease: [0.22, 1, 0.36, 1] }}
          style={{ display: 'flex', flexDirection: 'column', gap: 14, flex: 1, minHeight: 0 }}
        >
          {!zonaActiva ? (
            <div style={{ color: 'var(--text-secondary)', fontSize: 14 }}>
              Selecciona una zona en el croquis para ver su distribución.
            </div>
          ) : (
            <>
              {modoEdicion ? (
                <div style={{ display: 'flex', flexDirection: 'column', gap: 8, flexShrink: 0 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                    <input
                      aria-label="Nombre de zona"
                      className="input"
                      style={{ flex: 1, fontSize: 14, fontWeight: 600 }}
                      value={zonaActiva.nombre}
                      onChange={(e) => onRenameZona(zonaActiva.id, e.target.value)}
                    />
                    {isCustomCanvas && (
                      <button
                        type="button"
                        className="btn"
                        style={{ height: 38, padding: '0 10px', flexShrink: 0 }}
                        onClick={onResetCanvasSize}
                        title="Restablecer tamaño del plano"
                        aria-label="Restablecer tamaño del plano"
                      >
                        <ArrowCounterClockwise size={15} />
                      </button>
                    )}
                    <button
                      type="button"
                      className="btn btn-ghost"
                      style={{ height: 38, padding: '0 10px', color: 'var(--status-danger)', flexShrink: 0 }}
                      onClick={() => onEliminarZona(zonaActiva.id)}
                      title="Eliminar zona"
                      aria-label="Eliminar zona"
                    >
                      <Trash size={16} />
                    </button>
                  </div>
                  <div style={{ fontSize: 12, lineHeight: 1.4, color: 'var(--text-secondary)' }}>
                    Arrastra rejillas o productos para acomodar. Usa + para colocar productos.
                  </div>
                </div>
              ) : (
                <div style={{ flexShrink: 0 }}>
                  <h2
                    style={{
                      margin: 0,
                      fontSize: 20,
                      fontWeight: 600,
                      lineHeight: 1.2,
                      overflow: 'hidden',
                      textOverflow: 'ellipsis',
                      whiteSpace: 'nowrap',
                    }}
                  >
                    {zonaActiva.nombre}
                  </h2>
                  <span style={{ fontSize: 13, color: 'var(--text-secondary)' }}>
                    Distribución en estante
                  </span>
                </div>
              )}

              {/* Gráfico vertical del estante / refrigerador con rejillas modulares */}
              <div className="croquis-cabinet">
                <div className="croquis-cabinet-header">
                  <span>{zonaActiva.nombre}</span>
                  <span className="num-tabular">
                    {rejillas.length} {rejillas.length === 1 ? 'rejilla' : 'rejillas'}
                  </span>
                </div>

                <div className="croquis-cabinet-body scroll-area">
                  {rejillas.length === 0 ? (
                    <div className="croquis-cabinet-empty">
                      <span>Sin rejillas en esta zona.</span>
                      {modoEdicion && (
                        <button
                          type="button"
                          className="btn btn-pill"
                          style={{ height: 32, fontSize: 12 }}
                          onClick={handleAddRejilla}
                        >
                          <Plus size={14} />
                          Agregar primera rejilla
                        </button>
                      )}
                    </div>
                  ) : (
                    rejillas.map((rejilla, idx) => {
                      const productosRejilla = rejilla.productos
                        .map((id) => catalogoPorId.get(id))
                        .filter((p): p is ReporteProducto => Boolean(p));

                      const isShelfDropTarget =
                        dropTarget?.kind === 'shelf' && dropTarget.shelfId === rejilla.id;
                      const isPickerOpen = modoEdicion && activePickerShelfId === rejilla.id;

                      return (
                        <div
                          key={rejilla.id}
                          className={`croquis-shelf ${isShelfDropTarget ? 'is-drop-target' : ''}`}
                          draggable={modoEdicion}
                          onDragStart={(e) => {
                            if (!modoEdicion) return;
                            dragPayloadRef.current = { kind: 'shelf', shelfId: rejilla.id };
                            e.dataTransfer.effectAllowed = 'move';
                            e.dataTransfer.setData('text/plain', rejilla.id);
                          }}
                          onDragOver={(e) => {
                            if (!modoEdicion || !dragPayloadRef.current) return;
                            e.preventDefault();
                            setDropTarget({ kind: 'shelf', shelfId: rejilla.id });
                          }}
                          onDrop={(e) => {
                            if (!modoEdicion || !dragPayloadRef.current) return;
                            e.preventDefault();
                            e.stopPropagation();
                            const payload = dragPayloadRef.current;
                            if (payload.kind === 'shelf') {
                              onUpdateRejillas(
                                zonaActiva.id,
                                reorderRejillas(rejillas, payload.shelfId, rejilla.id),
                              );
                            } else {
                              onUpdateRejillas(
                                zonaActiva.id,
                                moveProductBetweenRejillas(
                                  rejillas,
                                  payload.fromShelfId,
                                  payload.productId,
                                  rejilla.id,
                                ),
                              );
                            }
                            clearDragState();
                          }}
                          onDragEnd={clearDragState}
                        >
                          <div className="croquis-shelf-head">
                            <div style={{ display: 'flex', alignItems: 'center', gap: 6, minWidth: 0, flex: 1 }}>
                              {modoEdicion ? (
                                <>
                                  <span className="croquis-shelf-grip" aria-hidden="true">
                                    <DotsSixVertical size={14} weight="bold" />
                                  </span>
                                  <input
                                    type="text"
                                    aria-label={`Nombre de rejilla ${idx + 1}`}
                                    className="croquis-shelf-label-input"
                                    value={rejilla.nombre ?? ''}
                                    placeholder={`Rejilla ${idx + 1}`}
                                    onPointerDown={(e) => e.stopPropagation()}
                                    onMouseDown={(e) => e.stopPropagation()}
                                    onChange={(e) => handleRenameRejilla(rejilla.id, e.target.value)}
                                  />
                                </>
                              ) : (
                                <span className="croquis-shelf-label">
                                  {rejilla.nombre?.trim() || `Rejilla ${idx + 1}`}
                                </span>
                              )}
                            </div>

                            {modoEdicion && (
                              <div className="croquis-shelf-actions">
                                <button
                                  type="button"
                                  className="croquis-shelf-icon-btn"
                                  disabled={idx === 0}
                                  onClick={() =>
                                    onUpdateRejillas(
                                      zonaActiva.id,
                                      moveRejillaByStep(rejillas, rejilla.id, -1),
                                    )
                                  }
                                  title="Subir rejilla"
                                  aria-label="Subir rejilla"
                                >
                                  <CaretUp size={13} weight="bold" />
                                </button>
                                <button
                                  type="button"
                                  className="croquis-shelf-icon-btn"
                                  disabled={idx === rejillas.length - 1}
                                  onClick={() =>
                                    onUpdateRejillas(
                                      zonaActiva.id,
                                      moveRejillaByStep(rejillas, rejilla.id, 1),
                                    )
                                  }
                                  title="Bajar rejilla"
                                  aria-label="Bajar rejilla"
                                >
                                  <CaretDown size={13} weight="bold" />
                                </button>
                                <button
                                  type="button"
                                  className={`croquis-shelf-icon-btn ${isPickerOpen ? 'is-active' : ''}`}
                                  onClick={() => togglePickerForShelf(rejilla.id)}
                                  title="Colocar o quitar productos"
                                  aria-label="Colocar o quitar productos"
                                >
                                  <Plus size={13} weight="bold" />
                                </button>
                                <button
                                  type="button"
                                  className="croquis-shelf-icon-btn is-danger"
                                  onClick={() => handleRemoveRejilla(rejilla.id)}
                                  title="Quitar rejilla"
                                  aria-label="Quitar rejilla"
                                >
                                  <Trash size={13} />
                                </button>
                              </div>
                            )}
                          </div>

                          {isPickerOpen && (
                            <div
                              className="croquis-shelf-picker"
                              onPointerDown={(e) => e.stopPropagation()}
                              onMouseDown={(e) => e.stopPropagation()}
                            >
                              <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginBottom: 6 }}>
                                <div style={{ position: 'relative', flex: 1 }}>
                                  <MagnifyingGlass
                                    size={13}
                                    style={{
                                      position: 'absolute',
                                      left: 9,
                                      top: '50%',
                                      transform: 'translateY(-50%)',
                                      color: 'var(--text-muted)',
                                      pointerEvents: 'none',
                                    }}
                                  />
                                  <input
                                    type="search"
                                    className="input"
                                    style={{ height: 30, fontSize: 12, paddingLeft: 28, paddingRight: 8 }}
                                    placeholder="Buscar producto…"
                                    value={pickerSearch}
                                    onChange={(e) =>
                                      setPickerState((prev) =>
                                        prev ? { ...prev, search: e.target.value } : prev,
                                      )
                                    }
                                  />
                                </div>
                                <button
                                  type="button"
                                  className="croquis-shelf-icon-btn"
                                  onClick={() => setPickerState(null)}
                                  aria-label="Cerrar selector"
                                >
                                  <X size={13} />
                                </button>
                              </div>

                              <div className="croquis-shelf-picker-list scroll-area">
                                {catalogoFiltrado.length === 0 ? (
                                  <div style={{ fontSize: 12, color: 'var(--text-muted)', padding: '6px 4px' }}>
                                    Sin coincidencias
                                  </div>
                                ) : (
                                  catalogoFiltrado.map((p) => {
                                    const placed = rejilla.productos.includes(p.IdProducto);
                                    return (
                                      <button
                                        key={p.IdProducto}
                                        type="button"
                                        className={`croquis-shelf-picker-item ${placed ? 'is-placed' : ''}`}
                                        onClick={() => handleToggleProductInShelf(rejilla.id, p.IdProducto)}
                                      >
                                        <span style={{ display: 'flex', alignItems: 'center', gap: 7, minWidth: 0 }}>
                                          <span className="croquis-shelf-picker-check">
                                            {placed && <Check size={11} weight="bold" />}
                                          </span>
                                          <span
                                            style={{
                                              overflow: 'hidden',
                                              textOverflow: 'ellipsis',
                                              whiteSpace: 'nowrap',
                                            }}
                                          >
                                            {p.Producto}
                                          </span>
                                        </span>
                                        <span className="num-tabular" style={{ color: 'var(--text-muted)', flexShrink: 0 }}>
                                          {p.Existencias} uds
                                        </span>
                                      </button>
                                    );
                                  })
                                )}
                              </div>
                            </div>
                          )}

                          <div className="croquis-shelf-bay">
                            {productosRejilla.length === 0 ? (
                              modoEdicion ? (
                                <button
                                  type="button"
                                  className="croquis-shelf-empty-btn"
                                  onClick={() => togglePickerForShelf(rejilla.id)}
                                >
                                  <Plus size={13} />
                                  Colocar producto en esta rejilla
                                </button>
                              ) : (
                                <div className="croquis-shelf-empty-text">Rejilla libre</div>
                              )
                            ) : (
                              productosRejilla.map((p) => {
                                const isMatch =
                                  qGlobal.length > 0 && p.Producto.toLowerCase().includes(qGlobal);
                                const isProductDropTarget =
                                  dropTarget?.kind === 'product' &&
                                  dropTarget.shelfId === rejilla.id &&
                                  dropTarget.productId === p.IdProducto;

                                return (
                                  <div
                                    key={p.IdProducto}
                                    className={[
                                      'croquis-shelf-slot',
                                      modoEdicion ? 'is-draggable' : '',
                                      isMatch ? 'is-search-match' : '',
                                      isProductDropTarget ? 'is-drop-target' : '',
                                    ]
                                      .filter(Boolean)
                                      .join(' ')}
                                    draggable={modoEdicion}
                                    onDragStart={(e) => {
                                      if (!modoEdicion) return;
                                      e.stopPropagation();
                                      dragPayloadRef.current = {
                                        kind: 'product',
                                        fromShelfId: rejilla.id,
                                        productId: p.IdProducto,
                                      };
                                      e.dataTransfer.effectAllowed = 'move';
                                      e.dataTransfer.setData('text/plain', String(p.IdProducto));
                                    }}
                                    onDragOver={(e) => {
                                      if (!modoEdicion || dragPayloadRef.current?.kind !== 'product') return;
                                      e.preventDefault();
                                      e.stopPropagation();
                                      setDropTarget({
                                        kind: 'product',
                                        shelfId: rejilla.id,
                                        productId: p.IdProducto,
                                      });
                                    }}
                                    onDrop={(e) => {
                                      if (!modoEdicion || dragPayloadRef.current?.kind !== 'product') return;
                                      e.preventDefault();
                                      e.stopPropagation();
                                      const payload = dragPayloadRef.current;
                                      onUpdateRejillas(
                                        zonaActiva.id,
                                        moveProductBetweenRejillas(
                                          rejillas,
                                          payload.fromShelfId,
                                          payload.productId,
                                          rejilla.id,
                                          p.IdProducto,
                                        ),
                                      );
                                      clearDragState();
                                    }}
                                    onDragEnd={clearDragState}
                                  >
                                    <div className="croquis-shelf-slot-top">
                                      <span className="croquis-shelf-slot-icon">
                                        <CategoryIcon categoria={p.Categoria} size={14} />
                                      </span>
                                      <span className="croquis-shelf-slot-name" title={p.Producto}>
                                        {p.Producto}
                                      </span>
                                      {modoEdicion && (
                                        <button
                                          type="button"
                                          className="croquis-shelf-slot-remove"
                                          onClick={(e) => {
                                            e.stopPropagation();
                                            handleRemoveProductFromShelf(rejilla.id, p.IdProducto);
                                          }}
                                          title="Quitar de esta rejilla"
                                          aria-label={`Quitar ${p.Producto}`}
                                        >
                                          <X size={11} weight="bold" />
                                        </button>
                                      )}
                                    </div>
                                    <div className="croquis-shelf-slot-bottom">
                                      <StockBadge existencias={p.Existencias} suffix=" uds" showWarningIcon />
                                    </div>
                                  </div>
                                );
                              })
                            )}
                          </div>

                          <div className="croquis-shelf-rail" aria-hidden="true" />
                        </div>
                      );
                    })
                  )}
                </div>

                <div className="croquis-cabinet-footer">
                  {modoEdicion ? (
                    <button
                      type="button"
                      className="btn croquis-add-shelf-btn"
                      onClick={handleAddRejilla}
                    >
                      <Plus size={14} weight="bold" />
                      Agregar rejilla
                    </button>
                  ) : (
                    <div className="croquis-cabinet-vent" aria-hidden="true">
                      <span />
                      <span />
                      <span />
                    </div>
                  )}
                </div>
              </div>
            </>
          )}
        </motion.div>
      </AnimatePresence>
    </aside>
  );
}
