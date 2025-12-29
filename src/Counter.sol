// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title Counter
 * @author Your Name
 * @notice A simple counter contract demonstrating OpenZeppelin integration
 * @dev Example contract for the Foundry Starter Template
 */
contract Counter is Ownable {
    /*//////////////////////////////////////////////////////////////
                                 ERRORS
    //////////////////////////////////////////////////////////////*/

    /// @notice Thrown when the increment amount is zero
    error Counter__IncrementAmountZero();

    /// @notice Thrown when trying to decrement below zero
    error Counter__DecrementBelowZero();

    /*//////////////////////////////////////////////////////////////
                                 EVENTS
    //////////////////////////////////////////////////////////////*/

    /// @notice Emitted when the counter value is changed
    /// @param oldValue The previous counter value
    /// @param newValue The new counter value
    event NumberChanged(uint256 indexed oldValue, uint256 indexed newValue);

    /// @notice Emitted when the counter is incremented
    /// @param by The amount incremented
    /// @param newValue The new counter value
    event Incremented(uint256 by, uint256 newValue);

    /// @notice Emitted when the counter is decremented
    /// @param by The amount decremented
    /// @param newValue The new counter value
    event Decremented(uint256 by, uint256 newValue);

    /*//////////////////////////////////////////////////////////////
                                 STATE
    //////////////////////////////////////////////////////////////*/

    /// @notice The current counter value
    uint256 public number;

    /*//////////////////////////////////////////////////////////////
                              CONSTRUCTOR
    //////////////////////////////////////////////////////////////*/

    /// @notice Initializes the counter with the deployer as owner
    constructor() Ownable(msg.sender) {
        number = 0;
    }

    /*//////////////////////////////////////////////////////////////
                            PUBLIC FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Sets the counter to a specific value
     * @param newNumber The new value to set
     */
    function setNumber(uint256 newNumber) public onlyOwner {
        uint256 oldNumber = number;
        number = newNumber;
        emit NumberChanged(oldNumber, newNumber);
    }

    /**
     * @notice Increments the counter by 1
     */
    function increment() public {
        unchecked {
            number++;
        }
        emit Incremented(1, number);
    }

    /**
     * @notice Increments the counter by a specified amount
     * @param amount The amount to increment by
     */
    function incrementBy(uint256 amount) public {
        if (amount == 0) revert Counter__IncrementAmountZero();

        unchecked {
            number += amount;
        }
        emit Incremented(amount, number);
    }

    /**
     * @notice Decrements the counter by 1
     */
    function decrement() public {
        if (number == 0) revert Counter__DecrementBelowZero();

        unchecked {
            number--;
        }
        emit Decremented(1, number);
    }

    /**
     * @notice Decrements the counter by a specified amount
     * @param amount The amount to decrement by
     */
    function decrementBy(uint256 amount) public {
        if (number < amount) revert Counter__DecrementBelowZero();

        unchecked {
            number -= amount;
        }
        emit Decremented(amount, number);
    }

    /**
     * @notice Resets the counter to zero
     */
    function reset() public onlyOwner {
        uint256 oldNumber = number;
        number = 0;
        emit NumberChanged(oldNumber, 0);
    }

    /*//////////////////////////////////////////////////////////////
                            VIEW FUNCTIONS
    //////////////////////////////////////////////////////////////*/

    /**
     * @notice Returns the current counter value
     * @return The current counter value
     */
    function getNumber() external view returns (uint256) {
        return number;
    }
}
