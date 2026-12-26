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

    function allocateClusterChain(
        bytes32 fileKey,
        uint32[] memory clusterIds,
        uint32[] memory offsets,
        uint32[] memory lengths
    ) external {
        require(fileDirectory[fileKey].exists, "File does not exist");
        uint256 count = clusterIds.length;
        require(count > 0, "Empty cluster list");
        require(count == offsets.length && count == lengths.length, "Mismatched parameter lengths");

        for (uint256 i = 0; i < count; i++) {
            uint32 cId = clusterIds[i];
            require(cId < totalClusters, "Cluster out of bounds");
            require(!clusterTable[cId].isAllocated, "Cluster already allocated");
        }

        uint32 firstNewCluster = clusterIds[0];

        if (fileDirectory[fileKey].startCluster == FAT_EOF) {
            fileDirectory[fileKey].startCluster = firstNewCluster;
        } else {
            uint32 curr = fileDirectory[fileKey].startCluster;
            uint32 iterations = 0;
            while (clusterTable[curr].nextCluster != FAT_EOF) {
                curr = clusterTable[curr].nextCluster;
                iterations++;
                require(iterations < totalClusters, "Cycle detected in cluster chain");
            }
            clusterTable[curr].nextCluster = firstNewCluster;
        }

        uint64 addedSize = 0;
        for (uint256 i = 0; i < count; i++) {
            uint32 cId = clusterIds[i];
            uint32 nextC = (i == count - 1) ? FAT_EOF : clusterIds[i + 1];

            clusterTable[cId] = ClusterEntry({
                nextCluster: nextC,
                dataOffset: offsets[i],
                dataLength: lengths[i],
                isAllocated: true
            });

            addedSize += lengths[i];
        }

        fileDirectory[fileKey].fileSize += addedSize;
    }

    function getFileClusterChain(bytes32 fileKey) external view returns (uint32[] memory) {
        require(fileDirectory[fileKey].exists, "File does not exist");
        uint32 curr = fileDirectory[fileKey].startCluster;
        if (curr == FAT_EOF) {
            return new uint32[](0);
        }

        uint32 count = 0;
        uint32 temp = curr;
        while (temp != FAT_EOF) {
            count++;
            temp = clusterTable[temp].nextCluster;
            require(count <= totalClusters, "Cycle detected");
        }

        uint32[] memory chain = new uint32[](count);
        temp = curr;
        for (uint32 i = 0; i < count; i++) {
            chain[i] = temp;
            temp = clusterTable[temp].nextCluster;
        }
        return chain;
    }
}
