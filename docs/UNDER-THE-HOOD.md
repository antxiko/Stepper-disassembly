# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 5,884 bytes |
| Data | 10,500 bytes |
| Instructions | 2,791 |
| Commented | 1,174, 42.1% |
| Routines and labels | 330 |
| sha1 of the dump | `1fa7398005fb0bd7075141035e8d888197162030` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 433 are written by hand, besides the names of the routines; the rest say which variable, which data or which routine each thing is.

## A floor in 256 bytes

The floors are **half of the cartridge**. Each has twenty rows of 32 squares **at two bits per square**: nothing, wall, dot or ladder. After that comes a list with everything else, three bytes per thing: what it is and where (`despliega_los_pisos`, 0x82C9).

At start-up all 32 go to RAM at four bits per square, so that the editor can put anything anywhere.

## Everything is looked up on the floor

The game does not look at the screen, but at a copy with **one byte per square**. What is at the centre of the body decides what happens (`mira_lo_que_pisa`, 0x893E). Enemies **mark the square they are on**, so as not to overlap (`marca_la_casilla`, 0x8D84).

## The jump is a list

How far you rise on each turn is written down, and the high jump is **another list with four more steps** (`salta`, 0x8BA3).

## The slots, in half a byte

Each slot keeps in one half the colour it asks for and in the other the one you took. To know whether they are in order, the two halves are swapped and **the byte has to stay the same** (`mira_una_ranura`, 0x849F).

## Both sides from one drawing

The drawings that face left are not stored: they are flipped at start-up (`vuelve_un_sprite`, 0x960B).

![the sprites](imagenes/sprites.png)

*The sprites, in white, already flipped.*

## What has been checked

- The scenes were set up by writing the floor, the place of the man and the enemies or the bar into memory, and then letting the game run on our emulator.
- The stars in order and out of order, how high the P makes you jump, that the red one does not kill, that the apple makes a ladder in the wall and that only the purple one hides.
- There is another dump with the title screen changed to another signature. We have not used it.
- We have not tried saving and loading the editor's tape, nor the game on a real MSX.
