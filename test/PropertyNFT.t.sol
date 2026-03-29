// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import "forge-std/Test.sol";
import "../src/PropertyNFT.sol";

contract PropertyNFTTest is Test {
    PropertyNFT nft;
    address owner = address(this);
    address issuer = address(0x1);
    address buyer = address(0x2);

    function setUp() public {
        nft = new PropertyNFT();
        nft.addIssuer(issuer);
    }

    function test_MintProperty() public {
        vm.prank(issuer);
        uint256 tokenId = nft.mintProperty(
            buyer,
            "QmTitleDeedHash123",
            500000000000, // $500K
            "123 Main St, San Francisco, CA",
            "QmLegalDocsCid456"
        );

        assertEq(tokenId, 0);
        assertEq(nft.ownerOf(0), buyer);
        assertEq(nft.totalProperties(), 1);
    }

    function test_PropertyData() public {
        vm.prank(issuer);
        nft.mintProperty(
            buyer,
            "QmTitleDeed",
            250000000000,
            "456 Oak Ave, NYC",
            "QmLegal"
        );

        PropertyNFT.PropertyData memory data = nft.getProperty(0);
        assertEq(data.valuation, 250000000000);
        assertEq(data.location, "456 Oak Ave, NYC");
        assertEq(data.titleDeedHash, "QmTitleDeed");
        assertEq(data.isVerified, false);
    }

    function test_VerifyProperty() public {
        vm.prank(issuer);
        nft.mintProperty(buyer, "QmHash", 100000, "Location", "QmLegal");

        nft.verifyProperty(0);

        PropertyNFT.PropertyData memory data = nft.getProperty(0);
        assertEq(data.isVerified, true);
        assertTrue(nft.verifiedProperties(0));
    }

    function test_TransferProperty() public {
        vm.prank(issuer);
        nft.mintProperty(issuer, "QmHash", 100000, "Location", "QmLegal");

        vm.prank(issuer);
        nft.transferFrom(issuer, buyer, 0);

        assertEq(nft.ownerOf(0), buyer);
    }

    function test_CannotMintWithoutIssuer() public {
        vm.prank(buyer);
        vm.expectRevert("Not issuer");
        nft.mintProperty(buyer, "QmHash", 100000, "Location", "QmLegal");
    }

    function test_CannotMintZeroValuation() public {
        vm.prank(issuer);
        vm.expectRevert("Zero valuation");
        nft.mintProperty(buyer, "QmHash", 0, "Location", "QmLegal");
    }

    function test_Pause() public {
        nft.pause();

        vm.prank(issuer);
        vm.expectRevert();
        nft.mintProperty(buyer, "QmHash", 100000, "Location", "QmLegal");
    }

    function test_Unpause() public {
        nft.pause();
        nft.unpause();

        vm.prank(issuer);
        uint256 tokenId = nft.mintProperty(buyer, "QmHash", 100000, "Location", "QmLegal");
        assertEq(tokenId, 0);
    }

    function test_AddRemoveIssuer() public {
        nft.addIssuer(buyer);
        assertTrue(nft.issuers(buyer));

        nft.removeIssuer(buyer);
        assertFalse(nft.issuers(buyer));
    }

    function test_UpdateValuation() public {
        vm.prank(issuer);
        nft.mintProperty(buyer, "QmHash", 100000, "Location", "QmLegal");

        nft.updateValuation(0, 200000);

        PropertyNFT.PropertyData memory data = nft.getProperty(0);
        assertEq(data.valuation, 200000);
    }

    function test_MultipleProperties() public {
        vm.startPrank(issuer);
        nft.mintProperty(buyer, "Qm1", 100000, "Loc1", "QmL1");
        nft.mintProperty(buyer, "Qm2", 200000, "Loc2", "QmL2");
        nft.mintProperty(buyer, "Qm3", 300000, "Loc3", "QmL3");
        vm.stopPrank();

        assertEq(nft.totalProperties(), 3);
        assertEq(nft.balanceOf(buyer), 3);
        assertEq(nft.tokenOfOwnerByIndex(buyer, 0), 0);
        assertEq(nft.tokenOfOwnerByIndex(buyer, 2), 2);
    }
}
