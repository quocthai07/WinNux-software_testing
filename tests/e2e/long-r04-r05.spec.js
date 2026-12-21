const {test:base, expect} = require('@playwright/test')
const {openSeed,api} = require('./seed-browser.cjs')

// Mỗi ca dùng cùng dữ liệu đầu vào với TC tương ứng, luôn hoàn nguyên khi kết thúc.
const test=base.extend({
  prepare: async ({page},use)=>{
    let current
    try {
      const {cases}=await import('../../testing/long/r04-r05/cases.mjs')
      await use(async n=>{
        current=await openSeed(page,n,cases[n].setup)
        return current
      })
    } finally {
      current?.restore()
    }
  }
})
test.describe.configure({mode:'default'})
test.use({baseURL: 'http://localhost:5173', channel: process.env.SHOPMEE_BROWSER || undefined, viewport: {width: 1440, height: 960}})
test.setTimeout(60000)

async function capture(page, name) {
  const filename = test.info().outputPath(name+'.png')
  await page.screenshot({path: filename, fullPage:true, animations:'disabled'})
  await test.info().attach(name, {path:filename, contentType:'image/png'})
}

test('PW-06 | TC-042 | Thêm một sản phẩm vào giỏ', async ({page,prepare}) => {
  const {item,state} = await prepare(42)
  await page.goto('/product/'+item.products.A)
  await page.locator('.variant-btn').first().click()
  const added=page.waitForResponse(r=>r.url().endsWith('/cart/add') && r.request().method()==='POST')
  await page.locator('.add-cart-btn').click()
  expect((await added).status()).toBe(200)
  await page.goto('/cart')
  await expect(page.locator('.qty-value')).toHaveText('1')
  await expect(page.locator('.final-price')).toHaveText(/120[.,]000/)
  expect(state().cart.A).toEqual([1])
  expect(state().stock.A).toBe(120)
  await capture(page,'PW-06')
})

test('PW-07 | TC-055 | Tăng A và tính lại tổng hai dòng', async ({page,prepare}) => {
  const {state,item}=await prepare(55)
  await page.goto('/cart')
  await expect(page.locator('.final-price')).toHaveText(/690[.,]000/)
  const row=page.locator('.cart-item-row').filter({hasText:item.names.A})
  await row.getByRole('button',{name:'+',exact:true}).click()
  await expect(row.locator('.qty-value')).toHaveText('3')
  await expect(page.locator('.final-price')).toHaveText(/810[.,]000/)
  await page.reload()
  await expect(page.locator('.final-price')).toHaveText(/810[.,]000/)
  expect(state().cart).toEqual({A:[3],B:[1]})
  await capture(page,'PW-07')
})

test('PW-08 | TC-059 | Xóa sản phẩm cuối cùng', async ({page,prepare}) => {
  const {state}=await prepare(59)
  await page.goto('/cart')
  await page.locator('.remove-item-btn').click()
  await page.locator('.custom-alert-btn.confirm').click()
  await expect(page.locator('.empty-cart-card')).toBeVisible()
  expect(state().cart.A).toEqual([])
  await capture(page,'PW-08')
})

test('PW-09 | TC-067 | Đặt COD và kiểm tra lưu đơn', async ({page,prepare}) => {
  const {state}=await prepare(67)
  await page.goto('/cart')
  await expect(page.locator('.final-price')).toHaveText(/690[.,]000/)
  await expect(page.locator('.cart-checkout-column select').first()).not.toHaveValue('')
  await page.locator('.checkout-submit-btn').click()
  await expect(page.locator('.success-card')).toBeVisible()
  await expect(page.locator('.order-details-box .price-text')).toHaveText(/690[.,]000/)
  const {orders,stock,cart}=state()
  expect(orders).toHaveLength(1)
  expect(orders[0]).toMatchObject({payment_method:'cash_on_delivery',status:'pending',total_amount:'690000.00'})
  expect(orders[0].items).toHaveLength(2)
  expect(orders[0].payment_status).toBe('pending')
  expect(stock).toEqual({A:118,B:0})
  expect(cart).toEqual({A:[],B:[]})
  await capture(page,'PW-09')
})

test('PW-10 | TC-076 | Chủ đơn hủy khi chờ xác nhận', async ({page,prepare}) => {
  const {item,state,headers}=await prepare(76)
  const created=await page.request.post(api+'/checkout',{headers,data:{payment_method:'cash_on_delivery',user_address_id:item.address}})
  expect(created.status()).toBe(201)
  expect(state().stock.A).toBe(118)
  await page.goto('/orders')
  await page.locator('.btn-cancel-order').click()
  const result=page.waitForResponse(r=>r.url().endsWith('/cancel') && r.request().method()==='POST')
  await page.getByRole('button',{name:'Đồng ý Hủy'}).click()
  expect((await result).status()).toBe(200)
  await expect(page.locator('.btn-cancel-order')).toHaveCount(0)
  const saved=state()
  expect(saved.orders[0].status).toBe('cancelled')
  expect(saved.stock.A).toBe(120)
  const again=await page.request.post(api+'/orders/'+saved.orders[0].id+'/cancel',{headers,data:{}})
  expect(again.status()).toBe(400)
  expect(state().stock.A).toBe(120)
  await capture(page,'PW-10')
})
