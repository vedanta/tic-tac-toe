import { motion, AnimatePresence } from 'framer-motion';
import type { Player, GameStatus as GameStatusType } from '../../types/game';
import styles from './GameStatus.module.css';

interface GameStatusProps {
  gameStatus: GameStatusType;
  winner: Player | null;
}

const statusVariants = {
  hidden: { opacity: 0, scale: 0.8, y: 20 },
  visible: {
    opacity: 1,
    scale: 1,
    y: 0,
    transition: {
      type: 'spring',
      stiffness: 400,
      damping: 25,
    },
  },
  exit: {
    opacity: 0,
    scale: 0.8,
    y: -20,
    transition: { duration: 0.2 },
  },
};

function GameStatus({ gameStatus, winner }: GameStatusProps) {
  const getMessage = (): string => {
    if (gameStatus === 'won' && winner) {
      return `${winner} Wins!`;
    }
    if (gameStatus === 'draw') {
      return "It's a Draw!";
    }
    return '';
  };

  const getStatusClass = (): string => {
    if (winner === 'X') return styles.winnerX;
    if (winner === 'O') return styles.winnerO;
    return styles.draw;
  };

  const message = getMessage();
  const isVisible = gameStatus !== 'playing';

  return (
    <div className={styles.container}>
      <AnimatePresence mode="wait">
        {isVisible && (
          <motion.div
            key={gameStatus}
            className={`${styles.status} ${getStatusClass()}`}
            variants={statusVariants}
            initial="hidden"
            animate="visible"
            exit="exit"
          >
            <span className={styles.message}>{message}</span>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}

export default GameStatus;
