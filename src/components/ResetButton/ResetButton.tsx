import { motion } from 'framer-motion';
import styles from './ResetButton.module.css';

interface ResetButtonProps {
  onReset: () => void;
}

function ResetButton({ onReset }: ResetButtonProps) {
  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault();
      onReset();
    }
  };

  return (
    <motion.button
      className={styles.button}
      onClick={onReset}
      onKeyDown={handleKeyDown}
      whileHover={{
        scale: 1.02,
        boxShadow: '0 0 25px var(--color-accent-glow)',
      }}
      whileTap={{ scale: 0.98 }}
      transition={{
        type: 'spring',
        stiffness: 400,
        damping: 25,
      }}
    >
      Play Again
    </motion.button>
  );
}

export default ResetButton;
