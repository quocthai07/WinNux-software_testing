const {chromium, expect} = require('@playwright/test')
const {execFileSync} = require('node:child_process')
const path = require('node:path')
const fixture = path.resolve(__dirname, '../../testing/long/r04-r05/fixture.php')
const api = 'http://127.0.0.1:8080/api/v1'
const db = (command, data) => JSON.parse(execFileSync('php', [fixture, command], {input: JSON.stringify(data), encoding: 'utf8'}))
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


const fs = require('node:fs')
const base = process.argv[2]
if (!base) throw Error('Specify an output directory')
const out = name=>path.resolve(base,name)
const launch=async()=>{
 const browser=await chromium.launch({channel:process.env.SHOPMEE_BROWSER||undefined})
 try {
 for (const id of (process.argv[3] ? [process.argv[3]] : ['EX1','EX2'])){
  const record=id==='EX1'
  const context=await browser.newContext({viewport:{width:1366,height:800},baseURL:process.env.SHOPMEE_PREVIEW?'http://localhost:5174':'http://localhost:5173',...(record?{recordVideo:{dir:base,size:{width:1366,height:800}}}:{})})
  const page=await context.newPage()
  const log=[]
  const note=(event,values)=>log.push({time:new Date().toISOString(),event,values})
  const pause=ms=>page.waitForTimeout(ms)
  note('Điều lệ',record?'Tìm cách vượt giới hạn 99 trên giao diện khi tồn cho phép. Xác minh lại sau tải trang.':'Thử bỏ chọn B khi thanh toán và theo dõi B, tồn kho và số tiền khi hủy A.')
  const {item,state}=await prepare(page,id,record?{stock:120}:{A:2,B:1})
  note('Trước thao tác',state())
  if(record){
    const video=page.video()
    await page.goto('/product/'+item.products.A)
    await page.locator('.variant-btn').first().click()
    await pause(2000)
    const qty=page.locator('.qty-input')
    await qty.fill('99')
    await pause(2800)
    await page.locator('.quantity-selector button').last().click()
    note('Bấm tăng từ 99',await qty.inputValue())
    await pause(3200)
    const posted=page.waitForResponse(r=>r.url().endsWith('/cart/add') && r.request().method()==='POST')
    await page.locator('.add-cart-btn').click()
    note('Phản hồi thêm giỏ',(await posted).status())
    await pause(2200)
    await page.goto('/cart')
    await page.locator('.qty-value').waitFor()
    await pause(2600)
    await page.reload()
    await page.locator('.qty-value').waitFor()
    note('Giỏ sau tải lại',[await page.locator('.qty-value').innerText(),await page.locator('.final-price').innerText(),state()])
    await page.screenshot({path:out(id+'.png')})
    await pause(4200)
    await context.close()
    await video.saveAs(out('Tai_hien_BUG-L01.webm'))
    await video.delete()
  } else {
    let reads=0
    await page.route('**/api/v1/cart',async route=>{
      if(route.request().method()!=='GET')return route.fallback()
      const current=++reads
      const response=await route.fetch()
      if (current===2 && process.env.SHOPMEE_DELAY) await pause(1400)
      note('GET /cart số '+current,response.status())
      await route.fulfill({response})
    })
    await page.goto('/cart')
    await expect(page.locator('.final-price')).toHaveText(/275[.,]000/)
    const row=page.locator('.cart-item-row').filter({hasText:'SP_B'})
    if (process.env.SHOPMEE_SETTLE) await page.waitForLoadState('networkidle')
    const box=row.locator('input[type=checkbox]')
    await box.uncheck()
    note('Ô chọn B ngay sau thao tác',await box.isChecked())
    note('Tổng ngay sau thao tác',await page.locator('.final-price').innerText())
    await page.screenshot({path:out('EX2-truoc.png')})
    await pause(2100)
    note('Ô chọn B sau khi chờ',await box.isChecked())
    note('Tổng tiền sau bỏ chọn B',await page.locator('.final-price').innerText())
    await page.screenshot({path:out('EX2-chon.png')})
    page.on('request',r=>{if(r.method()==='POST' && r.url().endsWith('/checkout'))note('Thân yêu cầu đặt đơn',r.postDataJSON())})
    await page.locator('.checkout-submit-btn').click()
    await expect(page.locator('.success-card')).toBeVisible()
    note('Đã đặt COD',state())
    await page.goto('/orders')
    await page.locator('.btn-cancel-order').click()
    const result=page.waitForResponse(r=>r.url().endsWith('/cancel') && r.request().method()==='POST')
    await page.getByRole('button',{name:'Đồng ý Hủy'}).click()
    note('Hủy đơn',(await result).status())
    await page.goto('/cart')
    await page.locator('.qty-value, .empty-cart-card').first().waitFor()
    note('Sau khi quay lại giỏ',[await page.locator('.final-price, .empty-cart-card').first().innerText(),state()])
    await page.screenshot({path:out(id+'.png')})
    await context.close()
  }
  fs.writeFileSync(out(id+'.json'),JSON.stringify(log,null,2)+'\n')
  console.log(JSON.stringify(log))
 }
 }finally{await browser.close()}
}
launch().catch(err=>{console.error(err);process.exitCode=1})
