import {execFileSync} from 'node:child_process'
import fs from 'node:fs'
import {fileURLToPath} from 'node:url'
import {addr} from './cases.mjs'
import assert from 'node:assert/strict'
const db=(mode,d)=>JSON.parse(execFileSync('php',[fileURLToPath(new URL('./fixture.php',import.meta.url)),mode],{input:JSON.stringify(d),encoding:'utf8'}))
const api='http://127.0.0.1:8080/api/v1'
const samples=['',' ','A','AB','a'.repeat(254),'a'.repeat(255),'a'.repeat(256)]
const users=db('setup',Object.fromEntries(samples.map((s,i)=>['BVA'+i,{address:false}])))
const rows=[]
for (const [i,specific_address] of samples.entries()){
 const id='BVA'+i
 const headers={Accept:'application/json','Content-Type':'application/json'}
 const login=await fetch(api+'/auth/login',{method:'POST',headers,body:JSON.stringify({email:users[id].email,password:'password'})})
 assert.equal(login.status,200)
 headers.Authorization='Bearer '+(await login.json()).data.access_token
 const res=await fetch(api+'/addresses/add',{method:'POST',headers,body:JSON.stringify({...addr,specific_address})})
 const {addresses}=db('read',{[id]:users[id]})[id]
 const stored=addresses[0]?.specific_address
 rows.push({id,input:specific_address.length<=2?JSON.stringify(specific_address):'a × '+specific_address.length,length:specific_address.length,trimmed:specific_address.trim().length,http:res.status,saved:addresses.length,storedLength:stored?.length??null,expected:specific_address.trim().length>=1&&specific_address.length<=255?201:422})
}
console.table(rows)
fs.writeFileSync(process.argv[2],JSON.stringify({time:new Date().toISOString(),rows},null,2)+'\n')
assert(rows.every(r=>r.expected===r.http&&(r.http===201?r.storedLength===r.length:r.saved===0)))
