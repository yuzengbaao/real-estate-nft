// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721Enumerable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title PropertyNFT
/// @notice ERC-721 NFT for real estate property tokenization
/// @dev Each NFT represents a property deed with metadata (title deed hash, valuation, location, legal docs)
contract PropertyNFT is ERC721, ERC721URIStorage, ERC721Enumerable, Ownable, Pausable, ReentrancyGuard {
    uint256 private _nextTokenId;

    struct PropertyData {
        string titleDeedHash;
        uint256 valuation;
        string location;
        string legalDocsCid;
        uint256 mintedAt;
        bool isVerified;
    }

    mapping(uint256 => PropertyData) public propertyData;
    mapping(address => bool) public issuers;
    mapping(uint256 => bool) public verifiedProperties;

    event PropertyMinted(uint256 indexed tokenId, address indexed issuer, string location, uint256 valuation);
    event PropertyVerified(uint256 indexed tokenId);
    event PropertyTransferred(uint256 indexed tokenId, address indexed from, address indexed to);
    event IssuerAdded(address indexed issuer);
    event IssuerRemoved(address indexed issuer);

    constructor() ERC721("RealEstate Property", "REPROP") Ownable(msg.sender) {}

    function mintProperty(
        address to,
        string calldata titleDeedHash,
        uint256 valuation,
        string calldata location,
        string calldata legalDocsCid
    ) external whenNotPaused nonReentrant returns (uint256) {
        require(issuers[msg.sender], "Not issuer");
        require(to != address(0), "Zero address");
        require(valuation > 0, "Zero valuation");
        require(bytes(titleDeedHash).length > 0, "No deed hash");
        require(bytes(location).length > 0, "No location");

        uint256 tokenId = _nextTokenId++;
        _safeMint(to, tokenId);

        propertyData[tokenId] = PropertyData({
            titleDeedHash: titleDeedHash,
            valuation: valuation,
            location: location,
            legalDocsCid: legalDocsCid,
            mintedAt: block.timestamp,
            isVerified: false
        });

        emit PropertyMinted(tokenId, msg.sender, location, valuation);
        return tokenId;
    }

    function verifyProperty(uint256 tokenId) external onlyOwner {
        require(_ownerOf(tokenId) != address(0), "No token");
        verifiedProperties[tokenId] = true;
        propertyData[tokenId].isVerified = true;
        emit PropertyVerified(tokenId);
    }

    function getProperty(uint256 tokenId) external view returns (PropertyData memory) {
        require(_ownerOf(tokenId) != address(0), "No token");
        return propertyData[tokenId];
    }

    function addIssuer(address issuer) external onlyOwner {
        require(issuer != address(0), "Zero address");
        require(!issuers[issuer], "Already issuer");
        issuers[issuer] = true;
        emit IssuerAdded(issuer);
    }

    function removeIssuer(address issuer) external onlyOwner {
        require(issuers[issuer], "Not issuer");
        issuers[issuer] = false;
        emit IssuerRemoved(issuer);
    }

    function updateValuation(uint256 tokenId, uint256 newValuation) external onlyOwner {
        require(_ownerOf(tokenId) != address(0), "No token");
        require(newValuation > 0, "Zero valuation");
        propertyData[tokenId].valuation = newValuation;
    }

    function totalProperties() external view returns (uint256) {
        return _nextTokenId;
    }

    function _update(address to, uint256 tokenId, address auth)
        internal override(ERC721, ERC721Enumerable) whenNotPaused
        returns (address)
    {
        address from = _ownerOf(tokenId);
        if (to != address(0) && from != address(0)) {
            emit PropertyTransferred(tokenId, from, to);
        }
        return super._update(to, tokenId, auth);
    }

    function _increaseBalance(address account, uint128 value)
        internal override(ERC721, ERC721Enumerable)
    {
        super._increaseBalance(account, value);
    }

    function tokenURI(uint256 tokenId)
        public view override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public view override(ERC721, ERC721URIStorage, ERC721Enumerable)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }

    function pause() external onlyOwner { _pause(); }
    function unpause() external onlyOwner { _unpause(); }
}
