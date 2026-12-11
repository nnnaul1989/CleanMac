import MoleCore

enum MoleActionCatalog {
    static let all: [MoleAction] = [
        .init(id:"clean", title:"Dọn dẹp", subtitle:"Cache, log và tệp còn sót", icon:"sparkles", group:"DỌN DẸP", preview:["clean","--dry-run"], live:["clean"], destructive:true),
        .init(id:"uninstall", title:"Gỡ ứng dụng", subtitle:"Gỡ ứng dụng và tệp liên quan", icon:"app.badge.minus", group:"DỌN DẸP", preview:["uninstall","--list"], live:["uninstall","--dry-run"], destructive:true),
        .init(id:"optimize", title:"Tối ưu hệ thống", subtitle:"Làm mới cache và dịch vụ", icon:"gauge.with.dots.needle.67percent", group:"BẢO TRÌ", preview:["optimize","--dry-run"], live:["optimize"], destructive:true),
        .init(id:"analyze", title:"Phân tích dung lượng", subtitle:"Xem thư mục nào đang chiếm chỗ", icon:"chart.pie", group:"KIỂM TRA", preview:["analyze","--json"], live:["analyze","--json"]),
        .init(id:"status", title:"Sức khỏe máy Mac", subtitle:"CPU, bộ nhớ, pin và ổ đĩa", icon:"heart.text.square", group:"KIỂM TRA", preview:["status","--json"], live:["status","--json"]),
        .init(id:"history", title:"Lịch sử Mole", subtitle:"Xem hoạt động dọn dẹp gần đây", icon:"clock.arrow.circlepath", group:"KIỂM TRA", preview:["history","--json"], live:["history","--json"]),
        .init(id:"purge", title:"Dọn dự án cũ", subtitle:"Xóa artifact build trong thư mục dự án", icon:"shippingbox", group:"DỌN DẸP", preview:["purge","--dry-run"], live:["purge","--yes"], destructive:true),
        .init(id:"installer", title:"Dọn bộ cài", subtitle:"Tìm DMG, PKG, ISO, XIP và ZIP", icon:"externaldrive", group:"DỌN DẸP", preview:["installer","--dry-run"], live:["installer"], destructive:true),
        .init(id:"slim", title:"Giảm dung lượng ứng dụng", subtitle:"Bỏ mã Intel khỏi app universal", icon:"arrow.down.right.and.arrow.up.left", group:"DỌN DẸP", preview:["slim","--dry-run"], live:["slim"], destructive:true),
        .init(id:"touchid", title:"Thiết lập Touch ID", subtitle:"Cấu hình xác thực sudo qua Touch ID", icon:"touchid", group:"CÔNG CỤ", preview:["touchid","enable","--dry-run"], live:["touchid","enable"], destructive:true),
        .init(id:"completion", title:"Shell completion", subtitle:"Thiết lập gợi ý lệnh trong terminal", icon:"terminal", group:"CÔNG CỤ", preview:["completion","--dry-run"], live:["completion"], destructive:true),
        .init(id:"update", title:"Cập nhật Mole", subtitle:"Cài phiên bản Mole mới nhất", icon:"arrow.down.circle", group:"CÔNG CỤ", preview:["--version"], live:["update"], destructive:true),
        .init(id:"remove", title:"Gỡ Mole", subtitle:"Gỡ Mole khỏi máy Mac", icon:"trash.slash", group:"CÔNG CỤ", preview:["--version"], live:["remove"], destructive:true),
    ]
}
