// 40 ca TC-001..TC-040. Mỗi ca: thông tin thiết kế + hàm chạy trả về {ok, actual}.
// Kết quả mong đợi lấy từ đặc tả R01.1–R03.4, không lấy từ mã nguồn.
const R1 = 'R01 – Đăng ký', R2 = 'R02 – Đăng nhập/Phiên', R3 = 'R03 – Tìm kiếm & Lọc'
const phone = '0901234567', pass8 = 'Abcd1234'
const mail = n => 'son.tc' + String(n).padStart(3, '0') + '@shopmee.vn'
const len = s => [...s].length
const name50 = 'Nguyễn ' + 'A'.repeat(43), name51 = name50 + 'A'
const pass64 = 'Abcd1234'.repeat(8), pass65 = pass64 + 'x'
const guest = 'Chưa đăng nhập. Mở http://localhost:5173/login, thẻ Đăng ký.'
const clean = s => s.trim().replace(/\.$/, '')
const cases = []
const add = c => cases.push({id: 'TC-' + String(cases.length + 1).padStart(3, '0'), ...c})

// ---------- R01: đăng ký qua giao diện, đối chiếu bảng users trong MySQL ----------
function reg({yc, kt, title, pr = 'P1', user, show, reject, expect, pre = guest, steps}) {
  const n = cases.length + 1
  const u = {name: 'Nguyễn Văn A', email: mail(n), phone, password: pass8, ...user}
  const line = {name: u.name || '(bỏ trống)', email: u.email || '(bỏ trống)', password: u.password || '(bỏ trống)', ...show}
  add({fn: R1, yc, kt, title, pr, pre, expect,
    data: `Họ tên: ${line.name}\nEmail: ${line.email}\nSĐT: ${phone}\nMật khẩu: ${line.password}\nXác nhận: ${line.confirm || (u.confirm ? u.confirm : 'như mật khẩu')}`,
    steps: steps || '1. Nhập dữ liệu ở cột bên trái.\n2. Bấm Đăng ký, đọc thông báo.\n3. Kiểm tra email trong bảng users.',
    async run(t) {
      const before = u.email ? t.db('users', u.email).length : 0
      const r = await t.register(u)
      const rows = u.email ? t.db('users', u.email) : []
      const made = rows.length - before
      const got = r.disabled ? `Nút Đăng ký bị khóa. Báo "${clean(r.msg)}"`
        : r.http ? `HTTP ${r.http}. Báo "${clean(r.msg)}"` : `Trình duyệt chặn gửi. Báo "${clean(r.msg)}"`
      const ok = reject ? made === 0 && r.http !== 200 && !!r.msg && !(r.http >= 500)
        : made === 1 && r.http === 200 && rows[0].name === u.name && rows[0].status === 'pending'
      return {ok, actual: `${got}. ${made ? `Đã tạo tài khoản (họ tên ${len(rows[0].name)} ký tự, mật khẩu ${len(u.password)} ký tự).` : 'Không tạo tài khoản mới.'}`}
    }})
}
const no = s => `Từ chối và báo lỗi ${s}. Không tạo tài khoản.`
const yes = s => `Chấp nhận ${s}. Tạo tài khoản và chuyển sang bước nhập OTP.`
reg({yc: 'R01.1', kt: 'EP', title: 'Từ chối đăng ký khi bỏ trống họ tên', user: {name: ''}, reject: 1, expect: no('họ tên bắt buộc')})
reg({yc: 'R01.1', kt: 'BVA', title: 'Từ chối họ tên 1 ký tự (dưới biên dưới 2)', user: {name: 'A'}, show: {name: 'A (1 ký tự)'}, reject: 1, expect: no('họ tên phải từ 2 đến 50 ký tự')})
reg({yc: 'R01.1', kt: 'BVA', title: 'Chấp nhận họ tên 2 ký tự (biên dưới)', user: {name: 'An'}, show: {name: 'An (2 ký tự)'}, expect: yes('họ tên 2 ký tự')})
reg({yc: 'R01.1', kt: 'BVA', title: 'Chấp nhận họ tên 50 ký tự (biên trên)', user: {name: name50}, show: {name: '"Nguyễn " + 43 chữ A (50 ký tự)'}, expect: yes('họ tên 50 ký tự')})
reg({yc: 'R01.1', kt: 'BVA', title: 'Từ chối họ tên 51 ký tự (trên biên trên 50)', user: {name: name51}, show: {name: '"Nguyễn " + 44 chữ A (51 ký tự)'}, reject: 1, expect: no('họ tên phải từ 2 đến 50 ký tự')})
reg({yc: 'R01.2', kt: 'EP', title: 'Từ chối đăng ký khi bỏ trống email', user: {email: ''}, reject: 1, expect: no('email bắt buộc')})
reg({yc: 'R01.2', kt: 'EP', title: 'Từ chối email thiếu ký tự @', user: {email: 'son.tc007.shopmee.vn'}, reject: 1, expect: no('email sai định dạng')})
reg({yc: 'R01.2', kt: 'EP', title: 'Từ chối email thiếu tên miền sau @', user: {email: 'son.tc008@'}, reject: 1, expect: no('email sai định dạng')})
reg({yc: 'R01.2', kt: 'EP', title: 'Từ chối email đã có tài khoản', user: {email: 'khach1@shopmee.vn'}, reject: 1, pre: guest + ' Đã có tài khoản khach1@shopmee.vn.', expect: no('email đã được sử dụng')})
reg({yc: 'R01.2', kt: 'Đoán lỗi', pr: 'P2', title: 'Từ chối email trùng nhưng viết hoa', user: {email: 'KHACH1@SHOPMEE.VN'}, reject: 1, pre: guest + ' Đã có tài khoản khach1@shopmee.vn.', expect: no('email đã được sử dụng')})
reg({yc: 'R01.3', kt: 'EP', title: 'Từ chối đăng ký khi bỏ trống mật khẩu', user: {password: ''}, reject: 1, expect: no('mật khẩu bắt buộc')})
reg({yc: 'R01.3', kt: 'BVA', title: 'Từ chối mật khẩu 7 ký tự (dưới biên dưới 8)', user: {password: 'Abcd123'}, show: {password: 'Abcd123 (7 ký tự)'}, reject: 1, expect: no('mật khẩu tối thiểu 8 ký tự')})
reg({yc: 'R01.3', kt: 'BVA', title: 'Chấp nhận mật khẩu 8 ký tự (biên dưới)', show: {password: 'Abcd1234 (8 ký tự)'}, expect: yes('mật khẩu 8 ký tự')})
reg({yc: 'R01.3', kt: 'BVA', title: 'Chấp nhận mật khẩu 64 ký tự (biên trên)', user: {password: pass64}, show: {password: '"Abcd1234" lặp 8 lần (64 ký tự)'}, expect: yes('mật khẩu 64 ký tự')})
reg({yc: 'R01.3', kt: 'BVA', title: 'Từ chối mật khẩu 65 ký tự (trên biên trên 64)', user: {password: pass65}, show: {password: '"Abcd1234" lặp 8 lần + x (65 ký tự)'}, reject: 1, expect: no('mật khẩu tối đa 64 ký tự')})
reg({yc: 'R01.3', kt: 'EP', title: 'Từ chối khi xác nhận mật khẩu không khớp', user: {confirm: 'Abcd1235'}, reject: 1, expect: no('mật khẩu xác nhận không khớp')})

