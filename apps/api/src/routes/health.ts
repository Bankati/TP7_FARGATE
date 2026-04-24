import { Router } from 'express';
import { PrismaClient } from '@prisma/client';

const router = Router();
const prisma = new PrismaClient();

router.get('/', async (_req, res) => {
  const checks = {
    uptime: process.uptime(),
    timestamp: new Date().toISOString(),
    database: false,
  };

  try {
    await prisma.$queryRaw`SELECT 1`;
    checks.database = true;
  } catch (err) {
    console.error('Health check DB error', err);
  }

  const status = checks.database ? 200 : 503;
  res.status(status).json({ status: status === 200 ? 'healthy' : 'unhealthy', checks });
});

export { router as healthRouter };
