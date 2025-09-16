# Akari (Light Up) Puzzle Solver in Prolog

This project implements a solver for the Akari puzzle in Prolog. Akari, also known as "Light Up," is a logic puzzle played on a rectangular grid of cells. The goal is to place lights in some of the empty cells so that every empty cell is lit.

## Features

*   **Constraint Satisfaction:** The solver uses Prolog's constraint satisfaction capabilities to find solutions.
*   **Backtracking Search:** Employs backtracking to explore the search space efficiently.
*   **Heuristics:** Includes heuristics to reduce the search space and speed up the solving process.
*   **Board Representation:** Represents the Akari board and its constraints using Prolog facts and rules.
*   **Clear Output:** Provides a visual representation of the solved puzzle.

## Rules of Akari

1.  **Lighting:** Lights emit a beam of light horizontally and vertically, illuminating all cells in that line until blocked by a wall or the edge of the board.
2.  **Illumination:** Every empty cell must be illuminated by at least one light.
3.  **No Light Conflicts:** Lights cannot illuminate each other; that is, no two lights can be placed in cells that can see each other.
4.  **Wall Numbers:** Some cells contain walls with numbers. The number on a wall indicates how many lights must be placed in the cells adjacent to that wall.

## Demo

![Akari Solver Demo](demo.gif)

## Usage

1.  **Define the Puzzle:** Represent the Akari puzzle using Prolog facts in the `akari.pl` file.
    *   `size(Rows, Cols).`: Defines the size of the board.
    *   `wall(X, Y).`: Specifies the location of walls.
    *   `wall_num(X, Y, N).`: Specifies the location of numbered walls and the number of adjacent lights required.

    ```prolog
    size(6, 6).
    wall(1, 2).
    wall_num(3, 3, 4).
    wall_num(1, 1, 0).
    wall_num(3, 5, 3).
    ```

2.  **Load the Solver:** Load the `akari.pl` file into a Prolog interpreter (e.g., SWI-Prolog).

    ```prolog
    ?- consult('akari.pl').
    ```

3.  **Initialize and Solve:** Call the `init_board.` predicate to initialize the board, and then call the `solve.` predicate to find a solution.

    ```prolog
    ?- init_board, solve, print_board.
    ```

4.  **View the Solution:** The `print_board.` predicate will display the solved Akari puzzle, with:
    *   `L`: representing lights
    *   `W`: Walls
    *   Numbers: Numbered walls
    *   `_`: Unlit cells
    *   `/`: Eliminated candidate cells.

## Predicates

*   `size(Rows, Cols)`: Defines the dimensions of the Akari board.
*   `wall(X, Y)`: Declares a wall at position (X, Y).
*   `wall_num(X, Y, N)`: Declares a numbered wall at (X, Y) requiring N adjacent lights.
*   `light(X, Y)`: (Dynamic predicate) Indicates a light at position (X, Y).
*   `unlit(X, Y)`: (Dynamic predicate) Indicates an unlit cell at position (X, Y).
*   `eliminated(X, Y)`: (Dynamic predicate) Indicates a cell that has been eliminated as a candidate for a light.
*   `init_board`: Initializes the board by collecting boundary data and setting all non-wall cells to `unlit`.
*   `solve`: Solves the Akari puzzle using constraint satisfaction and backtracking.
*   `print_board`: Prints the current state of the Akari board to the console.
* `solved`: Checks if the current state is solved.

## Heuristics Used

*   **Wall Number Satisfaction:** Prioritizes placing lights around numbered walls to satisfy their constraints early on.
*   **Elimination:**  Eliminates candidate cells based on the placement of lights and wall constraints.

## Dependencies

*   SWI-Prolog (or any compatible Prolog interpreter)

## License

This project is licensed under the MIT License - see the [LICENSE.md](LICENSE.md) file for details.
