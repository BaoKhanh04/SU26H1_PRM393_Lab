// ============================================================
// File: productController.js
// Mô tả: Controller xử lý CRUD sản phẩm và auto-seed dữ liệu mẫu.
//
// Endpoint: /api/products
//
// Luồng xử lý:
//   - GET /          Lấy tất cả (có lọc theo keyword và sort).
//   - GET /:id       Lấy 1 sản phẩm theo id.
//   - POST /         Tạo mới (yêu cầu đăng nhập).
//   - PUT /:id       Cập nhật (yêu cầu đăng nhập).
//   - DELETE /:id    Xóa (yêu cầu đăng nhập).
// ============================================================

// Import Model Product.
const Product = require('../models/Product');

// ============================================================
// HÀM getAllProducts: Lấy danh sách sản phẩm.
// Endpoint: GET /api/products
// Query params (optional):
//   - q: từ khoá tìm kiếm (regex trên name, không phân biệt hoa/thường).
//   - sort: 'price_asc' | 'price_desc' (sắp xếp theo giá).
//
// Logic đặc biệt: nếu DB rỗng -> tự seed 6 sản phẩm mẫu.
// Lý do: khi sinh viên mới cài app, DB chưa có gì -> tránh UX trống.
// ============================================================
exports.getAllProducts = async (req, res, next) => {
  try {
    // ============================================================
    // Bước 1: Xây dựng bộ filter (where clause).
    // Hỗ trợ nhiều tiêu chí:
    //   - q         : tìm theo tên (case-insensitive).
    //   - category  : lọc theo danh mục.
    //   - brand     : lọc theo thương hiệu.
    //   - minPrice  : giá tối thiểu.
    //   - maxPrice  : giá tối đa.
    //   - inStock   : chỉ lấy sản phẩm còn hàng (true/false).
    //   - sort      : 'price_asc' | 'price_desc' (giữ nguyên từ bản cũ).
    // ============================================================
    const keyword = req.query.q
      ? { name: { $regex: req.query.q, $options: 'i' } }
      : {};
    const filter = { ...keyword };

    if (req.query.category) filter.category = req.query.category;
    if (req.query.brand) filter.brand = req.query.brand;
    if (req.query.minPrice !== undefined) {
      filter.price = { ...filter.price, $gte: Number(req.query.minPrice) };
    }
    if (req.query.maxPrice !== undefined) {
      filter.price = { ...filter.price, $lte: Number(req.query.maxPrice) };
    }
    if (req.query.inStock !== undefined) {
      filter.inStock = req.query.inStock === 'true';
    }

    // Bước 2: Xây dựng sort option.
    let sortOption = { name: 1 };
    if (req.query.sort === 'price_asc') sortOption = { price: 1 };
    if (req.query.sort === 'price_desc') sortOption = { price: -1 };
    if (req.query.sort === 'rating') sortOption = { rating: -1 };
    if (req.query.sort === 'newest') sortOption = { createdAt: -1 };

    // Bước 3: Query DB.
    let products = await Product.find(filter).sort(sortOption);

    // Bước 4: Auto-seed nếu DB rỗng.
    if (products.length === 0 && Object.keys(filter).length === 0) {
      await Product.insertMany(getSampleProducts());
      products = await Product.find(filter).sort(sortOption);
    }

    res.status(200).json({
      success: true,
      count: products.length,
      data: { products },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getProductById: Lấy 1 sản phẩm theo id.
// Endpoint: GET /api/products/:id
// id trong URL được Express parse vào req.params.id.
// ============================================================
exports.getProductById = async (req, res, next) => {
  try {
    const product = await Product.findById(req.params.id);

    // Nếu không tìm thấy -> 404 Not Found.
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy sản phẩm.',
      });
    }

    res.status(200).json({
      success: true,
      data: { product },
    });
  } catch (error) {
    // Nếu id không đúng format ObjectId -> CastError -> 400.
    next(error);
  }
};

// ============================================================
// HÀM createProduct: Tạo sản phẩm mới.
// Endpoint: POST /api/products (yêu cầu auth).
// ============================================================
exports.createProduct = async (req, res, next) => {
  try {
    const { name, description, price, imageUrl, brand, category } = req.body;

    // Validate tối thiểu.
    if (!name || price === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Tên và giá là bắt buộc.',
      });
    }

    // Tạo sản phẩm. Mongoose sẽ validate theo Schema.
    const product = await Product.create({
      name,
      description,
      price,
      imageUrl,
      brand,
      category,
    });

    res.status(201).json({
      success: true,
      message: 'Tạo sản phẩm thành công.',
      data: { product },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM updateProduct: Cập nhật sản phẩm.
// Endpoint: PUT /api/products/:id (yêu cầu auth).
// ============================================================
exports.updateProduct = async (req, res, next) => {
  try {
    // findByIdAndUpdate(id, update, options):
    //   - new: true -> trả về document SAU khi update (không phải trước).
    //   - runValidators: true -> chạy lại Schema validation khi update.
    const product = await Product.findByIdAndUpdate(
      req.params.id,
      req.body,
      { new: true, runValidators: true }
    );

    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy sản phẩm.',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Cập nhật sản phẩm thành công.',
      data: { product },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM deleteProduct: Xóa sản phẩm.
// Endpoint: DELETE /api/products/:id (yêu cầu auth).
// ============================================================
exports.deleteProduct = async (req, res, next) => {
  try {
    const product = await Product.findByIdAndDelete(req.params.id);

    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy sản phẩm.',
      });
    }

    res.status(200).json({
      success: true,
      message: 'Xóa sản phẩm thành công.',
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getSampleProducts: Trả về danh sách 6 sản phẩm mẫu.
// Lưu ý: File này giữ danh sách mẫu đơn giản (laptop + phụ kiện).
// Để dữ liệu phong phú hơn, dùng file seed riêng (npm run seed).
// ============================================================
function getSampleProducts() {
  return [
    {
      name: 'Laptop Asus Vivobook 15',
      description: 'Laptop văn phòng 15.6 inch, CPU Intel Core i5-1235U, RAM 8GB, SSD 512GB. Màn hình Full HD, pin 8h.',
      price: 15990000,
      imageUrl: 'https://picsum.photos/seed/laptop1/600/400',
      brand: 'Asus',
      category: 'Laptop',
    },
    {
      name: 'Bàn phím cơ Logitech G Pro',
      description: 'Bàn phím cơ gaming không dây, switch GX Blue, đèn RGB. Kết nối Lightspeed wireless + Bluetooth.',
      price: 2490000,
      imageUrl: 'https://picsum.photos/seed/keyboard1/600/400',
      brand: 'Logitech',
      category: 'Bàn phím',
    },
    {
      name: 'Tai nghe HyperX Cloud II',
      description: 'Tai nghe gaming 7.1 surround, driver 53mm, micro khử ồn. Chụp tai memory foam.',
      price: 2390000,
      imageUrl: 'https://picsum.photos/seed/headphone1/600/400',
      brand: 'HyperX',
      category: 'Tai nghe',
    },
    {
      name: 'Sạc laptop Type-C 65W',
      description: 'Adapter sạc nhanh PD 65W, cổng USB-C, tương thích MacBook, Dell XPS, Lenovo ThinkPad.',
      price: 690000,
      imageUrl: 'https://picsum.photos/seed/charger1/600/400',
      brand: 'Anker',
      category: 'Sạc',
    },
    {
      name: 'RAM Kingston Fury 16GB DDR4',
      description: 'RAM desktop DDR4 3200MHz, kit 2x8GB, tản nhiệt nhôm. Tương thích Intel XMP.',
      price: 1290000,
      imageUrl: 'https://picsum.photos/seed/ram1/600/400',
      brand: 'Kingston',
      category: 'RAM',
    },
    {
      name: 'Bộ vệ sinh laptop 6 món',
      description: 'Bộ kit vệ sinh: bình xịt, khăn microfiber, que ngoáy, bàn chải mềm, gel dính bụi.',
      price: 99000,
      imageUrl: 'https://picsum.photos/seed/cleaner1/600/400',
      brand: 'OEM',
      category: 'Phụ kiện',
    },
  ];
}