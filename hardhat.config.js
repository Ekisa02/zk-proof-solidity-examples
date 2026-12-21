require('@nomiclabs/hardhat-waffle');
require('@nomiclabs/hardhat-ethers');

module.exports = {
  solidity: {
    compilers: [
      { version: '0.8.19' }
    ]
  },
  paths: {
    sources: './contracts',
    tests: './test'
  }
};
