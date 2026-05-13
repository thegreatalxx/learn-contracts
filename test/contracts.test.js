const { expect } = require("chai");

describe("SimpleStorage", function () {
  let simpleStorage;
  let owner;

  beforeEach(async function () {
    const SimpleStorage = await ethers.getContractFactory("SimpleStorage");
    simpleStorage = await SimpleStorage.deploy();
    [owner] = await ethers.getSigners();
  });

  it("should store and retrieve value", async function () {
    await simpleStorage.set(42);
    expect(await simpleStorage.get()).to.equal(42);
  });

  it("should emit ValueChanged event", async function () {
    await expect(simpleStorage.set(100))
      .to.emit(simpleStorage, "ValueChanged")
      .withArgs(100);
  });
});

describe("SimpleToken", function () {
  let token;
  let owner;
  let addr1;

  beforeEach(async function () {
    const SimpleToken = await ethers.getContractFactory("SimpleToken");
    token = await SimpleToken.deploy(1000);
    [owner, addr1] = await ethers.getSigners();
  });

  it("should have correct name and symbol", async function () {
    expect(await token.name()).to.equal("SimpleToken");
    expect(await token.symbol()).to.equal("SIM");
  });

  it("should have correct total supply", async function () {
    expect(await token.totalSupply()).to.equal(
      ethers.parseEther("1000")
    );
  });

  it("should transfer tokens", async function () {
    await token.transfer(addr1.address, ethers.parseEther("100"));
    expect(await token.balanceOf(addr1.address)).to.equal(
      ethers.parseEther("100")
    );
  });

  it("should mint new tokens", async function () {
    await token.mint(addr1.address, ethers.parseEther("50"));
    expect(await token.balanceOf(addr1.address)).to.equal(
      ethers.parseEther("50")
    );
  });
});

describe("UnstableFaucet", function () {
  let faucet;
  let token;
  let owner;
  let addr1;

  beforeEach(async function () {
    const SimpleToken = await ethers.getContractFactory("SimpleToken");
    token = await SimpleToken.deploy(10000);

    const UnstableFaucet = await ethers.getContractFactory("UnstableFaucet");
    faucet = await UnstableFaucet.deploy(await token.getAddress());

    [owner, addr1] = await ethers.getSigners();

    await token.transfer(await faucet.getAddress(), ethers.parseEther("1000"));
  });

  it("should dispense tokens", async function () {
    const balanceBefore = await token.balanceOf(owner.address);
    await faucet.request();
    const balanceAfter = await token.balanceOf(owner.address);
    expect(balanceAfter).to.be.gt(balanceBefore);
  });
});

describe("EventLogger", function () {
  let logger;
  let owner;

  beforeEach(async function () {
    const EventLogger = await ethers.getContractFactory("EventLogger");
    logger = await EventLogger.deploy();
    [owner] = await ethers.getSigners();
  });

  it("should store and retrieve data", async function () {
    await logger.store("testKey", "hello");
    expect(await logger.retrieve("testKey")).to.equal("hello");
  });

  it("should emit DataStored event", async function () {
    await expect(logger.store("key1", "value1"))
      .to.emit(logger, "DataStored");
  });

  it("should delete data", async function () {
    await logger.store("key", "value");
    await logger.remove("key");
    expect(await logger.retrieve("key")).to.equal("");
  });

  it("should transfer admin", async function () {
    const [, addr1] = await ethers.getSigners();
    await logger.transferAdmin(addr1.address);
    expect(await logger.admin()).to.equal(addr1.address);
  });
});

describe("MultiSig", function () {
  let multiSig;
  let owner;
  let addr1;
  let addr2;

  beforeEach(async function () {
    const MultiSig = await ethers.getContractFactory("MultiSig");
    [owner, addr1, addr2] = await ethers.getSigners();
    multiSig = await MultiSig.deploy(
      [owner.address, addr1.address],
      2
    );
  });

  it("should have correct owners", async function () {
    const owners = await multiSig.getOwners();
    expect(owners.length).to.equal(2);
  });

  it("should submit transaction", async function () {
    await multiSig.submitTransaction(owner.address, 0, "0x");
    expect(await multiSig.getTransactionCount()).to.equal(1);
  });

  it("should confirm and execute transaction", async function () {
    await multiSig.submitTransaction(owner.address, 0, "0x");
    await multiSig.confirmTransaction(0);
    const tx = await multiSig.getTransaction(0);
    expect(tx[3]).to.equal(true);
  });
});