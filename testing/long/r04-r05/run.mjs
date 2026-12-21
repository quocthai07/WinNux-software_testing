import fs from 'node:fs'
import assert from 'node:assert/strict'
import {cases,pre,cart,total,money,catalog,streetSeed} from './cases.mjs'
import seed from './seed.cjs'
const base = 'http://127.0.0.1:8080/api/v1'
const out = process.argv[2]
if (!out) throw Error('Specify a result JSON file.')
const sessions = new Map()
async function send(path,method,body,token) {
 const res = await fetch(base+path,{method,headers:{Accept:'application/json','Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},body:body && JSON.stringify(body)})
 const json=await res.json()
 if(res.status>=500) throw Error(method+' '+path+' '+res.status+' '+String(json.message).slice(0,95))
 return {status:res.status,json}
}

async function login(ctx, email=ctx.item.email){
 if(!sessions.has(email)){
  const r=await send('/auth/login','POST',ctx.credentials(email))
  if(!r.json.data?.access_token)throw Error('Seed login: '+r.status+' '+r.json.message)
  sessions.set(email,r.json.data)
 }
 const data=sessions.get(email)
 if(email===ctx.item.email)ctx.checkLogin(data)
 return data.access_token
}
const eq=(a,b)=>JSON.stringify(a)===JSON.stringify(b)
const cod='cash_on_delivery'
const stamp=new Date().toISOString()
const records=[]
async function check(n,c,ctx) {
 const x=ctx.item, token=n===68?null:await login(ctx)
 const {A=0,B=0}=c.setup, products=catalog(n)
 const stock=products.A.stock
 const log=[]
 const req=async(path,method='GET',body,as=token)=>{
   const r=await send(path,method,body,as)
   log.push({method,path,status:r.status,message:r.json.message,fields:Object.keys(r.json.errors||{})})
   return r
 }
 let ok=true, actual='', expectedStock=[stock,1], wantedCart=[A,B], wantedOrder=null
 if(n<=60){
  const {q,sku,op,a,b}=c
  const r=await (op.startsWith('add')?req('/cart/add','POST',{product_variant_id:x.variants[sku],quantity:q})
    :op==='update'?req('/cart/update','PUT',{cart_item_id:x.rows.A,quantity:q})
    :op==='delete'?req('/cart/'+x.rows.A,'DELETE'):req('/cart/bulk-delete','POST',{cart_item_ids:Object.values(x.rows)}))
  const items=(await req('/cart')).json.data.flatMap(g=>g.items)
  const count=(await req('/cart/count')).json.count
  const qty=k=>items.find(i=>i.variant_id===x.variants[k])?.quantity||0
  const sum=items.reduce((sum,i)=>sum+i.price*i.quantity,0)
  wantedCart=[a,b]
  ok=(c.http===200?r.status===200&&r.json.success:[400,422].includes(r.status))&&
    eq([qty('A'),qty('B')],wantedCart)&&items.length===Number(a>0)+Number(b>0)&&count===a+b&&sum===total(n,a,b)
  actual='HTTP '+r.status+'. Giỏ '+cart(qty('A'),qty('B'))+', '+money(sum)+'. Số lượng '+count+'.'
 }else if(n<=66){
  const addr=seed.addressFields(x)
  assert.equal(addr.specific_address,streetSeed)
  assert.equal(addr.receiver_phone,'0933333333')
  const r=await req('/addresses/add','POST',{...addr,receiver_phone:c.phone,specific_address:c.street})
  const rows=(await req('/addresses')).json.data
  const added=rows.filter(row=>row.id!==x.address)
  ok=r.status===c.http&&rows.some(row=>row.id===x.address)&&
   (n===62?added.length===1&&added[0].receiver_phone===c.phone&&added[0].specific_address===c.street:
    added.length===0&&Boolean(r.json.errors?.[n<65?'receiver_phone':'specific_address']))
  actual='HTTP '+r.status+'. '+(added.length?'Lưu thêm SĐT '+added[0].receiver_phone+'.':'Không thêm. Lỗi '+Object.keys(r.json.errors||{}).join(', ')+'.')+' Tổng '+rows.length+' địa chỉ.'
 }else{
  const body={payment_method:cod}
  if(!c.setup.omitAddress)body.user_address_id=x.address
  if(n===73)body.cart_item_ids=[x.rows.A]
  const created=await req('/checkout','POST',body)
  const order=created.json.data?.order_id
  if(n>=74&&!order)throw Error('Không tạo được dữ liệu ban đầu cho '+c.id+': '+created.status)
  const amount=total(n,A,n===73?0:B)
  if(n>=74||c.http===201){
    wantedOrder={amount,status:'pending',A,B:n===73?0:B}
    wantedCart=[0,n===73?1:0]
    expectedStock=[stock-A,n===73?1:1-B]
    ok=created.status===201&&created.json.data?.total_amount===amount
  }else ok=created.status===c.http
  const cancel=(as=token)=>req('/orders/'+order+'/cancel','POST',{},as)
  const status=async()=> (await req('/orders/'+order+'/status')).json
  const update=async state=>req('/seller/orders/'+order,'PATCH',{status:state},await login(ctx,x.seller))
  if(n<=73){
    actual='HTTP '+created.status+'. '
  }else if(n===74){
    const rows=(await req('/orders')).json.data
    const row=rows[0]
    ok&&=rows.length===1&&row.id===order&&+row.total_amount===amount&&row.items.length===2&&
     ['A','B'].every(k=>row.items.some(i=>i.product_variant_id===x.variants[k]&&i.quantity===c.setup[k]&&+i.unit_price===products[k].price))
    actual=rows.length+' đơn. '+row.items.length+' dòng, tổng '+money(+row.total_amount)+'.'
  }else if(n===75){
    const other=await login(ctx,x.other)
    const rows=(await req('/orders','GET',undefined,other)).json.data
    const res=await req('/orders/'+order+'/status','GET',undefined,other)
    ok&&=eq(rows.map(o=>o.id).sort(),[...x.otherOrders].sort())&&!rows.some(o=>o.id===order)&&[403,404].includes(res.status)&&!res.json.status
    actual='khach2 thấy '+rows.length+' đơn (ID '+rows.map(o=>o.id).join(', ')+'). Xem đơn khach3 nhận HTTP '+res.status+'.'
  }else if(n===76){
    const before=ctx.state()
    const first=await cancel()
    const intermediate=ctx.state()
    const second=await cancel()
    const state=await status()
    expectedStock=[stock,1]
    wantedOrder.status='cancelled'
    ok&&=before.stock.A===stock-A&&first.status===200&&intermediate.stock.A===stock&&second.status===400&&state.status==='cancelled'
    actual='Hủy lần 1 và 2 nhận HTTP '+first.status+' và '+second.status+'. '+state.status+', tồn '+before.stock.A+' → '+intermediate.stock.A+'.'
  }else if(n===77||n===78){
    if(n===77){const confirmed=await update('confirmed');ok&&=confirmed.status===200;wantedOrder.status='confirmed'}
    const r=await cancel(n===78?await login(ctx,x.other):token)
    const state=await status()
    ok&&=(n===77?r.status===400:[403,404].includes(r.status))&&state.status===wantedOrder.status
    actual='Hủy nhận HTTP '+r.status+'. Trạng thái '+state.status+'.'
  }else if(n===79){
    const states=[],attempts=[]
    for(const s of ['confirmed','shipping','delivered']){
      const res=await update(s)
      if(s!=='confirmed')attempts.push((await cancel()).status)
      states.push((await status()).status)
      ok&&=res.status===200
    }
    ok&&=eq(states,['confirmed','shipping','delivered'])&&eq(attempts,[400,400])
    wantedOrder.status='delivered'
    actual=states.join(' → ')+'. Hủy nhận HTTP '+attempts.join(' và ')+'.'
  }else{
    const res=await update('delivered'), state=await status()
    ok&&=[400,409,422].includes(res.status)&&state.status==='pending'&&state.payment_status==='pending'
    actual='HTTP '+res.status+'. Đơn '+state.status+', thanh toán '+state.payment_status+'.'
  }
 }
 const s=ctx.state()
 const checkCart=eq([s.cart.A,s.cart.B],wantedCart.map(q=>q?[q]:[]))&&s.cartLines===wantedCart.filter(Boolean).length
 const checkStock=eq([s.stock.A,s.stock.B],expectedStock)
 const w=wantedOrder, o=s.orders[0]
 const checkOrder=w ? s.orders.length===1&&o.status===w.status&&o.payment_method===cod&&
   o.payment_status===(w.status==='delivered'?'paid':'pending')&&Number(o.total_amount)===w.amount&&o.user_address_id===x.address&&
   o.items.length===Number(w.A>0)+Number(w.B>0)&&['A','B'].every(k=>!w[k]||o.items.some(i=>
    i.product_variant_id===x.variants[k]&&+i.unit_price===products[k].price&&i.quantity===w[k])) : !s.orders.length
 const checkAddr=s.baseAddressIntact&&(n===62?s.newAddresses.length===1&&s.newAddresses[0].receiver_phone===c.phone&&
    s.newAddresses[0].specific_address===c.street:!s.newAddresses.length)
 const checks={response:ok,checkCart,checkStock,checkOrder,checkAddr,otherOrders:eq(s.otherOrders,x.otherOrders)}
 const status=Object.values(checks).every(Boolean)?'Pass':'Fail'
 if(n>=67&&n<=73)actual+=(o?money(+o.total_amount)+', '+o.items.length+' dòng. ':'0 đơn. ')+'Giỏ '+cart(s.cart.A[0]||0,s.cart.B[0]||0)+'.'
 if(n===79)actual+=' Thanh toán '+o?.payment_status+'.'
 if(n<=60||n>=67){
  if(n===70||n===72)actual+=' Tồn B = '+s.stock.B+'.'
  else if(n!==69)actual+=(B||c.op==='addB')?' Tồn A/B = '+s.stock.A+'/'+s.stock.B+'.':' Tồn A = '+s.stock.A+'.'
 }
 console.log(c.id,status,actual)
 return {...c,pre:pre(c),products,actual,ok,expectedStock,wantedCart,wantedOrder,log,checks,status,database:s}
}
assert.deepEqual(Object.keys(cases).map(Number),Array.from({length:40},(_,i)=>41+i))
for(const [key,c] of Object.entries(cases)){
 const ctx=seed.prepareSeed(+key,c.setup)
 try{ records.push(await check(+key,c,ctx)) }finally{ctx.restore()}
}
fs.writeFileSync(out,JSON.stringify({seed:'FullTestDataSeeder',buyer:'khach3',seller:'seller1',other:'khach2',
 stamp,finished:new Date().toISOString(),cases:records},null,2)+'\n')
console.log('Executed',records.length,'Pass',records.filter(x=>x.status==='Pass').length)
