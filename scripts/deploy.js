const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying contracts with account:", deployer.address);

  // Deploy SimpleStorage
  const SimpleStorage = await hre.ethers.getContractFactory("SimpleStorage");
  const simpleStorage = await SimpleStorage.deploy();
  await simpleStorage.waitForDeployment();
  console.log("SimpleStorage deployed to:", await simpleStorage.getAddress());

  // Deploy SimpleToken (1 million supply)
  const SimpleToken = await hre.ethers.getContractFactory("SimpleToken");
  const simpleToken = await SimpleToken.deploy(1000000);
  await simpleToken.waitForDeployment();
  console.log("SimpleToken deployed to:", await simpleToken.getAddress());

  // Deploy UnstableFaucet
  const UnstableFaucet = await hre.ethers.getContractFactory("UnstableFaucet");
  const faucet = await UnstableFaucet.deploy(await simpleToken.getAddress());
  await faucet.waitForDeployment();
  console.log("UnstableFaucet deployed to:", await faucet.getAddress());

  // Deploy GuessTheNumber
  const GuessTheNumber = await hre.ethers.getContractFactory("GuessTheNumber");
  const guessGame = await GuessTheNumber.deploy();
  await guessGame.waitForDeployment();
  console.log("GuessTheNumber deployed to:", await guessGame.getAddress());

  // Deploy EventLogger
  const EventLogger = await hre.ethers.getContractFactory("EventLogger");
  const eventLogger = await EventLogger.deploy();
  await eventLogger.waitForDeployment();
  console.log("EventLogger deployed to:", await eventLogger.getAddress());

  // Deploy MultiSig (3 owners, 2 required)
  const MultiSig = await hre.ethers.getContractFactory("MultiSig");
  const owners = [deployer.address, (await hre.ethers.getSigners())[1]?.address || deployer.address];
  const multiSig = await MultiSig.deploy(owners, 2);
  await multiSig.waitForDeployment();
  console.log("MultiSig deployed to:", await multiSig.getAddress());

  console.log("\n--- All contracts deployed! ---");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });