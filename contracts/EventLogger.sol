// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title EventLogger
/// @notice Learn about events and logs in Solidity
/// @dev Events are ways to log data on-chain - cheaper than storage
/// @dev DApps listen to events to know when things happen
contract EventLogger {
    /// @notice Emitted when data is stored
    /// @param key The key identifying the data
    /// @param value The value being stored
    /// @param timestamp When it was stored
    event DataStored(
        bytes32 indexed key,
        string value,
        uint256 timestamp
    );

    /// @notice Emitted when data is deleted
    /// @param key The key that was deleted
    event DataDeleted(bytes32 indexed key);

    /// @notice Emitted when admin changes
    /// @param oldAdmin Previous admin address
    /// @param newAdmin New admin address
    event AdminChanged(address indexed oldAdmin, address indexed newAdmin);

    /// @notice Storage for key-value pairs
    mapping(bytes32 => string) private data;

    /// @notice Current admin
    address public admin;

    /// @notice Constructor - set the deployer as admin
    constructor() {
        admin = msg.sender;
    }

    /// @notice Store a string value
    /// @dev Events allow off-chain applications to track changes
    /// @param key The key (converted from string)
    /// @param value The string value to store
    function store(string memory key, string memory value) external {
        require(msg.sender == admin, "Only admin");
        bytes32 keyBytes = keccak256(abi.encodePacked(key));
        data[keyBytes] = value;

        emit DataStored(keyBytes, value, block.timestamp);
    }

    /// @notice Retrieve a stored value
    /// @param key The key to look up
    /// @return The stored string value
    function retrieve(string memory key) external view returns (string memory) {
        bytes32 keyBytes = keccak256(abi.encodePacked(key));
        return data[keyBytes];
    }

    /// @notice Delete a stored value
    /// @param key The key to delete
    function remove(string memory key) external {
        require(msg.sender == admin, "Only admin");
        bytes32 keyBytes = keccak256(abi.encodePacked(key));
        delete data[keyBytes];

        emit DataDeleted(keyBytes);
    }

    /// @notice Transfer admin rights
    /// @param newAdmin Address of new admin
    function transferAdmin(address newAdmin) external {
        require(msg.sender == admin, "Only admin");
        require(newAdmin != address(0), "Invalid address");

        address oldAdmin = admin;
        admin = newAdmin;

        emit AdminChanged(oldAdmin, newAdmin);
    }
}