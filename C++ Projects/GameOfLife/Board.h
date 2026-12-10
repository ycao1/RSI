/*
 * File: Board.h
 * Author: Yan-Ru Cao
 * Description: Header file of Board class
 * Date: 5/8/23
 */

// Include guard
#pragma once

#include <fstream>
#include <string>
#include <iostream>

// Size of board and max iterations
const int SIZE = 10;

class Board {
    private:
        // The magical board
        char board[SIZE + 2][SIZE + 2];

        // The filename that is read
        std::string read_file_name;

    public:
        // Construtor
        // Given a filename, seeds the board
        Board(std::string);

        // Start the magic; where everything actually happens
        void start(int);

        // Helper function for number of neighbors
        int numberOfNeighbors(int, int);

        // Helper function to print the whole board
        void printBoard(void);
};
