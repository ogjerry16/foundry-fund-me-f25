// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import { FundMe } from "../../src/FundMe.sol";
import { Test } from "forge-std/Test.sol";
import "forge-std/console.sol";
import { DeployFundMe } from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether; 
    address USER = makeAddr('user');

    function setUp() external {
   
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);
     

        // Test contract address: 0x7FA9385bE102ac3EAc297483Dd6233D62b3e1496
        // DeployFundMe address: 0x5615dEB798BB3E4dFa0139dFa1b3D433Cc23b72f
        // FundMe i_owner: 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38
        // Msg.sender in setUp(): 0x1804c8AB1F12E6bbf3894d4083f33e07309d1f38
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testFundFailIsWithoutEnoughETH() public {
        vm.expectRevert(); // Hey, this next line must revert!!
        fundMe.fund();
    }

    function testUpdatesFundedDataStructure() public {
        vm.prank(USER); // The next Tx will be sent by this USER OR Make the next call come from this address
        fundMe.fund{ value: SEND_VALUE }();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFundersToArrayOfFunders() public {
        vm.prank(USER); 
        fundMe.fund{ value: SEND_VALUE }();

        address funder = fundMe.getFunder(0);
        assertEq(funder, USER);
    }
    modifier funded() {
        vm.prank(USER); 
        fundMe.fund{ value: SEND_VALUE }();
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert();
        fundMe.withdraw(); 
    }

    function testWithdrawWithASingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();


        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;

        assertEq(endingFundMeBalance, 0);
        assertEq(endingOwnerBalance, startingOwnerBalance + startingFundMeBalance);

    }

    function testWithdrawFromMultipleFunders() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // We start from 1, because sometimes address(0) reverts or causes something simiar

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {

            hoax(address(i), SEND_VALUE); // hoax is deal and prank combined i.e pranks a new addy and deals it some money
            fundMe.fund{ value: SEND_VALUE }();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.withdraw();
        vm.stopPrank();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(startingFundMeBalance + startingOwnerBalance, fundMe.getOwner().balance);
    }

    function testWithdrawFromMultipleFundersCheaper() public funded {
        // Arrange
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1; // We start from 1, because sometimes address(0) reverts or causes something simiar

        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {

            hoax(address(i), SEND_VALUE); // hoax is deal and prank combined i.e pranks a new addy and deals it some money
            fundMe.fund{ value: SEND_VALUE }();
        }

        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.startPrank(fundMe.getOwner());
        fundMe.cheaperWithdraw();
        vm.stopPrank();

        // Assert
        assertEq(address(fundMe).balance, 0);
        assertEq(startingFundMeBalance + startingOwnerBalance, fundMe.getOwner().balance);
    }


}