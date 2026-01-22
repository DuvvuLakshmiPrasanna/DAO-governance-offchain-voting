// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/**
 * @title Treasury
 * @dev A simple contract to hold and manage DAO funds.
 * Can be controlled by the DAO through governance proposals.
 * Protected against reentrancy attacks.
 */
contract Treasury is Ownable, ReentrancyGuard {
    // Event emitted when funds are deposited
    event FundsDeposited(address indexed from, uint256 amount);

    // Event emitted when funds are withdrawn
    event FundsWithdrawn(address indexed to, uint256 amount);

    /**
     * @dev Constructor initializes the Treasury with the deployer as owner.
     */
    constructor() Ownable(msg.sender) {}

    /**
     * @dev Allows anyone to deposit ETH into the treasury.
     */
    function deposit() public payable {
        require(msg.value > 0, "Deposit amount must be greater than 0");
        emit FundsDeposited(msg.sender, msg.value);
    }

    /**
     * @dev Withdraws ETH from the treasury. Only callable by the owner (DAO via Timelock).
     * Protected against reentrancy attacks.
     * @param recipient The address to send funds to
     * @param amount The amount of ETH to withdraw
     */
    function withdrawFunds(address payable recipient, uint256 amount)
        public
        onlyOwner
        nonReentrant
    {
        require(recipient != address(0), "Invalid recipient address");
        require(amount > 0, "Withdrawal amount must be greater than 0");
        require(address(this).balance >= amount, "Insufficient balance in treasury");

        (bool success, ) = recipient.call{value: amount}("");
        require(success, "Transfer failed");

        emit FundsWithdrawn(recipient, amount);
    }

    /**
     * @dev Returns the current balance of the treasury.
     */
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    /**
     * @dev Fallback function to receive ETH.
     */
    receive() external payable {
        emit FundsDeposited(msg.sender, msg.value);
    }
}
