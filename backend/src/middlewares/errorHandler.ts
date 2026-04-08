import { Request, Response, NextFunction } from "express";

export interface AppError extends Error {
  statusCode?: number;
  status?: string;
}

export const errorHandler = (
  err: AppError,
  _req: Request,
  res: Response,
  _next: NextFunction
): void => {
  const statusCode = err.statusCode || 500;
  const status = err.status || "error";

  console.error("❌ Error:", err.message);

  if (process.env.NODE_ENV === "development") {
    res.status(statusCode).json({
      status,
      message: err.message,
      stack: err.stack,
    });
  } else {
    res.status(statusCode).json({
      status,
      message: statusCode === 500 ? "Lỗi hệ thống" : err.message,
    });
  }
};

export const notFoundHandler = (
  req: Request,
  _res: Response,
  next: NextFunction
): void => {
  const error: AppError = new Error(
    `Không tìm thấy route: ${req.originalUrl}`
  );
  error.statusCode = 404;
  error.status = "fail";
  next(error);
};
