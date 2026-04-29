// Navid Nafeie CS 458 Checkers app

import UIKit

class ViewController: UIViewController {
   
    // game board view, turn label to specify whos turn it is, and label to show who won at the end of the game
    var boardView: CheckersBoardView!
    var turnLabel: UILabel!
    var winnerLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = UIColor(red: 0.35, green: 0.17, blue: 0.05, alpha: 1.0)

        let boardSize = view.frame.width
      
        // Create and position the board itself
        boardView = CheckersBoardView(
            frame: CGRect(x: 0, y: 200, width: boardSize, height: boardSize)
        )

        view.addSubview(boardView)

        // Create label to display who's turn it is
        turnLabel = UILabel(frame: CGRect(x: 0, y: 120, width: view.frame.width, height: 40))
        turnLabel.textAlignment = .center
        turnLabel.textColor = .white
        turnLabel.font = UIFont.boldSystemFont(ofSize: 24)
        turnLabel.text = "Black Turn"

        view.addSubview(turnLabel)

        // When the turn changes, update turn label
        boardView.onTurnChange = { [weak self] player in
            if player == 1 {
                self?.turnLabel.text = "Black Turn"
            } else {
                self?.turnLabel.text = "Red Turn"
            }
        }
        
        // Update winner label and specify who won when game ends
        boardView.onGameOver = { [weak self] result in
            self?.winnerLabel.text = result
        }

        // New game button located at the button
        let button = UIButton(type: .system)
        button.frame = CGRect(
            x: view.frame.width/2 - 75,
            y: 200 + boardSize + 40,
            width: 150,
            height: 40
        )

        button.setTitle("New Game", for: .normal)
        button.setTitleColor(.white, for: .normal)

        button.layer.borderWidth = 2
        button.layer.borderColor = UIColor.white.cgColor

        button.addTarget(self, action: #selector(newGame), for: .touchUpInside)

        view.addSubview(button)
        
        // Create label to display who won the game in a gold colored text
        winnerLabel = UILabel(frame: CGRect(x: 0, y: 80, width: view.frame.width, height: 40))
        winnerLabel.textAlignment = .center
        winnerLabel.font = UIFont.boldSystemFont(ofSize: 28)
        winnerLabel.textColor = UIColor.systemYellow
        winnerLabel.text = ""
        view.addSubview(winnerLabel)
    }

    // Reset the game when "New Game" is pressed
    @objc func newGame() {
        boardView.initializeBoard()
        boardView.setNeedsDisplay()

        turnLabel.text = "Black Turn"
        winnerLabel.text = ""
    }
}
