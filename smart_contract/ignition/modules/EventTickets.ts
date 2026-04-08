import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const EventTicketsModule = buildModule("EventTicketsModule", (m) => {
  const eventTickets = m.contract("EventTickets", []);

  return { eventTickets };
});

export default EventTicketsModule;
