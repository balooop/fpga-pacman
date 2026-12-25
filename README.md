# FPGA maze game: Pac-Man on MAX 10

Our ECE 385 project separates movement from drawing. Game state changes on frame boundaries while the VGA controller scans the screen one pixel at a time.

## From a key press to a pixel

1. The [USB keyboard application](software/usb_kb/main.c) runs on the soft processor. The [top-level module](PacManTop.sv) passes a keycode from the system to the movement logic.
2. [Character movement](character_movement.sv) checks the maze before updating position. Four instances of [Enemy](enemies.sv) maintain separate positions and reset signals.
3. The [VGA controller](VGA_controller.sv) supplies scan coordinates. The [color mapper](Color_Mapper.sv) combines those coordinates with maze, character and coin data to choose the output pixel. It also signals collisions and the end of a game.
4. A [hardware timer](gametimer.sv) counts the board clock independently of the software input loop.

## Hardware and source

The project targeted an Intel MAX 10 (10M50DAF484C7G) with a 50 MHz input clock. The [original lab notes](ORIGINAL.md) cover generating the system from [Platform Designer](pacman_soc.qsys), compiling the FPGA project and building the keyboard software.

This is an archival source selection from our May 2021 submission, not a new game or a stand-alone bitstream. Some modules extend course labs; their original headers are retained. The course USB stack, generated system HDL, board support package, Quartus build database, vendor project settings and compiled outputs are not bundled. Rebuilding requires the corresponding board setup and lab dependencies. No hardware rerun has been performed.