add({fn: R1, yc: 'R01.4', kt: 'EP', pr: 'P1', title: 'Đăng ký hợp lệ, xác nhận OTP và đăng nhập được', pre: guest + ' Đọc được OTP trong email/nhật ký mail.',
  data: `Họ tên: Nguyễn Văn A\nEmail: ${mail(17)}\nSĐT: ${phone}\nMật khẩu: ${pass8}`,
  steps: '1. Nhập dữ liệu, bấm Đăng ký.\n2. Nhập mã OTP nhận được, bấm Xác nhận OTP.\n3. Đăng nhập bằng tài khoản vừa tạo.\n4. Xem vai trò, trạng thái trong bảng users.',
  expect: 'Tạo tài khoản khách hàng, thông báo thành công. Đăng nhập được bằng tài khoản mới.',
  async run(t) {
    const u = {name: 'Nguyễn Văn A', email: mail(17), phone, password: pass8}
    const r = await t.register(u)
    t.db('otp', u.email, '246810')
    await t.auth.confirmOtp('246810')
    await t.page.getByRole('button', {name: 'Đăng nhập ngay'}).waitFor()
    const msg = await t.auth.success.innerText()
    const l = await t.login(u)
    const [row] = t.db('users', u.email)
    return {ok: r.http === 200 && l.http === 200 && l.hello === 'Xin chào, Nguyễn Văn A' && row.role === 'buyer' && row.status === 'active',
      actual: `HTTP ${r.http}. Báo "${clean(msg)}". Tài khoản ${row.role}, ${row.status}. Đăng nhập HTTP ${l.http}, hiện "${l.hello}".`}
  }})
