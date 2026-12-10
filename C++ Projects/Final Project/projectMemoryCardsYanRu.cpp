/*
 * File: projectMemoryCardsYanRu.cpp
 * Author: Yan-Ru Cao
 * Description: A program that displays the memory matching game
 * Date: 12/1/22
 * Credits: My brother, for bug testing
 */

// A bunch of includes
#include <cmath>
#include <cstdlib>
#include <iostream>
#include <string>

// A `#define` that converts two numbers `X` and `Y` to the corrosponding element number
#define convertXYToIndex(X, Y) (LENGTH * Y - LENGTH + X - 1)

// A `#define` that extracts the x-component of a number `n`
#define extractXFromNum(n) ((n) % LENGTH)
// A `#define` that extracts the y-component of a number `n`
#define extractYFromNum(n) (n / LENGTH)

// A `#define` returns the array element (2D) from a given element number (1D)
#define locateCardByIndex(cards, n) (cards[extractYFromNum(n)][extractXFromNum(n)])

// Length of the box
const int LENGTH = 4;

// Just a bunch of highlights that define some color codes (ANSI Escape Codes) to tell the terminal to change color
// NOTE: This will only work on some machines
// See https://en.wikipedia.org/wiki/ANSI_escape_code for more
const std::string HIGHLIGHT_TEXT = "\033[34m";
const std::string ACCENT_TEXT = "\033[32m";
const std::string POP_TEXT = "\033[33m";
const std::string NORMAL_TEXT = "\033[0m";

// Defines a  `Card` (used to represent a card) as just an `int`
typedef int Card;

// Defines a `CardMask` (used to represent if a card is shown - a "mask" for that card) as just a `int` since it has three states
/* States:
        0 - Not shown
        1 - Temporarily shown
        2 - Permanently shown
 */
typedef int CardMask;

// `initializeCards` is a function that will initialize a given array of `Card`s and `CardMask`s
void initializeCards(Card cards[LENGTH][LENGTH], CardMask cardMasks[LENGTH][LENGTH]);

// `showWelcomeScreen` is a function that will show a "welcome" screen
void showWelcomeScreen(void);

// `getCardIndex` is a function that gets a card number from a user and returns the index of that `Card` from the `cards`
int getCardIndex(void);

// `showCards` is a function that, with a given input `Card`s, will show the cards based on the `cardMask`s
void showCards(Card cards[LENGTH][LENGTH], CardMask cardMask[LENGTH][LENGTH]);

// `userFinished` is a function that will return true if all of the `cardMask`s are true, else, returns false
bool userFinished(CardMask cardMask[LENGTH][LENGTH]);

int main(void)
{
    // Seed the random number generator
    srand(time(NULL));

    // Create a variable `cards` that will be the basis of this program
    Card cards[LENGTH][LENGTH];

    // Create the card mask
    CardMask cardMasks[LENGTH][LENGTH];

    // Initialize `cards` and `cardMasks`
    initializeCards(cards, cardMasks);

    // Show a little welcome screen
    showWelcomeScreen();

    // Print the starting board and how it starts
    std::cout << ACCENT_TEXT << "Starting board: \n"
              << NORMAL_TEXT;
    showCards(cards, cardMasks);

    // Repeats until all of the board is cleared (calls `userFinished()`)
    while (!userFinished(cardMasks))
    {
        // Create variables `card1_index` and `card2_index` to represent the cards' index
        int card1_index, card2_index;

        // Set the card numbers to what the user inputted
        card1_index = getCardIndex();
        card2_index = getCardIndex();

        // Repeat the process while the first and second cards are the same, since this won't work
        while (card1_index == card2_index)
        {
            std::cout << ACCENT_TEXT << "I'm sorry, but you picked the same card twice.\n";
            std::cout << "The program will have you enter the numbers again.\n\n" << NORMAL_TEXT << std::endl;
            card1_index = getCardIndex();
            card2_index = getCardIndex();
        }

        // Print a little welcome message
        showWelcomeScreen();
        
        // If the two card's numbers are the same CLEAR
        if (locateCardByIndex(cards, card1_index) == locateCardByIndex(cards, card2_index))
        {
            // Set the cards to shown permanantly
            std::cout << POP_TEXT << "You found a match!\n" << NORMAL_TEXT;
            locateCardByIndex(cardMasks, card1_index) = 2;
            locateCardByIndex(cardMasks, card2_index) = 2;
            std::cout << ACCENT_TEXT << "Boards: \n" << NORMAL_TEXT;
            showCards(cards, cardMasks);
        }
        else
        {
            // Set the cards to show temporarily

            // If the states are 0, then change them to 1 (to avoid the case of overwriting a previously foud card's state)
            if (locateCardByIndex(cardMasks, card1_index) == 0)
                locateCardByIndex(cardMasks, card1_index) = 1;
            if (locateCardByIndex(cardMasks, card2_index) == 0)
                locateCardByIndex(cardMasks, card2_index) = 1;
            std::cout << ACCENT_TEXT << "Board: \n" << NORMAL_TEXT;
            showCards(cards, cardMasks);

            // Reset them to `false` to unshow them if their state is 1 (temporarily show)
            if (locateCardByIndex(cardMasks, card1_index) == 1)
                locateCardByIndex(cardMasks, card1_index) = 0;
            if (locateCardByIndex(cardMasks, card2_index) == 1)
                locateCardByIndex(cardMasks, card2_index) = 0;
        }
    }

    // A string to represent if the user wants to play again
    std::string play_again = "";

    // Print a yay message
    std::cout << ACCENT_TEXT << "Yay, you did it!" << std::endl;

    // Asks if the user wants to play again
    std::cout << "Want to play again? (y/n) " << NORMAL_TEXT << std::endl;
    std::cin >> play_again;

    if (play_again == "y" || play_again == "Y")
    {
        // Repeat the whole thing
        main();
    }

    else
        std::cout << ACCENT_TEXT << "Thanks for playing! Bye for now!" << NORMAL_TEXT << std::endl;

    return 0;
}


