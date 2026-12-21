const {expect} = require('@playwright/test')
const {prepareSeed} = require('../../testing/long/r04-r05/seed.cjs')
const api = 'http://127.0.0.1:8080/api/v1'

async function openSeed(page, n, setup) {
  const seed = prepareSeed(n,setup)
  try {
    const login = await page.request.post(api+'/auth/login', {data:seed.credentials()})
    expect(login.ok()).toBeTruthy()
    const {data} = await login.json()
    seed.checkLogin(data)
    await page.addInitScript(({access_token, user}) => {
      localStorage.setItem('access_token',access_token)
      localStorage.setItem('user',JSON.stringify(user))
    },data)
    await page.route('**/*',route=>['localhost','127.0.0.1'].includes(new URL(route.request().url()).hostname)
      ? route.continue() : route.abort())
    return {...seed, headers:{Authorization:'Bearer '+data.access_token}}
  } catch(error) {
    seed.restore()
    throw error
  }
}
module.exports = {openSeed, api}
