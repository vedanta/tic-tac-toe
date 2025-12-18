import { motion } from 'framer-motion';
import type { Board as BoardType } from '../../types/game';
import Cell from '../Cell/Cell';
import styles from './Board.module.css';

interface BoardProps {
  board: BoardType;
  winningLine: number[] | null;
  onCellClick: (index: number) => void;
  disabled: boolean;
}

const boardVariants = {
  hidden: { opacity: 0, scale: 0.9 },
  visible: {
    opacity: 1,
    scale: 1,
    transition: {
      duration: 0.5,
      ease: [0.22, 1, 0.36, 1],
      staggerChildren: 0.05,
    },
  },
};

const cellContainerVariants = {
  hidden: { opacity: 0, scale: 0.8 },
  visible: {
    opacity: 1,
    scale: 1,
    transition: {
      duration: 0.3,
      ease: [0.22, 1, 0.36, 1],
    },
  },
};

function Board({ board, winningLine, onCellClick, disabled }: BoardProps) {
  return (
    <motion.div
      className={styles.board}
      variants={boardVariants}
      initial="hidden"
      animate="visible"
      role="grid"
      aria-label="Tic-Tac-Toe board"
    >
      {board.map((value, index) => (
        <motion.div key={index} variants={cellContainerVariants}>
          <Cell
            value={value}
            index={index}
            isWinning={winningLine?.includes(index) ?? false}
            onClick={() => onCellClick(index)}
            disabled={disabled || value !== null}
          />
        </motion.div>
      ))}
    </motion.div>
  );
}

export default Board;
