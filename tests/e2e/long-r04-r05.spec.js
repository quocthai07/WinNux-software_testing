const {test, expect} = require('@playwright/test')
const {execFileSync} = require('node:child_process')
const path = require('node:path')
const fixture = path.resolve(__dirname, '../../testing/long/r04-r05/fixture.php')
const api = 'http://127.0.0.1:8080/api/v1'
const db = (command, data) => JSON.parse(execFileSync('php', [fixture, command], {input: JSON.stringify(data), encoding: 'utf8'}))
test.use({baseURL: 'http://localhost:5173', channel: process.env.SHOPMEE_BROWSER || undefined, viewport: {width: 1440, height: 960}})
test.setTimeout(60000)

async function prepare(page, id, config) {
  const rows = db('setup', {[id]: config})
  const item = rows[id]
  const login = await page.request.post(api+'/auth/login', {data:{email:item.email, password:'password'}})
  expect(login.ok()).toBeTruthy()
  const {data} = await login.json()
  await page.addInitScript(({access_token, user}) => {
    localStorage.setItem('access_token', access_token)
    localStorage.setItem('user', JSON.stringify(user))
  }, data)
  await page.route('**/*', route => ['localhost','127.0.0.1'].includes(new URL(route.request().url()).hostname)
      ? route.continue() : route.abort())
  return {
    item, state: () => db('read', rows)[id],
    headers: {Authorization:'Bearer '+data.access_token}
  }
}

async function capture(page, name) {
  const filename = test.info().outputPath(name+'.png')
  await page.screenshot({path: filename, fullPage:true, animations:'disabled'})
  await test.info().attach(name, {path:filename, contentType:'image/png'})
}

test('PW-06 | TC-042 | Thêm một sản phẩm vào giỏ', async ({page}) => {
  const {item,state} = await prepare(page,'042',{})
  await page.goto('/product/'+item.products.A)
  await page.locator('.variant-btn').first().click()
  const added=page.waitForResponse(r=>r.url().endsWith('/cart/add') && r.request().method()==='POST')
  await page.locator('.add-cart-btn').click()
  expect((await added).status()).toBe(200)
  await page.goto('/cart')
  await expect(page.locator('.qty-value')).toHaveText('1')
  await expect(page.locator('.final-price')).toHaveText(/100[.,]000/)
  expect(state().cart.A).toEqual([1])
  await capture(page,'PW-06')
})

test('PW-07 | TC-055 | Tăng A và tính lại tổng hai dòng', async ({page}) => {
  const {state}=await prepare(page,'055',{A:2,B:1})
  await page.goto('/cart')
  await expect(page.locator('.final-price')).toHaveText(/275[.,]000/)
  const row=page.locator('.cart-item-row').filter({hasText:'SP_A'})
  await row.getByRole('button',{name:'+',exact:true}).click()
  await expect(row.locator('.qty-value')).toHaveText('3')
  await expect(page.locator('.final-price')).toHaveText(/375[.,]000/)
  expect(state().cart).toEqual({A:[3],B:[1]})
  await capture(page,'PW-07')
})

test('PW-08 | TC-059 | Xóa sản phẩm cuối cùng', async ({page}) => {
  const {state}=await prepare(page,'059',{A:2})
  await page.goto('/cart')
  await page.locator('.remove-item-btn').click()
  await page.locator('.custom-alert-btn.confirm').click()
  await expect(page.locator('.empty-cart-card')).toBeVisible()
  expect(state().cart.A).toEqual([])
  await capture(page,'PW-08')
})

test('PW-09 | TC-067 | Đặt COD và kiểm tra lưu đơn', async ({page}) => {
  const {state}=await prepare(page,'067',{A:2,B:1})
  await page.goto('/cart')
  await expect(page.locator('.final-price')).toHaveText(/275[.,]000/)
  await expect(page.locator('.cart-checkout-column select').first()).not.toHaveValue('')
  await page.locator('.checkout-submit-btn').click()
  await expect(page.locator('.success-card')).toBeVisible()
  await expect(page.locator('.order-details-box .price-text')).toHaveText(/275[.,]000/)
  const {orders,stock,cart}=state()
  expect(orders).toHaveLength(1)
  expect(orders[0]).toMatchObject({payment_method:'cash_on_delivery',status:'pending',total_amount:'275000.00'})
  expect(orders[0].items).toHaveLength(2)
  expect(stock).toEqual({A:8,B:0})
  expect(cart).toEqual({A:[],B:[]})
  await capture(page,'PW-09')
})

test('PW-10 | TC-076 | Chủ đơn hủy khi chờ xác nhận', async ({page}) => {
  const {item,state,headers}=await prepare(page,'076',{A:2})
  const created=await page.request.post(api+'/checkout',{headers,data:{payment_method:'cash_on_delivery',user_address_id:item.address}})
  expect(created.status()).toBe(201)
  expect(state().stock.A).toBe(8)
  await page.goto('/orders')
  await page.locator('.btn-cancel-order').click()
  const result=page.waitForResponse(r=>r.url().endsWith('/cancel') && r.request().method()==='POST')
  await page.getByRole('button',{name:'Đồng ý Hủy'}).click()
  expect((await result).status()).toBe(200)
  await expect(page.locator('.btn-cancel-order')).toHaveCount(0)
  const saved=state()
  expect(saved.orders[0].status).toBe('cancelled')
  expect(saved.stock.A).toBe(10)
  await capture(page,'PW-10')
})
