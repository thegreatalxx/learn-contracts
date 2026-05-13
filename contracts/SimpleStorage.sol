// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title SimpleStorage
/// @notice A basic storage contract for students to learn about state variables and data persistence.
/// @dev Students can store and retrieve a single uint256 value on the blockchain.
contract SimpleStorage {
    /// @notice Emitted when the stored value changes
    /// @param newValue The new value being stored
    event ValueChanged(uint256 newValue);

    /// @notice The stored number - this persists on the blockchain
    uint256 private storedValue;

    /// @notice Stores a new value
    /// @dev Emits ValueChanged event on successful update
    /// @param _value The uint256 value to store
    function set(uint256 _value) external {
        storedValue = _value;
        emit ValueChanged(_value);
    }

    /// @notice Retrieves the stored value
    /// @return The currently stored uint256 value
    function get() external view returns (uint256) {
        return storedValue;
    }
}