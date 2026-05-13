// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./SimpleToken.sol";

/// @title UnstableFaucet
/// @notice A free token faucet for classroom learning
/// @dev Students can request free tokens to experiment with
/// @dev Uses SimpleToken as the underlying token
contract UnstableFaucet {
    /// @notice The token being distributed
    SimpleToken public token;

    /// @notice Maximum tokens a single address can receive
    uint256 public constant MAX_FUND = 1000e18;

    /// @notice Emitted when tokens are dispensed
    /// @param recipient Address receiving tokens
    /// @param amount Amount dispensed
    event Dispensed(address indexed recipient, uint256 amount);

    /// @notice Emitted when faucet is funded
    /// @param funder Address providing tokens
    /// @param amount Amount provided
    event Funded(address indexed funder, uint256 amount);

    /// @notice Constructor - set the token address
    /// @param _token Address of the SimpleToken contract
    constructor(address _token) {
        token = SimpleToken(_token);
    }

    /// @notice Request tokens from the faucet
    /// @dev Students learn about contract interaction and token transfers
    function request() external {
        require(
            token.balanceOf(address(this)) >= 100e18,
            "Faucet empty"
        );

        token.transfer(msg.sender, 100e18);
        emit Dispensed(msg.sender, 100e18);
    }

    /// @notice Fund the faucet with more tokens
    /// @param amount Amount of tokens to add
    function fund(uint256 amount) external {
        require(
            token.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );
        emit Funded(msg.sender, amount);
    }

    /// @notice Check faucet balance
    /// @return Current token balance
    function balance() external view returns (uint256) {
        return token.balanceOf(address(this));
    }
}