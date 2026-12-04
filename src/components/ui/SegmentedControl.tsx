import { useLayoutEffect, useRef, type ReactNode } from 'react';

export interface SegmentedOption<T extends string> {
  id: T;
  label: ReactNode;
  icon?: ReactNode;
}

interface SegmentedControlProps<T extends string> {
  options: Array<SegmentedOption<T>>;
  value: T;
  onChange: (value: T) => void;
  ariaLabel: string;
  compact?: boolean;
}

/**
 * Control segmentado con píldora deslizante por CSS puro (sin medición FLIP de layoutId).
 */
export function SegmentedControl<T extends string>({
  options,
  value,
  onChange,
  ariaLabel,
  compact = false,
}: SegmentedControlProps<T>) {
  const pillRef = useRef<HTMLSpanElement | null>(null);
  const btnRefs = useRef<Record<string, HTMLButtonElement | null>>({});

  useLayoutEffect(() => {
    const btn = btnRefs.current[value];
    const pill = pillRef.current;
    if (btn && pill) {
      pill.style.width = `${btn.offsetWidth}px`;
      pill.style.transform = `translateX(${btn.offsetLeft}px)`;
      pill.style.opacity = '1';
    }
  }, [value, options]);

  return (
    <div
      className="segmented-control"
      role="tablist"
      aria-label={ariaLabel}
      style={{ position: 'relative' }}
    >
      <span
        ref={pillRef}
        aria-hidden="true"
        style={{
          position: 'absolute',
          top: 4,
          bottom: 4,
          left: 0,
          width: 0,
          opacity: 0,
          borderRadius: 'var(--radius-pill)',
          background: 'var(--accent-gold)',
          transition: 'transform 250ms cubic-bezier(0.22, 1.18, 0.36, 1), width 250ms cubic-bezier(0.22, 1.18, 0.36, 1)',
          pointerEvents: 'none',
          zIndex: 0,
        }}
      />
      {options.map((opt) => {
        const selected = opt.id === value;
        return (
          <button
            key={opt.id}
            ref={(el) => {
              btnRefs.current[opt.id] = el;
            }}
            type="button"
            role="tab"
            aria-selected={selected}
            className={`segmented-btn ${selected ? 'is-active' : ''}`}
            style={{
              zIndex: 1,
              ...(compact ? { height: 28, padding: '0 11px' } : {}),
            }}
            onClick={() => onChange(opt.id)}
          >
            {opt.icon && <span style={{ display: 'inline-flex' }}>{opt.icon}</span>}
            <span>{opt.label}</span>
          </button>
        );
      })}
    </div>
  );
}
