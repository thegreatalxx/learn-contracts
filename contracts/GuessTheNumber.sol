// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title GuessTheNumber
/// @notice A simple guessing game to learn about gas costs and function execution
/// @dev The secret number is set on deployment - students guess and learn about require()
/// @dev This is for educational purposes - prizes are symbolic
contract GuessTheNumber {
    /// @notice The secret number (0-100)
    uint256 private secretNumber;

    /// @notice Number of attempts made
    mapping(address => uint256) public attempts;

    /// @notice Winner event
    /// @param winner The address that guessed correctly
    /// @param prize Amount won
    event Winner(address indexed winner, uint256 prize);

    /// @notice WrongGuess event
    /// @param guesser The address that guessed
    /// @param guess The incorrect guess
    event WrongGuess(address indexed guesser, uint256 guess);

    /// @notice Constructor - set a random-ish secret number
    /// @dev In production, use Chainlink VRF for true randomness
    constructor() {
        secretNumber = uint256(keccak256(abi.encodePacked(block.timestamp, msg.sender))) % 101;
    }

    /// @notice Make a guess
    /// @dev Students learn: gas costs increase with computation
    /// @param guess The player's guess (0-100)
    function guess(uint256 guess_) external payable {
        require(msg.value >= 0.01 ether, "Minimum 0.01 ETH to play");
        require(guess_ <= 100, "Guess must be 0-100");
        require(attempts[msg.sender] < 3, "Max 3 attempts");

        attempts[msg.sender]++;

        if (guess_ == secretNumber) {
            emit Winner(msg.sender, 0.05 ether);
            (bool success, ) = msg.sender.call{value: 0.05 ether}("");
            require(success, "Transfer failed");
        } else {
            emit WrongGuess(msg.sender, guess_);
            if (attempts[msg.sender] >= 3) {
                // After 3 failed attempts, give a hint
                secretNumber = secretNumber > 50 ? secretNumber - 10 : secretNumber + 10;
            }
        }
    }

    /// @notice Get the hint (available after 3 attempts)
    /// @return A hint about the secret number
    function getHint() external view returns (string memory) {
        require(attempts[msg.sender] >= 3, "Need 3 attempts first");
        return secretNumber > 50 ? "Higher" : "Lower";
    }

    /// @notice Check remaining attempts
    /// @return Number of attempts remaining
    function remainingAttempts() external view returns (uint256) {
        return 3 - attempts[msg.sender];
    }
}