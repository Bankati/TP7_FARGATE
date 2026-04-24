import { Router } from 'express';
import { PrismaClient } from '@prisma/client';
import { z } from 'zod';

const router = Router();
const prisma = new PrismaClient();

const createSchema = z.object({
  title: z.string().min(1).max(255),
  content: z.string().optional(),
  done: z.boolean().optional(),
});

const updateSchema = createSchema.partial();

router.get('/', async (_req, res) => {
  const items = await prisma.item.findMany({ orderBy: { createdAt: 'desc' } });
  res.json(items);
});

router.get('/:id', async (req, res) => {
  const item = await prisma.item.findUnique({ where: { id: req.params.id } });
  if (!item) return res.status(404).json({ error: 'item not found' });
  res.json(item);
});

router.post('/', async (req, res) => {
  const parsed = createSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'validation failed', issues: parsed.error.issues });
  }
  const item = await prisma.item.create({ data: parsed.data });
  res.status(201).json(item);
});

router.patch('/:id', async (req, res) => {
  const parsed = updateSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: 'validation failed', issues: parsed.error.issues });
  }
  try {
    const item = await prisma.item.update({ where: { id: req.params.id }, data: parsed.data });
    res.json(item);
  } catch {
    res.status(404).json({ error: 'item not found' });
  }
});

router.delete('/:id', async (req, res) => {
  try {
    await prisma.item.delete({ where: { id: req.params.id } });
    res.status(204).send();
  } catch {
    res.status(404).json({ error: 'item not found' });
  }
});

export { router as itemsRouter };
