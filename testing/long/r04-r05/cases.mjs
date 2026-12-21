// Danh mục 40 ca. A giá 100.000 đ, B giá 75.000 đ. S là tồn A, tồn B mặc định 1.
export const cases = {}
export const tc = n => 'TC-' + String(n).padStart(3,'0')
export const money = n => n.toLocaleString('vi-VN') + ' đ'
export const total = (a,b) => a*100000+b*75000
export const cart = (a,b) => [a && a+' A',b && b+' B'].filter(Boolean).join(' + ') || 'rỗng'
function define(n,req,method,title,setup,data,steps,expected,extra={}) {
  cases[n] = {id:tc(n),req,method,title,priority:'P1',setup,data,steps,expected,...extra}
}

const cartCases = [
  // STT, SL đầu A/B, tồn A, hành động, số lượng, SL cuối A/B, HTTP mong đợi
  [41,0,0,10,'add',0,0,0,422,'Từ chối số lượng bằng 0'],
  [42,0,0,10,'add',1,1,0,200,'Thêm số lượng tối thiểu'],
  [43,0,0,10,'add',2,2,0,200,'Thêm hai sản phẩm'],
  [44,0,0,120,'add',98,98,0,200,'Thêm ngay dưới giới hạn 99'],
  [45,0,0,120,'add',99,99,0,200,'Thêm đúng giới hạn 99'],
  [46,0,0,120,'add',100,0,0,422,'Từ chối 100 dù còn đủ tồn'],
  [47,0,0,10,'add',11,0,0,400,'Từ chối vượt tồn một đơn vị'],
  [48,0,0,0,'add',1,0,0,400,'Từ chối sản phẩm hết hàng'],
  [49,0,0,10,'add',1.5,0,0,422,'Từ chối số thập phân'],
  [50,0,0,10,'add',-1,0,0,422,'Từ chối số âm'],
  [51,2,0,10,'add',8,10,0,200,'Cộng dồn vừa đủ tồn'],
  [52,2,0,10,'add',9,2,0,400,'Chặn cộng dồn vượt tồn'],
  [53,2,0,10,'update',0,2,0,422,'Đổi số lượng về 0'],
  [54,2,0,10,'update',11,2,0,400,'Đổi số lượng vượt tồn'],
  [55,2,1,10,'update',3,3,1,200,'Tăng số lượng và tính lại tổng'],
  [56,2,1,10,'update',1,1,1,200,'Giảm số lượng về 1'],
  [57,2,0,10,'addB',1,2,1,200,'Cộng tiền hai biến thể khác nhau'],
  [58,2,1,10,'delete',null,0,1,200,'Xóa A và giữ B'],
  [59,2,0,10,'delete',null,0,0,200,'Xóa dòng cuối'],
  [60,2,1,10,'bulk',null,0,0,200,'Xóa đồng thời cả hai dòng'],
]
for (const [n,A,B,stock,op,q,a,b,http,title] of cartCases) {
 const sku=op==='addB'?'B':'A'
 const verb=({add:'POST /cart/add',addB:'POST /cart/add',update:'PUT /cart/update',delete:'DELETE /cart/{id A}',bulk:'POST /cart/bulk-delete'})[op]
 const data=op==='bulk'?'cart_item_ids gồm ID dòng A và B':op==='delete'?'ID dòng A':(op==='update'?'ID dòng ':'ID biến thể ')+sku+', quantity = '+q
 const act=(http===200?'Chấp nhận':'Từ chối')+'. Giỏ '+cart(a,b)+', tổng '+money(total(a,b))+'. Tồn không đổi.'
 define(n,n<=50?'R04.1':n<=57?'R04.2':'R04.3',[49,50,55,57,58,59,60].includes(n)?'EP':'BVA',title,
  {A,B,stock},data,'1. Gửi '+verb+' với dữ liệu bên trái.\n2. Đọc GET /cart và /cart/count. Đối chiếu tổng và tồn.',act,
  {op,q,sku,a,b,http})
}
export const addr = {receiver_name:'Khách thử',receiver_phone:'0901234567',province:'TP HCM',district:'Quận 5',ward:'Phường 4',specific_address:'12 Đường Mẫu'}
for (const [n,phone,street,title] of [
 [61,'090123456',addr.specific_address,'SĐT chỉ có 9 chữ số'],
 [62,'0901234567',addr.specific_address,'SĐT đủ 10 chữ số, có số 0 đầu'],
 [63,'09012345678',addr.specific_address,'SĐT có 11 chữ số'],
 [64,'09012A4567',addr.specific_address,'SĐT chứa một chữ cái'],
 [65,addr.receiver_phone,'','Để trống địa chỉ cụ thể'],
 [66,addr.receiver_phone,'   ','Địa chỉ chỉ có khoảng trắng'],
]) {
 define(n,'R05.1',n<64?'BVA':'EP',title,{address:false},'SĐT '+phone+'\nĐịa chỉ '+(street===''?'chuỗi rỗng':street.trim()===''?'3 dấu cách':street),
  '1. POST /addresses/add, giữ các trường còn lại theo mẫu.\n2. Đọc GET /addresses và kiểm tra dữ liệu đã lưu.',
  n===62?'Lưu đúng một địa chỉ và giữ số 0 đầu.':'Báo lỗi '+(n<65?'số điện thoại':'địa chỉ')+'. Sổ địa chỉ vẫn rỗng.',
  {phone,street,http:n===62?201:422,priority:'P2'})
}

