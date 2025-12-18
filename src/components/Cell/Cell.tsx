import { motion, AnimatePresence } from 'framer-motion';
import type { CellValue } from '../../types/game';
import styles from './Cell.module.css';

interface CellProps {
  value: CellValue;
  index: number;
  isWinning: boolean;
  onClick: () => void;
  disabled: boolean;
}

const markVariants = {
  hidden: { scale: 0, opacity: 0 },
  visible: {
    scale: 1,
    opacity: 1,
    transition: {
      type: 'spring',
      stiffness: 300,
      damping: 20,
    },
  },
  exit: {
    scale: 0,
    opacity: 0,
    transition: {
      duration: 0.2,
    },
  },
};

const winningVariants = {
  initial: {},
  winning: {
    boxShadow: [
      '0 0 0 rgba(251, 191, 36, 0)',
      '0 0 30px rgba(251, 191, 36, 0.6)',
      '0 0 15px rgba(251, 191, 36, 0.4)',
    ],
    transition: {
      duration: 1.5,
      repeat: Infinity,
      repeatType: 'reverse' as const,
    },
  },
};

function Cell({ value, index, isWinning, onClick, disabled }: CellProps) {
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      if (!disabled) {
        onClick();
      }
    }
  };

  const cellClassName = [
    styles.cell,
    isWinning && styles.winning,
    !disabled && !value && styles.clickable,
  ]
    .filter(Boolean)
    .join(' ');

  return (
    <motion.button
      className={cellClassName}
      onClick={onClick}
      onKeyDown={handleKeyDown}
      disabled={disabled}
      tabIndex={disabled && value !== null ? -1 : 0}
      aria-label={`Cell ${index + 1}, ${value || 'empty'}`}
      role="gridcell"
      variants={winningVariants}
      initial="initial"
      animate={isWinning ? 'winning' : 'initial'}
      whileHover={!disabled && !value ? { scale: 1.02, backgroundColor: 'var(--color-surface-hover)' } : {}}
      whileTap={!disabled && !value ? { scale: 0.98 } : {}}
    >
      <AnimatePresence mode="wait">
        {value && (
          <motion.span
            key={value}
            className={`${styles.mark} ${styles[`mark${value}`]}`}
            variants={markVariants}
            initial="hidden"
            animate="visible"
            exit="exit"
          >
            {value === 'X' ? (
              <svg viewBox="0 0 100 100" className={styles.markSvg}>
                <motion.line
                  x1="20" y1="20" x2="80" y2="80"
                  stroke="currentColor"
                  strokeWidth="10"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.3, ease: 'easeOut' }}
                />
                <motion.line
                  x1="80" y1="20" x2="20" y2="80"
                  stroke="currentColor"
                  strokeWidth="10"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.3, ease: 'easeOut', delay: 0.1 }}
                />
              </svg>
            ) : (
              <svg viewBox="0 0 100 100" className={styles.markSvg}>
                <motion.circle
                  cx="50" cy="50" r="35"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="10"
                  strokeLinecap="round"
                  initial={{ pathLength: 0 }}
                  animate={{ pathLength: 1 }}
                  transition={{ duration: 0.4, ease: 'easeOut' }}
                />
              </svg>
            )}
          </motion.span>
        )}
      </AnimatePresence>
    </motion.button>
  );
}

export default Cell;
