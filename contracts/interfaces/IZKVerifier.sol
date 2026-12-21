// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

/// @title IZKVerifier
/// @notice Minimal verifier interface that accepts a byte-encoded proof and public inputs
interface IZKVerifier {
    /// @notice Verifies a proof with public inputs
    /// @param proof Arbitrary byte-encoded proof object (format depends on verifier)
    /// @param publicInputs ABI-encoded public inputs expected by the circuit
    /// @return valid True if the proof verifies for the provided public inputs
    function verify(bytes calldata proof, bytes calldata publicInputs) external view returns (bool valid);
}
