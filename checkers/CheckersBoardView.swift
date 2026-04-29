// Navid Nafeie CS 458 Checkers app

import UIKit

class CheckersBoardView: UIView {

    let boardSize = 8 // a 8x8 board design
    
    // Array for board state
    var board = [[Int]](repeating: [Int](repeating: 0, count: 8), count: 8)
   
    // Current selected piece
    var selectedRow: Int? = nil
    var selectedCol: Int? = nil
  
    // If a player tries to move to a invalid spot, it will highlight in red
    var invalidRow: Int? = nil
    var invalidCol: Int? = nil
   
    // Tracks current player
    var currentPlayer = 1
   
    // Callbacks
    var onTurnChange: ((Int) -> Void)?
    var onGameOver: ((String) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        initializeBoard()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        initializeBoard()
    }
   
    // Set up initial checkers positions
    func initializeBoard() {

        board = [[Int]](repeating: [Int](repeating: 0, count: 8), count: 8)

        for row in 0..<8 {
            for col in 0..<8 {
            
                // Pieces are only placed on dark squares
                if (row + col) % 2 == 1 {

                    if row < 3 {
                        board[row][col] = 1
                    }

                    if row > 4 {
                        board[row][col] = 2
                    }
                }
            }
        }

        currentPlayer = 1
    }

    override func draw(_ rect: CGRect) {

        guard let context = UIGraphicsGetCurrentContext() else { return }

        let squareSize = rect.width / CGFloat(boardSize)
        // Board color selection
        let lightBrown = UIColor(red: 0.93, green: 0.79, blue: 0.69, alpha: 1.0)
        let darkBrown = UIColor(red: 0.55, green: 0.27, blue: 0.07, alpha: 1.0)

        for row in 0..<boardSize {
            for col in 0..<boardSize {

                let square = CGRect(
                    x: CGFloat(col) * squareSize,
                    y: CGFloat(row) * squareSize,
                    width: squareSize,
                    height: squareSize
                )

                // Board squares
                if (row + col) % 2 == 0 {
                    context.setFillColor(lightBrown.cgColor)
                } else {
                    context.setFillColor(darkBrown.cgColor)
                }

                context.fill(square)

                // Invalid move highlight (red)
                if row == invalidRow && col == invalidCol {
                    context.setStrokeColor(UIColor.red.cgColor)
                    context.setLineWidth(4)
                    context.stroke(square)
                }

                // Highlight selected square (yellow)
                if row == selectedRow && col == selectedCol {
                    context.setStrokeColor(UIColor.yellow.cgColor)
                    context.setLineWidth(4)
                    context.stroke(square)
                }

                let piece = board[row][col]

                if piece != 0 {

                    let pieceRect = square.insetBy(dx: squareSize * 0.15, dy: squareSize * 0.15)
                 
                    // Set piece color
                    if piece == 1 || piece == 3 {
                        context.setFillColor(UIColor.black.cgColor)
                    }

                    if piece == 2 || piece == 4 {
                        context.setFillColor(UIColor.red.cgColor)
                    }

                    context.fillEllipse(in: pieceRect)

                    // King indicator (small yellow circle on top of piece)
                    if piece == 3 || piece == 4 {

                        context.setStrokeColor(UIColor.yellow.cgColor)
                        context.setLineWidth(3)

                        let crown = pieceRect.insetBy(dx: pieceRect.width * 0.25, dy: pieceRect.height * 0.25)
                        context.strokeEllipse(in: crown)
                    }
                }
            }
        }
    }

    // Handle moving a piece
    func movePiece(toRow: Int, toCol: Int) {

        guard let fromRow = selectedRow, let fromCol = selectedCol else { return }
      
        // Clear previous invalid highlight
        invalidRow = nil
        invalidCol = nil

        let piece = board[fromRow][fromCol]
       
        // Destination must be empty
        if board[toRow][toCol] != 0 { return }

        let rowDiff = toRow - fromRow
        let colDiff = toCol - fromCol

        var didMove = false

        // Normal diagonal move
        if (piece == 1 && rowDiff == 1 && abs(colDiff) == 1) ||
           (piece == 2 && rowDiff == -1 && abs(colDiff) == 1) ||
           ((piece == 3 || piece == 4) && abs(rowDiff) == 1 && abs(colDiff) == 1) {

            board[toRow][toCol] = piece
            board[fromRow][fromCol] = 0
            didMove = true
        }

        // Capture move (a jump)
        else if abs(rowDiff) == 2 && abs(colDiff) == 2 {

            let middleRow = (fromRow + toRow) / 2
            let middleCol = (fromCol + toCol) / 2

            let middlePiece = board[middleRow][middleCol]
            
            // Ensure opponent piece is being captured
            if (piece == 1 && middlePiece == 2) ||
               (piece == 2 && middlePiece == 1) ||
               (piece == 3 && (middlePiece == 2 || middlePiece == 4)) ||
               (piece == 4 && (middlePiece == 1 || middlePiece == 3)) {

                board[toRow][toCol] = piece
                board[fromRow][fromCol] = 0
                board[middleRow][middleCol] = 0
                didMove = true
            }
        }

        if didMove {

            // Promote to king if reaching opposite side
            if board[toRow][toCol] == 1 && toRow == 7 {
                board[toRow][toCol] = 3
            }

            if board[toRow][toCol] == 2 && toRow == 0 {
                board[toRow][toCol] = 4
            }
           
            // Check if the game has ended
            let gameOver = checkGameOver()
           
            // Only switch turns if game is not over
            if !gameOver {
                currentPlayer = (currentPlayer == 1) ? 2 : 1
                onTurnChange?(currentPlayer)
            }

        } else {
            // Invalid move, marked square in red
            invalidRow = toRow
            invalidCol = toCol
        }

        selectedRow = nil
        selectedCol = nil

        setNeedsDisplay()
    }
   
    // Check if a player has no pieces left
    func checkGameOver() -> Bool {

        var blackCount = 0
        var redCount = 0

        for row in 0..<8 {
            for col in 0..<8 {

                if board[row][col] == 1 || board[row][col] == 3 {
                    blackCount += 1
                }

                if board[row][col] == 2 || board[row][col] == 4 {
                    redCount += 1
                }
            }
        }
     
        // Game ends if one side has no pieces
        if blackCount == 0 || redCount == 0 {

            if blackCount == 0 {
                onGameOver?("Red Wins")
            } else {
                onGameOver?("Black Wins")
            }

            return true
        }

        return false
    }
      
    // Handle user taps on the board
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {

        guard let touch = touches.first else { return }

        let location = touch.location(in: self)

        let squareSize = frame.width / CGFloat(boardSize)

        let col = Int(location.x / squareSize)
        let row = Int(location.y / squareSize)
     
        // Ignores taps outside the board
        if row < 0 || row >= 8 || col < 0 || col >= 8 { return }
      
        // Clear invalid highlight on new tap
        invalidRow = nil
        invalidCol = nil

        if let _ = selectedRow {
          
            // Attempt to move selected piece
            movePiece(toRow: row, toCol: col)

        } else {
          
            // Select piece if it belongs to current player
            if board[row][col] == currentPlayer {
                selectedRow = row
                selectedCol = col
            }
        }

        setNeedsDisplay()
    }
}
