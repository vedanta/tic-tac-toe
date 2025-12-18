import { motion } from 'framer-motion';
import { useGameLogic } from './useGameLogic';
import Header from '../Header/Header';
import Board from '../Board/Board';
import GameStatus from '../GameStatus/GameStatus';
import ResetButton from '../ResetButton/ResetButton';
import styles from './Game.module.css';

const containerVariants = {
  hidden: { opacity: 0, y: 20 },
  visible: {
    opacity: 1,
    y: 0,
    transition: {
      duration: 0.6,
      ease: [0.22, 1, 0.36, 1],
      staggerChildren: 0.1,
    },
  },
};

const itemVariants = {
  hidden: { opacity: 0, y: 10 },
  visible: {
    opacity: 1,
    y: 0,
    transition: {
      duration: 0.4,
      ease: [0.22, 1, 0.36, 1],
    },
  },
};

function Game() {
  const {
    board,
    currentPlayer,
    winner,
    winningLine,
    gameStatus,
    handleCellClick,
    handleReset,
  } = useGameLogic();

  return (
    <motion.div
      className={styles.game}
      variants={containerVariants}
      initial="hidden"
      animate="visible"
    >
      <motion.div variants={itemVariants}>
        <Header currentPlayer={currentPlayer} gameStatus={gameStatus} />
      </motion.div>

      <motion.div variants={itemVariants}>
        <Board
          board={board}
          winningLine={winningLine}
          onCellClick={handleCellClick}
          disabled={gameStatus !== 'playing'}
        />
      </motion.div>

      <GameStatus gameStatus={gameStatus} winner={winner} />

      <motion.div variants={itemVariants}>
        <ResetButton onReset={handleReset} />
      </motion.div>
    </motion.div>
  );
}

export default Game;
