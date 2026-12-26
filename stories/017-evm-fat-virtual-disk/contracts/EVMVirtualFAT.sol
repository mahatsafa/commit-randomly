// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./IClusterIntegrityVerifier.sol";

contract EVMVirtualFAT {
    uint32 public constant FAT_EOF = 0xFFFFFFFF;

    // POSIX permission bits: owner/group/other rwx packed into 9 bits
    uint32 public constant PERM_READ  = 0x124; // 0b100100100 (owner, group, other R)
    uint32 public constant PERM_WRITE = 0x92;  // 0b010010010 (owner, group, other W)
    uint32 public constant PERM_EXEC  = 0x49;  // 0b001001001 (owner, group, other X)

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
        address owner;
    }

    mapping(uint32 => ClusterEntry) public clusterTable;
    mapping(bytes32 => FileEntry) public fileDirectory;

    // Cluster integrity checksums: clusterId => sha256 checksum (32 bytes)
    mapping(uint32 => bytes32) public clusterChecksum;

    // Registered verifier (can be replaced with a real implementation/off-chain oracle)
    IClusterIntegrityVerifier public integrityVerifier;

    uint32 public totalClusters;

    // Custom errors
    error FileAlreadyExists(string name);
    error FileDoesNotExist(string name);
    error Forbidden(string name, address caller, string op);
    error ClusterOutOfBounds(uint32 clusterId);
    error ClusterAlreadyAllocated(uint32 clusterId);
    error IntegrityVerificationFailed(uint32 clusterId);

    // Events for audit trail and off-chain indexing
    event FileCreated(bytes32 indexed key, string name, uint32 permissions, address owner, uint64 createdAt);
    event FileClusterChainAllocated(bytes32 indexed key, uint32[] clusterIds, uint32 totalLength, address operator);
    event ClusterEntrySet(uint32 indexed clusterId, uint32 nextCluster, uint32 dataOffset, uint32 dataLength, bool isAllocated, address operator);
    event ClusterChecksumSet(uint32 indexed clusterId, bytes32 checksum, address setter);
    event ClusterChecksumVerified(uint32 indexed clusterId, bytes32 checksum, address verifier, bool ok);

    constructor(uint32 _totalClusters) {
        totalClusters = _totalClusters;
    }

    function setIntegrityVerifier(address verifier) external {
        integrityVerifier = IClusterIntegrityVerifier(verifier);
    }

    function getFileKey(string memory fileName) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(fileName));
    }

    modifier onlyPermitted(bytes32 key, uint32 requiredPerm, string memory op) {
        FileEntry storage file = fileDirectory[key];
        if (!file.exists) revert FileDoesNotExist(file.name);
        if (
            msg.sender == file.owner &&
            (file.permissions & (requiredPerm << 6)) != 0
        ) return;
        if ((file.permissions & requiredPerm) == 0) {
            revert Forbidden(file.name, msg.sender, op);
        }
        _;
    }

    function createEmptyFile(string memory fileName, uint32 permissions)
        external
        returns (bytes32 key)
    {
        key = getFileKey(fileName);
        if (fileDirectory[key].exists) revert FileAlreadyExists(fileName);
        fileDirectory[key] = FileEntry({
            name: fileName,
            startCluster: FAT_EOF,
            fileSize: 0,
            permissions: permissions,
            createdAt: uint64(block.timestamp),
            exists: true,
            owner: msg.sender
        });
        emit FileCreated(key, fileName, permissions, msg.sender, uint64(block.timestamp));
    }

    function setClusterEntry(
        uint32 clusterId,
        uint32 nextCluster,
        uint32 dataOffset,
        uint32 dataLength,
        bool isAllocated
    )
        external
        onlyPermitted(getClusterOwningFile(clusterId), PERM_WRITE, "setClusterEntry")
    {
        if (clusterId >= totalClusters) revert ClusterOutOfBounds(clusterId);
        clusterTable[clusterId] = ClusterEntry({
            nextCluster: nextCluster,
            dataOffset: dataOffset,
            dataLength: dataLength,
            isAllocated: isAllocated
        });
        emit ClusterEntrySet(
            clusterId,
            nextCluster,
            dataOffset,
            dataLength,
            isAllocated,
            msg.sender
        );
    }

    function allocateClusterChain(
        bytes32 fileKey,
        uint32[] memory clusterIds,
        uint32[] memory offsets,
        uint32[] memory lengths
    )
        external
        onlyPermitted(fileKey, PERM_WRITE, "allocateClusterChain")
    {
        FileEntry storage file = fileDirectory[fileKey];
        if (!file.exists) revert FileDoesNotExist(file.name);

        uint256 count = clusterIds.length;
        if (count == 0) revert();
        if (count != offsets.length || count != lengths.length) revert();

        for (uint256 i = 0; i < count; i++) {
            uint32 cId = clusterIds[i];
            if (cId >= totalClusters) revert ClusterOutOfBounds(cId);
            if (clusterTable[cId].isAllocated) revert ClusterAlreadyAllocated(cId);
        }

        uint32 firstNewCluster = clusterIds[0];

        if (file.startCluster == FAT_EOF) {
            file.startCluster = firstNewCluster;
        } else {
            uint32 curr = file.startCluster;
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

        file.fileSize += addedSize;

        emit FileClusterChainAllocated(fileKey, clusterIds, uint32(addedSize), msg.sender);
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

    function getClusterOwningFile(uint32 clusterId) public view returns (bytes32) {
        for (bytes32 key = bytes32(0); key <= bytes32(type(uint256).max); key++) {
            if (!fileDirectory[key].exists) continue;
            uint32 curr = fileDirectory[key].startCluster;
            uint32 n = 0;
            while (curr != FAT_EOF && n <= totalClusters) {
                if (curr == clusterId) return key;
                curr = clusterTable[curr].nextCluster;
                n++;
            }
        }
        return bytes32(0);
    }

    // ====== CLUSTER DATA INTEGRITY: CHECKSUM LOGIC ======

    function setClusterChecksum(uint32 clusterId, bytes32 checksum)
        external
        onlyPermitted(getClusterOwningFile(clusterId), PERM_WRITE, "setClusterChecksum")
    {
        if (clusterId >= totalClusters) revert ClusterOutOfBounds(clusterId);
        clusterChecksum[clusterId] = checksum;
        emit ClusterChecksumSet(clusterId, checksum, msg.sender);
    }

    function verifyClusterChecksum(uint32 clusterId, bytes calldata clusterData)
        external
        returns (bool)
    {
        if (clusterId >= totalClusters) revert ClusterOutOfBounds(clusterId);
        bytes32 expected = clusterChecksum[clusterId];
        require(expected != bytes32(0), "No checksum set for cluster");

        IClusterIntegrityVerifier verifier = integrityVerifier;
        require(address(verifier) != address(0), "Verifier not set");

        bytes32 actual = verifier.sha256sum(clusterData);
        bool ok = (expected == actual);

        emit ClusterChecksumVerified(clusterId, actual, msg.sender, ok);
        if (!ok) revert IntegrityVerificationFailed(clusterId);
        return ok;
    }

    // ====== INLINE ASSEMBLY (YUL) OPTIMIZED EXTRACTION ======

    function extractClusterMetadataYul(uint32 clusterId)
        external
        view
        returns (
            uint32 nextCluster,
            uint32 dataOffset,
            uint32 dataLength,
            bool isAllocated
        )
    {
        if (clusterId >= totalClusters) revert ClusterOutOfBounds(clusterId);

        assembly {
            // Compute storage slot for clusterTable[clusterId]
            // mapping slot formula: keccak256(abi.encode(key, mapping_slot))
            mstore(0x00, clusterId)
            mstore(0x20, clusterTable.slot)
            let slot := keccak256(0x00, 0x40)

            // Read the single packed 32-byte storage slot
            let packed := sload(slot)

            // Extract fields based on struct memory packing (lowest byte first)
            nextCluster := and(packed, 0xFFFFFFFF)
            dataOffset := and(shr(32, packed), 0xFFFFFFFF)
            dataLength := and(shr(64, packed), 0xFFFFFFFF)
            isAllocated := iszero(iszero(and(shr(96, packed), 0xFF)))
        }
    }
}
