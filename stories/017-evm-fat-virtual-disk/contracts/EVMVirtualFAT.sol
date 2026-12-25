// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract EVMVirtualFAT {
    uint32 public constant FAT_EOF = 0xFFFFFFFF;

    struct ClusterEntry {
        uint32 nextCluster;
        uint32 dataOffset;
        uint32 dataLength;
        bool isAllocated;
    }

    struct FileEntry {
        string name;
        uint32 startCluster;
        uint64 fileSize;
        uint32 permissions;
        uint64 createdAt;
        bool exists;
    }

    mapping(uint32 => ClusterEntry) public clusterTable;
    mapping(bytes32 => FileEntry) public fileDirectory;

    uint32 public totalClusters;

    constructor(uint32 _totalClusters) {
        totalClusters = _totalClusters;
    }

    function getFileKey(string memory fileName) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(fileName));
    }

    function createEmptyFile(string memory fileName, uint32 permissions) external returns (bytes32 key) {
        key = getFileKey(fileName);
        require(!fileDirectory[key].exists, "File already exists");

        fileDirectory[key] = FileEntry({
            name: fileName,
            startCluster: FAT_EOF,
            fileSize: 0,
            permissions: permissions,
            createdAt: uint64(block.timestamp),
            exists: true
        });
    }

    function setClusterEntry(
        uint32 clusterId,
        uint32 nextCluster,
        uint32 dataOffset,
        uint32 dataLength,
        bool isAllocated
    ) external {
        require(clusterId < totalClusters, "Cluster out of bounds");
        clusterTable[clusterId] = ClusterEntry({
            nextCluster: nextCluster,
            dataOffset: dataOffset,
            dataLength: dataLength,
            isAllocated: isAllocated
        });
    }
}
