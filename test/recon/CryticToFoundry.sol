// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {FoundryAsserts} from "@chimera/FoundryAsserts.sol";

import "forge-std/console2.sol";

import {Test} from "forge-std/Test.sol";
import {TargetFunctions} from "./TargetFunctions.sol";


// forge test --match-contract CryticToFoundry -vv
contract CryticToFoundry is Test, TargetFunctions, FoundryAsserts {
    function setUp() public {
        setup();

        // Expose only the three targets needed to reach a borrow, all pinned to the fixed
        // concrete market from `Setup` (so no target makes an unresolved symbolic-address
        // call that would force `--symbolic` back to concrete fuzzing). The symbolic
        // invariant engine must itself assemble a supply -> supplyCollateral -> borrow
        // sequence to trip `invariant_hasBorrowed`.
        bytes4[] memory selectors = new bytes4[](3);
        selectors[0] = this.morpho_supply.selector;
        selectors[1] = this.morpho_supplyCollateral.selector;
        selectors[2] = this.morpho_borrow.selector;
        targetSelector(FuzzSelector({addr: address(this), selectors: selectors}));
        targetContract(address(this));
    }

    // forge test --match-test test_crytic -vvv
    function test_crytic() public {
        // TODO: add failing property tests here for debugging
    }
}