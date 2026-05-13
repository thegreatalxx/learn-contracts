// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/// @title MultiSig
/// @notice A multisignature wallet for learning about access control and authorization
/// @dev Requires multiple owners to approve transactions before execution
/// @dev Use for educational purposes - not production ready
contract MultiSig {
    /// @notice Event emitted when a transaction is submitted
    /// @param txId ID of the transaction
    /// @param owner Who submitted it
    /// @param to Destination address
    /// @param value ETH amount
    /// @param data Transaction data
    event SubmitTransaction(
        uint256 indexed txId,
        address indexed owner,
        address indexed to,
        uint256 value,
        bytes data
    );

    /// @notice Event emitted when an owner confirms a transaction
    /// @param txId ID of the transaction
    /// @param owner Who confirmed
    event ConfirmTransaction(uint256 indexed txId, address indexed owner);

    /// @notice Event emitted when a transaction is executed
    /// @param txId ID of the transaction
    /// @param executor Who executed it
    event ExecuteTransaction(uint256 indexed txId, address indexed executor);

    /// @notice Event emitted when an owner revokes confirmation
    /// @param txId ID of the transaction
    /// @param owner Who revoked
    event RevokeConfirmation(uint256 indexed txId, address indexed owner);

    /// @notice List of owner addresses
    address[] public owners;

    /// @notice Mapping to check if address is owner
    mapping(address => bool) public isOwner;

    /// @notice Number of required approvals
    uint256 public required;

    /// @notice Transaction structure
    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 confirmations;
    }

    /// @notice All transactions
    Transaction[] public transactions;

    /// @notice Mapping: txId => owner => confirmed
    mapping(uint256 => mapping(address => bool)) public confirmations;

    /// @notice Constructor
    /// @param _owners List of owner addresses
    /// @param _required Number of signatures required
    constructor(address[] memory _owners, uint256 _required) {
        require(_owners.length > 0, "No owners");
        require(
            _required > 0 && _required <= _owners.length,
            "Invalid required amount"
        );

        for (uint256 i = 0; i < _owners.length; i++) {
            require(_owners[i] != address(0), "Invalid owner");
            require(!isOwner[_owners[i]], "Duplicate owner");

            isOwner[_owners[i]] = true;
            owners.push(_owners[i]);
        }

        required = _required;
    }

    /// @notice Submit a transaction
    /// @dev Any owner can submit
    /// @param to Destination address
    /// @param value ETH amount to send
    /// @param data Call data
    function submitTransaction(
        address to,
        uint256 value,
        bytes memory data
    ) external {
        require(isOwner[msg.sender], "Not an owner");

        uint256 txId = transactions.length;
        transactions.push(
            Transaction({
                to: to,
                value: value,
                data: data,
                executed: false,
                confirmations: 1
            })
        );

        confirmations[txId][msg.sender] = true;
        emit SubmitTransaction(txId, msg.sender, to, value, data);
    }

    /// @notice Confirm a transaction
    /// @param txId Transaction ID to confirm
    function confirmTransaction(uint256 txId) external {
        require(isOwner[msg.sender], "Not an owner");
        require(!confirmations[txId][msg.sender], "Already confirmed");
        require(!transactions[txId].executed, "Already executed");

        confirmations[txId][msg.sender] = true;
        transactions[txId].confirmations++;

        emit ConfirmTransaction(txId, msg.sender);

        if (transactions[txId].confirmations >= required) {
            executeTransaction(txId);
        }
    }

    /// @notice Execute a transaction
    /// @dev Called automatically when enough confirmations
    /// @param txId Transaction ID to execute
    function executeTransaction(uint256 txId) public {
        Transaction storage transaction = transactions[txId];

        require(
            transaction.confirmations >= required,
            "Not enough confirmations"
        );
        require(!transaction.executed, "Already executed");

        transaction.executed = true;
        (bool success, ) = transaction.to.call{value: transaction.value}(
            transaction.data
        );
        require(success, "Execution failed");

        emit ExecuteTransaction(txId, msg.sender);
    }

    /// @notice Revoke a confirmation
    /// @param txId Transaction ID
    function revokeConfirmation(uint256 txId) external {
        require(isOwner[msg.sender], "Not an owner");
        require(confirmations[txId][msg.sender], "Not confirmed");
        require(!transactions[txId].executed, "Already executed");

        confirmations[txId][msg.sender] = false;
        transactions[txId].confirmations--;

        emit RevokeConfirmation(txId, msg.sender);
    }

    /// @notice Get transaction count
    /// @return Number of transactions
    function getTransactionCount() external view returns (uint256) {
        return transactions.length;
    }

    /// @notice Get transaction details
    /// @param txId Transaction ID
    /// @return to, value, data, executed, confirmations
    function getTransaction(uint256 txId)
        external
        view
        returns (
            address to,
            uint256 value,
            bytes memory data,
            bool executed,
            uint256 confirmations
        )
    {
        Transaction memory t = transactions[txId];
        return (t.to, t.value, t.data, t.executed, t.confirmations);
    }

    /// @notice Get list of owners
    /// @return Array of owner addresses
    function getOwners() external view returns (address[] memory) {
        return owners;
    }

    /// @notice Allow receiving ETH
    receive() external payable {}
}