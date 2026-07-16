// ============================================================
// File: aiController.js
// Mô tả: Controller xử lý AI Shopping Assistant.
//
// POST /api/ai/ask
//   Body: { message: string }
//   Response: { success, data: { reply, suggestedProducts } }
// ============================================================

const Product = require('../models/Product');
const { askGemini } = require('../services/geminiService');

const askAI = async (req, res) => {
  try {
    const { message } = req.body;

    if (!message || typeof message !== 'string' || message.trim().length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập câu hỏi.',
      });
    }

    // Lấy toàn bộ sản phẩm từ DB làm ngữ cảnh cho AI.
    const products = await Product.find({}).lean();

    if (products.length === 0) {
      return res.status(200).json({
        success: true,
        data: {
          reply:
            'Hiện tại cửa hàng chưa có sản phẩm nào. Vui lòng quay lại sau nhé!',
          suggestedProducts: [],
        },
      });
    }

    const { reply, suggestedIds } = await askGemini(message.trim(), products);

    // Map các ID gợi ý thành object product đầy đủ.
    const suggestedProducts = suggestedIds.length > 0
      ? products
          .filter((p) => {
            const id = (p._id || p.id).toString();
            return suggestedIds.includes(id);
          })
          .slice(0, 5) // tối đa 5 sản phẩm gợi ý
          .map((p) => ({
            _id: p._id || p.id,
            name: p.name,
            price: p.price,
            imageUrl: p.imageUrl,
            brand: p.brand,
            category: p.category,
            inStock: p.inStock,
            salePrice: p.salePrice,
            rating: p.rating,
          }))
      : [];

    return res.status(200).json({
      success: true,
      data: { reply, suggestedProducts },
    });
  } catch (error) {
    console.error('❌ [AI Controller] askAI error:', error.message);
    return res.status(500).json({
      success: false,
      message:
        'AI đang bận hoặc key Gemini đã hết quota. '
        + 'Vui lòng thử lại sau hoặc kiểm tra GEMINI_API_KEY trong .env. '
        + '(' + (error.message || error.toString()).slice(0, 200) + ')',
    });
  }
};

module.exports = { askAI };
