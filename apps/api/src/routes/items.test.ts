import request from 'supertest';
import { app } from '../index';

describe('Items API', () => {
  it('GET /api/items returns an array', async () => {
    const res = await request(app).get('/api/items');
    expect(res.status).toBe(200);
    expect(Array.isArray(res.body)).toBe(true);
  });

  it('POST /api/items creates an item', async () => {
    const res = await request(app)
      .post('/api/items')
      .send({ title: 'Test item', content: 'content' });
    expect(res.status).toBe(201);
    expect(res.body.title).toBe('Test item');
  });

  it('POST /api/items fails without title', async () => {
    const res = await request(app).post('/api/items').send({ content: 'no title' });
    expect(res.status).toBe(400);
    expect(res.body.error).toBe('validation failed');
  });
});
