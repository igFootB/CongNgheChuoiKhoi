import app from "./app";
import { testConnection } from "./config/db";

const PORT = process.env.PORT || 5000;

const startServer = async () => {
  // Kiểm tra kết nối database
  await testConnection();

  app.listen(PORT, () => {
    console.log(`
    ╔══════════════════════════════════════════╗
    ║                                          ║
    ║   🚀 Server đang chạy tại port ${PORT}      ║
    ║   📡 API: http://localhost:${PORT}/api       ║
    ║   🔧 Môi trường: ${process.env.NODE_ENV || "development"}        ║
    ║                                          ║
    ╚══════════════════════════════════════════╝
    `);
  });
};

startServer().catch((error) => {
  console.error("❌ Không thể khởi động server:", error);
  process.exit(1);
});
