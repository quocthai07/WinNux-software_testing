import fs from 'node:fs'
import {execFileSync} from 'node:child_process'
import {fileURLToPath} from 'node:url'
import {cases,tc,addr,pre,cart,total,money} from './cases.mjs'
const base = 'http://127.0.0.1:8080/api/v1'
const dir = fileURLToPath(new URL('.',import.meta.url))
const fixture=(action,payload)=>JSON.parse(execFileSync('php',[dir+'fixture.php',action],{input:JSON.stringify(payload),encoding:'utf8'}))
const setup=Object.fromEntries(Object.entries(cases).map(([n,c])=>[n,c.setup]))
const data=fixture('setup',{...setup,999:{address:false}})
const sessions = new Map()
async function send(path,method,body,token) {
 const res = await fetch(base+path,{method,headers:{Accept:'application/json','Content-Type':'application/json',...(token?{Authorization:'Bearer '+token}:{})},body:body && JSON.stringify(body)})
 const json=await res.json()
 if(res.status>=500) throw Error(method+' '+path+' '+res.status+' '+String(json.message).slice(0,95))
 return {status:res.status,json}
}
async function login(email){
 if(!sessions.has(email)){
  const r=await send('/auth/login','POST',{email,password:'password'})
  if(!r.json.data?.access_token)throw Error('Fixture login: '+r.status+' '+r.json.message)
  sessions.set(email,r.json.data.access_token)
 }
 return sessions.get(email)
}
const eq=(a,b)=>JSON.stringify(a)===JSON.stringify(b)
const cod='cash_on_delivery'
const stamp=new Date().toISOString()
const records=[]
for(const [key,c] of Object.entries(cases)){
 const n=+key, x=data[n], token=n===68?null:await login(x.email)
 const {A=0,B=0,stock=10}=c.setup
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
    eq([qty('A'),qty('B')],wantedCart)&&items.length===Number(a>0)+Number(b>0)&&count===a+b&&sum===total(a,b)
  actual='HTTP '+r.status+'. Giỏ '+cart(qty('A'),qty('B'))+', '+money(sum)+'. Số lượng '+count+'.'
 }else if(n<=66){
  const r=await req('/addresses/add','POST',{...addr,receiver_phone:c.phone,specific_address:c.street})
  const rows=(await req('/addresses')).json.data
  ok=r.status===c.http&&(n===62?rows.length===1&&rows[0].receiver_phone===c.phone&&rows[0].specific_address===c.street:rows.length===0&&Boolean(r.json.errors?.[n<65?'receiver_phone':'specific_address']))
  actual='HTTP '+r.status+'. '+(rows.length?'Đã lưu '+rows.length+' địa chỉ với SĐT '+rows[0].receiver_phone+'.':'Không lưu địa chỉ. Trường lỗi '+Object.keys(r.json.errors||{}).join(', ')+'.')
 }else{
  const body={payment_method:cod}
  if(x.address)body.user_address_id=x.address
  if(n===73)body.cart_item_ids=[x.rows.A]
  const created=await req('/checkout','POST',body)
  const order=created.json.data?.order_id
  if(n>=74&&!order)throw Error('Không tạo được dữ liệu ban đầu cho '+c.id+': '+created.status)
  const amount=total(A,n===73?0:B)
  if(n>=74||c.http===201){
    wantedOrder={amount,status:'pending',A,B:n===73?0:B}
    wantedCart=[0,n===73?1:0]
    expectedStock=[stock-A,n===73?1:1-B]
    ok=created.status===201&&created.json.data?.total_amount===amount
  }else ok=created.status===c.http
  const cancel=(as=token)=>req('/orders/'+order+'/cancel','POST',{},as)
  const status=async()=> (await req('/orders/'+order+'/status')).json
  const update=async state=>req('/seller/orders/'+order,'PATCH',{status:state},await login(x.seller))
  if(n<=73){
    actual='HTTP '+created.status+'. '
  }else if(n===74){
    const rows=(await req('/orders')).json.data
    const row=rows[0]
    ok&&=rows.length===1&&row.id===order&&+row.total_amount===amount&&row.items.length===2&&
     ['A','B'].every(k=>row.items.some(i=>i.product_variant_id===x.variants[k]&&i.quantity===c.setup[k]&&+i.unit_price===(k==='A'?100000:75000)))
    actual=rows.length+' đơn. '+row.items.length+' dòng, tổng '+money(+row.total_amount)+'.'
  }else if(n===75){
    const other=await login(data[999].email)
    const rows=(await req('/orders','GET',undefined,other)).json.data
    const res=await req('/orders/'+order+'/status','GET',undefined,other)
    ok&&=rows.length===0&&[403,404].includes(res.status)&&!res.json.status
    actual='B thấy '+rows.length+' đơn. Đọc trạng thái đơn A nhận HTTP '+res.status+'.'
  }else if(n===76){
    const first=await cancel()
    const intermediate=fixture('read',{[key]:x})[key]
    const second=await cancel()
    const state=await status()
    expectedStock=[10,1]
    wantedOrder.status='cancelled'
    ok&&=first.status===200&&intermediate.stock.A===10&&second.status===400&&state.status==='cancelled'
    actual='Hủy lần 1 và 2 nhận HTTP '+first.status+' và '+second.status+'. '+state.status+', tồn sau lần 1 là '+intermediate.stock.A+'.'
  }else if(n===77||n===78){
    if(n===77){ok&&=(await update('confirmed')).status===200;wantedOrder.status='confirmed'}
    const r=await cancel(n===78?await login(data[999].email):token)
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
 records.push({...c,pre:pre(c),actual,ok,expectedStock,wantedCart,wantedOrder,log})
 console.log(c.id,actual)
}
const db=fixture('read',data)
for(const r of records){
 const n=Number(r.id.slice(-3)), s=db[n], x=data[n]
 const checkCart=eq([s.cart.A,s.cart.B],r.wantedCart.map(q=>q?[q]:[]))
 const checkStock=eq([s.stock.A,s.stock.B],r.expectedStock)
 const w=r.wantedOrder, o=s.orders[0]
 const checkOrder=w?s.orders.length===1&&o.status===w.status&&o.payment_method===cod&&Number(o.total_amount)===w.amount&&o.user_address_id===x.address&&
   o.items.length===(w.B?2:1)&&['A','B'].every(k=>!w[k]||o.items.some(i=>i.product_variant_id===x.variants[k]&&+i.unit_price===(k==='A'?100000:75000)&&i.quantity===w[k])):!s.orders.length
 const checkAddr=n<61||n>66||(n===62?s.addresses.length===1&&s.addresses[0].receiver_phone===r.phone&&s.addresses[0].specific_address===r.street:!s.addresses.length)
 r.checks={response:r.ok,checkCart,checkStock,checkOrder,checkAddr}
 r.status=Object.values(r.checks).every(Boolean)?'Pass':'Fail'
 if(n>=67&&n<=73)r.actual+=(o?money(+o.total_amount)+', '+o.items.length+' dòng. ':'0 đơn. ')+'Giỏ '+cart(s.cart.A[0]||0,s.cart.B[0]||0)+'. '
 if(n<=60||n>=67)r.actual+=' Tồn A/B = '+s.stock.A+'/'+s.stock.B+'.'
 r.database=s
 if(r.status==='Fail')console.log('FAIL',r.id,r.actual,JSON.stringify(r.checks))
}
const out=process.argv[2]
if(!out)throw Error('Specify a result JSON file.')
fs.writeFileSync(out,JSON.stringify({stamp,finished:new Date().toISOString(),cases:records},null,2)+'\n')
console.log('Executed',records.length,'Pass',records.filter(x=>x.status==='Pass').length)
