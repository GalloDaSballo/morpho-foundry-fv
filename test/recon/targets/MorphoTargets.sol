// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

import {BaseTargetFunctions} from "@chimera/BaseTargetFunctions.sol";
import {BeforeAfter} from "../BeforeAfter.sol";
import {Properties} from "../Properties.sol";
// Chimera deps
import {vm} from "@chimera/Hevm.sol";

// Helpers
import {Panic} from "@recon/Panic.sol";

import "src/Morpho.sol";

abstract contract MorphoTargets is
    BaseTargetFunctions,
    Properties
{
    /// CUSTOM TARGET FUNCTIONS - Add your own target functions here ///


    /// AUTO GENERATED TARGET FUNCTIONS - WARNING: DO NOT DELETE OR MODIFY THIS LINE ///

    function morpho_accrueInterest(MarketParams memory marketParams) public asActor {
        morpho.accrueInterest(marketParams);
    }

    /// @dev Borrow against the fixed, concrete market from `Setup`. Only `assets` stays
    /// symbolic: the market (and therefore every address `borrow` calls into) is fully
    /// resolved, so `forge test --symbolic` explores the borrow path symbolically instead
    /// of falling back to concrete fuzzing on an unresolved token/oracle/IRM address.
    /// The other ABI params are ignored on purpose to preserve the generated selector.
    function morpho_borrow(MarketParams memory, uint256 assets, uint256, address, address) public asActor {
        address actor = _getActor();
        morpho.borrow(marketParams, assets, 0, actor, actor);
        hasBorrowed = true; // Toggled iff success above
    }

    function morpho_createMarket(MarketParams memory marketParams) public asActor {
        morpho.createMarket(marketParams);
    }

    function morpho_enableIrm(address irm) public asActor {
        morpho.enableIrm(irm);
    }

    function morpho_enableLltv(uint256 lltv) public asActor {
        morpho.enableLltv(lltv);
    }

    function morpho_flashLoan(address token, uint256 assets, bytes memory data) public asActor {
        morpho.flashLoan(token, assets, data);
    }

    function morpho_liquidate(MarketParams memory marketParams, address borrower, uint256 seizedAssets, uint256 repaidShares, bytes memory data) public asActor {
        morpho.liquidate(marketParams, borrower, seizedAssets, repaidShares, data);
    }

    function morpho_repay(MarketParams memory marketParams, uint256 assets, uint256 shares, address onBehalf, bytes memory data) public asActor {
        morpho.repay(marketParams, assets, shares, onBehalf, data);
    }

    function morpho_setAuthorization(address authorized, bool newIsAuthorized) public asActor {
        morpho.setAuthorization(authorized, newIsAuthorized);
    }

    function morpho_setAuthorizationWithSig(Authorization memory authorization, Signature memory signature) public asActor {
        morpho.setAuthorizationWithSig(authorization, signature);
    }

    function morpho_setFee(MarketParams memory marketParams, uint256 newFee) public asActor {
        morpho.setFee(marketParams, newFee);
    }

    function morpho_setFeeRecipient(address newFeeRecipient) public asActor {
        morpho.setFeeRecipient(newFeeRecipient);
    }

    function morpho_setOwner(address newOwner) public asActor {
        morpho.setOwner(newOwner);
    }

    /// @dev Supply liquidity to the fixed concrete market (only `assets` symbolic), so the
    /// symbolic invariant engine can build the supply -> supplyCollateral -> borrow sequence
    /// itself instead of it being pre-baked in `Setup`. Market pinned => no symbolic-address
    /// fallback. Signature preserved to keep the generated selector.
    function morpho_supply(MarketParams memory, uint256 assets, uint256, address, bytes memory) public asActor {
        address actor = _getActor();
        morpho.supply(marketParams, assets, 0, actor, hex"");
    }

    function morpho_supplyCollateral(MarketParams memory, uint256 assets, address, bytes memory) public asActor {
        address actor = _getActor();
        morpho.supplyCollateral(marketParams, assets, actor, hex"");
    }

    function morpho_withdraw(MarketParams memory marketParams, uint256 assets, uint256 shares, address onBehalf, address receiver) public asActor {
        morpho.withdraw(marketParams, assets, shares, onBehalf, receiver);
    }

    function morpho_withdrawCollateral(MarketParams memory marketParams, uint256 assets, address onBehalf, address receiver) public asActor {
        morpho.withdrawCollateral(marketParams, assets, onBehalf, receiver);
    }
}