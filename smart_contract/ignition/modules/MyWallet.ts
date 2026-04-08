import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("MyWalletModule", (m) => {
  const mywallet = m.contract("MyWallet");

  return { mywallet };
});
