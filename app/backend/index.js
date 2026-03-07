const express = require('express');
const app = express();
const port = process.env.PORT || 3000;

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.get('/api/data', (req, res) => {
  res.json({ items: ['hello', 'la team :)'] });
});

app.listen(port, () => {
  console.log(`Backend listening on port ${port}`);
});