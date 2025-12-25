// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;


import "lib/forge-std/src/Test.sol";
import "../src/BlindBox.sol";

contract BlindBoxTest is Test {
    BlindBox private _blindBox;
    address private _owner;
    address private _user1;
    address private _user2;

    function setUp() public {
        _owner = address(this);
        _user1 = address(0x1);
        _user2 = address(0x2);
        _blindBox = new BlindBox();
    }

    function testInitialSaleState() public {
        assertFalse(_blindBox.saleActive());
    }

    function testStartAndStopSale() public {
        _blindBox.startSale();
        assertTrue(_blindBox.saleActive());

        _blindBox.stopSale();
        assertFalse(_blindBox.saleActive());
    }

    function testPurchaseBoxes() public {
        _blindBox.startSale();
        vm.deal(_user1, 1 ether);
        vm.prank(_user1);
        _blindBox.purchaseBoxes{value: 0.5 ether}(5);

        assertEq(_blindBox.boxesSold(), 5);
        assertEq(_blindBox.boxesPurchased(_user1), 5);
        assertEq(_blindBox.ownerOf(1), _user1);
        assertEq(_blindBox.ownerOf(5), _user1);
    }

    function testExceedMaxBoxesPerAddress() public {
        _blindBox.startSale();
        vm.deal(_user1, 1 ether);
        vm.prank(_user1);
        _blindBox.purchaseBoxes{value: 0.5 ether}(5);

        vm.prank(_user1);
        vm.expectRevert("Exceeds maximum boxes per address");
        _blindBox.purchaseBoxes{value: 0.1 ether}(1);
    }  

    function testExceedMaxBoxesAvailable() public {
        _blindBox.startSale();
        vm.deal(_user1, 100 ether);
        vm.deal(_user2, 100 ether);

        // User1 buys 1000 boxes
        vm.prank(_user1);
        _blindBox.purchaseBoxes{value: 100 ether}(1000);

        // User2 tries to buy 1 more box
        vm.prank(_user2);
        vm.expectRevert("Exceeds maximum boxes available");
        _blindBox.purchaseBoxes{value: 0.1 ether}(1);
    }     
}