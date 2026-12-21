import fs from 'node:fs'
import assert from 'node:assert/strict'
import seed from './seed.cjs'
const api='http://127.0.0.1:8080/api/v1'
const samples=['',' ','A','AB','a'.repeat(254),'a'.repeat(255),'a'.repeat(256)]
const rows=[]
for (const [i,specific_address] of samples.entries()){
 const ctx=seed.prepareSeed(65)
 try {
  const headers={Accept:'application/json','Content-Type':'application/json'}
  const login=await fetch(api+'/auth/login',{method:'POST',headers,body:JSON.stringify(ctx.credentials())})
  assert.equal(login.status,200)
  const {data}=await login.json()
  ctx.checkLogin(data)
  headers.Authorization='Bearer '+data.access_token
  const body={...seed.addressFields(ctx.item),specific_address}
  const res=await fetch(api+'/addresses/add',{method:'POST',headers,body:JSON.stringify(body)})
  const {newAddresses,baseAddressIntact}=ctx.state()
  assert(baseAddressIntact)
  const stored=newAddresses[0]?.specific_address
  rows.push({id:'BVA'+i,input:specific_address.length<=2?JSON.stringify(specific_address):'a × '+specific_address.length,length:specific_address.length,trimmed:specific_address.trim().length,http:res.status,saved:newAddresses.length,storedLength:stored?.length??null,expected:specific_address.trim().length>=1&&specific_address.length<=255?201:422})
 } finally { ctx.restore() }
}
console.table(rows)
fs.writeFileSync(process.argv[2],JSON.stringify({seed:'FullTestDataSeeder',time:new Date().toISOString(),rows},null,2)+'\n')
assert(rows.every(r=>r.expected===r.http&&(r.http===201?r.storedLength===r.length:r.saved===0)))
