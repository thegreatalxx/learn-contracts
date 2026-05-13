// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @title SimpleToken
/// @notice A basic ERC20 token for students to learn about token standards
/// @dev This is a demo token with no real value - use for learning only
/// @dev Inherits from OpenZeppelin's ERC20 implementation
contract SimpleToken is ERC20 {
    /// @notice Decimals for token display (18 is standard)
    uint8 public constant DECIMALS = 18;

    /// @notice Minter role for creating new tokens
    address public minter;

    /// @notice Token created event
    /// @param to Address receiving tokens
    /// @param amount Amount of tokens minted
    event TokensMinted(address indexed to, uint256 amount);

    /// @notice Constructor - deploys the token with initial supply
    /// @param initialSupply The initial number of tokens to create (multiplied by 10^decimals)
    constructor(uint256 initialSupply) ERC20("SimpleToken", "SIM") {
        minter = msg.sender;
        _mint(msg.sender, initialSupply * 10 ** DECIMALS);
    }

    /// @notice Mint new tokens (only minter can call)
    /// @dev Students learn about access control with require()
    /// @param to Address to receive minted tokens
    /// @param amount Number of tokens to mint
    function mint(address to, uint256 amount) external {
        require(msg.sender == minter, "Only minter can mint");
        _mint(to, amount);
        emit TokensMinted(to, amount);
    }

    /// @notice Get decimals (required for ERC20 compatibility)
    /// @return The number of decimal places
    function decimals() public pure override returns (uint8) {
        return DECIMALS;
    }
}