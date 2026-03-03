// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "./KMXLicenseRegistry.sol";

contract KMXNFT is ERC721, AccessControl, KMXLicenseRegistry {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant BUYOUT_ROLE = keccak256("BUYOUT_ROLE");

    uint256 public nextTokenId;

    constructor(address admin) ERC721("KMX Creative IP", "KMX-IP") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(MINTER_ROLE, admin);
        _grantRole(BUYOUT_ROLE, admin);
    }

    function mintIP(
        address to,
        LicenseType license,
        bool platformRestricted
    ) external onlyRole(MINTER_ROLE) {
        uint256 tokenId = ++nextTokenId;

        _mint(to, tokenId);
        _setLicense(tokenId, license);
        _setPlatformRestriction(tokenId, platformRestricted);
    }

    /**
     * @dev Overrides _update to check for platform restrictions prevents bypass via standard transferFrom.
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override returns (address) {
        address from = _ownerOf(tokenId);

        // Check restrictions on transfers (not mints or burns)
        if (from != address(0) && to != address(0)) {
            LicenseData memory data = licenses[tokenId];
            if (data.platformRestricted) {
                require(
                    hasRole(DEFAULT_ADMIN_ROLE, msg.sender),
                    "Platform-restricted asset"
                );
            }
        }

        return super._update(to, tokenId, auth);
    }

    function executeBuyout(
        uint256 tokenId,
        uint256 price
    ) external onlyRole(BUYOUT_ROLE) {
        _executeBuyout(tokenId, price);
    }

    // Fix supportsInterface conflict
    function supportsInterface(
        bytes4 interfaceId
    ) public view override(ERC721, AccessControl) returns (bool) {
        return super.supportsInterface(interfaceId);
    }
}
