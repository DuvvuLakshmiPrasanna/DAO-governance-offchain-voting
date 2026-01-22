// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/governance/Governor.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorSettings.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorCountingSimple.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorVotes.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorVotesQuorumFraction.sol";
import "@openzeppelin/contracts/governance/extensions/GovernorTimelockControl.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title DAOGovernor
 * @dev The main governor contract for the DAO governance system.
 * Handles proposal creation, voting, queuing, and execution with timelock control.
 * Includes support for off-chain voting result attestation.
 */
contract DAOGovernor is
    Governor,
    GovernorSettings,
    GovernorCountingSimple,
    GovernorVotes,
    GovernorVotesQuorumFraction,
    GovernorTimelockControl,
    AccessControl
{
    // Role for attesting off-chain voting results
    bytes32 public constant ATTESTER_ROLE = keccak256("ATTESTER_ROLE");

    // Event emitted when off-chain voting results are submitted
    event OffchainVoteResultSubmitted(uint256 indexed proposalId, bool passed);

    /**
     * @dev Constructor initializes the Governor with voting token, timelock, and settings.
     * @param name_ The name of the governor
     * @param _token The voting token (GOVToken)
     * @param _timelock The timelock controller managing execution delays
     */
    constructor(
        string memory name_,
        IVotes _token,
        TimelockController _timelock
    )
        Governor(name_)
        GovernorSettings(
            1,     // votingDelay: 1 block
            50400, // votingPeriod: ~1 week on Ethereum
            1e18   // proposalThreshold: 1 token
        )
        GovernorVotes(_token)
        GovernorVotesQuorumFraction(4) // 4% quorum
        GovernorTimelockControl(_timelock)
    {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(ATTESTER_ROLE, msg.sender);
    }

    // Required overrides

    /**
     * @dev Returns the voting delay (in blocks).
     */
    function votingDelay()
        public
        view
        override(Governor, GovernorSettings)
        returns (uint256)
    {
        return super.votingDelay();
    }

    /**
     * @dev Returns the voting period (in blocks).
     */
    function votingPeriod()
        public
        view
        override(Governor, GovernorSettings)
        returns (uint256)
    {
        return super.votingPeriod();
    }

    /**
     * @dev Returns the quorum required for a proposal to pass.
     * @param blockNumber The block number to check quorum at
     */
    function quorum(uint256 blockNumber)
        public
        view
        override(Governor, GovernorVotesQuorumFraction)
        returns (uint256)
    {
        return super.quorum(blockNumber);
    }

    /**
     * @dev Returns the proposal threshold (minimum voting power to create a proposal).
     */
    function proposalThreshold()
        public
        view
        override(Governor, GovernorSettings)
        returns (uint256)
    {
        return super.proposalThreshold();
    }

    /**
     * @dev Returns the state of a proposal.
     * @param proposalId The ID of the proposal
     */
    function state(uint256 proposalId)
        public
        view
        override(Governor, GovernorTimelockControl)
        returns (ProposalState)
    {
        return super.state(proposalId);
    }

    /**
     * @dev Returns whether a proposal needs to be queued (always true for timelock).
     * @param proposalId The proposal ID
     */
    function proposalNeedsQueuing(uint256 proposalId)
        public
        view
        override(Governor, GovernorTimelockControl)
        returns (bool)
    {
        return super.proposalNeedsQueuing(proposalId);
    }

    /**
     * @dev Returns the vote weight for an account at a specific block.
     * @param account The account to check
     * @param blockNumber The block number
     * @param params Additional parameters
     */
    function _getVotes(
        address account,
        uint256 blockNumber,
        bytes memory params
    ) internal view override(Governor, GovernorVotes) returns (uint256) {
        return super._getVotes(account, blockNumber, params);
    }

    /**
     * @dev Internal function to queue a proposal.
     */
    function _queueOperations(
        uint256 proposalId,
        address[] memory targets,
        uint256[] memory values,
        bytes[] memory calldatas,
        bytes32 descriptionHash
    ) internal override(Governor, GovernorTimelockControl) returns (uint48) {
        return super._queueOperations(proposalId, targets, values, calldatas, descriptionHash);
    }

    /**
     * @dev Internal function to execute a proposal.
     */
    function _executeOperations(
        uint256 proposalId,
        address[] memory targets,
        uint256[] memory values,
        bytes[] memory calldatas,
        bytes32 descriptionHash
    ) internal override(Governor, GovernorTimelockControl) {
        super._executeOperations(proposalId, targets, values, calldatas, descriptionHash);
    }

    /**
     * @dev Internal function to cancel a proposal.
     */
    function _cancel(
        address[] memory targets,
        uint256[] memory values,
        bytes[] memory calldatas,
        bytes32 descriptionHash
    ) internal override(Governor, GovernorTimelockControl) returns (uint256) {
        return super._cancel(targets, values, calldatas, descriptionHash);
    }

    /**
     * @dev Returns the executor address (who can execute proposals).
     */
    function _executor()
        internal
        view
        override(Governor, GovernorTimelockControl)
        returns (address)
    {
        return super._executor();
    }

    /**
     * @dev Checks if the governor supports a given interface.
     */
    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(Governor, AccessControl)
        returns (bool)
    {
        return 
            Governor.supportsInterface(interfaceId) ||
            AccessControl.supportsInterface(interfaceId);
    }

    // Custom functions for off-chain voting integration

    /**
     * @dev Submits off-chain voting results for a proposal (conceptual implementation).
     * This function demonstrates the integration of off-chain voting with on-chain execution.
     * Only callable by the ATTESTER_ROLE.
     * @param proposalId The ID of the proposal
     * @param passed Whether the proposal passed according to off-chain voting
     */
    function submitOffchainVoteResult(uint256 proposalId, bool passed)
        public
        onlyRole(ATTESTER_ROLE)
    {
        ProposalState currentState = state(proposalId);
        require(
            currentState == ProposalState.Pending || currentState == ProposalState.Active,
            "Proposal is not in a valid state for off-chain result submission"
        );

        emit OffchainVoteResultSubmitted(proposalId, passed);
    }

    /**
     * @dev Grants the attester role to an address.
     * @param account The account to grant the attester role to
     */
    function grantAttesterRole(address account) public onlyRole(DEFAULT_ADMIN_ROLE) {
        _grantRole(ATTESTER_ROLE, account);
    }

    /**
     * @dev Revokes the attester role from an address.
     * @param account The account to revoke the attester role from
     */
    function revokeAttesterRole(address account) public onlyRole(DEFAULT_ADMIN_ROLE) {
        _revokeRole(ATTESTER_ROLE, account);
    }

    /**
     * @dev Sets the quorum percentage.
     * @param quorumNumerator The new quorum numerator (percentage * 100, e.g., 400 for 4%)
     */
    function updateQuorum(uint256 quorumNumerator) public onlyRole(DEFAULT_ADMIN_ROLE) {
        _updateQuorumNumerator(quorumNumerator);
    }
}
