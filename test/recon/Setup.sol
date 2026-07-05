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

        // Whitelist the IRM and LLTV, then create the market. Nothing else: no oracle
        // price, no funding, no approvals, no supply/collateral. Whatever state a borrow
        // needs must be reached by the invariant engine from here.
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
