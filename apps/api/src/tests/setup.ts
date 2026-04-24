import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

beforeAll(async () => {
  // Ensure clean test DB
});

afterAll(async () => {
  await prisma.$disconnect();
});
