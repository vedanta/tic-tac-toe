export type Player = 'X' | 'O';

export type CellValue = Player | null;

export type Board = CellValue[];

export type GameStatus = 'playing' | 'won' | 'draw';

export interface GameState {
  board: Board;
  currentPlayer: Player;
  winner: Player | null;
  winningLine: number[] | null;
  gameStatus: GameStatus;
}

export interface WinResult {
  winner: Player | null;
  line: number[] | null;
}
