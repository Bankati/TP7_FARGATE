import request from 'supertest';
import { app } from '../index';

describe('Health endpoint', () => {
  it('returns health status', async () => {
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.checks).toBeDefined();
    expect(res.body.status).toBe('healthy');
  });
});
