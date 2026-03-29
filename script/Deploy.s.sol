// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import "forge-std/Script.sol";
import "../src/PropertyNFT.sol";

contract DeployPropertyNFT is Script {
    function run() external {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);

        vm.startBroadcast(deployerKey);

        PropertyNFT nft = new PropertyNFT();
        
        // Add deployer as issuer
        nft.addIssuer(deployer);

        // Mint a sample property as demo
        nft.mintProperty(
            deployer,
            "QmPropertyDeedHash001",
            500000000000, // $500K (6 decimals)
            "123 Main Street, San Francisco, CA 94105",
            "QmLegalDocsBundle001"
        );

        // Verify the sample property
        nft.verifyProperty(0);

        vm.stopBroadcast();

        console.log("PropertyNFT deployed at:", address(nft));
        console.log("Sample property minted: tokenId=0");
        console.log("Total supply:", nft.totalProperties());
    }
}
