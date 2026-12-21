import seed from './seed.cjs'
export const {catalog} = seed
export const cases = {}
export const tc = n => 'TC-' + String(n).padStart(3,'0')
export const money = n => n.toLocaleString('vi-VN') + ' đ'
export const total = (n,a,b) => a*catalog(n).A.price+b*catalog(n).B.price
export const cart = (a,b) => [a && a+' A',b && b+' B'].filter(Boolean).join(' + ') || 'rỗng'
function define(n,req,method,title,setup,data,steps,expected,extra={}) {
 const {A,B}=catalog(n)
 const prices=[]
 if (n<=60 || n>=67 && n!==69) {
  if (n!==70 && n!==72) prices.push('A = '+A.sku+' · '+money(A.price))
  if (setup.B || extra.op==='addB') prices.push('B = '+B.sku+' · '+money(B.price))
 }
 cases[n]={id:tc(n),req,method,title,priority:'P1',setup,data:[data,...prices].join('\n'),steps,expected,...extra}
}

const cartCases = [
  // STT, giỏ A/B, hành động, số lượng, giỏ A/B kỳ vọng, mã HTTP, tiêu đề
  [41,0,0,'add',0,0,0,422,'Từ chối số lượng bằng 0'],
  [42,0,0,'add',1,1,0,200,'Thêm số lượng tối thiểu'],
  [43,0,0,'add',2,2,0,200,'Thêm hai đơn vị của cùng biến thể'],
  [44,0,0,'add',98,98,0,200,'Thêm ngay dưới giới hạn 99'],
  [45,0,0,'add',99,99,0,200,'Thêm đúng giới hạn 99'],
  [46,0,0,'add',100,0,0,422,'Từ chối 100 dù còn đủ tồn'],
  [47,0,0,'add',6,0,0,400,'Từ chối vượt tồn một đơn vị'],
  [48,0,0,'add',1,0,0,400,'Từ chối sản phẩm hết hàng'],
  [49,0,0,'add',1.5,0,0,422,'Từ chối số thập phân'],
  [50,0,0,'add',-1,0,0,422,'Từ chối số âm'],
  [51,2,0,'add',3,5,0,200,'Cộng dồn vừa đủ tồn'],
  [52,2,0,'add',4,2,0,400,'Chặn cộng dồn vượt tồn'],
  [53,2,0,'update',0,2,0,422,'Đổi số lượng về 0'],
  [54,2,0,'update',6,2,0,400,'Đổi số lượng vượt tồn'],
  [55,2,1,'update',3,3,1,200,'Tăng số lượng và tính lại tổng'],
  [56,2,1,'update',1,1,1,200,'Giảm số lượng về 1'],
  [57,2,0,'addB',1,2,1,200,'Cộng tiền hai biến thể khác nhau'],
  [58,2,1,'delete',null,0,1,200,'Xóa A và giữ B'],
  [59,2,0,'delete',null,0,0,200,'Xóa dòng cuối'],
  [60,2,1,'bulk',null,0,0,200,'Xóa đồng thời cả hai dòng'],
]
for (const [n,A,B,op,q,a,b,http,title] of cartCases) {
 const sku=op==='addB'?'B':'A'
 const verb=({add:'POST /cart/add',addB:'POST /cart/add',update:'PUT /cart/update',delete:'DELETE /cart/{id A}',bulk:'POST /cart/bulk-delete'})[op]
 const data=op==='bulk'?'cart_item_ids gồm ID dòng A và B':op==='delete'?'ID dòng A':(op==='update'?'ID dòng ':'ID biến thể ')+sku+', quantity = '+q
 const act=(http===200?'Chấp nhận':'Từ chối')+'. Giỏ '+cart(a,b)+', tổng '+money(total(n,a,b))+'. Tồn không đổi.'
 define(n,n<=50?'R04.1':n<=57?'R04.2':'R04.3',[49,50,55,57,58,59,60].includes(n)?'EP':'BVA',title,
  {A,B},data,'1. Gửi '+verb+' với dữ liệu bên trái.\n2. Đọc GET /cart và /cart/count. Đối chiếu tổng và tồn.',act,
  {op,q,sku,a,b,http})
}

// Biến đổi duy nhất trường đang kiểm tra trên địa chỉ mẫu của khach3.
export const streetSeed = '100 Võ Văn Ngân'
for (const [n,phone,street,title] of [
 [61,'090123456',streetSeed,'SĐT chỉ có 9 chữ số'],
 [62,'0901234567',streetSeed,'SĐT đủ 10 chữ số, có số 0 đầu'],
 [63,'09012345678',streetSeed,'SĐT có 11 chữ số'],
 [64,'09012A4567',streetSeed,'SĐT chứa một chữ cái'],
 [65,'0933333333','','Để trống địa chỉ cụ thể'],
 [66,'0933333333','   ','Địa chỉ chỉ có khoảng trắng'],
]) {
 define(n,'R05.1',n<64?'BVA':'EP',title,{},'SĐT '+phone+'\nĐịa chỉ '+(street===''?'chuỗi rỗng':street.trim()===''?'3 dấu cách':street),
  '1. POST /addresses/add theo địa chỉ mặc định, thay trường cần thử.\n2. GET /addresses và đối chiếu MySQL.',
  n===62?'Thêm đúng một địa chỉ, giữ số 0 đầu và địa chỉ gốc. Tổng 2 địa chỉ.':'Từ chối '+(n<65?'SĐT':'địa chỉ')+' sai. Chỉ còn 1 địa chỉ gốc.',
  {phone,street,http:n===62?201:422,priority:'P2'})
}

