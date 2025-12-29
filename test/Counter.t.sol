// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {Counter} from "../src/Counter.sol";

/**
 * @title CounterTest
 * @notice Comprehensive test suite for the Counter contract
 * @dev Demonstrates Foundry testing patterns and best practices
 */
contract CounterTest is Test {
    /*//////////////////////////////////////////////////////////////
                                 EVENTS
    //////////////////////////////////////////////////////////////*/

    event NumberChanged(uint256 indexed oldValue, uint256 indexed newValue);
    event Incremented(uint256 by, uint256 newValue);
    event Decremented(uint256 by, uint256 newValue);

    /*//////////////////////////////////////////////////////////////
                                 STATE
    //////////////////////////////////////////////////////////////*/

    Counter public counter;
    address public owner;
    address public user;

    /*//////////////////////////////////////////////////////////////
                                 SETUP
    //////////////////////////////////////////////////////////////*/

    function setUp() public {
        owner = address(this);
        user = makeAddr("user");

        // Deploy counter as owner
        counter = new Counter();
    }

    /*//////////////////////////////////////////////////////////////
                           DEPLOYMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_InitialNumberIsZero() public view {
        assertEq(counter.number(), 0);
    }

    function test_OwnerIsDeployer() public view {
        assertEq(counter.owner(), owner);
    }

    /*//////////////////////////////////////////////////////////////
                           INCREMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Increment() public {
        counter.increment();
        assertEq(counter.number(), 1);
    }

    function test_IncrementEmitsEvent() public {
        vm.expectEmit(false, false, false, true);
        emit Incremented(1, 1);
        counter.increment();
    }

    function test_IncrementBy() public {
        counter.incrementBy(5);
        assertEq(counter.number(), 5);
    }

    function test_IncrementByEmitsEvent() public {
        vm.expectEmit(false, false, false, true);
        emit Incremented(10, 10);
        counter.incrementBy(10);
    }

    function test_RevertWhen_IncrementByZero() public {
        vm.expectRevert(Counter.Counter__IncrementAmountZero.selector);
        counter.incrementBy(0);
    }

    function testFuzz_IncrementBy(uint256 amount) public {
        vm.assume(amount > 0);
        vm.assume(amount < type(uint256).max);

        counter.incrementBy(amount);
        assertEq(counter.number(), amount);
    }

    /*//////////////////////////////////////////////////////////////
                           DECREMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Decrement() public {
        counter.increment();
        counter.decrement();
        assertEq(counter.number(), 0);
    }

    function test_DecrementEmitsEvent() public {
        counter.incrementBy(5);

        vm.expectEmit(false, false, false, true);
        emit Decremented(1, 4);
        counter.decrement();
    }

    function test_DecrementBy() public {
        counter.incrementBy(10);
        counter.decrementBy(5);
        assertEq(counter.number(), 5);
    }

    function test_RevertWhen_DecrementBelowZero() public {
        vm.expectRevert(Counter.Counter__DecrementBelowZero.selector);
        counter.decrement();
    }

    function test_RevertWhen_DecrementByBelowZero() public {
        counter.incrementBy(5);

        vm.expectRevert(Counter.Counter__DecrementBelowZero.selector);
        counter.decrementBy(10);
    }

    function testFuzz_DecrementBy(uint256 initial, uint256 decrease) public {
        vm.assume(initial > 0);
        vm.assume(decrease > 0);
        vm.assume(decrease <= initial);

        counter.incrementBy(initial);
        counter.decrementBy(decrease);

        assertEq(counter.number(), initial - decrease);
    }

    /*//////////////////////////////////////////////////////////////
                           SET NUMBER TESTS
    //////////////////////////////////////////////////////////////*/

    function test_SetNumber() public {
        counter.setNumber(100);
        assertEq(counter.number(), 100);
    }

    function test_SetNumberEmitsEvent() public {
        vm.expectEmit(true, true, false, true);
        emit NumberChanged(0, 42);
        counter.setNumber(42);
    }

    function test_RevertWhen_NonOwnerSetsNumber() public {
        vm.prank(user);
        vm.expectRevert();
        counter.setNumber(100);
    }

    function testFuzz_SetNumber(uint256 newNumber) public {
        counter.setNumber(newNumber);
        assertEq(counter.number(), newNumber);
    }

    /*//////////////////////////////////////////////////////////////
                             RESET TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Reset() public {
        counter.incrementBy(100);
        counter.reset();
        assertEq(counter.number(), 0);
    }

    function test_ResetEmitsEvent() public {
        counter.incrementBy(50);

        vm.expectEmit(true, true, false, true);
        emit NumberChanged(50, 0);
        counter.reset();
    }

    function test_RevertWhen_NonOwnerResets() public {
        counter.incrementBy(100);

        vm.prank(user);
        vm.expectRevert();
        counter.reset();
    }

    /*//////////////////////////////////////////////////////////////
                           VIEW FUNCTION TESTS
    //////////////////////////////////////////////////////////////*/

    function test_GetNumber() public {
        counter.incrementBy(42);
        assertEq(counter.getNumber(), 42);
    }

    /*//////////////////////////////////////////////////////////////
                           INTEGRATION TESTS
    //////////////////////////////////////////////////////////////*/

    function test_MultipleOperations() public {
        // Increment multiple times
        counter.increment();
        counter.increment();
        counter.incrementBy(8);
        assertEq(counter.number(), 10);

        // Decrement
        counter.decrement();
        counter.decrementBy(4);
        assertEq(counter.number(), 5);

        // Set and reset
        counter.setNumber(100);
        assertEq(counter.number(), 100);

        counter.reset();
        assertEq(counter.number(), 0);
    }

    function test_DifferentUsersCanIncrement() public {
        // Owner increments
        counter.increment();

        // User increments
        vm.prank(user);
        counter.increment();

        assertEq(counter.number(), 2);
    }
}
