# Architecture

[← Back to README](../README.md)

The game is a single-file DOS COM program that starts at offset `100h`. Code, data and stack share one 64 KB segment.

- [Program flow](#program-flow)
- [Modules](#modules)
- [Memory layout](#memory-layout)
- [Algorithms](#algorithms)
- [Rendering](#rendering)
- [Account file](#account-file)
- [Interrupts](#interrupts)

## Program flow

```mermaid
flowchart TD
    S([Start]) --> L[Set video mode, seed random numbers,<br>load saved account]
    L --> P[Player portal]
    P -- 1 --> SU[Create account]
    P -- 2 --> LO[Login]
    P -- 3 --> X([Exit])
    SU --> P
    LO -- Username matches --> M[Main menu]
    M -- 1 --> G[New round]
    M -- 2 --> H[How to play]
    M -- 3 --> D[Select difficulty]
    M -- 4 --> P
    M -- 5 --> X
    H --> M
    D --> M
    G --> K[Draw screen and read key]
    K -- Move, flag or reveal --> K
    K -- Win or mine --> R[Result screen]
    K -- Esc --> M
    K -- R --> G
    R -- R --> G
    R -- Enter or Esc --> M
```

## Modules

| Module | Procedures and labels | Responsibility |
|:---|:---|:---|
| Board and mines | `init_board`, `random_cell`, `generate_board` | Reset the round, place mines, calculate clues |
| Neighbor iterator | `begin_neighbors`, `next_neighbor` | Visit the valid cells around a cell |
| Controls | `game_loop`, `key_movement`, `selected_index` | Read keys and move the selector |
| Flag and reveal | `toggle_flag`, `reveal_cell`, `flood_reveal`, `open_safe_cell` | Change the state of cells |
| Status and results | `count_move`, `check_win`, `result_keys` | Count moves and end the round |
| Accounts | `save_account`, `load_account`, `valid_email`, `valid_name` | Validate, save and load the player |
| Display | `draw_game`, `frame`, `text_at`, `number_at` | Write text, numbers and colors |

## Memory layout

The board is stored as three arrays of 25 bytes. A cell at a given row and column, both counted from 0, has the index `row × 5 + column`.

| Array | Values |
|:---|:---|
| `board` | `0` to `8` = clue, `9` = mine |
| `state` | `0` = hidden, `1` = revealed, `2` = flagged |
| `queue` | Indexes of blank cells waiting to be processed by the flood fill |

| Variable | Size | Purpose |
|:---|:---|:---|
| `selRow`, `selCol` | byte | Selector position |
| `mineCount` | byte | 3, 5 or 7, depending on difficulty |
| `safeCount` | byte | Safe cells revealed so far |
| `flagCount` | byte | Flags on the board |
| `moves` | word | Successful reveals and flag changes |
| `result` | byte | `0` = playing, `1` = win, `2` = loss |
| `firstMove` | byte | `1` until the mines are placed |
| `seed` | word | Current random number state |

## Algorithms

### Random mine placement

`random_cell` uses a 16-bit linear congruential generator:

```text
seed  = (seed × 25173 + 13849) mod 65536
index = seed mod 25
```

The first seed comes from the BIOS clock. `generate_board` runs on the first reveal and tries again whenever the index is the selected cell or already holds a mine.

### Neighbor iterator

Clue calculation and flood fill both need the cells around a given cell. `begin_neighbors` stores the center cell, and each call to `next_neighbor` returns the next valid index in `BX` with the carry flag clear. The carry flag is set when no neighbors are left.

Positions outside the board need no separate check for negative numbers. Row or column −1 is stored as `FFh`, so one unsigned comparison with 5 rejects both edges.

### Flood fill

Opening a blank cell opens every connected blank cell and the numbers around them. The program uses a queue instead of recursion, which keeps stack use small and predictable:

1. Reveal the selected cell. If its clue is 0, add it to the queue.
2. Take the next cell from the queue and visit its neighbors.
3. Reveal each hidden neighbor. If its clue is 0, add it to the queue.
4. Stop when the queue is empty.

Each cell is marked as revealed before it is added, so no cell enters the queue twice. A 25-byte queue is therefore always large enough. Flagged cells are skipped.

### Win condition

The player wins when `safeCount = 25 − mineCount`. Flags do not affect the result.

## Rendering

Text is written directly to video memory at segment `B800h`. Each character uses two bytes, the character and its color, so a position on the 80 × 25 screen has the offset:

```text
offset = (row × 80 + column) × 2
```

The header and footer are drawn once. During play, the board is redrawn in place and only the message row is cleared. This avoids the flicker caused by clearing the whole screen after every key.

## Account file

The account is saved in `PLAYER.DAT` as a fixed 63-byte record:

| Offset | Size | Content |
|---:|---:|:---|
| 0 | 1 | Username length (1 to 20) |
| 1 | 21 | Username, ending with a zero byte |
| 22 | 41 | Email, ending with a zero byte |

When the program starts, a file with the wrong size or an invalid name length is ignored. The data is not encrypted, so the file is excluded from Git.

## Interrupts

| Interrupt | Function | Purpose |
|:---|:---|:---|
| `INT 10h` | `AH=00h` | Set 80 × 25 text mode |
| `INT 10h` | `AH=02h` | Move the cursor |
| `INT 10h` | `AH=06h` | Clear part of the screen |
| `INT 16h` | `AH=00h` | Read a key |
| `INT 1Ah` | `AH=00h` | Read the clock for the random seed |
| `INT 21h` | `AH=0Ah` | Read a line of text |
| `INT 21h` | `AH=3Ch`, `3Dh`, `3Eh` | Create, open and close the account file |
| `INT 21h` | `AH=3Fh`, `40h` | Read and write the account file |
| `INT 21h` | `AH=4Ch` | End the program |
