// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IKMXNFT {
    function ownerOf(uint256 tokenId) external view returns (address);

    function executeBuyout(
        uint256 tokenId,
        uint256 value
    ) external;
}
