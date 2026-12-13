const express = require('express');
const app = express();

app.use('/.well-known/acme-challenge', express.static(
  '/home/ubuntu/node2/public/.well-known/acme-challenge',
  { dotfiles: 'allow' }
));

app.listen(8000);
