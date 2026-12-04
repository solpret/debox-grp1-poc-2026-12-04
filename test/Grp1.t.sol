// SPDX-License-Identifier: MIT
pragma solidity ^0.8.16;
import "forge-std/Test.sol";
import "../src/GroupAssetManagement.sol";

contract Grp1Test is Test {
    GroupAssetManagement group;
    address constant SBT_DUMMY = 0xdc968C02Db6b9EdA63E53148f278c9b2520F1906; // MOD SBT live
    address constant SIGNER = 0x82eb6481aB69dF6f8B43b9883cA611B8EA630095; // owner/signer live
    address user = address(0xBEEF);

    function setUp() public {
        group = new GroupAssetManagement(SBT_DUMMY, SIGNER);
    }

    function testDonateZeroAddressFreeCredit() public {
        bytes memory meta = hex"1234";
        uint256 balBefore = address(group).balance;
        vm.startPrank(user, user);
        group.donate(meta, 1 ether, address(0));
        vm.stopPrank();
        // Ledger credited 1 ether...
        assertEq(group.getBalance(meta, address(0)), 1 ether);
        // ...but no ETH ever entered the contract (free credit).
        assertEq(address(group).balance, balBefore);
    }

    function testDonateEoaTokenFreeCredit() public {
        bytes memory meta = hex"5678";
        address eoaToken = address(0xCAFE);
        uint256 balBefore = address(group).balance;
        vm.startPrank(user, user);
        group.donate(meta, 5 ether, eoaToken);
        vm.stopPrank();
        assertEq(group.getBalance(meta, eoaToken), 5 ether);
        assertEq(address(group).balance, balBefore);
    }

    function testDonateMainTokenControl() public {
        bytes memory meta = hex"1234";
        vm.deal(user, 10 ether);
        uint256 balBefore = address(group).balance;
        vm.startPrank(user, user);
        group.donateMainToken{value: 1 ether}(meta, 1 ether);
        vm.stopPrank();
        assertEq(group.getBalance(meta, address(0)), 1 ether);
        assertEq(address(group).balance, balBefore + 1 ether);
    }
}