const checkoutCases=[
 [67,{A:2,B:1},'Đặt COD đủ điều kiện','Chọn cả A và B','Tạo đơn chờ xác nhận, 2 dòng, 690.000 đ. Giỏ trống, tồn A/B = 118/0.',201],
 [68,{A:1},'Chưa đăng nhập','Không gửi token','Từ chối yêu cầu chưa xác thực. Không tạo đơn, không đổi giỏ và tồn.',401],
 [69,{},'Giỏ trống','Không có dòng hàng','Từ chối giỏ trống. Không tạo đơn, tồn giữ nguyên.',400],
 [70,{B:2},'Tồn không đủ khi đặt','Giỏ có 2 B nhưng chỉ còn 1','Từ chối thiếu hàng. Không tạo đơn, giữ 2 B trong giỏ và tồn B = 1.',400],
 [71,{A:1,omitAddress:true},'Thiếu mã địa chỉ giao hàng','Bỏ user_address_id','Báo thiếu địa chỉ. Không tạo đơn, giữ 1 A và tồn 120.',422],
 [72,{B:1},'Mua đúng sản phẩm cuối','Chọn 1 B, tồn 1','Tạo đơn 450.000 đ, giỏ trống và tồn B bằng 0.',201],
 [73,{A:2,B:1},'Chỉ đặt dòng đã chọn','cart_item_ids chỉ có ID dòng A','Tạo đơn 240.000 đ cho 2 A, giữ B trong giỏ, tồn A/B = 118/1.',201],
]
for(const [n,setup,title,data,expected,http] of checkoutCases)
 define(n,'R05.2',n===73?'Thăm dò':n===72?'BVA':'Bảng quyết định',title,setup,'COD. '+data,
 '1. POST /checkout theo dữ liệu ca.\n2. Đối chiếu đơn, chi tiết, giỏ và tồn kho trong MySQL.',expected,{http})

for (const [n,req,method,title,data,steps,expected] of [
 [74,'R05.3','EP','Đọc lịch sử và chi tiết đơn','Đơn 2 A và 1 B','GET /orders. Đối chiếu mã đơn, hai dòng, giá và số lượng.','Đúng 1 đơn của khach3, 2 A, 1 B, tổng 690.000 đ.'],
 [75,'R05.3','EP','Tách lịch sử của hai khách','khach2 có sẵn 2 đơn','Đăng nhập khach2. GET /orders rồi GET /orders/{id}/status với ID đơn khach3.','Chỉ thấy đúng 2 đơn cũ của khach2. Không đọc được trạng thái đơn của khach3.'],
 [76,'R05.4','Chuyển trạng thái','Hủy đơn chờ xác nhận hai lần','Chủ đơn, pending','Chủ đơn POST /orders/{id}/cancel hai lần. Kiểm tra tồn sau mỗi lần.','Lần đầu hủy và hoàn 2 A. Lần hai bị từ chối. Tồn cuối 120.'],
 [77,'R05.4','Chuyển trạng thái','Từ chối hủy sau xác nhận','Chủ đơn, confirmed','seller1 xác nhận. Chủ đơn yêu cầu hủy. Đọc lại trạng thái và tồn.','Từ chối hủy. Giữ confirmed và tồn 118.'],
 [78,'R05.4','EP','Chỉ chủ đơn có quyền hủy','khach2, đơn của khach3','khach2 yêu cầu hủy đơn khach3. khach3 đọc lại trạng thái.','Từ chối. Đơn vẫn pending và tồn 118.'],
 [79,'R05.4','Chuyển trạng thái','Giao hàng theo thứ tự và kiểm tra quyền hủy','confirmed, shipping, delivered','seller1 xác nhận rồi giao. Chủ đơn thử hủy khi đang giao và sau khi nhận.','Đúng thứ tự, hai lần hủy đều bị từ chối. Giữ delivered, đã thanh toán, tồn 118.'],
 [80,'R05.4','Thăm dò','Bỏ qua xác nhận và vận chuyển','pending sang delivered','seller1 PATCH /seller/orders/{id} sang delivered. khach3 đọc trạng thái và thanh toán.','Từ chối nhảy trạng thái. Giữ pending, chưa thanh toán, tồn 118.'],
]) define(n,req,method,title,{A:2,B:n===74?1:0},data,'1. Đặt COD theo tiền điều kiện.\n2. '+steps,expected)
export function pre(c){
 const {A=0,B=0}=c.setup
 const n=Number(c.id.slice(-3))
 if (c.req==='R05.1') return 'khach3 có 1 địa chỉ mặc định của FullTestDataSeeder.'
 if (n>=74) return 'khach3 đặt COD '+cart(A,B)+'. Đơn pending, tồn A từ 120 còn 118.'
 const stock=[]
 if(n!==69 && n!==70 && n!==72)stock.push('A = '+catalog(n).A.stock)
 if(B||c.op==='addB')stock.push('B = 1')
 return (n===68?'Giỏ khach3, không gửi token.':'khach3 đăng nhập.')+' Giỏ '+cart(A,B)+'.'+(stock.length?' Tồn '+stock.join(', ')+'.':'')+(n>=67?' Có địa chỉ mặc định.':'')
}
