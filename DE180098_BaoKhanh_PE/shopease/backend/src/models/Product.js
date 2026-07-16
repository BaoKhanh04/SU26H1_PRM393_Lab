// ============================================================
// File: Product.js
// Mô tả: Định nghĩa Schema cho collection "products" trong MongoDB.
// Mỗi document = 1 sản phẩm trong cửa hàng ShopEase
// (laptop, bàn phím cơ, tai nghe, sạc laptop, RAM, ...).
//
// Lưu ý về các field kỹ thuật:
//   - Mỗi nhóm sản phẩm có spec riêng (vd: laptop có CPU/RAM/Display,
//     tai nghe có driver/connection, RAM có bus...).
//   - Thay vì tạo schema riêng cho từng loại, dùng các field có tên
//     "chung nhất" nhưng vẫn cover được đa dạng sản phẩm:
//     cpuOrChip  -> CPU/Chip xử lý chính (vd: Intel i9, Apple M3).
//     gpuOrDriver -> GPU rời hoặc driver âm thanh.
//     ramOrMemory -> RAM hoặc unified memory.
//     storage    -> SSD/HDD/ROM.
//     displayOrSpec -> Màn hình hoặc spec chính của phụ kiện.
//     osOrConnection -> HĐH hoặc chuẩn kết nối (Bluetooth, USB-C, ...).
//   - Với sản phẩm không áp dụng field nào -> để rỗng ''.
// ============================================================

// Import mongoose.
const mongoose = require('mongoose');

// Khai báo schema cho Product.
const productSchema = new mongoose.Schema(
  {
    // name: tên sản phẩm.
    name: {
      type: String,
      required: [true, 'Tên sản phẩm là bắt buộc'],
      trim: true,
    },

    // description: mô tả chi tiết sản phẩm.
    description: {
      type: String,
      default: '',
    },

    // price: giá bán sản phẩm (đơn vị: VNĐ).
    price: {
      type: Number,
      required: [true, 'Giá là bắt buộc'],
      min: [0, 'Giá phải lớn hơn hoặc bằng 0'],
    },

    // imageUrl: URL hình ảnh sản phẩm.
    imageUrl: {
      type: String,
      default: 'https://via.placeholder.com/300x200.png?text=No+Image',
    },

    // brand: thương hiệu (vd: "ASUS", "Apple", "Logitech").
    brand: {
      type: String,
      default: 'Khác',
    },

    // category: danh mục sản phẩm (vd: "Laptop", "Tai nghe", "RAM").
    category: {
      type: String,
      default: 'Phụ kiện',
    },

    // cpuOrChip: CPU hoặc chip xử lý chính (vd: "Intel Core i9-13980HX").
    cpuOrChip: {
      type: String,
      default: '',
    },

    // gpuOrDriver: GPU rời hoặc driver âm thanh (vd: "NVIDIA RTX 4070 8GB").
    gpuOrDriver: {
      type: String,
      default: '',
    },

    // ramOrMemory: dung lượng RAM hoặc unified memory (vd: "32GB DDR5").
    ramOrMemory: {
      type: String,
      default: '',
    },

    // storage: ổ cứng / bộ nhớ trong (vd: "1TB SSD NVMe").
    storage: {
      type: String,
      default: '',
    },

    // displayOrSpec: màn hình hoặc spec chính (vd: "16 inch FHD+ 165Hz",
    // "40mm Driver", "Full size").
    displayOrSpec: {
      type: String,
      default: '',
    },

    // osOrConnection: HĐH hoặc chuẩn kết nối (vd: "Windows 11",
    // "Bluetooth 5.2", "USB-C PD 100W").
    osOrConnection: {
      type: String,
      default: '',
    },

    // weight: trọng lượng sản phẩm (vd: "2.5kg").
    weight: {
      type: String,
      default: '',
    },

    // warranty: thời gian bảo hành (vd: "24 tháng").
    warranty: {
      type: String,
      default: '',
    },

    // inStock: còn hàng hay hết hàng.
    inStock: {
      type: Boolean,
      default: true,
    },

    // rating: đánh giá trung bình 1-5 sao (tính lại khi có review mới).
    rating: {
      type: Number,
      default: 4.5,
      min: 0,
      max: 5,
    },

    // reviewCount: tổng số review của sản phẩm.
    reviewCount: {
      type: Number,
      default: 0,
      min: 0,
    },

    // salePrice: giá khuyến mãi (optional, nếu có < price thì đang giảm giá).
    salePrice: {
      type: Number,
      default: null,
    },

    // soldCount: số lượng đã bán (để hiển thị "Đã bán X").
    soldCount: {
      type: Number,
      default: 0,
      min: 0,
    },
  },
  {
    timestamps: true,
  }
);

// Text index trên name để search nhanh hơn.
productSchema.index({ name: 'text' });

module.exports = mongoose.model('Product', productSchema);