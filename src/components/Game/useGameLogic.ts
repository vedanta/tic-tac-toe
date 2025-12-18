import { useState, useCallback } from 'react';
import type { GameState, Player } from '../../types/game';
import { INITIAL_GAME_STATE } from '../../utils/constants';
import { checkWinner, checkDraw } from '../../utils/gameLogic';

interface UseGameLogicReturn extends GameState {
  handleCellClick: (index: number) => void;
  handleReset: () => void;
}

export function useGameLogic(): UseGameLogicReturn {
  const [gameState, setGameState] = useState<GameState>(INITIAL_GAME_STATE);

  const handleCellClick = useCallback((index: number) => {
    setGameState((prevState) => {
      // Ignore clicks if game is over or cell is occupied
      if (prevState.gameStatus !== 'playing' || prevState.board[index] !== null) {
        return prevState;
      }

      // Create new board with the mark
      const newBoard = [...prevState.board];
      newBoard[index] = prevState.currentPlayer;

      // Check for winner
      const { winner, line } = checkWinner(newBoard);

      if (winner) {
        return {
          ...prevState,
          board: newBoard,
          winner,
          winningLine: line,
          gameStatus: 'won',
        };
      }

      // Check for draw
      if (checkDraw(newBoard)) {
        return {
          ...prevState,
          board: newBoard,
          gameStatus: 'draw',
        };
      }

      // Continue game with next player
      const nextPlayer: Player = prevState.currentPlayer === 'X' ? 'O' : 'X';

      return {
        ...prevState,
        board: newBoard,
        currentPlayer: nextPlayer,
      };
    });
  }, []);

  const handleReset = useCallback(() => {
    setGameState({ ...INITIAL_GAME_STATE, board: Array(9).fill(null) });
  }, []);

  return {
    ...gameState,
    handleCellClick,
    handleReset,
  };
}
