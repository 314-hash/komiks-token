// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract KMXLicenseRegistry {
    enum LicenseType {
        READ_ONLY,
        ADAPTATION,
        RESALE
    }

    struct LicenseData {
        LicenseType license;
        bool platformRestricted;
        bool buyoutExecuted;
        uint256 buyoutPrice;
    }

    mapping(uint256 => LicenseData) internal licenses;

    event LicenseAssigned(uint256 indexed tokenId, LicenseType license);
    event BuyoutExecuted(uint256 indexed tokenId, uint256 price);
    event PlatformRestrictionSet(uint256 indexed tokenId, bool restricted);

    function _setLicense(uint256 tokenId, LicenseType license) internal {
        licenses[tokenId].license = license;
        emit LicenseAssigned(tokenId, license);
    }

    function _setPlatformRestriction(uint256 tokenId, bool restricted) internal {
        licenses[tokenId].platformRestricted = restricted;
        emit PlatformRestrictionSet(tokenId, restricted);
    }

    function _executeBuyout(uint256 tokenId, uint256 price) internal {
        licenses[tokenId].buyoutExecuted = true;
        licenses[tokenId].buyoutPrice = price;
        emit BuyoutExecuted(tokenId, price);
    }

    function getLicense(uint256 tokenId) external view returns (LicenseData memory) {
        return licenses[tokenId];
    }
}
 