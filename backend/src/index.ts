import { Hono } from 'hono';
import { cors } from 'hono/cors';

import { getBank, getCurriculum, getPatterns, getTopic } from './data/loader.js';

const app = new Hono();

app.use('*', cors());

app.get('/health', (c) => c.json({ ok: true }));

app.get('/curriculum', (c) => c.json(getCurriculum()));

app.get('/bank', (c) => c.json(getBank()));

app.get('/patterns', (c) => c.json(getPatterns()));

app.get('/topics/:id', (c) => {
  const id = c.req.param('id');
  const topic = getTopic(id);
  if (!topic) {
    return c.json({ error: 'topic_not_found', id }, 404);
  }
  return c.json(topic);
});

// Convenience: problems for a topic (subset of the topic payload).
app.get('/problems', (c) => {
  const topicId = c.req.query('topic');
  if (!topicId) {
    return c.json({ error: 'missing_topic_query' }, 400);
  }
  const topic = getTopic(topicId) as { problems?: unknown[] } | null;
  if (!topic) {
    return c.json({ error: 'topic_not_found', id: topicId }, 404);
  }
  return c.json({ topic: topicId, problems: topic.problems ?? [] });
});

export default app;
