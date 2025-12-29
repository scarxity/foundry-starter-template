// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Script, console} from "forge-std/Script.sol";
import {Counter} from "../src/Counter.sol";

/**
 * @title DeployScript
 * @notice Deployment script for Counter contract
 * @dev Run with: forge script script/Deploy.s.sol:DeployScript --rpc-url <rpc> --broadcast
 *
 * Environment Variables Required:
 * - PRIVATE_KEY: Deployer's private key
 * - SEPOLIA_RPC_URL: RPC endpoint for Sepolia testnet
 * - ETHERSCAN_API_KEY: For contract verification
 */
contract DeployScript is Script {
    // Deployment configuration
    uint256 public deployerPrivateKey;
    address public deployer;

    function setUp() public {
        // Load private key from environment
        deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        deployer = vm.addr(deployerPrivateKey);

        console.log("===========================================");
        console.log("Deployer address:", deployer);
        console.log("Deployer balance:", deployer.balance);
        console.log("===========================================");
    }

    function run() public returns (Counter counter) {
        // Pre-deployment checks
        require(deployer.balance > 0.01 ether, "Insufficient balance for deployment");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy Counter contract
        counter = new Counter();
        console.log("Counter deployed at:", address(counter));

        // Initialize if needed
        counter.setNumber(0);
        console.log("Counter initialized with value: 0");

        vm.stopBroadcast();

        // Post-deployment verification
        _verifyDeployment(counter);

        return counter;
    }

    function _verifyDeployment(Counter counter) internal view {
        console.log("\n--- Deployment Verification ---");
        console.log("Contract address:", address(counter));
        console.log("Current number:", counter.number());
        console.log("Deployment successful!");
    }
}

/**
 * @title DeployMultipleScript
 * @notice Example script for deploying multiple contracts
 */
contract DeployMultipleScript is Script {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy multiple contracts here
        Counter counter1 = new Counter();
        Counter counter2 = new Counter();

        console.log("Counter 1:", address(counter1));
        console.log("Counter 2:", address(counter2));

        vm.stopBroadcast();
    }
}
