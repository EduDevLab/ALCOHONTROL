import type { PointerEvent as ReactPointerEvent } from 'react';
import type { ReporteProducto, ZonaCroquis } from '../../types/alcohontrol.ts';
import type { ZoneResizeHandle } from './croquisGeometry.ts';

interface CroquisZoneItemProps {
  zona: ZonaCroquis;
  isSelected: boolean;
  isEditing: boolean;
  isInteracting: boolean;
  hasActiveSearch: boolean;
  matchSearch: boolean;
  productosZona: ReporteProducto[];
  onSelect: (id: string) => void;
  onStartPanOrSelect: (zonaId: string, e: ReactPointerEvent<HTMLDivElement>) => void;
  onStartDrag: (zona: ZonaCroquis, e: ReactPointerEvent<HTMLDivElement>) => void;
  onStartResize: (zona: ZonaCroquis, handle: ZoneResizeHandle, e: ReactPointerEvent<HTMLDivElement>) => void;
}

const EDGE_HANDLES: Array<{ handle: ZoneResizeHandle; className: string }> = [
  { handle: 'n', className: 'croquis-zone-handle croquis-zone-handle-n' },
  { handle: 's', className: 'croquis-zone-handle croquis-zone-handle-s' },
  { handle: 'e', className: 'croquis-zone-handle croquis-zone-handle-e' },
  { handle: 'w', className: 'croquis-zone-handle croquis-zone-handle-w' },
];

const CORNER_HANDLES: Array<{ handle: ZoneResizeHandle; className: string; label: string }> = [
  { handle: 'nw', className: 'croquis-zone-handle croquis-zone-handle-corner croquis-zone-handle-nw', label: 'Reescalar esquina superior izquierda' },
  { handle: 'ne', className: 'croquis-zone-handle croquis-zone-handle-corner croquis-zone-handle-ne', label: 'Reescalar esquina superior derecha' },
  { handle: 'sw', className: 'croquis-zone-handle croquis-zone-handle-corner croquis-zone-handle-sw', label: 'Reescalar esquina inferior izquierda' },
  { handle: 'se', className: 'croquis-zone-handle croquis-zone-handle-corner croquis-zone-handle-se', label: 'Reescalar esquina inferior derecha' },
];

export function CroquisZoneItem({
  zona,
  isSelected,
  isEditing,
  isInteracting,
  hasActiveSearch,
  matchSearch,
  productosZona,
  onSelect,
  onStartPanOrSelect,
  onStartDrag,
  onStartResize,
}: CroquisZoneItemProps) {
  const isNarrow = zona.width <= 165;
  const isShort = zona.height <= 105;
  const isCompact = isNarrow || isShort;

  const cols =
    zona.width >= 760
      ? 4
      : zona.width >= 520
        ? 3
        : zona.width >= 340
          ? 2
          : 1;
  const headerAndPadding = isCompact ? 38 : 52;
  const rowHeight = isCompact ? 18 : 23;
  const maxRowsPerCol = Math.max(1, Math.floor((zona.height - headerAndPadding) / rowHeight));
  const capacity = cols * maxRowsPerCol;

  const hasOverflow = productosZona.length > capacity;
  const visibleCount = hasOverflow ? Math.max(1, capacity - 1) : productosZona.length;
  const visibleProductos = productosZona.slice(0, visibleCount);
  const remainingCount = productosZona.length - visibleProductos.length;

  const tooltip =
    productosZona.length === 0
      ? `${zona.nombre} — Sin productos asignados`
      : `${zona.nombre}: ${productosZona.map((p) => `${p.Producto} (${p.Existencias})`).join(', ')}`;

  const classNames = [
    'croquis-zone',
    isCompact ? 'is-compact' : '',
    isSelected ? 'is-selected' : '',
    matchSearch ? 'is-search-match' : '',
    hasActiveSearch && !matchSearch ? 'is-search-dimmed' : '',
    isInteracting ? 'is-interacting' : '',
  ]
    .filter(Boolean)
    .join(' ');

  return (
    <div
      data-zone-id={zona.id}
      className={classNames}
      title={tooltip}
      onPointerDown={(e) => {
        if (e.button === 1) return;
        if (e.button !== 0) return;
        e.stopPropagation();
        if (isEditing) {
          onSelect(zona.id);
          onStartDrag(zona, e);
        } else {
          onStartPanOrSelect(zona.id, e);
        }
      }}
      style={{
        left: zona.x,
        top: zona.y,
        width: zona.width,
        height: zona.height,
        cursor: isEditing ? (isInteracting ? 'grabbing' : 'grab') : 'inherit',
      }}
    >
      <div className="croquis-zone-content">
        <div className="croquis-zone-header">
          <span
            className="croquis-zone-title"
            style={{ fontSize: isCompact ? 15 : 18 }}
          >
            {zona.nombre}
          </span>
        </div>

        {productosZona.length === 0 ? (
          <div className="croquis-zone-empty">Sin productos</div>
        ) : (
          <div
            className="croquis-zone-list"
            style={{ gridTemplateColumns: `repeat(${cols}, minmax(0, 1fr))` }}
          >
            {visibleProductos.map((p) => {
              const stockTone =
                p.Existencias === 0
                  ? 'is-danger'
                  : p.Existencias <= 30
                    ? 'is-warn'
                    : 'is-ok';
              return (
                <div key={p.IdProducto} className="croquis-zone-item-row">
                  <span className="croquis-zone-item-name">{p.Producto}</span>
                  <span className={`croquis-zone-item-qty num-tabular ${stockTone}`}>
                    {p.Existencias}
                  </span>
                </div>
              );
            })}
            {remainingCount > 0 && (
              <div className="croquis-zone-more">+{remainingCount} más</div>
            )}
          </div>
        )}
      </div>

      {isEditing && (
        <>
          {EDGE_HANDLES.map(({ handle, className }) => (
            <div
              key={handle}
              data-zone-handle={handle}
              className={className}
              onPointerDown={(e) => {
                if (e.button !== 0) return;
                e.stopPropagation();
                onSelect(zona.id);
                onStartResize(zona, handle, e);
              }}
            />
          ))}
          {CORNER_HANDLES.map(({ handle, className, label }) => (
            <div
              key={handle}
              role="separator"
              aria-label={label}
              data-zone-handle={handle}
              className={className}
              onPointerDown={(e) => {
                if (e.button !== 0) return;
                e.stopPropagation();
                onSelect(zona.id);
                onStartResize(zona, handle, e);
              }}
            />
          ))}
        </>
      )}
    </div>
  );
}
