import type { PointerEvent as ReactPointerEvent } from 'react';
import { motion } from 'motion/react';
import type { ReporteProducto, ZonaCroquis } from '../../types/alcohontrol.ts';
import type { ZoneResizeHandle } from './croquisGeometry.ts';

interface CroquisZoneItemProps {
  zona: ZonaCroquis;
  index: number;
  isSelected: boolean;
  isEditing: boolean;
  isInteracting: boolean;
  matchSearch: boolean;
  productosZona: ReporteProducto[];
  onSelect: (id: string) => void;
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
  index,
  isSelected,
  isEditing,
  isInteracting,
  matchSearch,
  productosZona,
  onSelect,
  onStartDrag,
  onStartResize,
}: CroquisZoneItemProps) {
  const agotados = productosZona.filter((p) => p.Existencias === 0).length;
  const bajos = productosZona.filter((p) => p.Existencias > 0 && p.Existencias <= 30).length;

  const isNarrow = zona.width <= 150;
  const isShort = zona.height <= 105;
  const isCompact = isNarrow || isShort;
  const maxLines = isShort ? 1 : zona.height >= 170 ? 4 : 2;
  const maxItems = isShort ? 2 : zona.height >= 170 ? 5 : 3;

  const summaryText =
    productosZona.length === 0
      ? 'Sin productos asignados'
      : productosZona
          .slice(0, maxItems)
          .map((p) => `${p.Producto} (${p.Existencias})`)
          .join(isNarrow ? '\n' : ' · ');

  const tooltip =
    productosZona.length === 0
      ? `${zona.nombre} — Sin productos asignados`
      : `${zona.nombre}: ${productosZona.map((p) => `${p.Producto} (${p.Existencias})`).join(', ')}`;

  const classNames = [
    'croquis-zone',
    isCompact ? 'is-compact' : '',
    isSelected ? 'is-selected' : '',
    matchSearch ? 'is-search-match' : '',
    isInteracting ? 'is-interacting' : '',
  ]
    .filter(Boolean)
    .join(' ');

  return (
    <motion.div
      data-zone-id={zona.id}
      className={classNames}
      title={tooltip}
      initial={{ opacity: 0, scale: 0.96 }}
      animate={{ opacity: 1, scale: 1 }}
      transition={{
        duration: 0.22,
        delay: Math.min(index * 0.03, 0.2),
        ease: [0.22, 1, 0.36, 1],
      }}
      onPointerDown={(e) => {
        if (e.button !== 0) return;
        onSelect(zona.id);
        if (isEditing) {
          onStartDrag(zona, e);
        }
      }}
      style={{
        left: zona.x,
        top: zona.y,
        width: zona.width,
        height: zona.height,
        cursor: isEditing ? (isInteracting ? 'grabbing' : 'grab') : 'pointer',
      }}
    >
      <div className="croquis-zone-content">
        <div
          className="croquis-zone-header"
          style={
            isNarrow
              ? { flexDirection: 'column', alignItems: 'flex-start', gap: 5 }
              : undefined
          }
        >
          <span
            className="croquis-zone-title"
            style={{ fontSize: isCompact ? 13 : 14 }}
          >
            {zona.nombre}
          </span>
          {agotados > 0 ? (
            <span className="badge badge-danger num-tabular croquis-zone-badge">
              {agotados} agot.
            </span>
          ) : bajos > 0 ? (
            <span className="badge badge-warn num-tabular croquis-zone-badge">
              {bajos} bajo
            </span>
          ) : (
            <span className="badge badge-ok num-tabular croquis-zone-badge">
              {productosZona.length}
            </span>
          )}
        </div>

        <div
          className="croquis-zone-preview"
          style={{
            WebkitLineClamp: maxLines,
            whiteSpace: isNarrow ? 'pre-line' : 'normal',
          }}
        >
          {summaryText}
        </div>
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

      {isInteracting && (
        <span className="croquis-dim-badge" data-testid={`zone-dim-${zona.id}`}>
          {zona.width} × {zona.height}
        </span>
      )}
    </motion.div>
  );
}
