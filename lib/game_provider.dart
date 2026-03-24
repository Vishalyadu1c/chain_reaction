// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'cell_model.dart';

class GameProvider with ChangeNotifier{

  final int rows = 17;
  final int cols = 8;

  late List<List<CellModel>> gameGrid;

  int currentPlayer = 0;
  int totalPlayers = 4;

  List<bool> isEliminated = [false, false, false, false];
  List<bool> isPlayed = [false, false, false, false];


  void initGame() {
    gameGrid = List.generate(
      rows,
      (row) => List.generate(cols, (col) => CellModel(count: 0)),
    );

    currentPlayer = 0;
    isEliminated = [false, false, false, false];
    isPlayed = [false, false, false, false];

    notifyListeners();
  }


  void onTap(int row, int col, BuildContext context) {
    if (isEliminated[currentPlayer]) return;

    CellModel cell = gameGrid[row][col];

    if (cell.player == null || cell.player == currentPlayer) {
      isPlayed[currentPlayer] = true;

      addBall(row, col);

      checkEliminatPlayer();
      checkWinner(context);
      nextMove();

      notifyListeners();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Invalid move!")),
      );
    }
  }

   void nextMove() {
    do {
      currentPlayer++;
      if (currentPlayer == totalPlayers) currentPlayer = 0;
    } while (isEliminated[currentPlayer]);
  }

  void addBall(int row, int col) {
    CellModel cell = gameGrid[row][col];

    cell.count += 1;
    cell.player = currentPlayer;

    if (cell.count >= getCount(row, col)) {
      blast(row, col);
    }
  }

  int getCount(int row, int col) {
    int count = 0;

    if (row > 0) count++;
    if (row < rows - 1) count++;
    if (col > 0) count++;
    if (col < cols - 1) count++;

    return count;
  }

  void blast(int row, int col) {
    CellModel cell = gameGrid[row][col];

    cell.count = 0;
    cell.player = null;

    List<List<int>> directions = [
      [0, 1],
      [1, 0],
      [0, -1],
      [-1, 0],
    ];

    for (var d in directions) {
      int r = row + d[0];
      int c = col + d[1];

      if (isValid(r, c)) {
        addBall(r, c);
      }
    }
  }

   bool isValid(int row, int col) {
    return row >= 0 && row < rows && col >= 0 && col < cols;
  }

  void checkEliminatPlayer() {
    for (int i = 0; i < totalPlayers; i++) {
      if (!isPlayed[i]) continue;

      bool found = false;

      for (var row in gameGrid) {
        for (var cell in row) {
          if (cell.player == i) {
            found = true;
            break;
          }
        }
        if (found) break;
      }

      if (!found) {
        isEliminated[i] = true;
      }
    }
  }


   void checkWinner(BuildContext context) {
    int notOutPlayers =0;
    int winner = -1;
    for (int i = 0; i < totalPlayers; i++) {
      if(!isEliminated[i]){
        notOutPlayers ++;
        winner = i;
      }
    }

    if(notOutPlayers==1){
      // show winner dialog box
      Future.delayed(Duration.zero, () {
        showWinnerDialog(context,winner);
      });
    }
  }

  void showWinnerDialog(BuildContext context, int winner) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text("Game Over"),
        content: Text("Player ${winner + 1} wins"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              initGame();
            },
            child: Text("Restart"),
          )
        ],
      ),
    );
  }

  Color getPlayerColor(int? player) {
    switch (player) {
      case 0:
        return Colors.red;
      case 1:
        return Colors.green.shade700;
      case 2:
        return Colors.deepPurple;
      case 3:
        return Colors.amber.shade700;
      default:
        return Colors.transparent;
    }
  }

}