import express, { Application, Request, Response } from 'express';
import cors from 'cors';
import healthRoutes from './routes/health.routes';
import testRoutes from './routes/test.routes';
import meRoutes from './routes/me.routes';
import shiftRoutes from './routes/shift.routes';

const app: Application = express();

// ===========================
// MIDDLEWARE
// ===========================

// Enable CORS for all origins (customize as needed)
app.use(
  cors({
    origin: '*', // In production, specify allowed origins
    credentials: true,
  })
);

// Parse JSON request bodies
app.use(express.json());

// Parse URL-encoded request bodies
app.use(express.urlencoded({ extended: true }));

// ===========================
// ROUTES
// ===========================

// Health check route (public)
app.use('/', healthRoutes);

// Test routes (includes protected endpoint)
app.use('/api', testRoutes);

// User routes (protected)
app.use('/api', meRoutes);

// Shift routes (protected)
app.use('/api/shifts', shiftRoutes);

// Root endpoint
app.get('/', (req: Request, res: Response) => {
  res.json({
    message: 'STAFFLY Backend API',
    version: '1.0.0',
    status: 'running',
  });
});

// 404 handler
app.use((req: Request, res: Response) => {
  res.status(404).json({
    error: 'Not Found',
    message: 'The requested endpoint does not exist',
    path: req.path,
  });
});

// Global error handler
app.use((err: Error, req: Request, res: Response, next: any) => {
  console.error('Server Error:', err);
  res.status(500).json({
    error: 'Internal Server Error',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Something went wrong',
  });
});

export default app;
