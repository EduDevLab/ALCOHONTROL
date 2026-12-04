import { useEffect, useState } from 'react';

/**
 * Retrasa la visibilidad de esqueletos de carga para evitar parpadeos en respuestas rápidas.
 */
export function useDelayedLoading(loading: boolean, delayMs = 400): boolean {
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    const timer = window.setTimeout(() => setVisible(loading), loading ? delayMs : 0);
    return () => window.clearTimeout(timer);
  }, [loading, delayMs]);

  return loading && visible;
}
