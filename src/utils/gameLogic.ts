import type { Board, Player, WinResult } from '../types/game';
import { WIN_COMBINATIONS } from './constants';

/**
 * Checks if there is a winner on the board
 * @param board The current game board
 * @returns An object containing the winner and the winning line indices
 */
export function checkWinner(board: Board): WinResult {
  for (const [a, b, c] of WIN_COMBINATIONS) {
    if (board[a] && board[a] === board[b] && board[a] === board[c]) {
      return { winner: board[a] as Player, line: [a, b, c] };
    }
  }
  return { winner: null, line: null };
}

/**
 * Checks if the game is a draw (board full with no winner)
 * @param board The current game board
 * @returns True if the board is full (draw), false otherwise
 */
export function checkDraw(board: Board): boolean {
  return board.every((cell) => cell !== null);
}
