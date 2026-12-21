// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./interfaces/IZKVerifier.sol";

/// @title CommitmentRegistry
/// @notice A simple registry that stores commitments once a zk-proof verifies knowledge of the preimage
/// without revealing it. This demonstrates how a contract might integrate a verifier.
contract CommitmentRegistry is Ownable {
    IZKVerifier public verifier;

    // commitment => owner
    mapping(bytes32 => address) public owners;

    event CommitmentRegistered(bytes32 indexed commitment, address indexed owner);
    event VerifierUpdated(address indexed oldVerifier, address indexed newVerifier);

    constructor(address _verifier) {
        require(_verifier != address(0), "CommitmentRegistry: invalid verifier");
        verifier = IZKVerifier(_verifier);
    }

    /// @notice Update the verifier contract (onlyOwner)
    function setVerifier(address _verifier) external onlyOwner {
        require(_verifier != address(0), "CommitmentRegistry: invalid verifier");
        address old = address(verifier);
        verifier = IZKVerifier(_verifier);
        emit VerifierUpdated(old, _verifier);
    }

    /// @notice Register a commitment after providing a zk proof that proves knowledge of preimage
    /// @param commitment The commitment to register (e.g., keccak256(preimage))
    /// @param proof The zk proof bytes understood by the verifier
    /// @param publicInputs ABI-encoded public inputs expected by the circuit. For example, ABI.encode(commitment)
    function register(bytes32 commitment, bytes calldata proof, bytes calldata publicInputs) external {
        require(owners[commitment] == address(0), "CommitmentRegistry: already registered");

        // ask verifier to check proof
        bool ok = verifier.verify(proof, publicInputs);
        require(ok, "CommitmentRegistry: invalid proof");

        owners[commitment] = msg.sender;
        emit CommitmentRegistered(commitment, msg.sender);
    }

    /// @notice Check whether a commitment is registered
    function isRegistered(bytes32 commitment) external view returns (bool) {
        return owners[commitment] != address(0);
    }
}