add({fn: R1, yc: 'R01.4', kt: 'Đoán lỗi', pr: 'P1', title: 'Mật khẩu lưu dạng băm và không lộ trong phản hồi', pre: 'Chưa có tài khoản ' + mail(18) + '.',
  data: `POST /register\nEmail: ${mail(18)}\nMật khẩu: ${pass8}`,
  steps: '1. Gửi POST /register rồi POST /auth/login.\n2. Tìm mật khẩu trong hai phản hồi.\n3. Xem cột password của bảng users.',
  expect: 'CSDL chỉ lưu chuỗi băm, khác mật khẩu gốc. Phản hồi API không chứa mật khẩu.',
  async run(t) {
    const body = {name: 'Nguyễn Văn A', email: mail(18), phone, password: pass8, password_confirmation: pass8}
    const a = await t.api('POST', '/register', {body}), b = await t.api('POST', '/auth/login', {body})
    const [row] = t.db('users', body.email)
    const leak = [a, b].some(x => x.text.includes(pass8) || x.text.includes(row.password) || /"password"/.test(x.text))
    return {ok: a.status === 200 && b.status === 200 && /^\$2y\$/.test(row.password) && !leak,
      actual: `HTTP ${a.status} và ${b.status}. Cột password là chuỗi bcrypt ${row.password.length} ký tự ($2y$...). ${leak ? 'Phản hồi có lộ mật khẩu.' : 'Hai phản hồi không chứa mật khẩu.'}`}
  }})

// ---------- R02 ----------
const k1 = {email: 'khach1@shopmee.vn', password: '12345678'}
const loginPre = 'Chưa đăng nhập. Mở http://localhost:5173/login.'
const loginSteps = '1. Nhập email và mật khẩu.\n2. Bấm Đăng nhập.\n3. Đọc thông báo và thanh điều hướng.'
const denied = (l, extra = '') => ({ok: l.http !== 200 && !(l.http >= 500) && !l.token && !!l.msg,
  actual: (l.http === 200 ? `HTTP 200. Đăng nhập được, hiện "${l.hello}". Đã cấp token.` : l.http ? `HTTP ${l.http}. Báo "${clean(l.msg)}". Không cấp token.` : `Trình duyệt chặn gửi. Báo "${clean(l.msg)}". Không cấp token.`) + extra})
add({fn: R2, yc: 'R02.1', kt: 'EP', pr: 'P1', title: 'Đăng nhập đúng với tài khoản hoạt động', pre: loginPre, data: 'khach1@shopmee.vn / 12345678', steps: loginSteps,
  expect: 'Đăng nhập thành công, cấp token và hiển thị tên Nguyễn Văn An.',
  async run(t) {const l = await t.login(k1); return {ok: l.http === 200 && l.token && l.hello === 'Xin chào, Nguyễn Văn An', actual: `HTTP ${l.http}. Hiện "${l.hello}". ${l.token ? 'Có token.' : 'Không có token.'}`}}})
