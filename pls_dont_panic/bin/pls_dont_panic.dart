import 'dart:io';
import 'dart:math';

// Глобальные переменные
List<List<String>> board = [];
int size = 0;
String currentPlayer = 'X';
int moves = 0;
bool vsComputer = false;
Random random = Random();

void displayIntro() {
  var introArray = [
    "██╗  ██╗██████╗ ███████╗███████╗████████╗██╗██╗  ██╗██╗",
    "██║ ██╔╝██╔══██╗██╔════╝██╔════╝╚══██╔══╝██║██║ ██╔╝██║",
    "█████╔╝ ██████╔╝█████╗  ███████╗   ██║   ██║█████╔╝ ██║",
    "██╔═██╗ ██╔══██╗██╔══╝  ╚════██║   ██║   ██║██╔═██╗ ██║",
    "██║  ██╗██║  ██║███████╗███████║   ██║   ██║██║  ██╗██║",
    "╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚══════╝   ╚═╝   ╚═╝╚═╝  ╚═╝╚═╝",
    "███╗   ██╗ ██████╗ ██╗     ██╗██╗  ██╗██╗",
    "████╗  ██║██╔═══██╗██║     ██║██║ ██╔╝██║",
    "██╔██╗ ██║██║   ██║██║     ██║█████╔╝ ██║",
    "██║╚██╗██║██║   ██║██║     ██║██╔═██╗ ██║",
    "██║ ╚████║╚██████╔╝███████╗██║██║  ██╗██║",
    "╚═╝  ╚═══╝ ╚═════╝ ╚══════╝╚═╝╚═╝  ╚═╝╚═╝",
  ];

  for (int i = 0; i < introArray.length; i++) {
    print(introArray[i]);
  }
  print("");
  print("Первый игрок: X");
  print("Второй игрок: O");
  print("");
}

void gameStarting() {
  print("1. Играть против друга");
  print("2. Играть против компьютера");
  print("3. Выйти");
  print("Выберите режим (1-3):");

  String? input = stdin.readLineSync() ?? "";

  switch (input) {
    case "1":
      vsComputer = false;
      initializeGame();
      break;
    case "2":
      vsComputer = true;
      initializeGame();
      break;
    case "3":
      exit(0);
    default:
      print("Неверный выбор");
      gameStarting();
  }
}

int getBoardSize() {
  print("Размер поля (3-9):");
  int? length;

  while (length == null || length < 3 || length > 9) {
    String? input = stdin.readLineSync();
    length = int.tryParse(input ?? '');

    if (length == null || length < 3 || length > 9) {
      print("Введите число от 3 до 9:");
    }
  }
  return length;
}

void initializeGame() {
  size = getBoardSize();
  board = List.generate(size, (_) => List.filled(size, ' '));
  moves = 0;

  // Случайный выбор первого игрока
  currentPlayer = random.nextBool() ? 'X' : 'O';
  print("Первым ходит: $currentPlayer");

  playGame();
}

void drawBoard() {
  print("");
  for (int i = 0; i < size; i++) {
    String row = '';
    for (int j = 0; j < size; j++) {
      row += ' ${board[i][j]} ';
      if (j < size - 1) row += '│';
    }
    print(row);

    if (i < size - 1) {
      String separator = '';
      for (int j = 0; j < size; j++) {
        separator += '───';
        if (j < size - 1) separator += '┼';
      }
      print(separator);
    }
  }
  print("");
}

void makeMove() {
  if (vsComputer && currentPlayer == 'O') {
    computerMove();
    return;
  }

  while (true) {
    print("Игрок $currentPlayer, ваш ход");
    stdout.write("Строка (1-$size): ");
    String? rowInput = stdin.readLineSync();
    stdout.write("Столбец (1-$size): ");
    String? colInput = stdin.readLineSync();

    if (rowInput != null && colInput != null) {
      try {
        int row = int.parse(rowInput) - 1;
        int col = int.parse(colInput) - 1;

        if (row >= 0 && row < size && col >= 0 && col < size) {
          if (board[row][col] == ' ') {
            board[row][col] = currentPlayer;
            moves++;
            break;
          } else {
            print("Клетка занята");
          }
        } else {
          print("Числа от 1 до $size");
        }
      } catch (e) {
        print("Введите числа");
      }
    }
  }
}

void computerMove() {
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        board[i][j] = 'O';
        if (checkWin('O')) {
          moves++;
          return;
        }
        board[i][j] = ' ';
      }
    }
  }

  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        board[i][j] = 'X';
        if (checkWin('X')) {
          board[i][j] = 'O';
          moves++;
          return;
        }
        board[i][j] = ' ';
      }
    }
  }

  List<List<int>> emptyCells = [];
  for (int i = 0; i < size; i++) {
    for (int j = 0; j < size; j++) {
      if (board[i][j] == ' ') {
        emptyCells.add([i, j]);
      }
    }
  }

  if (emptyCells.isNotEmpty) {
    var move = emptyCells[random.nextInt(emptyCells.length)];
    board[move[0]][move[1]] = 'O';
    moves++;
  }
}

bool checkWin(String player) {
  for (int i = 0; i < size; i++) {
    bool win = true;
    for (int j = 0; j < size; j++) {
      if (board[i][j] != player) {
        win = false;
        break;
      }
    }
    if (win) return true;
  }

  for (int j = 0; j < size; j++) {
    bool win = true;
    for (int i = 0; i < size; i++) {
      if (board[i][j] != player) {
        win = false;
        break;
      }
    }
    if (win) return true;
  }

  bool diag1 = true;
  bool diag2 = true;
  for (int i = 0; i < size; i++) {
    if (board[i][i] != player) diag1 = false;
    if (board[i][size - 1 - i] != player) diag2 = false;
  }

  return diag1 || diag2;
}

bool checkDraw() {
  return moves == size * size;
}

void playGame() {
  bool gameOver = false;

  while (!gameOver) {
    drawBoard();
    makeMove();

    if (checkWin(currentPlayer)) {
      drawBoard();
      if (vsComputer && currentPlayer == 'O') {
        print("Компьютер победил");
      } else {
        print("Игрок $currentPlayer победил");
      }
      gameOver = true;
    } else if (checkDraw()) {
      drawBoard();
      print("Ничья");
      gameOver = true;
    } else {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
    }
  }

  askForRestart();
}

void askForRestart() {
  print("Сыграть еще? (yes/no)");
  String? answer = stdin.readLineSync()?.toLowerCase();

  if (answer == "yes" || answer == "y") {
    gameStarting();
  } else {
    exit(0);
  }
}

void main() {
  displayIntro();
  gameStarting();
}
