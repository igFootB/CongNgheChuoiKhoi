import { Router, Request, Response } from "express";

const router = Router();

// Health check
router.get("/health", (_req: Request, res: Response) => {
  res.json({
    status: "ok",
    message: "Server đang hoạt động",
    timestamp: new Date().toISOString(),
  });
});

// TODO: Thêm các routes khác tại đây
// router.use("/events", eventRoutes);
// router.use("/tickets", ticketRoutes);
// router.use("/users", userRoutes);

export default router;
