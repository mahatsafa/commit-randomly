// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "../contracts/EVMVirtualFAT.sol";

contract EVMVirtualFATTest {
    EVMVirtualFAT internal fat;

    function setUp() public {
        fat = new EVMVirtualFAT(1024);
    }

    function testCreateFileAndSetCluster() public {
        uint32 defaultPermissions = 420;
        bytes32 key = fat.createEmptyFile("hello.txt", defaultPermissions);
        fat.setClusterEntry(0, 0xFFFFFFFF, 0, 512, true);

        (
            string memory name,
            uint32 startCluster,
            uint64 fileSize,
            uint32 permissions,
            uint64 createdAt,
            bool exists
        ) = fat.fileDirectory(key);

        require(exists, "File should exist");
        require(startCluster == 0xFFFFFFFF, "Start cluster should be EOF");
        require(fileSize == 0, "File size should be 0");
        require(permissions == defaultPermissions, "Permissions mismatch");
        require(createdAt > 0, "Creation timestamp invalid");

        bytes32 keyCalc = fat.getFileKey(name);
        require(keyCalc == key, "Key mismatch");

        (uint32 nextCluster, uint32 dataOffset, uint32 dataLength, bool isAllocated) = fat.clusterTable(0);
        require(nextCluster == 0xFFFFFFFF, "Next cluster mismatch");
        require(dataOffset == 0, "Offset mismatch");
        require(dataLength == 512, "Length mismatch");
        require(isAllocated, "Cluster should be allocated");
    }
}