for (const [n, st, title, what] of [[20, 'pending', 'Từ chối tài khoản chưa xác nhận OTP', 'chưa kích hoạt'], [21, 'blocked', 'Từ chối tài khoản đã bị khóa', 'bị khóa']])
  add({fn: R2, yc: 'R02.1', kt: 'EP', pr: 'P1', title, pre: `${loginPre} Tài khoản ${mail(n)} ở trạng thái ${st}.`, data: `${mail(n)} / ${pass8}`,
    steps: (st === 'pending' ? '1. Đăng ký tài khoản mới, dừng ở bước OTP, mở lại /login.' : '1. Dùng tài khoản đã bị khóa (status = blocked).') + '\n2. Đăng nhập bằng tài khoản đó.\n3. Đọc thông báo và thanh điều hướng.',
    expect: `Từ chối vì tài khoản ${what}. Không cấp token.`,
    async run(t) {
      const body = {name: 'Nguyễn Văn A', email: mail(n), phone, password: pass8, password_confirmation: pass8}
      const r = await t.api('POST', '/register', {body})
      if (r.status !== 200) throw Error('setup ' + r.status)
      if (st !== 'pending') t.db('status', mail(n), st)
      return denied(await t.login(body), ` Trạng thái trong MySQL: ${t.db('users', mail(n))[0].status}.`)
    }})
for (const [title, u, data, why, pr] of [
  ['Từ chối khi bỏ trống email và mật khẩu', {email: '', password: ''}, 'Email: (bỏ trống)\nMật khẩu: (bỏ trống)', 'trường bắt buộc', 'P1'],
  ['Từ chối khi sai mật khẩu', {...k1, password: '12345679'}, 'khach1@shopmee.vn / 12345679', 'email hoặc mật khẩu không đúng', 'P1'],
  ['Từ chối email chưa đăng ký', {email: 'son.chuadangky@shopmee.vn', password: '12345678'}, 'son.chuadangky@shopmee.vn / 12345678', 'email hoặc mật khẩu không đúng', 'P1']])
  add({fn: R2, yc: 'R02.2', kt: 'EP', pr, title, pre: loginPre, data, steps: loginSteps, expect: `Từ chối đăng nhập và báo lỗi ${why}.`, run: async t => denied(await t.login(u))})
add({fn: R2, yc: 'R02.3', kt: 'Chuyển trạng thái', pr: 'P1', title: 'Đăng xuất rồi mở lại trang Đơn hàng', pre: 'khach1 đã đăng nhập ở trang chủ.', data: 'khach1@shopmee.vn / 12345678',
  steps: '1. Bấm Đăng xuất.\n2. Xem thanh điều hướng.\n3. Mở http://localhost:5173/orders.', expect: 'Về trạng thái khách. Mở Đơn hàng bị chuyển sang trang Đăng nhập.',
  async run(t) {
    await t.login(k1); await t.logout()
    const link = await t.home.loginLink.isVisible(), token = await t.token()
    await t.page.goto('/orders'); await t.page.waitForURL('**/login', {timeout: 5000}).catch(() => {})
    const path = new URL(t.page.url()).pathname
    return {ok: link && !token && path === '/login', actual: `Thanh điều hướng ${link ? 'hiện' : 'không hiện'} nút Đăng nhập. Trình duyệt ${token ? 'còn' : 'không còn'} token. /orders chuyển đến ${path}.`}
  }})
add({fn: R2, yc: 'R02.3', kt: 'Đoán lỗi', pr: 'P1', title: 'Token cũ phải mất hiệu lực sau khi bấm Đăng xuất', pre: 'khach1 đã đăng nhập ở trang chủ.', data: 'access_token của khach1, sao chép từ localStorage trước khi đăng xuất',
  steps: '1. Sao chép access_token (F12 > Application > Local Storage).\n2. Bấm Đăng xuất.\n3. Gửi GET /orders kèm token cũ, header Accept: application/json.', expect: 'Token đã bị hủy. API từ chối với HTTP 401.',
  async run(t) {
    await t.login(k1); const token = await t.token(), calls = []
    t.page.on('request', r => r.url().includes('/auth/logout') && calls.push(r.url()))
    await t.logout()
    const r = await t.api('GET', '/orders', {token})
    return {ok: r.status === 401, actual: `Giao diện ${calls.length ? 'có' : 'không'} gọi POST /auth/logout. GET /orders với token cũ nhận HTTP ${r.status}${r.status === 200 ? `, đọc được ${r.json.data.length} đơn của khach1` : ''}.`}
  }})
