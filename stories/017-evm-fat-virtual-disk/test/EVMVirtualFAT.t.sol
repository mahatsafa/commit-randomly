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

        bytes32 keyCalc = fat.getFileKey("hello.txt");
        require(keyCalc == key, "Key mismatch");

        (uint32 nextCluster, uint32 dataOffset, uint32 dataLength, bool isAllocated) = fat.clusterTable(0);
        require(nextCluster == 0xFFFFFFFF, "Next cluster mismatch");
        require(dataOffset == 0, "Offset mismatch");
        require(dataLength == 512, "Length mismatch");
        require(isAllocated, "Cluster should be allocated");
    }

    function testAllocateClusterChain() public {
        bytes32 key = fat.createEmptyFile("doc.pdf", 420);

        uint32[] memory ids = new uint32[](3);
        ids[0] = 5;
        ids[1] = 12;
        ids[2] = 2;

        uint32[] memory offsets = new uint32[](3);
        offsets[0] = 0;
        offsets[1] = 128;
        offsets[2] = 256;

        uint32[] memory lengths = new uint32[](3);
        lengths[0] = 512;
        lengths[1] = 256;
        lengths[2] = 1024;

        fat.allocateClusterChain(key, ids, offsets, lengths);

        uint32[] memory chain = fat.getFileClusterChain(key);
        require(chain.length == 3, "Chain length mismatch");
        require(chain[0] == 5, "First cluster mismatch");
        require(chain[1] == 12, "Second cluster mismatch");
        require(chain[2] == 2, "Third cluster mismatch");

        (uint32 startCluster, uint64 fileSize, , , ) = fat.fileDirectory(key);
        require(startCluster == 5, "Start cluster updated incorrectly");
        require(fileSize == 1792, "File size sum mismatch");

        uint32[] memory appendIds = new uint32[](1);
        appendIds[0] = 9;
        uint32[] memory appendOffsets = new uint32[](1);
        appendOffsets[0] = 0;
        uint32[] memory appendLengths = new uint32[](1);
        appendLengths[0] = 512;

        fat.allocateClusterChain(key, appendIds, appendOffsets, appendLengths);

        uint32[] memory updatedChain = fat.getFileClusterChain(key);
        require(updatedChain.length == 4, "Updated chain length mismatch");
        require(updatedChain[3] == 9, "Appended cluster mismatch");

        (, uint64 updatedSize, , , ) = fat.fileDirectory(key);
        require(updatedSize == 2304, "Updated file size mismatch");
    }

    function testExtractClusterMetadataYul() public {
        bytes32 key = fat.createEmptyFile("yul.bin", 420);

        uint32[] memory ids = new uint32[](1);
        ids[0] = 15;
        uint32[] memory offsets = new uint32[](1);
        offsets[0] = 64;
        uint32[] memory lengths = new uint32[](1);
        lengths[0] = 256;

        fat.allocateClusterChain(key, ids, offsets, lengths);

        (uint32 nextC, uint32 dOffset, uint32 dLen, bool isAlloc) = fat.extractClusterMetadataYul(15);
        (uint32 solNextC, uint32 solOffset, uint32 solLen, bool solAlloc) = fat.clusterTable(15);

        require(nextC == solNextC, "Yul nextCluster mismatch");
        require(dOffset == solOffset, "Yul dataOffset mismatch");
        require(dLen == solLen, "Yul dataLength mismatch");
        require(isAlloc == solAlloc, "Yul isAllocated mismatch");
    }

    function testDefragmentDisk() public {
        bytes32 key = fat.createEmptyFile("frag.txt", 420);

        // Allocate 3 clusters: 0->1->2
        uint32[] memory ids = new uint32[](3);
        ids[0] = 0;
        ids[1] = 1;
        ids[2] = 2;
        uint32[] memory offsets = new uint32[](3);
        offsets[0] = 0; offsets[1] = 128; offsets[2] = 256;
        uint32[] memory lengths = new uint32[](3);
        lengths[0] = 100; lengths[1] = 100; lengths[2] = 100;

        fat.allocateClusterChain(key, ids, offsets, lengths);

        // Simulate manual fragmentation: mark cluster 1 as unallocated
        fat.setClusterEntry(1, 2, 128, 100, false);

        fat.defragmentDisk(key);

        uint32[] memory chain = fat.getFileClusterChain(key);
        require(chain.length == 2, "Defragmentation should leave only allocated clusters");
        require(chain[0] == 0, "First cluster should be 0");
        require(chain[1] == 2, "Second cluster should be 2");
    }

    function testCleanupDistortedClusters() public {
        bytes32 key = fat.createEmptyFile("clean.txt", 420);
        fat.setClusterEntry(0, 1, 0, 50, true);
        fat.setClusterEntry(1, 2, 50, 50, false); // unallocated
        fat.setClusterEntry(2, 0xFFFFFFFF, 100, 50, true);
        fat.setClusterChecksum(1, bytes32(uint256(99)));

        fat.cleanupDistortedClusters();

        ( , , , bool isAllocated1) = fat.clusterTable(1);
        require(!isAllocated1, "Cluster 1 should be cleaned up");
        bytes32 cs1 = fat.clusterChecksum(1);
        require(cs1 == bytes32(0), "Checksum should be deleted with cluster 1");
    }
}
