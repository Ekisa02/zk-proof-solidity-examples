# Usage Guide

Testing locally:

- Install: npm install
- Compile: npx hardhat compile
- Run tests: npx hardhat test

Extending to real zk toolchains:

1. Author a circuit (e.g., Circom) that takes private witness and outputs public commitments.
2. Produce a verifier contract (e.g., snarkjs export) and deploy it.
3. Replace SimulatedVerifier deployment with the real verifier address.
4. Ensure the proofs output by the prover are encoded the same way the verifier contract expects, and wrap/ABI-encode public inputs accordingly before calling register.
