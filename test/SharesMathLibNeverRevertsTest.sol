// SPDX-License-Identifier: GPL-2.0-or-later
pragma solidity ^0.8.0;

import {Test} from "forge-std/Test.sol";
import {SharesMathLib} from "../src/libraries/SharesMathLib.sol";

/// @notice Wraps the `internal` functions of `SharesMathLib` behind `external` entry points.
/// @dev Wrapping is required so the functions can be reached with a real external CALL, which is
/// what a Solidity `try/catch` intercepts. The library functions themselves are `internal pure`
/// and cannot be `try`-ed directly.
contract SharesMathLibHarness {
    using SharesMathLib for uint256;

    function toSharesDown(uint256 assets, uint256 totalAssets, uint256 totalShares)
        external
        pure
        returns (uint256)
    {
        return assets.toSharesDown(totalAssets, totalShares);
    }

    function toAssetsDown(uint256 shares, uint256 totalAssets, uint256 totalShares)
        external
        pure
        returns (uint256)
    {
        return shares.toAssetsDown(totalAssets, totalShares);
    }

    function toSharesUp(uint256 assets, uint256 totalAssets, uint256 totalShares)
        external
        pure
        returns (uint256)
    {
        return assets.toSharesUp(totalAssets, totalShares);
    }

    function toAssetsUp(uint256 shares, uint256 totalAssets, uint256 totalShares)
        external
        pure
        returns (uint256)
    {
        return shares.toAssetsUp(totalAssets, totalShares);
    }
}

/// @notice Proves that `SharesMathLib` never reverts over the protocol's realistic value ranges.
/// @dev Two independent revert sources exist in the underlying `mulDiv*` math:
///      1. Division by zero: impossible here, because the denominators are always
///         `totalAssets + VIRTUAL_ASSETS` (>= 1) and `totalShares + VIRTUAL_SHARES` (>= 1e6).
///         The virtual amounts structurally guarantee a non-zero divisor.
///      2. Multiplication overflow: only reachable for astronomically large inputs. We bound
///         every input to `MAX` (1e36), which keeps every product well below `type(uint256).max`
///         (~1.16e77), so the arithmetic cannot overflow.
///      Each call is made inside a `try/catch`; the `catch` branch asserts `false`, so if any
///      call ever reverts the prove_ fails. Reaching the `try` body's success arm on every fuzz
///      run is the proof that the library does not revert.
contract SharesMathLibNeverRevertsprove_ is Test {
    /// @dev Generous upper bound covering any realistic assets/shares amount while ruling out
    /// overflow: MAX * (MAX + VIRTUAL_SHARES) ~= 1e72 << type(uint256).max.
    uint256 internal constant MAX = 1e36;

    SharesMathLibHarness internal harness;

    function setUp() public {
        harness = new SharesMathLibHarness();
    }

    function prove_ToSharesDownNeverReverts(uint256 assets, uint256 totalAssets, uint256 totalShares) public {
        assets = bound(assets, 0, MAX);
        totalAssets = bound(totalAssets, 0, MAX);
        totalShares = bound(totalShares, 0, MAX);

        try harness.toSharesDown(assets, totalAssets, totalShares) {
            // Success: the library returned without reverting, as expected.
        } catch {
            assertTrue(false, "toSharesDown reverted");
        }
    }

    function prove_ToAssetsDownNeverReverts(uint256 shares, uint256 totalAssets, uint256 totalShares) public {
        shares = bound(shares, 0, MAX);
        totalAssets = bound(totalAssets, 0, MAX);
        totalShares = bound(totalShares, 0, MAX);

        try harness.toAssetsDown(shares, totalAssets, totalShares) {
            // Success.
        } catch {
            assertTrue(false, "toAssetsDown reverted");
        }
    }

    function prove_ToSharesUpNeverReverts(uint256 assets, uint256 totalAssets, uint256 totalShares) public {
        assets = bound(assets, 0, MAX);
        totalAssets = bound(totalAssets, 0, MAX);
        totalShares = bound(totalShares, 0, MAX);

        try harness.toSharesUp(assets, totalAssets, totalShares) {
            // Success.
        } catch {
            assertTrue(false, "toSharesUp reverted");
        }
    }

    function prove_ToAssetsUpNeverReverts(uint256 shares, uint256 totalAssets, uint256 totalShares) public {
        shares = bound(shares, 0, MAX);
        totalAssets = bound(totalAssets, 0, MAX);
        totalShares = bound(totalShares, 0, MAX);

        try harness.toAssetsUp(shares, totalAssets, totalShares) {
            // Success.
        } catch {
            assertTrue(false, "toAssetsUp reverted");
        }
    }
}
