import Fastify from 'fastify';
import cors from '@fastify/cors';

const app = Fastify({ logger: true });
await app.register(cors, { origin: true });

app.get('/health', async () => ({ ok: true, service: 'shikiju-api' }));
app.get('/v1/places', async () => ({ items: [] }));
app.post('/v1/warm-ai/draft', async () => ({
  draft: '今天發生了一件想和你分享的小事。',
  suggestions: ['你今天也有遇到類似的事嗎？', '下次我們可以一起去。']
}));

const port = Number(process.env.PORT ?? 3000);
await app.listen({ port, host: '0.0.0.0' });
