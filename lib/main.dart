// ignore_for_file: unused_local_variable

import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.accents.first),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final int rows = 17;
  final int cols = 8;

  late List<List<CellModel>> gameGrid;

  int currentPlayer = 0;
  int totalPlayers = 4;

  List<bool> isEliminated = [false, false, false, false];
  List<bool> isPlayed = [false, false, false, false];

  @override
  initState() {
    super.initState();
    gameGrid = List.generate(
      rows,
      (row) => List.generate(cols, (col) => CellModel(count: 0)),
    );
  }

  void nextMove() {
    do {
      currentPlayer = currentPlayer + 1;

      if (currentPlayer == 4) {
        setState(() {
          currentPlayer = 0;
        });
      }
    } while (isEliminated[currentPlayer]);
  }

  void _onTap(int row, int coll) {
    if (isEliminated[currentPlayer]) return;

    CellModel cell = gameGrid[row][coll];

    if (cell.player == null || cell.player == currentPlayer) {
      setState(() {
        isPlayed[currentPlayer] = true;

        addBall(row, coll);

        checkEliminatPlayer();

        checkWinner();

        nextMove();
      });
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid move!")));
    }
  }

  void addBall(int row, int coll) {
    CellModel cell = gameGrid[row][coll];

    cell.count += 1;
    cell.player = currentPlayer;

    if (cell.count >= getCount(row, coll)) {
      blast(row, coll);
    }
  }

  int getCount(int row, int coll) {
    int count = 0;

    if (row > 0) count++;

    if (row < rows - 1) count++;

    if (coll > 0) count++;

    if (coll < cols - 1) count++;

    return count;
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

  void blast(int row, int coll) {
    CellModel cell = gameGrid[row][coll];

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
      int c = coll + d[1];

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

  void checkWinner() {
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
      showWinnerDialog(winner);

    }
  }

  void showWinnerDialog(int winner) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: Text("Game Over"),
        content: Text("Player ${winner + 1} wins"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              setState(() {
                gameGrid = List.generate(
                  rows,
                  (row) => List.generate(cols, (col) => CellModel(count: 0)),
                );

                currentPlayer = 0;
                isEliminated = [false, false, false, false];
                isPlayed = [false, false, false, false];
              });
            },
            child: Text("Restart"),
          ),
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 8.0),
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Chain Reaction Game',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium!.copyWith(fontSize: 16.5),
                  ),
                  IconButton(
                    onPressed: () {
                     setState(() {
                        gameGrid = List.generate(
                        rows,
                        (row) =>
                            List.generate(cols, (col) => CellModel(count: 0)),
                      );

                      currentPlayer = 0;
                      isEliminated = [false, false, false, false];
                isPlayed = [false, false, false, false];
                     });
                    },
                    icon: Icon(Icons.restart_alt),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsetsGeometry.all(8.0),
                child: GridView.builder(
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: rows * cols,
                  itemBuilder: (context, index) {
                    int row = index ~/ cols;
                    int coll = index % cols;

                    final cell = gameGrid[row][coll];
                    return InkWell(
                      onTap: () => _onTap(row, coll),
                      child: Container(
                        alignment: Alignment.center,
                        height: 42,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: getPlayerColor(cell.player),
                          border: Border.all(color: Colors.black38, width: 0.2),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          '${cell.count > 0 ? cell.count : ''}',
                          style: TextStyle(
                            color: cell.count > 0 ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CellModel {
  int count;
  int? player;

  CellModel({required this.count, this.player});
}
