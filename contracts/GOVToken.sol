// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Nonces.sol";

/**
 * @title GOVToken
 * @dev ERC20 governance token with voting power delegation capabilities.
 * Allows token holders to delegate their voting power to themselves or other addresses.
 */
contract GOVToken is ERC20, ERC20Permit, ERC20Votes, Ownable {
    /**
     * @dev Constructor initializes the token with a name, symbol, and initial supply.
     * @param name_ The name of the token
     * @param symbol_ The symbol of the token
     * @param initialSupply The initial supply of tokens (in wei)
     */
    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply
    ) 
        ERC20(name_, symbol_)
        ERC20Permit(name_)
        Ownable(msg.sender)
    {
        require(initialSupply > 0, "Initial supply must be greater than 0");
        _mint(msg.sender, initialSupply);
    }

    /**
     * @dev Hook that is called after every token transfer.
     * Updates voting power snapshots after transfers.
     */
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override(ERC20, ERC20Votes) {
        super._update(from, to, value);
    }

    /**
     * @dev Hook called after token supply changes.
     * Updates voting power snapshots.
     */
    function nonces(address owner) 
        public 
        view 
        override(ERC20Permit, Nonces)
        returns (uint256) 
    {
        return super.nonces(owner);
    }
}
