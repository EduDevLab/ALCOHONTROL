import { useState } from 'react';
import { Check, Minus, PencilSimple, Plus, Printer, WarningCircle } from '@phosphor-icons/react';
import { Modal } from '../ui/Modal.tsx';
import type { DetalleVentaItem, Empleado, VentaResumen } from '../../types/alcohontrol.ts';
import { formatCurrency, formatDateShort } from '../../utils/format.ts';

export interface TicketChangesPayload {
  idVenta: number;
  header?: { IdEmpleado: number; FechaVenta: string };
  itemUpdates: Array<{ idDetalle: number; cantidad: number }>;
  itemDeletes: number[];
}

interface CortesTicketModalProps {
  venta: VentaResumen | null;
  items: DetalleVentaItem[];
  empleados: Empleado[];
  loading: boolean;
  onClose: () => void;
  onSaveChanges: (payload: TicketChangesPayload) => Promise<void>;
}

export function CortesTicketModal({
  venta,
  items,
  empleados,
  loading,
  onClose,
  onSaveChanges,
}: CortesTicketModalProps) {
  const origEmpId = venta?.IdEmpleado ?? empleados[0]?.IdEmpleado ?? 1;
  const origFecha = venta?.FechaVenta ? String(venta.FechaVenta).slice(0, 10) : '';

  const [editMode, setEditMode] = useState(false);
  const [empId, setEmpId] = useState<number>(() => origEmpId);
  const [fechaEdit, setFechaEdit] = useState<string>(() => origFecha);
  const [draftQtys, setDraftQtys] = useState<Record<number, number>>({});
  const [saving, setSaving] = useState(false);
  const [modalError, setModalError] = useState<string | null>(null);

  const getDraftQty = (item: DetalleVentaItem) => draftQtys[item.IdDetalle] ?? item.Cantidad;

  const setDraftQty = (idDetalle: number, next: number) => {
    setDraftQtys((prev) => ({ ...prev, [idDetalle]: Math.max(0, next) }));
  };

  const headerChanged = empId !== origEmpId || fechaEdit !== origFecha;
  const itemUpdates: Array<{ idDetalle: number; cantidad: number }> = [];
  const itemDeletes: number[] = [];

  for (const item of items) {
    const qty = getDraftQty(item);
    if (qty !== item.Cantidad) {
      if (qty === 0) {
        itemDeletes.push(item.IdDetalle);
      } else {
        itemUpdates.push({ idDetalle: item.IdDetalle, cantidad: qty });
      }
    }
  }

  const hasChanges = headerChanged || itemUpdates.length > 0 || itemDeletes.length > 0;
  const previewTotal = editMode
    ? items.reduce((acc, item) => acc + getDraftQty(item) * Number(item.PrecioUnitario), 0)
    : Number(venta?.TotalVenta ?? 0);

  const handleCancelEdit = () => {
    setEmpId(origEmpId);
    setFechaEdit(origFecha);
    setDraftQtys({});
    setModalError(null);
    setEditMode(false);
  };

  const handleSaveAll = async () => {
    if (!venta || saving || !hasChanges || !fechaEdit) return;
    setModalError(null);
    setSaving(true);
    try {
      await onSaveChanges({
        idVenta: venta.IdVenta,
        header: headerChanged ? { IdEmpleado: empId, FechaVenta: fechaEdit } : undefined,
        itemUpdates,
        itemDeletes,
      });
      setDraftQtys({});
      setEditMode(false);
    } catch (err) {
      setModalError(err instanceof Error ? err.message : 'No se pudieron guardar los cambios.');
    } finally {
      setSaving(false);
    }
  };

  return (
    <Modal
      open={Boolean(venta)}
      onClose={onClose}
      eyebrow="Alcohontrol · Expendio Pacífico"
      title={venta ? `Ticket de Venta #${venta.IdVenta}` : 'Ticket de Venta'}
      subtitle={venta ? `Tamazula, Guasave · ${formatDateShort(venta.FechaVenta)}` : undefined}
      disableClose={saving}
      width={480}
    >
      {venta && (
        <>
          {editMode ? (
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: '1.2fr 1fr',
                gap: 8,
                padding: '10px 12px',
                borderRadius: 'var(--radius-xl)',
                background: 'var(--bg-elevated)',
                border: '1px solid rgba(229, 169, 59, 0.35)',
              }}
            >
              <div>
                <label
                  htmlFor="ticket-edit-cajero"
                  style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 4 }}
                >
                  Cajero
                </label>
                <select
                  id="ticket-edit-cajero"
                  className="select"
                  style={{ height: 34, fontSize: 12 }}
                  disabled={saving}
                  value={empId}
                  onChange={(e) => setEmpId(Number(e.target.value))}
                >
                  {empleados.map((emp) => (
                    <option key={emp.IdEmpleado} value={emp.IdEmpleado}>
                      {emp.Nombre}
                    </option>
                  ))}
                </select>
              </div>
              <div>
                <label
                  htmlFor="ticket-edit-fecha"
                  style={{ display: 'block', fontSize: 11, color: 'var(--text-muted)', marginBottom: 4 }}
                >
                  Fecha
                </label>
                <input
                  id="ticket-edit-fecha"
                  type="date"
                  className="input num-tabular"
                  style={{ height: 34, fontSize: 12, padding: '0 10px' }}
                  disabled={saving}
                  value={fechaEdit}
                  onChange={(e) => setFechaEdit(e.target.value)}
                />
              </div>
            </div>
          ) : (
            <div
              style={{
                display: 'flex',
                justifyContent: 'space-between',
                alignItems: 'center',
                fontSize: 12,
                color: 'var(--text-secondary)',
                padding: '8px 12px',
                borderRadius: 'var(--radius-xl)',
                background: 'var(--bg-elevated)',
                border: '1px solid var(--border-subtle)',
              }}
            >
              <span>Cajero: {venta.Empleado}</span>
              <span className="badge badge-neutral num-tabular">
                {venta.TotalArticulosVendidos} {venta.TotalArticulosVendidos === 1 ? 'artículo' : 'artículos'}
              </span>
            </div>
          )}

          {modalError && (
            <div
              role="alert"
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: 8,
                padding: '9px 12px',
                borderRadius: 'var(--radius-xl)',
                background: 'rgba(239, 68, 68, 0.12)',
                border: '1px solid rgba(239, 68, 68, 0.32)',
                color: '#fca5a5',
                fontSize: 12,
              }}
            >
              <WarningCircle size={15} weight="fill" style={{ color: 'var(--status-danger)', flexShrink: 0 }} />
              <span>{modalError}</span>
            </div>
          )}

          <div
            className="scroll-area"
            style={{
              borderTop: '1px dashed var(--border-subtle)',
              borderBottom: '1px dashed var(--border-subtle)',
              padding: '12px 0',
              maxHeight: 260,
              display: 'flex',
              flexDirection: 'column',
              gap: 10,
            }}
          >
            {loading ? (
              [0, 1, 2].map((idx) => <div key={idx} className="skeleton" style={{ width: '100%', height: 28 }} />)
            ) : items.length === 0 ? (
              <div style={{ padding: '12px 0', fontSize: 13, color: 'var(--text-muted)', textAlign: 'center' }}>
                Sin partidas registradas para este folio.
              </div>
            ) : (
              items.map((item) => {
                const draftQty = getDraftQty(item);
                const removed = editMode && draftQty === 0;

                return (
                  <div
                    key={item.IdDetalle}
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      gap: 10,
                      fontSize: 13,
                      opacity: removed ? 0.48 : 1,
                    }}
                  >
                    <div style={{ minWidth: 0 }}>
                      <span
                        className="num-tabular"
                        style={{ color: 'var(--accent-gold)', fontWeight: 600, marginRight: 6 }}
                      >
                        {editMode ? draftQty : item.Cantidad}x
                      </span>
                      <span
                        style={{
                          color: 'var(--text-primary)',
                          fontWeight: 500,
                          textDecoration: removed ? 'line-through' : 'none',
                        }}
                      >
                        {item.Producto}
                      </span>
                      <span className="num-tabular" style={{ fontSize: 11, color: 'var(--text-muted)', marginLeft: 6 }}>
                        ({formatCurrency(item.PrecioUnitario)})
                      </span>
                    </div>

                    {editMode ? (
                      <div style={{ display: 'inline-flex', alignItems: 'center', gap: 8, flexShrink: 0 }}>
                        <div style={{ display: 'inline-flex', alignItems: 'center', gap: 5 }}>
                          <button
                            type="button"
                            className="btn-circle"
                            style={{ width: 26, height: 26 }}
                            disabled={saving || draftQty <= 0}
                            onClick={() => setDraftQty(item.IdDetalle, draftQty - 1)}
                            aria-label={`Restar ${item.Producto}`}
                          >
                            <Minus size={11} />
                          </button>
                          <span className="num-tabular" style={{ minWidth: 22, textAlign: 'center', fontWeight: 600 }}>
                            {draftQty}
                          </span>
                          <button
                            type="button"
                            className="btn-circle"
                            style={{ width: 26, height: 26 }}
                            disabled={saving}
                            onClick={() => setDraftQty(item.IdDetalle, draftQty + 1)}
                            aria-label={`Sumar ${item.Producto}`}
                          >
                            <Plus size={11} />
                          </button>
                        </div>

                        <span className="num-tabular" style={{ minWidth: 66, textAlign: 'right', fontWeight: 600 }}>
                          {removed ? 'Devuelto' : formatCurrency(draftQty * Number(item.PrecioUnitario))}
                        </span>
                      </div>
                    ) : (
                      <span className="num-tabular" style={{ fontWeight: 600, flexShrink: 0 }}>
                        {formatCurrency(item.Subtotal)}
                      </span>
                    )}
                  </div>
                );
              })
            )}
          </div>

          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'baseline' }}>
            <div>
              <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>Folio #{venta.IdVenta}</div>
              <div style={{ fontSize: 14, fontWeight: 500 }}>Total del ticket</div>
            </div>
            <div className="hero-metric" style={{ fontSize: 28, fontWeight: 600, color: 'var(--accent-gold)' }}>
              {formatCurrency(previewTotal)}
            </div>
          </div>

          {editMode ? (
            <div style={{ display: 'grid', gridTemplateColumns: '1fr 1.4fr', gap: 10 }}>
              <button type="button" className="btn btn-pill" disabled={saving} onClick={handleCancelEdit}>
                Cancelar
              </button>
              <button
                type="button"
                className="btn btn-pill btn-gold"
                disabled={saving || !hasChanges || !fechaEdit}
                onClick={() => void handleSaveAll()}
              >
                <Check size={14} weight="bold" />
                {saving ? 'Guardando…' : 'Guardar cambios'}
              </button>
            </div>
          ) : (
            <div style={{ display: 'flex', justifyContent: 'flex-end', alignItems: 'center', gap: 8 }}>
              <button
                type="button"
                className="btn btn-pill"
                disabled={loading}
                onClick={() => {
                  setModalError(null);
                  setEditMode(true);
                }}
              >
                <PencilSimple size={14} />
                Editar ticket
              </button>

              <button type="button" className="btn btn-pill btn-gold" onClick={() => window.print()}>
                <Printer size={14} weight="bold" />
                Imprimir
              </button>

              <button type="button" className="btn btn-pill" onClick={onClose}>
                Cerrar
              </button>
            </div>
          )}
        </>
      )}
    </Modal>
  );
}
