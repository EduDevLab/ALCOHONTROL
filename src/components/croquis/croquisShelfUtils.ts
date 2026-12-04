import type { RejillaCroquis, ZonaCroquis } from '../../types/alcohontrol.ts';

/** Crea un conjunto inicial de rejillas vacías para zonas nuevas o sin distribución previa. */
export function createDefaultEmptyRejillas(count = 3): RejillaCroquis[] {
  return Array.from({ length: count }, (_, idx) => ({
    id: `rejilla-${idx + 1}`,
    productos: [],
  }));
}

/** Crea una nueva rejilla con identificador único dentro de la zona. */
export function createNextRejilla(existing: RejillaCroquis[]): RejillaCroquis {
  const usedIds = new Set(existing.map((r) => r.id));
  let index = existing.length + 1;
  while (usedIds.has(`rejilla-${index}`)) {
    index += 1;
  }
  return {
    id: `rejilla-${index}`,
    productos: [],
  };
}

/** Normaliza o migra las rejillas de una zona para que siempre tenga una estructura modular válida. */
export function normalizeZonaRejillas(zona: ZonaCroquis): RejillaCroquis[] {
  if (Array.isArray(zona.rejillas)) {
    return zona.rejillas.map((r, idx) => ({
      id: r.id?.trim() || `${zona.id}-r${idx + 1}`,
      ...(r.nombre?.trim() ? { nombre: r.nombre.trim() } : {}),
      productos: Array.isArray(r.productos) ? [...new Set(r.productos)] : [],
    }));
  }

  const legacyProductos = Array.isArray(zona.productos) ? [...new Set(zona.productos)] : [];
  if (legacyProductos.length === 0) {
    return createDefaultEmptyRejillas(3);
  }

  if (legacyProductos.length <= 4) {
    return legacyProductos.map((id, idx) => ({
      id: `${zona.id}-r${idx + 1}`,
      productos: [id],
    }));
  }

  const chunked: RejillaCroquis[] = [];
  for (let i = 0; i < legacyProductos.length; i += 2) {
    chunked.push({
      id: `${zona.id}-r${chunked.length + 1}`,
      productos: legacyProductos.slice(i, i + 2),
    });
  }
  return chunked;
}

/** Obtiene la lista única y ordenada de productos a partir de las rejillas de una zona. */
export function syncProductosFromRejillas(rejillas: RejillaCroquis[]): number[] {
  const seen = new Set<number>();
  const ordered: number[] = [];
  for (const r of rejillas) {
    for (const id of r.productos) {
      if (!seen.has(id)) {
        seen.add(id);
        ordered.push(id);
      }
    }
  }
  return ordered;
}

/** Reordena una rejilla moviéndola a la posición de otra rejilla destino. */
export function reorderRejillas(rejillas: RejillaCroquis[], fromId: string, toId: string): RejillaCroquis[] {
  if (fromId === toId) return rejillas;
  const fromIdx = rejillas.findIndex((r) => r.id === fromId);
  const toIdx = rejillas.findIndex((r) => r.id === toId);
  if (fromIdx === -1 || toIdx === -1) return rejillas;

  const next = [...rejillas];
  const [moved] = next.splice(fromIdx, 1);
  next.splice(toIdx, 0, moved);
  return next;
}

/** Desplaza una rejilla un paso arriba (-1) o abajo (+1). */
export function moveRejillaByStep(rejillas: RejillaCroquis[], id: string, delta: -1 | 1): RejillaCroquis[] {
  const idx = rejillas.findIndex((r) => r.id === id);
  const targetIdx = idx + delta;
  if (idx === -1 || targetIdx < 0 || targetIdx >= rejillas.length) return rejillas;

  const next = [...rejillas];
  [next[idx], next[targetIdx]] = [next[targetIdx], next[idx]];
  return next;
}

/** Mueve un producto dentro de la misma rejilla o entre rejillas distintas. */
export function moveProductBetweenRejillas(
  rejillas: RejillaCroquis[],
  fromShelfId: string,
  productId: number,
  toShelfId: string,
  targetProductId?: number,
): RejillaCroquis[] {
  if (fromShelfId === toShelfId) {
    if (targetProductId === undefined || targetProductId === productId) return rejillas;
    return rejillas.map((r) => {
      if (r.id !== fromShelfId) return r;
      const fromIdx = r.productos.indexOf(productId);
      const toIdx = r.productos.indexOf(targetProductId);
      if (fromIdx === -1 || toIdx === -1) return r;
      const nextProductos = [...r.productos];
      nextProductos.splice(fromIdx, 1);
      nextProductos.splice(toIdx, 0, productId);
      return { ...r, productos: nextProductos };
    });
  }

  return rejillas.map((r) => {
    if (r.id === fromShelfId) {
      return { ...r, productos: r.productos.filter((id) => id !== productId) };
    }
    if (r.id === toShelfId) {
      const withoutDup = r.productos.filter((id) => id !== productId);
      if (targetProductId !== undefined) {
        const targetIdx = withoutDup.indexOf(targetProductId);
        if (targetIdx !== -1) {
          withoutDup.splice(targetIdx, 0, productId);
          return { ...r, productos: withoutDup };
        }
      }
      return { ...r, productos: [...withoutDup, productId] };
    }
    return r;
  });
}