void initializeCards(Card cards[LENGTH][LENGTH], CardMask cardMasks[LENGTH][LENGTH])
{
    // Set the numbers
    for (int i = 0; i < LENGTH * LENGTH; i++)
    {
        locateCardByIndex(cards, i) = i / 2 + 1;
    }

    // Seeds all the `cardMask`s to `false`
    for (int i = 0; i < LENGTH * LENGTH; i++)
            locateCardByIndex(cardMasks, i) = false;


    // Randomely swap two numbers to make sure that the board is sufficiently randomized
    for (int j = 0; j < LENGTH * LENGTH; j++)
    {
        // Get the number to switch with
        // Since there are a large number of swaps, swapping with one's self is not much of an issue
        int switchWith = rand() % (LENGTH * LENGTH);

        // Acutually swap the two cards
        Card tempCard = locateCardByIndex(cards, j);
        locateCardByIndex(cards, j) = locateCardByIndex(cards, switchWith);
        locateCardByIndex(cards, switchWith) = tempCard;
    }
}


void showWelcomeScreen(void)
{
    // Clear the terminal and check if it returns something weird
    // Works for my environment
    if (system("clear") != 0)
    {
        std::cout << "Something went wrong with clearing the screen." << std::endl;
        exit(2);
    }

    // Print a little welcome screen
    std::cout << HIGHLIGHT_TEXT << "Welcome to Memory Cards, a game \"by\" Yan-Ru Cao.\n";
    std::cout << "The goal of this game is to find all the matches. At the beginning, " << LENGTH * 2 << " pairs of cards will be randomized on the board shown.\n";
    std::cout << "Then, you will guess to cards (both in the form X_VALUE SPACE Y_VALUE, for example 3 4 and 1 2). Both the x's and y's are from 1 - " << LENGTH << ".\n";
    std::cout << "If the pairs match, the numbers will be flipped over permenantly. Otherwise, it will flip over for that turn.\n";
    std::cout << "Have fun!" << NORMAL_TEXT << std::endl; 
}


int getCardIndex(void)
{
    // The variables in which the x and y coordinates will be stored in
    int x, y;

    // Get the x and y coordinates from the user
    std::cout << "Please enter card you want to select in the form X_VALUE SPACE Y_VALUE (x's and y's are from 1 - " << LENGTH << "): ";

    // If the input is invalid, repeat the process until it is valid
    while (!(std::cin >> x >> y) || x > LENGTH || x < 1 || y > LENGTH || y < 1)
    {
        std::cout << "I'm sorry, but that is not a valid card.\n";
        std::cout << "\tPlease enter card you want to select in the form X_VALUE SPACE Y_VALUE (x's and y's are from 1 - " << LENGTH << "): ";
        std::cin.clear();
        std::cin.ignore(1000, '\n');
    }

    // Repeat that number to the user
    std::cout << "You entered the card (" << x << ", " << y << ")\n\n";

    // Convert the XY to the corrosponding index, and return it
    return convertXYToIndex(x, y);
}


void showCards(Card cards[LENGTH][LENGTH], CardMask cardMask[LENGTH][LENGTH])
{
    // Print out the top row with colors
    std::cout << HIGHLIGHT_TEXT << "  ";
    for (int i = 1; i <= LENGTH; i++)
        std::cout << i << " ";
    std::cout << NORMAL_TEXT << std::endl;

    // For every row afterwards ...
    for (int j = 0; j < LENGTH; j++)
    {
        // Print out the row number formatted
        std::cout << HIGHLIGHT_TEXT << j + 1 << NORMAL_TEXT << " ";

        // For every column in the row ...
        for (int k = 0; k < LENGTH; k++)
        {
            // If the cards's corrosponding `cardMask` is true, print the actual number
            if (cardMask[j][k] != 0)
                if (cardMask[j][k] == 1)
                    std::cout << cards[j][k] << " ";
                else
                    std::cout << POP_TEXT << cards[j][k] << " " << NORMAL_TEXT;

            // If not ...
            else
                std::cout << "* ";
        }

        // An `std::endl` to go to the next line
        std::cout << std::endl;
    }
}


bool userFinished(CardMask cardMasks[LENGTH][LENGTH])
{
    // For every row ...
    for (int i = 0; i < LENGTH; i++)
    {
        // For every column ...
        for (int j = 0; j < LENGTH; j++)
            // If any card is not shown ...
            if (!cardMasks[i][j])
                return false;
    }

    // All cards are shown, return `true`
    return true;
}
