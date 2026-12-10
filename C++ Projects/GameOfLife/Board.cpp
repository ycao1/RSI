/*
 * File: Board.cpp
 * Author: Yan-Ru Cao
 * Description: Implementation of Board class
 * Date: 5/8/23
 */

// Include our custom header file
#include "Board.h"

// For copying
#include <algorithm>


Board::Board(std::string file)
{
    // Set the read file name
    read_file_name = file;

    // Open said file
    std::ifstream read_file;
    read_file.open(read_file_name);

    // Check if invalid file
    if (!read_file.is_open())
    {
        std::cout << "Error: File not found" << std::endl;
        exit(1);
    }

    // Seed the board with "-"s to start with
    for (int i = 0; i < SIZE + 2; i++)
        for (int j = 0; j < SIZE + 2; j++)
            board[i][j] = '-';

    // Just a tempoary char to write into
    char temp_char;

    // Starting indices for the seeding
    int i = 1;
    int j = 1;

    // Get all of the chars in the file
    while (read_file.get(temp_char))
    {
        // Check if newline detected
        if (temp_char == '\n')
        {
            // Increase the line count and go back to the start
            i++;
            j = 1;
            continue;
        }

        // Write the char into the board
        board[i][j] = temp_char;

        // Increase to next column
        j++;
    }
}

void Board::start(int max_iterations)
{
    // Run until iterations are over (or no change detected -- see below)
    for (int iteration_counter = 0; iteration_counter < max_iterations; iteration_counter++)
    {
        // Reset the screen and sleep for .7 seconds to make it seem more realistic
        system("sleep 0.7");
        system("clear");

        // Print the current state of the board
        printBoard();

        // Boolean to keep track of if the board changed or not
        bool changed = false;

        // A copy of the current board
        char current_state_copy[SIZE + 2][SIZE + 2];

        // Copy the board
        for (int i = 0; i < SIZE + 2; i++)
            std::copy_n(board[i], SIZE + 2, current_state_copy[i]);

        // For every row ...
        for (int i = 1; i < SIZE + 1; i++)
        {
            // For every column ...
            for (int j = 1; j < SIZE + 1; j++)
            {
                // Count the number of neighbors
                int non = numberOfNeighbors(i, j);

                // Two cases:
                // Case 1: Currently populated
                if (board[i][j] == '*')
                {
                    // If going to die due to overpopulation or loneliness ...
                    if (non < 2 || non > 3)
                    {
                        // Kill and change the "changed" to true
                        current_state_copy[i][j] = '-';
                        changed = true;
                    }
                }

                // Case 2: Not currently populated
                else 
                {
                    // If exactly 3 neighbors ...
                    if (non == 3)
                    {
                        // Arise, my cell! (and change the "changed" to true)
                        current_state_copy[i][j] = '*';
                        changed = true;
                    }
                }
            }
        }

        // Copy back into the main board
        for (int i = 0; i < SIZE + 2; i++)
            std::copy_n(current_state_copy[i], SIZE + 2, board[i]);

        // Check if there is no change
        if (changed == false)
        {
            // No change detected; break
            std::cout << "No further change has occured / stable setup detected. Exiting now" << std::endl;
            break;
        }
    }

}

int Board::numberOfNeighbors(int i, int j)
{
    // Assume 0 neighbors
    int numberOfNeighbors = 0;

    // Add all of the surrounding "*" cells
    for (int m : {-1, 0, 1})
        for (int n : {-1, 0, 1})
            if (board[i + m][j + n] == '*')
                numberOfNeighbors++;

    // Overcounted if current square is alive; minus 1
    if (board[i][j] == '*')
        return numberOfNeighbors - 1;
    
    // Correctly counted
    else
        return numberOfNeighbors;
}

void Board::printBoard(void)
{
    // Print all squares, with newlines between each row
    for (int i = 1; i < SIZE + 1; i++)
    {
        for (int j = 1; j < SIZE + 1; j++)
        {
            std::cout << board[i][j];
        }
        std::cout << std::endl;
    }
}