import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import pino from 'pino';
import dotenv from 'dotenv';

import { healthRouter } from './routes/health';
import { itemsRouter } from './routes/items';

dotenv.config();

const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  transport: process.env.NODE_ENV === 'development'
    ? { target: 'pino-pretty', options: { colorize: true } }
    : undefined,
});

const app = express();
const PORT = Number(process.env.PORT) || 3000;

app.use(helmet());
app.use(cors());
app.use(express.json());

app.use((req, _res, next) => {
  logger.info({ method: req.method, path: req.path, ip: req.ip }, 'incoming request');
  next();
});

app.use('/health', healthRouter);
app.use('/api/items', itemsRouter);

app.get('/', (_req, res) => {
  res.json({ status: 'ok', service: 'tp7-api', version: '1.0.0' });
});

app.use((_req, res) => {
  res.status(404).json({ error: 'not found' });
});

const server = app.listen(PORT, '0.0.0.0', () => {
  logger.info(`Server listening on port ${PORT}`);
});

export { app, logger, server };
