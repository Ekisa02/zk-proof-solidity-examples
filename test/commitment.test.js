const { expect } = require('chai');
const { ethers } = require('hardhat');

describe('CommitmentRegistry with SimulatedVerifier', function () {
  let owner, alice, bob;
  let verifier, registry;

  beforeEach(async function () {
    [owner, alice, bob] = await ethers.getSigners();

    const Sim = await ethers.getContractFactory('SimulatedVerifier');
    verifier = await Sim.deploy();
    await verifier.deployed();

    const Reg = await ethers.getContractFactory('CommitmentRegistry');
    registry = await Reg.deploy(verifier.address);
    await registry.deployed();
  });

  it('allows registering a commitment when proof is authorized', async function () {
    // Simulate a preimage and commitment
    const preimage = ethers.utils.toUtf8Bytes('secret-42');
    const commitment = ethers.utils.keccak256(preimage);

    // In this simplified model, publicInputs is ABI.encode(commitment)
    const publicInputs = ethers.utils.defaultAbiCoder.encode(['bytes32'], [commitment]);

    // Create a fake proof blob (in real use, produced by a prover)
    const fakeProof = ethers.utils.toUtf8Bytes('proof-for-secret-42');

    // Authorize the exact (proof, publicInputs) pair in the simulated verifier
    await verifier.connect(owner).authorizeProof(fakeProof, publicInputs);

    // Register should succeed
    await expect(registry.connect(alice).register(commitment, fakeProof, publicInputs))
      .to.emit(registry, 'CommitmentRegistered')
      .withArgs(commitment, alice.address);

    expect(await registry.isRegistered(commitment)).to.equal(true);
  });

  it('rejects registration with unauthorized proof', async function () {
    const preimage = ethers.utils.toUtf8Bytes('other');
    const commitment = ethers.utils.keccak256(preimage);
    const publicInputs = ethers.utils.defaultAbiCoder.encode(['bytes32'], [commitment]);
    const fakeProof = ethers.utils.toUtf8Bytes('unauthorized-proof');

    await expect(registry.connect(bob).register(commitment, fakeProof, publicInputs))
      .to.be.revertedWith('CommitmentRegistry: invalid proof');
  });

  it('prevents double registration', async function () {
    const preimage = ethers.utils.toUtf8Bytes('dup');
    const commitment = ethers.utils.keccak256(preimage);
    const publicInputs = ethers.utils.defaultAbiCoder.encode(['bytes32'], [commitment]);
    const fakeProof = ethers.utils.toUtf8Bytes('proof-dup');

    await verifier.connect(owner).authorizeProof(fakeProof, publicInputs);
    await registry.connect(alice).register(commitment, fakeProof, publicInputs);

    await expect(registry.connect(bob).register(commitment, fakeProof, publicInputs))
      .to.be.revertedWith('CommitmentRegistry: already registered');
  });
});