const checkoutCases=[
 [67,{A:2,B:1},'Đặt COD đủ điều kiện','Chọn cả A và B','Tạo 1 đơn chờ xác nhận, 2 chi tiết, 275.000 đ. Giỏ trống, tồn A/B = 8/0.',201],
 [68,{A:1},'Chưa đăng nhập','Không gửi token','Từ chối yêu cầu chưa xác thực. Không tạo đơn, không đổi giỏ và tồn.',401],
 [69,{},'Giỏ trống','Không có dòng hàng','Từ chối giỏ trống. Không tạo đơn, tồn giữ nguyên.',400],
 [70,{A:2,stock:1},'Tồn giảm trước khi đặt','Đặt 2 A khi chỉ còn 1','Từ chối thiếu hàng. Không tạo đơn, giữ 2 A trong giỏ và tồn 1.',400],
 [71,{A:1,address:false},'Không có địa chỉ giao hàng','Bỏ user_address_id','Báo thiếu địa chỉ. Không tạo đơn, giữ 1 A và tồn 10.',422],
 [72,{A:1,stock:1},'Mua đúng sản phẩm cuối','Chọn 1 A, tồn 1','Tạo đơn 100.000 đ, giỏ trống và tồn A bằng 0.',201],
 [73,{A:2,B:1},'Chỉ đặt dòng đã chọn','cart_item_ids chỉ có ID dòng A','Tạo đơn 200.000 đ cho 2 A, giữ B trong giỏ, tồn A/B = 8/1.',201],
]
for(const [n,setup,title,data,expected,http] of checkoutCases)
 define(n,'R05.2',n===73?'Thăm dò':n===72?'BVA':'Bảng quyết định',title,setup,'COD. '+data,
 '1. POST /checkout theo điều kiện.\n2. Đối chiếu đơn, chi tiết, giỏ và tồn kho trong MySQL.',expected,{http})

for (const [n,req,method,title,data,steps,expected] of [
 [74,'R05.3','EP','Đọc lịch sử và chi tiết đơn','Đơn 2 A và 1 B','GET /orders. Mở đơn và đối chiếu mã đơn, hai dòng, giá và số lượng.','Đúng 1 đơn của KH_A, 2 A, 1 B, tổng 275.000 đ.'],
 [75,'R05.3','EP','Tách lịch sử của hai khách','KH_B chưa có đơn','Đăng nhập KH_B. GET /orders, kiểm tra trạng thái đơn KH_A qua GET /orders/{id}/status.','Danh sách của B rỗng. Không trả trạng thái đơn của A.'],
 [76,'R05.4','Chuyển trạng thái','Hủy đơn chờ xác nhận hai lần','Chủ đơn, pending','Chủ đơn POST /orders/{id}/cancel hai lần. Kiểm tra tồn sau mỗi lần.','Lần đầu hủy và hoàn 2 A. Lần hai bị từ chối. Tồn cuối 10.'],
 [77,'R05.4','Chuyển trạng thái','Từ chối hủy sau xác nhận','Chủ đơn, confirmed','Shop xác nhận. Chủ đơn yêu cầu hủy. Đọc lại trạng thái và tồn.','Từ chối hủy. Giữ confirmed và tồn 8.'],
 [78,'R05.4','EP','Chỉ chủ đơn có quyền hủy','KH_B, đơn pending của A','KH_B gửi yêu cầu hủy đơn KH_A. KH_A đọc lại trạng thái.','Từ chối. Đơn vẫn pending và tồn 8.'],
 [79,'R05.4','Chuyển trạng thái','Giao hàng theo thứ tự và kiểm tra quyền hủy','confirmed, shipping, delivered','Shop xác nhận rồi giao. Chủ đơn thử hủy khi đang giao và sau khi nhận.','Đúng thứ tự, hai lần hủy đều bị từ chối. Giữ delivered, tồn 8.'],
 [80,'R05.4','Thăm dò','Bỏ qua xác nhận và vận chuyển','pending sang delivered','Shop PATCH /seller/orders/{id} trực tiếp sang delivered. Chủ đơn đọc trạng thái và thanh toán.','Từ chối nhảy trạng thái. Giữ pending, chưa thanh toán, tồn 8.'],
]) define(n,req,method,title,{A:2,B:n===74?1:0},data,steps,expected)
export function pre(c){
 const {A=0,B=0,stock=10,address=true}=c.setup
 if (c.req==='R05.1') return 'KH_A đăng nhập, sổ địa chỉ trống.'
 if (c.req==='R05.3'||c.req==='R05.4') return 'KH_A đã đặt COD '+cart(A,B)+'. Đơn pending, tồn A còn 8.'
 return (c.id==='TC-068'?'Không có phiên.':'KH_A đăng nhập.')+' Giỏ '+cart(A,B)+'. Tồn A = '+stock+(B||c.op==='addB'?', B = 1.':'.')+(c.req==='R05.2'?(address?' Có địa chỉ.':' Chưa có địa chỉ.'):'')
}
