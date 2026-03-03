// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./KMXNFT.sol";

contract KMXBuyout is ReentrancyGuard, Ownable {
    KMXNFT public immutable nft;
    address public treasury;

    event TreasuryUpdated(
        address indexed oldTreasury,
        address indexed newTreasury
    );

    constructor(address nftAddress, address _treasury) Ownable(msg.sender) {
        require(nftAddress != address(0), "Invalid NFT address");
        require(_treasury != address(0), "Invalid treasury address");

        nft = KMXNFT(nftAddress);
        treasury = _treasury;
    }

    function setTreasury(address _treasury) external onlyOwner {
        require(_treasury != address(0), "Invalid treasury address");

        emit TreasuryUpdated(treasury, _treasury);
        treasury = _treasury;
    }

    function executeBuyout(uint256 tokenId)
        external
        payable
        nonReentrant
    {
        require(msg.value > 0, "Invalid value");

        // Ownership check is deterministic and revert-based
        require(msg.sender == nft.ownerOf(tokenId), "Not NFT owner");

        // External call MUST revert on failure
        nft.executeBuyout(tokenId, msg.value);

        // ETH forwarding — revert if transfer fails
        (bool sent, ) = payable(treasury).call{value: msg.value}("");
        require(sent, "ETH transfer failed");
    }
}
 