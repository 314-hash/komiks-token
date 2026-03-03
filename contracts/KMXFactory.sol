// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./KMXNFT.sol";

contract KMXFactory {
    KMXNFT public nft;

    constructor(address nftAddress) {
        nft = KMXNFT(nftAddress);
    }

    function createIP(
        address creator,
        KMXLicenseRegistry.LicenseType license,
        bool platformRestricted
    ) external {
        nft.mintIP(creator, license, platformRestricted);
    }
}
 