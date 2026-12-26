// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// Interface for external cluster SHA-256 verification (mocked or real)
interface IClusterIntegrityVerifier {
    // Returns sha256(clusterData)
    function sha256sum(bytes calldata clusterData) external view returns (bytes32);
}