add({fn: R2, yc: 'R02.3', kt: 'Chuyển trạng thái', pr: 'P1', title: 'API đăng xuất hủy token hiện tại', pre: 'Đã lấy token của khach1 qua POST /auth/login.', data: 'Authorization: Bearer <token của khach1>',
  steps: '1. Gửi GET /orders kèm token.\n2. Gửi POST /auth/logout.\n3. Gửi lại GET /orders với token đó.', expect: 'Trước đăng xuất đọc được đơn. Sau đăng xuất API trả HTTP 401.',
  async run(t) {
    const token = (await t.api('POST', '/auth/login', {body: k1})).json.data.access_token
    const s = [await t.api('GET', '/orders', {token}), await t.api('POST', '/auth/logout', {token}), await t.api('GET', '/orders', {token})].map(r => r.status)
    return {ok: s.join() === '200,200,401', actual: `GET /orders, POST /auth/logout, GET /orders lần lượt nhận HTTP ${s.join(', ')}.`}
  }})
add({fn: R2, yc: 'R02.4', kt: 'EP', pr: 'P1', title: 'Khách mở trang Đơn hàng và Giỏ hàng', pre: 'Chưa đăng nhập, localStorage trống.', data: '/orders và /cart',
  steps: '1. Mở http://localhost:5173/orders.\n2. Mở http://localhost:5173/cart.', expect: 'Cả hai trang chuyển sang trang Đăng nhập.',
  async run(t) {
    const got = []
    for (const p of ['/orders', '/cart']) {await t.page.goto(p); await t.page.waitForURL('**/login', {timeout: 5000}).catch(() => {}); got.push(`${p} → ${new URL(t.page.url()).pathname}`)}
    return {ok: got.every(x => x.endsWith('/login')), actual: got.join('. ') + '.'}
  }})
add({fn: R2, yc: 'R02.4', kt: 'EP', pr: 'P1', title: 'API xem đơn từ chối khi không có token', pre: 'Không gửi header Authorization.', data: 'GET /orders\nAccept: application/json',
  steps: '1. Gửi GET /orders không kèm token.\n2. Đọc mã HTTP và nội dung.', expect: 'HTTP 401. Không trả dữ liệu đơn hàng.',
  async run(t) {const r = await t.api('GET', '/orders'); return {ok: r.status === 401 && !r.json.data, actual: `HTTP ${r.status}, "${clean(r.json.message)}". ${r.json.data ? 'Có' : 'Không có'} dữ liệu đơn.`}}})
add({fn: R2, yc: 'R02.4', kt: 'Đoán lỗi', pr: 'P1', title: 'API hủy đơn từ chối token giả', pre: 'khach1 có đơn pending trong dữ liệu mẫu.', data: 'POST /orders/{id đơn pending của khach1}/cancel\nAuthorization: Bearer 1|tokengia',
  steps: '1. Gửi yêu cầu hủy kèm token giả.\n2. Đọc lại trạng thái đơn trong MySQL.', expect: 'HTTP 401. Đơn vẫn ở trạng thái pending.',
  async run(t) {
    const token = (await t.api('POST', '/auth/login', {body: k1})).json.data.access_token
    const id = (await t.api('GET', '/orders', {token})).json.data.find(o => o.status === 'pending').id
    const r = await t.api('POST', `/orders/${id}/cancel`, {token: '1|tokengia', body: {}}), st = t.db('order', id).status
    return {ok: r.status === 401 && st === 'pending', actual: `HTTP ${r.status}, "${clean(r.json.message)}". Đơn vẫn ${st}.`}
  }})

