// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/governance/TimelockController.sol";

/**
 * @title DAOTimelock
 * @dev TimelockController for managing proposal execution with a delay.
 * This contract acts as the owner of executed proposals and enforces a minimum delay
 * between queuing and execution for security.
 */
contract DAOTimelock is TimelockController {
    /**
     * @dev Constructor initializes the timelock with roles and delay.
     * @param minDelay_ The minimum delay (in seconds) between queueing and execution
     * @param proposers_ Array of addresses allowed to propose transactions
     * @param executors_ Array of addresses allowed to execute transactions
     * @param admin_ The admin address that can manage roles
     */
    constructor(
        uint256 minDelay_,
        address[] memory proposers_,
        address[] memory executors_,
        address admin_
    ) TimelockController(minDelay_, proposers_, executors_, admin_) {}
}
