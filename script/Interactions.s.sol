// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { Script, console } from "forge-std/Script.sol";
import { DevOpsTools } from 'lib/foundry-devops/src/DevOpsTools.sol';
import { FundMe } from "../src/FundMe.sol";

contract FundFundMe is Script {
    uint256 public constant SEND_VALUE = 0.1 ether;

    function fundFundMe(address mostRecentlyDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).fund{value: SEND_VALUE}();
        vm.stopBroadcast();
        console.log("Funded FundMe with %s", SEND_VALUE);
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        fundFundMe(mostRecentlyDeployed);
    }
}

contract WithdrawFundMe is Script {
    function withdrawFundMe(address mostRecentlyDeployed) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentlyDeployed)).withdraw();
        vm.stopBroadcast();
        console.log("Withdraw FundMe balance!");
        console.log("The address of the mostRecentlyDeployed contract is %s", mostRecentlyDeployed);
    }

    function run() external {
        address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
        withdrawFundMe(mostRecentlyDeployed);
    }
}













































// contract FundFundMe is Script {
//     uint256 public constant FUND_AMOUNT = 0.1 ether;

//     function run() external {
//         vm.startBroadcast();
//         address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
//         fundFundMe(mostRecentlyDeployed);
//         vm.stopBroadcast();
//     }

//     function fundFundMe(address mostRecentlyDeployed) public {
//         FundMe(payable(mostRecentlyDeployed)).fund{value: FUND_AMOUNT}();
//         console.log("Funded FundMe with %s", FUND_AMOUNT);
//     }
// }

// contract WithdrawFundMe is Script {
//    uint256 public constant FUND_AMOUNT = 0.1 ether;

//     function run() external {
//         address mostRecentlyDeployed = DevOpsTools.get_most_recent_deployment("FundMe", block.chainid);
//         vm.startBroadcast();
//         withdrawFundMe(mostRecentlyDeployed);
//         vm.stopBroadcast();
//     }

//     function withdrawFundMe(address mostRecentlyDeployed) public {
//         FundMe(payable(mostRecentlyDeployed)).withdraw();
//         console.log("Withdrew %s from FundMe", FUND_AMOUNT);
//     }
// }