// ---------- R03: kỳ vọng tính từ 12 sản phẩm của FullTestDataSeeder ----------
const home = 'Mở http://localhost:5173. Dữ liệu mẫu có 12 sản phẩm đang bán.'
const list = a => a.length > 3 ? `${a.length} sản phẩm` : a.length ? a.join('; ') : '0 sản phẩm'
const same = (a, b) => [...a].sort().join('|') === [...b].sort().join('|')
const searchSteps = '1. Nhập từ khóa vào ô tìm kiếm.\n2. Bấm Tìm kiếm.\n3. Xem danh sách và yêu cầu /products/search ở thẻ Network.'
function ui({yc, kt, pr = 'P1', title, key, want, expect, data, steps = searchSteps, cat, empty}) {
  add({fn: R3, yc, kt, pr, title, pre: home, data: data || 'Từ khóa: ' + key, steps, expect,
    async run(t) {
      await t.home.open()
      let dialog = false; t.page.on('dialog', d => {dialog = true; d.dismiss()})
      if (cat) await t.home.filterBy(cat)
      const res = key === undefined ? null : await t.home.search(key)
      await t.page.locator('.skeleton-card').first().waitFor({state: 'detached'})
      const got = await t.home.names.allInnerTexts(), http = res ? res.status() : 200
      let ok = http === 200 && same(got, want) && !dialog, extra = ''
      if (empty) {
        const note = await t.page.getByText(/không tìm thấy|không có sản phẩm/i).count()
        ok = ok && note > 0; extra = note ? ' Có thông báo không tìm thấy.' : ' Không có thông báo không tìm thấy.'
        if (dialog) extra += ' Mã script đã chạy.'
      } else if (got.length) {
        const c = t.home.cards.first(), img = await c.locator('img').evaluate(async i => {await i.decode().catch(() => {}); return i.naturalWidth > 0})
        const price = await c.locator('.new-price').innerText(), stock = await c.locator('.stock').innerText()
        ok = ok && img && /\d/.test(price) && /\d/.test(stock)
        extra = ` Thẻ đầu ${img ? 'có ảnh' : 'mất ảnh'}, giá ${price}, ${stock.toLowerCase()}.`
      }
      const q = res ? ` Yêu cầu gửi đi: ${decodeURIComponent(new URL(res.url()).search).replace(/&page=.*/, '')}.` : ''
      return {ok, actual: `HTTP ${http}. Hiển thị ${list(got)}.${extra}${q}`}
    }})
}
function apiCase({yc, kt, pr = 'P1', title, path, params, want, expect, pre = 'API http://localhost:8080/api/v1. Dữ liệu mẫu 12 sản phẩm.', data}) {
  add({fn: R3, yc, kt, pr, title, pre, data, expect, steps: '1. Gửi yêu cầu GET ở cột bên trái.\n2. Đối chiếu tên sản phẩm trong data với dữ liệu mẫu.',
    async run(t) {
      const cats = (await t.api('GET', '/categories')).json.data
      const p = {...params}; if (p.category_id) p.category_id = cats.find(c => c.name === p.category_id).id
      const r = await t.api('GET', path + '?' + new URLSearchParams(p))
      const got = r.status === 200 ? r.json.data.data.map(x => x.name) : []
      return {ok: r.status === 200 && same(got, want), actual: `HTTP ${r.status}. Trả về ${list(got)}.`}
    }})
}
const none = 'Không lỗi HTTP 500. Danh sách trống và báo không tìm thấy sản phẩm.'
ui({yc: 'R03.1', kt: 'EP', title: 'Tìm theo từ khóa khớp một sản phẩm', key: 'Tai nghe', want: ['Tai nghe Bluetooth ShopMee Pro'], expect: 'Chỉ hiển thị Tai nghe Bluetooth ShopMee Pro, đủ ảnh, giá bán và tồn kho.'})
apiCase({yc: 'R03.1', kt: 'EP', title: 'API tìm kiếm trả đúng sản phẩm theo tên', path: '/products/search', params: {q: 'bàn phím'}, data: 'GET /products/search?q=bàn phím', want: ['Bàn phím cơ không dây 75%'], expect: 'HTTP 200. Chỉ trả về Bàn phím cơ không dây 75%.'})
ui({yc: 'R03.2', kt: 'EP', title: 'Từ khóa không khớp sản phẩm nào', key: 'xyzkhongco', want: [], empty: 1, expect: none})
ui({yc: 'R03.2', kt: 'Đoán lỗi', title: 'Từ khóa chứa thẻ script', key: '<script>alert(1)</script>', want: [], empty: 1, expect: none + ' Không chạy mã script.'})
apiCase({yc: 'R03.2', kt: 'Đoán lỗi', pr: 'P2', title: 'API tìm kiếm với ký tự đặc biệt !@#$%', path: '/products/search', params: {q: '!@#$%'}, data: 'GET /products/search?q=!@#$%\n(mã hóa URL: %21%40%23%24%25)', want: [], expect: 'Không lỗi HTTP 500. Danh sách trả về trống.'})
const all = ['Tai nghe Bluetooth ShopMee Pro', 'Cáp sạc nhanh Type-C 100W 2m', 'Sạc dự phòng 20000mAh Slim', 'Bàn phím cơ không dây 75%', 'Chuột công thái học Silent', 'Giá đỡ Laptop hợp kim nhôm', 'Áo thun Cotton Basic Nam', 'Quần Jean Slimfit Nam', 'Áo sơ mi Linen Nữ công sở', 'Túi Tote Canvas in chữ', 'Bình giữ nhiệt Inox 304 500ml', 'Đèn bàn học chống cận LED']
ui({yc: 'R03.3', kt: 'EP', pr: 'P2', title: 'Tìm kiếm khi bỏ trống từ khóa', key: '', data: 'Từ khóa: (bỏ trống)', want: all, expect: 'Hiển thị lại đủ 12 sản phẩm đang bán.'})
ui({yc: 'R03.4', kt: 'EP', title: 'Lọc theo danh mục Thời trang Nam', cat: 'Thời trang Nam', data: 'Danh mục: Thời trang Nam', want: ['Áo thun Cotton Basic Nam', 'Quần Jean Slimfit Nam'], steps: '1. Bấm danh mục Thời trang Nam.\n2. Đối chiếu danh sách với dữ liệu mẫu.', expect: 'Chỉ hiển thị Áo thun Cotton Basic Nam và Quần Jean Slimfit Nam.'})
ui({yc: 'R03.4', kt: 'Bảng quyết định', title: 'Kết hợp danh mục và từ khóa trên trang chủ', cat: 'Laptop & Văn phòng', key: 'chuột', data: 'Danh mục: Laptop & Văn phòng\nTừ khóa: chuột', want: ['Chuột công thái học Silent'], steps: '1. Bấm danh mục Laptop & Văn phòng.\n2. Nhập từ khóa, bấm Tìm kiếm.\n3. Xem danh sách, danh mục đang chọn và yêu cầu ở thẻ Network.', expect: 'Chỉ hiển thị Chuột công thái học Silent (giao của hai điều kiện).'})
apiCase({yc: 'R03.4', kt: 'Bảng quyết định', title: 'API kết hợp từ khóa và danh mục, có kết quả', path: '/products', params: {search: 'áo', category_id: 'Thời trang Nam'}, data: 'GET /products?search=áo&category_id={Thời trang Nam}', want: ['Áo thun Cotton Basic Nam'], expect: 'Chỉ trả về Áo thun Cotton Basic Nam, không có áo của danh mục khác.'})
apiCase({yc: 'R03.4', kt: 'Bảng quyết định', pr: 'P2', title: 'API kết hợp từ khóa và danh mục không giao nhau', path: '/products', params: {search: 'Tai nghe', category_id: 'Thời trang Nữ'}, data: 'GET /products?search=Tai nghe&category_id={Thời trang Nữ}', want: [], expect: 'HTTP 200. Danh sách trả về trống.'})

module.exports = {cases}
