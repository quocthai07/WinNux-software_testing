const {execFileSync} = require('node:child_process')
const path = require('node:path')
module.exports = (...args) => JSON.parse(
  execFileSync('php', [path.join(__dirname, 'fixture.php'), ...args.map(String)], {encoding: 'utf8'}))
