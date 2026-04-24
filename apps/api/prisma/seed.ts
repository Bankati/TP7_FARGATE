import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  await prisma.item.createMany({
    data: [
      { title: 'Apprendre ECS Fargate', content: 'Deployer une app conteneurisee', done: false },
      { title: 'CI/CD GitHub Actions', content: 'Automatiser le build et le deploy', done: false },
      { title: 'Infrastructure Terraform', content: 'VPC, ALB, RDS, ECS', done: false },
    ],
    skipDuplicates: true,
  });
  console.log('Database seeded');
}

main()
  .catch((e) => { console.error(e); process.exit(1); })
  .finally(async () => { await prisma.$disconnect(); });
