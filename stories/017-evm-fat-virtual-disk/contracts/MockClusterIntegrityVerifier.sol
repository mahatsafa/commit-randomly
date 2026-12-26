// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IClusterIntegrityVerifier.sol";

contract MockClusterIntegrityVerifier is IClusterIntegrityVerifier {
    // Pure Solidity sha256 as a reference implementation
    function sha256sum(bytes calldata clusterData) external pure override returns (bytes32) {
        return sha256(clusterData);
    }
}
