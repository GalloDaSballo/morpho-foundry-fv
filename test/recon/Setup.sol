// SPDX-License-Identifier: GPL-2.0
pragma solidity ^0.8.0;

// Chimera deps
import {BaseSetup} from "@chimera/BaseSetup.sol";
import {vm} from "@chimera/Hevm.sol";

// Managers
import {ActorManager} from "@recon/ActorManager.sol";
import {AssetManager} from "@recon/AssetManager.sol";

// Helpers
import {Utils} from "@recon/Utils.sol";

// Canaries
import "./CanaryStorage.sol";

// Your deps
import "src/Morpho.sol";
import {ORACLE_PRICE_SCALE} from "src/libraries/ConstantsLib.sol";
import {ERC20Mock} from "src/mocks/ERC20Mock.sol";
import {OracleMock} from "src/mocks/OracleMock.sol";
import {IrmMock} from "src/mocks/IrmMock.sol";

abstract contract Setup is BaseSetup, ActorManager, AssetManager, Utils, CanaryStorage {
    Morpho morpho;

    bool hasBorrowed;

    /// @dev Concrete market infrastructure. Deploying these (rather than letting the
    /// fuzzer pass a symbolic `MarketParams`) keeps every external call `borrow` makes
    /// — the loan-token transfer, the oracle read, the IRM call — targeted at a *known,
    /// deployed* address. `forge test --symbolic` can only stay symbolic while call
    /// targets are resolvable; an unresolved symbolic address forces a fallback to
    /// concrete fuzzing, which is why the canary never fired before.
    ERC20Mock internal loanToken;
    ERC20Mock internal collateralToken;
    OracleMock internal oracle;
    IrmMock internal irm;

    /// @dev The single, fully-concrete market the borrow canary exercises.
    MarketParams internal marketParams;

    uint256 internal constant LLTV = 0.8e18; // 80%, must be < WAD
    uint256 internal constant SUPPLIED = 1e24; // loan-token liquidity available to borrow
    uint256 internal constant COLLATERAL = 1e24; // collateral backing the actor's position

    /// === Setup === ///
    /// This contains all calls to be performed in the tester constructor, both for Echidna and Foundry
    function setup() internal virtual override {
        // owner == address(this), which is also the default actor.
        morpho = new Morpho(address(this));

        // Deploy the concrete market infrastructure (so the market's addresses are
        // resolvable and `--symbolic` doesn't fall back on a symbolic token/oracle/IRM).
        loanToken = new ERC20Mock();
        collateralToken = new ERC20Mock();
        oracle = new OracleMock();
        irm = new IrmMock();

        // Price 1:1 at the oracle scale, so a collateralised borrow can be healthy.
        oracle.setPrice(ORACLE_PRICE_SCALE);

        // Whitelist the IRM and LLTV, then create the market.
        morpho.enableIrm(address(irm));
        morpho.enableLltv(LLTV);

        marketParams = MarketParams({
            loanToken: address(loanToken),
            collateralToken: address(collateralToken),
            oracle: address(oracle),
            irm: address(irm),
            lltv: LLTV
        });
        morpho.createMarket(marketParams);

        // Fund the default actor (address(this)) with balances + approvals so that
        // `supply`/`supplyCollateral` can actually pull tokens — but DO NOT supply or add
        // collateral here. Establishing the liquidity and collateral is left to the FV
        // engine, which must assemble the supply -> supplyCollateral -> borrow sequence
        // itself; pre-doing it would collapse the test into a single state transition.
        loanToken.setBalance(address(this), 4 * SUPPLIED);
        collateralToken.setBalance(address(this), 4 * COLLATERAL);
        loanToken.approve(address(morpho), type(uint256).max);
        collateralToken.approve(address(morpho), type(uint256).max);
    }

    /// === MODIFIERS === ///
    /// Prank admin and actor

    modifier asAdmin {
        vm.startPrank(address(this));
        _;
        vm.stopPrank();
    }

    modifier asActor {
        vm.startPrank(address(_getActor()));
        _;
        vm.stopPrank();
    }
}
