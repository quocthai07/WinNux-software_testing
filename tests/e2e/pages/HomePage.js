// Page Object cho trang chủ, thanh điều hướng, ô tìm kiếm và bộ lọc danh mục.
class HomePage {
  constructor(page) {
    this.page = page
    this.greeting = page.locator('.navbar .user-name')
    this.loginLink = page.locator('.navbar .login-link')
    this.logoutButton = page.getByRole('button', {name: 'Đăng xuất', exact: true})
    this.searchInput = page.getByPlaceholder('Tìm kiếm sản phẩm...')
    this.searchButton = page.locator('.search-btn')
    this.categories = page.locator('.categories-container')
    this.cards = page.locator('.product-card')
    this.names = page.locator('.product-card .product-name')
  }
  async open() {
    await this.page.goto('/')
    await this.cards.first().waitFor()
    await this.category('Tất cả').waitFor()
  }
  category(name) {
    return this.categories.getByRole('button', {name, exact: true})
  }
  async filterBy(name) {
    const done = this.page.waitForResponse(r => r.url().includes('/api/v1/products?'))
    await this.category(name).click()
    return done
  }
  async search(keyword) {
    await this.searchInput.fill(keyword)
    const done = this.page.waitForResponse(r => r.url().includes('/api/v1/products/search'))
    await this.searchButton.click()
    return done
  }
}
module.exports = {HomePage}
