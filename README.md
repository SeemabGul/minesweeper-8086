<div align="center">

# 💣 MINESWEEPER 8086

### 🚩 A Classic Puzzle Game in Assembly Language

**Read the clues. Flag the mines. Clear the board.**

![Language](https://img.shields.io/badge/language-8086%20Assembly-1f6feb)
![Platform](https://img.shields.io/badge/platform-DOS%20%7C%20emu8086-2da44e)
![Format](https://img.shields.io/badge/format-COM%20program-8250df)
![Course](https://img.shields.io/badge/course-COAL-bf8700)

<img src="assets/gameplay.gif" alt="A full round: moving the selector, placing a flag, opening blank cells and winning" width="720">

</div>

---

## 📌 Table of Contents

- [About the Project](#-about-the-project)
- [Project Objectives](#-project-objectives)
- [Game Features](#-game-features)
- [Technologies Used](#-technologies-used)
- [How to Run](#-how-to-run)
- [Controls and Rules](#-controls-and-rules)
- [Game Flowchart](#-game-flowchart)
- [COAL Concepts](#-coal-concepts)
- [Game Screenshots](#-game-screenshots)
- [Project Structure](#-project-structure)
- [Project Documentation](#-project-documentation)
- [Known Limitations](#-known-limitations)
- [Team](#-team)

---

## 🎮 About the Project

**Minesweeper 8086** is a complete 5 × 5 Minesweeper game built as a semester project for Computer Organization and Assembly Language (COAL). The player creates an account, chooses a difficulty level and clears the board without hitting a mine.

It uses only original 8086 instructions, BIOS and DOS interrupts, and direct writes to video memory. There are no libraries or macros.

## 🎯 Project Objectives

- Build a complete, playable game using only 8086 instructions.
- Store and process a game board with arrays and indexed addressing.
- Implement random mine placement and a flood fill algorithm in Assembly.
- Validate keyboard input and save the player's account to a file.
- Draw a fast, colorful interface through direct video memory access.

## ✨ Game Features

- 🛡 **Safe first move:** mines are placed after the first reveal, so the first cell is never a mine.
- 🌊 **Automatic opening:** blank cells open their neighbors through a breadth-first flood fill.
- 🎯 **Three difficulty levels:** 3, 5 or 7 mines.
- ⚡ **Fast rendering:** the board is updated in place in video memory instead of clearing the screen on every key.
- 📊 **Live dashboard:** mines, flags, moves, score and safe cells left.
- 🔐 **Saved account:** sign-up with input validation, stored in a file between sessions.

## 💻 Technologies Used

| Technology | Purpose |
|:---|:---|
| 8086 Assembly Language | Game logic, screens and file handling |
| emu8086 | Assembling and running the game |
| DOSBox | Testing and smoother gameplay |
| BIOS and DOS interrupts | Screen, keyboard, clock and file access |

## 🚀 How to Run

**Requirements:** [emu8086](https://emu8086.com) on Windows.

1. Download this repository with **Code → Download ZIP** and extract it.
2. Open `src/Minesweeper.asm` in emu8086.
3. Click **Emulate**, then **Run**.
4. Choose **Create account**, then log in with the same username.
5. Choose **Start game**.

For smoother play, compile the file to a `.com` program in emu8086 and run that program in [DOSBox](https://www.dosbox.com).

## 👾 Controls and Rules

| Key | Action |
|:---|:---|
| <kbd>↑</kbd> <kbd>↓</kbd> <kbd>←</kbd> <kbd>→</kbd> or <kbd>W</kbd> <kbd>A</kbd> <kbd>S</kbd> <kbd>D</kbd> | Move the selector |
| <kbd>Enter</kbd> or <kbd>Space</kbd> | Reveal the selected cell |
| <kbd>F</kbd> | Place or remove a flag |
| <kbd>R</kbd> | Start a new round |
| <kbd>Esc</kbd> | Return to the main menu |

**Rules**

Reveal every safe cell without hitting a mine. A number shows how many of the eight surrounding cells contain mines. Each safe cell is worth 10 points.

| Difficulty | Mines | Safe cells | Maximum score |
|:---|---:|---:|---:|
| Easy | 3 | 22 | 220 |
| Medium (default) | 5 | 20 | 200 |
| Hard | 7 | 18 | 180 |

## 🔄 Game Flowchart

This is what happens when the player reveals a cell:

```mermaid
flowchart TD
    A[Reveal selected cell] --> B{Flagged or<br>already open?}
    B -- Yes --> C[Show a message]
    B -- No --> D{First reveal?}
    D -- Yes --> E[Place mines and<br>calculate clues]
    D -- No --> F{Mine?}
    E --> F
    F -- Yes --> G[Game over]
    F -- No --> H[Open cell and<br>connected blank cells]
    H --> I{All safe cells<br>open?}
    I -- Yes --> J[Victory]
    I -- No --> K[Wait for next key]
```

📄 **[View the complete program flowchart](docs/ARCHITECTURE.md#program-flow)**

## 🧠 COAL Concepts

| Concept | Where it appears |
|:---|:---|
| Arrays and indexed addressing | `board`, `state` and `queue`, 25 bytes each |
| Procedures and the stack | Registers saved with `PUSH` and restored with `POP` |
| Multiplication and division | Row and column to index, random numbers, decimal output |
| Carry flag as a return value | `next_neighbor` sets `CF` when no neighbors are left |
| String instructions | `LODSB`, `STOSW` and `REP STOSW` for screen output |
| Direct video memory | Text and colors written to segment `B800h` |
| BIOS interrupts | `INT 10h` screen, `INT 16h` keyboard, `INT 1Ah` clock |
| DOS interrupts | `INT 21h` text input, file access and program exit |

## 📸 Game Screenshots

| Flag placed | Blank cells opened |
|:---:|:---:|
| ![Flag placed on the board](assets/screenshots/07-flag.png) | ![Connected blank cells opened](assets/screenshots/08-flood-fill.png) |
| **Victory** | **Game over** |
| ![Victory screen](assets/screenshots/09-victory.png) | ![Game over screen with mines shown](assets/screenshots/10-game-over.png) |

<details>
<summary><b>Show the account, menu and help screens</b></summary>
<br>

| Player portal | Create account |
|:---:|:---:|
| ![Player portal](assets/screenshots/01-player-portal.png) | ![Create account](assets/screenshots/02-create-account.png) |
| **Login** | **Main menu** |
| ![Login](assets/screenshots/03-login.png) | ![Main menu](assets/screenshots/04-main-menu.png) |
| **How to play** | **Select difficulty** |
| ![How to play](assets/screenshots/05-how-to-play.png) | ![Select difficulty](assets/screenshots/06-difficulty.png) |

</details>

## 📁 Project Structure

```text
minesweeper-8086/
├── src/
│   └── Minesweeper.asm      Complete source code
├── docs/
│   ├── ARCHITECTURE.md      Program flow, memory layout and algorithms
│   └── TESTING.md           Test cases and results
├── assets/
│   ├── gameplay.gif         Recorded round
│   └── screenshots/         All game screens
├── .gitattributes
├── .gitignore
└── README.md
```

## 📚 Project Documentation

- 📄 **[Architecture](docs/ARCHITECTURE.md):** program flow, memory layout, algorithms and interrupts
- 📄 **[Testing](docs/TESTING.md):** test cases, simulated games and the bug that was fixed

## 📝 Known Limitations

- The login checks the username only. There is no password.
- One account is stored at a time, and a new sign-up replaces the old one.
- The board size is fixed at 5 × 5.
- Scores are not saved after a round.

## 👥 Team

- Asma Zamir
- Seemab Gul
- Najam u Sahar

---

<div align="center">
<strong>MINESWEEPER 8086</strong><br>
<sub>Computer Organization and Assembly Language · Semester Project</sub>
</div>
