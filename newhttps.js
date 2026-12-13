const https = require('https');
const fs = require('fs');

const dir = '/etc/letsencrypt/live/vetrisoft.in/';

https.createServer({
  key: fs.readFileSync(dir + 'privkey.pem'),
  cert: fs.readFileSync(dir + 'fullchain.pem')
}, (req, res) => res.end('HTTPS is working\n'))
  .listen(3000, () => console.log('Test server on port 3000'));
