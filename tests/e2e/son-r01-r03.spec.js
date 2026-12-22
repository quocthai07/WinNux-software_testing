const {test, expect} = require('@playwright/test')
const {AuthPage} = require('./pages/AuthPage.js')
const {HomePage} = require('./pages/HomePage.js')
const db = require('../../testing/son/r01-r03/db.cjs')
const data = require('./data/r01-r03.json')
const api = 'http://127.0.0.1:8080/api/v1'

test.describe.configure({mode: 'default'})
test.use({baseURL: 'http://localhost:5173', channel: process.env.SHOPMEE_BROWSER || undefined, viewport: {width: 1440, height: 960}})
// Bộ này chỉ tạo và xóa tài khoản son.*@shopmee.vn, không đổi dữ liệu của FullTestDataSeeder.
test.beforeEach(() => db('cleanup'))
test.afterEach(() => db('cleanup'))

async function capture(page, name) {
  const path = test.info().outputPath(name + '.png')
  await page.screenshot({path, animations: 'disabled'})
  await test.info().attach(name, {path, contentType: 'image/png'})
}

test('PW-01 | TC-017 | Đăng ký hợp lệ, xác nhận OTP và đăng nhập', async ({page}) => {
  const auth = new AuthPage(page), home = new HomePage(page)
  const user = {...data.newUser, email: 'son.pw01@shopmee.vn'}
  await auth.openRegister()
  await auth.fillRegister(user)
  await auth.submit.click()
  await expect(auth.success).toContainText('Đăng ký thành công')
  expect(db('users', user.email)[0]).toMatchObject({name: user.name, role: 'buyer', status: 'pending'})
  db('otp', user.email, data.otp)
  await auth.confirmOtp(data.otp)
  await expect(auth.success).toContainText('Xác nhận OTP thành công')
  expect(db('users', user.email)[0].status).toBe('active')
  await page.getByRole('button', {name: 'Đăng nhập ngay'}).click()
  await auth.login(user)
  await expect(home.greeting).toHaveText('Xin chào, ' + user.name)
  await capture(page, 'PW-01')
})

test('PW-02 | TC-009 | Từ chối đăng ký với email đã có tài khoản', async ({page}) => {
  const auth = new AuthPage(page)
  await auth.openRegister()
  await auth.fillRegister({...data.newUser, email: data.customer.email})
  const sent = page.waitForResponse(r => r.url().endsWith('/register') && r.request().method() === 'POST')
  await auth.submit.click()
  expect((await sent).status()).toBe(422)
  await expect(auth.error).toContainText('Email này đã được sử dụng')
  await expect(auth.otp).toHaveCount(0)
  const rows = db('users', data.customer.email)
  expect(rows).toHaveLength(1)
  expect(rows[0].name).toBe(data.customer.name)
  await capture(page, 'PW-02')
})

test('PW-03 | TC-019, TC-025 | Đăng nhập rồi đăng xuất trên giao diện', async ({page}) => {
  const auth = new AuthPage(page), home = new HomePage(page)
  await auth.openLogin()
  await auth.login(data.customer)
  await expect(home.greeting).toHaveText('Xin chào, ' + data.customer.name)
  await capture(page, 'PW-03-dang-nhap')
  await home.logoutButton.click()
  await expect(home.loginLink).toBeVisible()
  await expect(home.greeting).toHaveCount(0)
  await page.goto('/orders')
  await expect(page).toHaveURL(/\/login$/)
  await capture(page, 'PW-03-dang-xuat')
})

test('PW-04 | TC-028, TC-029 | Chặn khách vào trang và API cần đăng nhập', async ({page}) => {
  for (const path of data.protectedPages) {
    await page.goto(path)
    await expect(page).toHaveURL(/\/login$/)
  }
  const orders = await page.request.get(api + '/orders', {headers: {Accept: 'application/json'}})
  expect(orders.status()).toBe(401)
  expect(await orders.json()).not.toHaveProperty('data')
  await capture(page, 'PW-04')
})

test('PW-05 | TC-036, TC-037 | Lọc danh mục và tìm với từ khóa trống', async ({page}) => {
  const home = new HomePage(page)
  await home.open()
  await home.filterBy(data.category)
  await expect(home.names).toHaveCount(data.categoryProducts.length)
  expect((await home.names.allInnerTexts()).sort()).toEqual([...data.categoryProducts].sort())
  await expect(home.category(data.category)).toHaveClass(/active/)
  await capture(page, 'PW-05-loc')
  expect((await home.search('')).status()).toBe(200)
  await expect(home.cards).toHaveCount(data.productTotal)
  await capture(page, 'PW-05-tim-rong')
})
