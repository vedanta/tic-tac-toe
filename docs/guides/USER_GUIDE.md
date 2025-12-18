# User Guide

## Tic-Tac-Toe
## Version: 1.0.0

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Getting Started](#2-getting-started)
3. [How to Play](#3-how-to-play)
4. [Game Interface](#4-game-interface)
5. [Accessibility](#5-accessibility)
6. [Tips and Strategies](#6-tips-and-strategies)
7. [FAQ](#7-faq)

---

## 1. Introduction

### 1.1 What is Tic-Tac-Toe?

Tic-Tac-Toe is a classic two-player strategy game. Players take turns placing their marks (X or O) on a 3x3 grid. The first player to get three marks in a row (horizontally, vertically, or diagonally) wins the game.

### 1.2 About This Application

This web application provides:
- A clean, elegant interface for playing Tic-Tac-Toe
- Smooth animations for an enjoyable experience
- Responsive design that works on any device
- Full keyboard accessibility

### 1.3 Who Is This For?

This game is designed for:
- Two players sharing a device
- Anyone wanting a quick, casual game
- Users who appreciate polished design
- People of all ages

---

## 2. Getting Started

### 2.1 Opening the Game

1. Open the game URL in any modern web browser
2. The game loads instantly - no sign-up required
3. You are ready to play!

### 2.2 System Requirements

| Requirement | Minimum |
|-------------|---------|
| Browser | Chrome 80+, Firefox 75+, Safari 13+, Edge 80+ |
| JavaScript | Must be enabled |
| Screen Size | Any (responsive design) |
| Connection | Only needed to load the page initially |

### 2.3 First Look

When you open the game, you will see:

```
+--------------------------------------------+
|                                            |
|              TIC-TAC-TOE                   |
|                                            |
|               X's Turn                     |
|                                            |
|           +-----+-----+-----+              |
|           |     |     |     |              |
|           +-----+-----+-----+              |
|           |     |     |     |              |
|           +-----+-----+-----+              |
|           |     |     |     |              |
|           +-----+-----+-----+              |
|                                            |
|             [ Play Again ]                 |
|                                            |
+--------------------------------------------+
```

---

## 3. How to Play

### 3.1 Basic Rules

1. **Two Players:** X and O take turns
2. **X Goes First:** Player X always starts
3. **Place Your Mark:** Click any empty cell to place your mark
4. **Alternating Turns:** After each move, it becomes the other player's turn
5. **Win Condition:** First to get 3 in a row wins
6. **Draw:** If all 9 cells are filled with no winner, the game is a draw

### 3.2 Winning Combinations

There are 8 ways to win:

**Rows (3 ways):**
```
X X X        . . .        . . .
. . .        X X X        . . .
. . .        . . .        X X X
```

**Columns (3 ways):**
```
X . .        . X .        . . X
X . .        . X .        . . X
X . .        . X .        . . X
```

**Diagonals (2 ways):**
```
X . .        . . X
. X .        . X .
. . X        X . .
```

### 3.3 Step-by-Step Gameplay

1. **Player X's Turn**
   - The header shows "X's Turn"
   - Player X clicks an empty cell
   - An X mark appears with a smooth animation

2. **Player O's Turn**
   - The header updates to "O's Turn"
   - Player O clicks an empty cell
   - An O mark appears with a smooth animation

3. **Continue Alternating**
   - Players continue taking turns
   - Occupied cells cannot be selected

4. **Game Ends**
   - When a player gets 3 in a row: "X Wins!" or "O Wins!" appears
   - If all cells are filled with no winner: "It's a Draw!" appears
   - The winning cells glow to highlight the victory

5. **Play Again**
   - Click the "Play Again" button to start a new game
   - The board clears and X goes first again

---

## 4. Game Interface

### 4.1 Interface Elements

| Element | Location | Purpose |
|---------|----------|---------|
| Title | Top | Shows "Tic-Tac-Toe" |
| Turn Indicator | Below title | Shows whose turn it is |
| Game Board | Center | 3x3 grid for gameplay |
| Status Message | Below board | Shows winner or draw |
| Play Again Button | Bottom | Resets the game |

### 4.2 Visual Feedback

**Player Colors:**
- **X:** Pink/magenta with glow effect
- **O:** Cyan/teal with glow effect

**Game States:**
- **Playing:** Turn indicator shows current player
- **Won:** Winning cells glow golden, winner announced
- **Draw:** "It's a Draw!" displayed in golden

**Interactions:**
- **Hover:** Empty cells slightly brighten
- **Click:** Mark animates in with satisfying motion
- **Win:** Winning line pulses with glow

### 4.3 Animations

The game features smooth animations:
- Game board fades in when loaded
- Marks scale up as they appear
- X and O are drawn with line animations
- Turn indicator transitions smoothly
- Winner announcement bounces in
- Winning cells pulse with glow

---

## 5. Accessibility

### 5.1 Keyboard Navigation

The game is fully playable with keyboard:

| Key | Action |
|-----|--------|
| Tab | Move focus to next cell |
| Shift+Tab | Move focus to previous cell |
| Enter | Place mark in focused cell |
| Space | Place mark in focused cell |

### 5.2 Screen Reader Support

- All cells have descriptive labels (e.g., "Cell 1, empty")
- Game status is announced when changed
- Semantic HTML for proper structure

### 5.3 Visual Accessibility

- High contrast colors
- Clear visual focus indicators
- Large touch/click targets
- No reliance on color alone (shapes differentiate X and O)

---

## 6. Tips and Strategies

### 6.1 Basic Strategies

**For Beginners:**
- Try to control the center cell - it is part of 4 winning combinations
- Watch for when your opponent has two in a row - block them!
- Try to create two ways to win at once (a "fork")

**Corner Strategy:**
- Corners are strong positions - they are part of 3 winning combinations
- If X takes center, O should take a corner
- Control opposite corners to create winning opportunities

### 6.2 The Perfect Game

Tic-Tac-Toe is a "solved" game:
- With perfect play from both sides, the game always ends in a draw
- X has a slight advantage going first
- The center is the strongest first move for X

### 6.3 Fun Variations

Try these house rules for added challenge:
- **Speed Round:** Each player has 3 seconds to move
- **Reverse:** Try to force your opponent to get 3 in a row
- **Tournament:** Best of 5 games, alternate who goes first

---

## 7. FAQ

### General Questions

**Q: Do I need to create an account?**
A: No. The game is completely free and requires no sign-up.

**Q: Can I play against the computer?**
A: Not currently. This version is designed for two human players on the same device.

**Q: Does the game save my progress?**
A: No. Games are not saved. When you close the browser, the game resets.

**Q: Can I play on my phone?**
A: Yes! The game is fully responsive and works on mobile devices.

### Gameplay Questions

**Q: Why can I not click on a cell?**
A: Either the cell is already occupied, or the game is over. Click "Play Again" to start fresh.

**Q: Who goes first?**
A: X always goes first. After clicking "Play Again," X starts again.

**Q: What happens when it is a draw?**
A: If all 9 cells are filled and no one has won, the message "It's a Draw!" appears.

### Technical Questions

**Q: The animations are not smooth. What can I do?**
A: Try using a modern browser like Chrome or Firefox. Close other heavy applications.

**Q: The game is not loading. What should I do?**
A: Ensure JavaScript is enabled. Try refreshing the page. Check your internet connection.

**Q: Can I play offline?**
A: After the initial load, the game works offline. However, refreshing requires an internet connection.

---

## 8. Quick Reference

### Controls Summary

| Action | Mouse | Keyboard |
|--------|-------|----------|
| Select cell | Click | Enter or Space |
| Navigate cells | - | Tab / Shift+Tab |
| Reset game | Click "Play Again" | Tab to button, Enter |

### Game Flow

```
1. X clicks a cell
2. O clicks a cell
3. Repeat until win or draw
4. Click "Play Again" for new game
```

---

Enjoy playing Tic-Tac-Toe!
