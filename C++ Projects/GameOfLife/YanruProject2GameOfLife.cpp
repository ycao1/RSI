/*
 * File: YanruProject2GameOfLife.cpp
 * Author: Yan-Ru Cao
 * Description: Game of Life game using class Board
 * Date: 5/15/23
 */

// The special include file
#include "Board.h"

int main(void)
{
    // Get the filename from user
    std::string filename;

    // Enter "board1.txt" for the default file (the one given)
    std::cout << "Please Enter Game of Life Starting File (enter 'board1.txt' for default): ";
    std::cin >> filename;

    // Create a board with that file
    Board board(filename);

    // Start the magic!
    board.start(SIZE);
}