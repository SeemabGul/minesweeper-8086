# Testing

[← Back to README](../README.md)

## Test cases

These cases were run in DOSBox 0.74-3 on a build made with the NASM assembler, after converting the source to NASM syntax.

| # | Action | Expected result | Result |
|---:|:---|:---|:---:|
| 1 | Log in before creating an account | "No account exists" message | Pass |
| 2 | Sign up with the email `bademail` | Invalid email message | Pass |
| 3 | Sign up with the username `bad!name` | Invalid username message | Pass |
| 4 | Sign up with valid details | Account created | Pass |
| 5 | Log in with a different username | "Username does not match" message | Pass |
| 6 | Log in with the correct username | Main menu opens with a welcome message | Pass |
| 7 | Select each difficulty | Menu shows Easy, Medium or Hard | Pass |
| 8 | Place a flag | Flag appears and the flag counter increases | Pass |
| 9 | Reveal a flagged cell | Reveal is blocked with a message | Pass |
| 10 | Reveal a blank cell | Connected safe cells open | Pass |
| 11 | Reveal every safe cell | Victory message | Pass |
| 12 | Reveal a mine | Game over message, all mines shown | Pass |
| 13 | Press Enter on the result screen | Main menu opens | Pass |

## Simulated games

The game logic was also run through 1,500 random rounds in a CPU emulator, across all three difficulty levels. After every action, the board, counters and result were compared with a separate reference version of the rules.

| Check | Result |
|:---|:---:|
| Correct number of mines | Pass |
| First revealed cell is never a mine | Pass |
| Every clue matches the surrounding mines | Pass |
| Flood fill opens exactly the right cells | Pass |
| Flags never exceed the number of mines | Pass |
| Win and loss detected at the right moment | Pass |

These rounds ended in 332 wins and 1,168 losses.

## Issue found and fixed

**Safe cell counter showed the wrong number.** When the counter dropped from two digits to one, the second digit stayed on the screen, so 9 appeared as 90. The program now clears the old digits before writing the new value.
