// Chạy TC-001..TC-040 tuần tự: node testing/son/r01-r03/run.cjs <results.json> [thư mục ảnh]
const fs = require('node:fs'), path = require('node:path')
const e2e = path.join(__dirname, '../../../tests/e2e')
const {chromium} = require(path.join(e2e, 'node_modules/@playwright/test'))
const {AuthPage} = require(path.join(e2e, 'pages/AuthPage.js'))
const {HomePage} = require(path.join(e2e, 'pages/HomePage.js'))
const {cases} = require('./cases.cjs')
const db = require('./db.cjs')
const [out, shots] = process.argv.slice(2)
if (!out) throw Error('Thiếu tên tệp kết quả JSON.')
if (shots) fs.mkdirSync(shots, {recursive: true})
const apiBase = 'http://127.0.0.1:8080/api/v1'

async function main() {
  const browser = await chromium.launch({channel: process.env.SHOPMEE_BROWSER || undefined, args: ['--lang=vi'], env: {...process.env, LANGUAGE: 'vi'}})
  const results = []
  db('cleanup')
  try {
    for (const c of cases) {
      const ctx = await browser.newContext({baseURL: 'http://localhost:5173', viewport: {width: 1440, height: 960}, locale: 'vi-VN'})
      const page = await ctx.newPage(), auth = new AuthPage(page), home = new HomePage(page), log = []
      page.on('response', r => {
        const u = new URL(r.url())
        if (u.pathname.startsWith('/api/v1/')) log.push(`${r.request().method()} ${decodeURIComponent(u.pathname.slice(7) + u.search)} ${r.status()}`)
      })
      // Bấm nút gửi; nếu trình duyệt chặn thì đọc thông báo của ô đầu tiên không hợp lệ.
      const submit = async url => {
        if (await auth.submit.isDisabled()) return {disabled: true, msg: await auth.mismatch.innerText()}
        const invalid = await auth.form.evaluate(f => {const x = [...f.elements].find(e => e.validationMessage); return x ? x.validationMessage : ''})
        const wait = invalid ? page.waitForTimeout(600) : page.waitForResponse(r => r.url().endsWith(url))
        await auth.submit.click()
        const r = await wait
        return invalid ? {msg: invalid} : {http: r.status()}
      }
      const t = {page, auth, home, db,
        token: () => page.evaluate(() => localStorage.getItem('access_token')),
        async api(method, p, {token, body} = {}) {
          const r = await fetch(apiBase + p, {method, headers: {Accept: 'application/json', 'Content-Type': 'application/json', ...(token && {Authorization: 'Bearer ' + token})}, body: body && JSON.stringify(body)})
          const text = await r.text(); log.push(`${method} ${decodeURIComponent(p.replace(/%25/g, '%2525'))} ${r.status}`)
          return {status: r.status, text, json: JSON.parse(text)}
        },
        async register(u) {
          await auth.openRegister(); await auth.fillRegister(u)
          const r = await submit('/api/v1/register')
          if (r.http) {
            const box = r.http === 200 ? auth.success : auth.error
            await box.waitFor(); r.msg = await box.innerText()
          }
          return r
        },
        async login(u) {
          await auth.openLogin(); await auth.fillLogin(u)
          const r = await submit('/api/v1/auth/login')
          if (r.http === 200) {await home.greeting.waitFor(); r.hello = await home.greeting.innerText()}
          else if (r.http) {await auth.error.waitFor(); r.msg = await auth.error.innerText()}
          r.token = !!(await t.token())
          return r
        },
        async logout() {await Promise.all([page.waitForEvent('load'), home.logoutButton.click()]); await home.loginLink.waitFor()}
      }
      let r
      try {r = await c.run(t)} catch (e) {r = {error: true, ok: false, actual: 'LỖI BỘ CHẠY: ' + e.message.split('\n')[0]}}
      if (shots && page.url() !== 'about:blank') await page.screenshot({path: path.join(shots, c.id + '.png'), animations: 'disabled'})
      const {run, ...info} = c
      results.push({...info, status: r.error ? 'Blocked' : r.ok ? 'Pass' : 'Fail', actual: r.actual, log})
      console.log(c.id, results.at(-1).status, r.actual.replace(/\n/g, ' '))
      await ctx.close()
    }
  } finally {
    db('cleanup'); await browser.close()
  }
  fs.writeFileSync(out, JSON.stringify({at: new Date().toISOString(), cases: results}, null, 1) + '\n')
  console.log(Object.entries(Object.groupBy(results, r => r.status)).map(([k, v]) => k + ' ' + v.length).join(', '))
}
main().catch(e => {console.error(e); process.exitCode = 1})
