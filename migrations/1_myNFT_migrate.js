const myNFT = artifacts.require("myNFT");

module.exports = function (deployer) {
    const name = "MyNFT";
    const symbol = "MIN";
    deployer.deploy(myNFT, name, symbol);
}