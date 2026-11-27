import { useState } from 'react';
import { Check, Minus, PencilSimple, Plus, Printer, Trash, WarningCircle } from '@phosphor-icons/react';
import { Modal } from '../ui/Modal.tsx';
import type { DetalleVentaItem, Empleado, VentaResumen } from '../../types/alcohontrol.ts';
import { formatCurrency, formatDateShort } from '../../utils/format.ts';

interface CortesTicketModalProps {
  venta: VentaResumen | null;
  items: DetalleVentaItem[];
  empleados: Empleado[];
  loading: boolean;
  onClose: () => void;
  onUpdateHeader: (idVenta: number, payload: { IdEmpleado: number; FechaVenta: string }) => Promise<void>;
  onUpdateItemQty: (idVenta: number, idDetalle: number, cantidad: number) => Promise<void>;
  onDeleteItem: (idVenta: number, idDetalle: number) => Promise<void>;
  onRequestCancelVenta: (venta: VentaResumen) => void;
}

export function CortesTicketModal({
  venta,
  items,
  empleados,
  loading,
  onClose,
  onUpdateHeader,
  onUpdateItemQty,
  onDeleteItem,
  onRequestCancelVenta,
}: CortesTicketModalProps) {
  const [editMode, setEditMode] = useState(false);
  const [empId, setEmpId] = useState<number>(() => venta?.IdEmpleado ?? empleados[0]?.IdEmpleado ?? 1);
  const [fechaEdit, setFechaEdit] = useState<string>(() =>
    venta?.FechaVenta ? String(venta.FechaVenta).slice(0, 10) : '',
  );
  const [draftQtys, setDraftQtys] = useState<Record<number, number>>({});
  const [busyKey, setBusyKey] = useState<string | null>(null);
  const [modalError, setModalError] = useState<string | null>(null);

  const isBusy = busyKey !== null;

  const getDraftQty = (item: DetalleVentaItem) => draftQtys[item.IdDetalle] ?? item.Cantidad;

  const setDraftQty = (idDetalle: number, next: number) => {
    setDraftQtys((prev) => ({ ...prev, [idDetalle]: Math.max(1, next) }));
  };

  const handleSaveHeader = async () => {
    if (!venta || isBusy || !fechaEdit) return;
    setModalError(null);
    setBusyKey('header');
    try {
      await onUpdateHeader(venta.IdVenta, { IdEmpleado: empId, FechaVenta: fechaEdit });
    } catch (err) {
      setModalError(err instanceof Error ? err.message : 'No se pudo actualizar la venta.');
    } finally {
      setBusyKey(null);
    }
  };

  const handleApplyItemQty = async (item: DetalleVentaItem) => {
    if (!venta || isBusy) return;
    const nextQty = getDraftQty(item);
    if (nextQty === item.Cantidad) return;
    setModalError(null);
    setBusyKey(`item-${item.IdDetalle}`);
    try {
      await onUpdateItemQty(venta.IdVenta, item.IdDetalle, nextQty);
      setDraftQtys((prev) => {
        const copy = { ...prev };
        delete copy[item.IdDetalle];
        return copy;
      });
    } catch (err) {
      setModalError(err instanceof Error ? err.message : 'No se pudo ajustar la cantidad.');
    } finally {
      setBusyKey(null);
    }
  };

  const handleRemoveItem = async (item: DetalleVentaItem) => {
    if (!venta || isBusy) return;
    setModalError(null);
    setBusyKey(`del-${item.IdDetalle}`);
    try {
      await onDeleteItem(venta.IdVenta, item.IdDetalle);
    } catch (err) {
      setModalError(err instanceof Error ? err.message : 'No se pudo devolver la partida.');
    } finally {
      setBusyKey(null);
    }
  };

  return (
    <Modal
      open={Boolean(venta)}
      onClose={onClose}
      eyebrow="Alcohontrol · Expendio Pacífico"
      title={venta ? `Ticket de Venta #${venta.IdVenta}` : 'Ticket de Venta'}
      subtitle={venta ? `Tamazula, Guasave · ${formatDateShort(venta.FechaVenta)}` : undefined}
      disableClose={isBusy}
      width={480}
    >
      {venta && (
        <>
          {editMode ? (
            <div
              style={{
                display: 'flex',
                flexDirection: 'column',
                gap: 8,
                padding: '10px 12px',
                borderRadius: 'var(--radius-xl)',
                background: 'var(--bg-elevated)',
                border: '1px solid rgba(229, 169, 59, 0.35)',
              }}
            >
              <div style={{ display: 'grid', gridTemplateColumns: '1.2fr 1fr auto', gap: 8, alignItems: 'center' }}>
                <select
                  aria-label="Cajero del ticket"
                  className="select"
                  style={{ height: 34, fontSize: 12 }}
                  value={empId}
                  onChange={(e) => setEmpId(Number(e.target.value))}
                >
                  {empleados.map((emp) => (
                    <option key={emp.IdEmpleado} value={emp.IdEmpleado}>
                      {emp.Nombre}
                    </option>
                  ))}
                </select>
                <input
                  type="date"
                  aria-label="Fecha del ticket"
                  className="input num-tabular"
                  style={{ height: 34, fontSize: 12, padding: '0 10px' }}
                  value={fechaEdit}
                  onChange={(e) => setFechaEdit(e.target.value)}
                />
                <button
                  type="button"
                  className="btn btn-pill btn-gold"
                  style={{ height: 34, fontSize: 12 }}
                  disabled={isBusy || !fechaEdit}
                  onClick={() => void handleSaveHeader()}
                >
                  {busyKey === 'header' ? '…' : 'Guardar'}
                </button>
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
                const changed = draftQty !== item.Cantidad;
                const itemBusy = busyKey === `item-${item.IdDetalle}` || busyKey === `del-${item.IdDetalle}`;

                return (
                  <div
                    key={item.IdDetalle}
                    style={{
                      display: 'flex',
                      justifyContent: 'space-between',
                      alignItems: 'center',
                      gap: 10,
                      fontSize: 13,
                    }}
                  >
                    <div style={{ minWidth: 0 }}>
                      <span
                        className="num-tabular"
                        style={{ color: 'var(--accent-gold)', fontWeight: 600, marginRight: 6 }}
                      >
                        {item.Cantidad}x
                      </span>
                      <span style={{ color: 'var(--text-primary)', fontWeight: 500 }}>{item.Producto}</span>
                      <span className="num-tabular" style={{ fontSize: 11, color: 'var(--text-muted)', marginLeft: 6 }}>
                        ({formatCurrency(item.PrecioUnitario)})
                      </span>
                    </div>

                    {editMode ? (
                      <div style={{ display: 'inline-flex', alignItems: 'center', gap: 6, flexShrink: 0 }}>
                        <button
                          type="button"
                          className="btn-circle"
                          style={{ width: 26, height: 26 }}
                          disabled={isBusy || draftQty <= 1}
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
                          disabled={isBusy}
                          onClick={() => setDraftQty(item.IdDetalle, draftQty + 1)}
                          aria-label={`Sumar ${item.Producto}`}
                        >
                          <Plus size={11} />
                        </button>

                        {changed && (
                          <button
                            type="button"
                            className="btn btn-pill btn-gold"
                            style={{ height: 26, padding: '0 9px', fontSize: 11 }}
                            disabled={itemBusy}
                            onClick={() => void handleApplyItemQty(item)}
                          >
                            <Check size={11} weight="bold" />
                            Aplicar
                          </button>
                        )}

                        <button
                          type="button"
                          className="btn-circle"
                          style={{ width: 26, height: 26, color: 'var(--status-danger)' }}
                          disabled={isBusy}
                          onClick={() => void handleRemoveItem(item)}
                          title="Devolver partida al inventario"
                          aria-label={`Devolver ${item.Producto}`}
                        >
                          <Trash size={12} />
                        </button>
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
              {formatCurrency(venta.TotalVenta)}
            </div>
          </div>

          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 8, flexWrap: 'wrap' }}>
            <button
              type="button"
              className="btn btn-pill"
              style={{ color: 'var(--status-danger)' }}
              disabled={isBusy}
              onClick={() => onRequestCancelVenta(venta)}
            >
              <Trash size={14} />
              Cancelar venta
            </button>

            <div style={{ display: 'inline-flex', alignItems: 'center', gap: 8 }}>
              <button
                type="button"
                className={`btn btn-pill ${editMode ? 'btn-gold' : ''}`}
                disabled={isBusy || loading}
                onClick={() => {
                  setModalError(null);
                  setEditMode((v) => !v);
                }}
              >
                <PencilSimple size={14} />
                {editMode ? 'Listo' : 'Editar ticket'}
              </button>

              {!editMode && (
                <button type="button" className="btn btn-pill btn-gold" disabled={isBusy} onClick={() => window.print()}>
                  <Printer size={14} weight="bold" />
                  Imprimir
                </button>
              )}

              <button type="button" className="btn btn-pill" disabled={isBusy} onClick={onClose}>
                Cerrar
              </button>
            </div>
          </div>
        </>
      )}
    </Modal>
  );
}
