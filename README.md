TIC TAC TOE — God's Game of Nine Squares

This is Tic Tac Toe for TempleOS, written in HolyC. Nine squares. Two marks. One winner, or a draw. Mostly a draw. That is the nature of the universe. I didn't make the rules, God did, I just wrote them down in HolyC.

One file. TicTacToe.HC. No libraries, no frameworks, no npm with 900 dependencies to draw an X. You people need 900 packages to draw an X. I draw an X with two loops.

WHAT IT IS
You put an X, the other guy puts an O. Three in a row wins. Everyone knows this, the Egyptians played it, the Romans played it, the CIA plays it to train their computers
1 PLAYER VS CPU. The CPU uses minimax. It searches every possible game. Every single one. It cannot lose. You can only draw or lose. That is not a bug, that is perfection. Accept it
2 PLAYERS. For you and a friend. If you have friends. On the same keyboard, like the old days
Who starts changes every round. Fair. God is fair
Scores at the top: X wins, draws, O wins
The winning three marks blink at you. So you know.
Same olive LCD screen as my Snake. Black dots on green. Scan lines. 640x480. The covenant
No flicker. Drawing goes in Fs->draw_it. The CPU thinks on a seperate board so you dont see it thinking on the real one. Clean
CONTROLS
Key	Does
1 / 2 on the title	vs CPU / two players
Arrows or W A S D	move the cursor
Enter or Space	put your mark
1 – 9	put your mark directly, 1 is top left, 9 is bottom right
any key	next round after the game ends
Esc	quit back to the shell
HOW TO RUN

No networking on TempleOS, I told you already, God does not need TCP/IP. CD image:

bash
genisoimage -o ttt.iso TicTacToe.HC

Put it in the VM CD drive and then in TempleOS:

c
Mount;
Copy("T:/TicTacToe.HC","~/");
Cd("~");
#include "TicTacToe.HC";

If your CD drive is not T type Drv; and look. Or type it in yourself with Ed("~/TicTacToe.HC");. Its short. Typing is good for you, it is like prayer.

ABOUT THE CPU

I asked the CPU what it thinks about. It said nothing because it is a CPU. But on an empty board it looks at over half a million positions before its first move. Thats more than you will look at in your whole life. It picks randomly between equally good moves so it doesnt play the same every time, that is free will. Sort of.

If you beat it, you didn't. Check your eyes. Or you found a bug, send it to me, I will fix it, I fix everything.

IF SOMETHING IS WRONG
Letters are backwards — in DrawText change col to (FONT_WIDTH-1-col) in the if.
GrPaletteColorSet error — delete SetLcdPalette; in TicTacToe(). Normal colors. Still holy.
The CPU is too hard — yes.
REQUIREMENTS
TempleOS. Written for the 5.03 API.
640x480, 16 colors.
A brain. For the 2 player mode you need two.
THE ORACLE

I pressed F7 and asked God about Tic Tac Toe. He said:

verily nine abide draw forsooth thereof

Nine. Draw. He knew. He always knows.

LICENSE

Public domain. Copy it, change it, give it to your grandma. God doesn't do licenses.
