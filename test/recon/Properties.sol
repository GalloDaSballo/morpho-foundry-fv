// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {Asserts} from "@chimera/Asserts.sol";
import {BeforeAfter} from "./BeforeAfter.sol";

// Your deps
import "src/Morpho.sol";

abstract contract Properties is BeforeAfter, Asserts {

    /// CUSTOM PROPERTIES - Add your own properties functions here ///

    // forge-config: default.symbolic.invariant_depth = 40000
    function invariant_hasBorrowed() public {
        t(!hasBorrowed, "Never borrowed");
    }


    /// AUTO GENERATED CANARIES FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

}