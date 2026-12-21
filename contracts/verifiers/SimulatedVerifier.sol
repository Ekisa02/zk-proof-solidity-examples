// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../interfaces/IZKVerifier.sol";

/// @title SimulatedVerifier
/// @notice A deterministic, test-only verifier that accepts proofs constructed by a helper script/test.
/// It maps keccak256(proof || publicInputs) to an allowed boolean. Tests can pre-authorize proofs by
/// calling authorizeProof.
contract SimulatedVerifier is IZKVerifier {
    mapping(bytes32 => bool) private allowed;
    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "SimulatedVerifier: only owner");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    /// @notice Authorize a (proof, publicInputs) pair so verify returns true
    function authorizeProof(bytes calldata proof, bytes calldata publicInputs) external onlyOwner {
        bytes32 key = keccak256(abi.encodePacked(proof, publicInputs));
        allowed[key] = true;
    }

    /// @inheritdoc IZKVerifier
    function verify(bytes calldata proof, bytes calldata publicInputs) external view override returns (bool valid) {
        bytes32 key = keccak256(abi.encodePacked(proof, publicInputs));
        return allowed[key];
    }
}
