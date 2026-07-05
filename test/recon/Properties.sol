// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {Asserts} from "@chimera/Asserts.sol";
import {BeforeAfter} from "./BeforeAfter.sol";

// Your deps
import "src/Morpho.sol";

abstract contract Properties is BeforeAfter, Asserts {

    /// CUSTOM PROPERTIES - Add your own properties functions here ///

    // A single borrow against the pre-provisioned market from `Setup` trips this canary,
    // so the default symbolic invariant depth is plenty. (An inline `forge-config` depth
    // directive is NOT honored here because this function is inherited by CryticToFoundry
    // rather than declared on it; set the depth via foundry.toml's [profile.*.symbolic]
    // section or `forge test --symbolic --symbolic-invariant-depth <N>` if you need to.)
    function invariant_hasBorrowed() public {
        t(!hasBorrowed, "Never borrowed");
    }


    /// AUTO GENERATED CANARIES FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

}