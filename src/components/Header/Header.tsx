import { motion, AnimatePresence } from 'framer-motion';
import type { Player, GameStatus as GameStatusType } from '../../types/game';
import styles from './Header.module.css';

interface HeaderProps {
  currentPlayer: Player;
  gameStatus: GameStatusType;
}

const turnVariants = {
  initial: { opacity: 0, y: -10 },
  animate: { opacity: 1, y: 0 },
  exit: { opacity: 0, y: 10 },
};

function Header({ currentPlayer, gameStatus }: HeaderProps) {
  const isPlaying = gameStatus === 'playing';

  return (
    <header className={styles.header}>
      <h1 className={styles.title}>Tic-Tac-Toe</h1>
      <div className={styles.turnIndicator}>
        <AnimatePresence mode="wait">
          {isPlaying && (
            <motion.span
              key={currentPlayer}
              className={`${styles.turn} ${styles[`turn${currentPlayer}`]}`}
              variants={turnVariants}
              initial="initial"
              animate="animate"
              exit="exit"
              transition={{
                duration: 0.2,
                ease: [0.22, 1, 0.36, 1],
              }}
            >
              {currentPlayer}'s Turn
            </motion.span>
          )}
        </AnimatePresence>
      </div>
    </header>
  );
}

export default Header;
