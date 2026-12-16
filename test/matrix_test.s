// Assembly code to light up a pixel on the matrix
// starts on line 50
addi x2 x2 0x40 // add 64 to x2 | 04010113
sw x2 FFFFFFF0(x0) // store 64 (from x2) into FFFFFFF0 | fe202823 // light up a pixel on top half of matrix
sw x2 FFFFFFF1(x0) // store 64 (from x2) into FFFFFFF1 | fe2028a3 // light up a pixel on bottom half of matrix
addi x1 x1 0x1 // add 1 to x1 | 00108093
sw x1 FFFFFFEC(x0) // store 1 (from x1) into FFFFFFEC | fe102623 // initiate frame display
