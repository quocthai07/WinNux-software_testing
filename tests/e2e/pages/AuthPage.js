// Page Object cho trang /login (hai thẻ Đăng nhập và Đăng ký).
class AuthPage {
  constructor(page) {
    this.page = page
    this.tabs = page.locator('.auth-tabs')
    this.form = page.locator('.form-content form')
    this.email = page.locator('input[type="email"]')
    this.password = page.getByPlaceholder('Nhập mật khẩu...')
    this.name = page.locator('input[name="name"]')
    this.phone = page.locator('input[name="phone"]')
    this.newPassword = page.locator('input[name="password"]')
    this.confirmPassword = page.locator('input[name="confirmPassword"]')
    this.otp = page.getByPlaceholder('Nhập mã OTP...')
    this.submit = page.locator('.form-content .submit-btn')
    this.error = page.locator('.auth-message.error')
    this.success = page.locator('.auth-message.success')
    this.mismatch = page.locator('.field-warning')
  }
  async openLogin() {
    await this.page.goto('/login')
    await this.password.waitFor()
  }
  async openRegister() {
    await this.page.goto('/login')
    await this.tabs.getByRole('button', {name: 'Đăng ký', exact: true}).click()
    await this.name.waitFor()
  }
  async fillLogin({email, password}) {
    await this.email.fill(email)
    await this.password.fill(password)
  }
  async login(user) {
    await this.fillLogin(user)
    await this.submit.click()
  }
  async fillRegister(user) {
    await this.name.fill(user.name)
    await this.email.fill(user.email)
    await this.phone.fill(user.phone)
    await this.newPassword.fill(user.password)
    await this.confirmPassword.fill(user.confirm ?? user.password)
  }
  async confirmOtp(code) {
    await this.otp.fill(code)
    await this.submit.click()
  }
}
module.exports = {AuthPage}
