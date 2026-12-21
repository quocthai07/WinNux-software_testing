const {execFileSync} = require('node:child_process')
const path = require('node:path')
const assert = require('node:assert/strict')

// Giá và tồn kỳ vọng được đối chiếu với MySQL trước mỗi ca để phát hiện dữ liệu bị thay đổi.
const cable = {sku:'CAP-100W-2M', price:120000, stock:120}
const earphones = {sku:'TN-PRO-TRANG', price:590000, stock:5}
const soldOut = {sku:'SDP-20K-XAM', price:450000, stock:0}
const lastUnit = {sku:'SDP-20K-DEN', price:450000, stock:1}
function catalog(n) {
  const A = n===48 ? soldOut : [47,51,52,54].includes(n) ? earphones : cable
  return {A, B:lastUnit}
}
function db(mode, input) {
  const data = execFileSync('php',[path.join(__dirname,'fixture.php'),mode], {
    input: JSON.stringify(input), encoding:'utf8'
  })
  return JSON.parse(data)
}
function prepareSeed(n, setup={}) {
  const item = db('setup',{A:setup.A, B:setup.B, catalog:catalog(n)})
  return {
    item, state:()=>db('read',item), restore:()=>db('restore',item),
    // FullTestDataSeeder.php tạo các tài khoản thử với cùng mật khẩu mẫu.
    credentials:(email=item.email)=>({email, password:process.env.SHOPMEE_SEED_PASSWORD || '12345678'}),
    checkLogin:data=>assert.equal(data?.user?.id, item.uid, 'API and CLI must use the same disposable seed database')
  }
}
function addressFields(item) {
  const {receiver_name, receiver_phone, province, district, ward, specific_address} = item.addressData
  return {receiver_name, receiver_phone, province, district, ward, specific_address}
}
module.exports = {catalog, prepareSeed, addressFields}
