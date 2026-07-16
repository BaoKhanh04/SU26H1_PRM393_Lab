// ============================================================
// File: geminiService.js
// Mô tả: Service gọi Gemini API để hỗ trợ mua sắm thông minh.
//
// Flow:
//   1. Nhận câu hỏi user (ví dụ: "tư vấn laptop học tập, chơi game
//      dưới 20 triệu").
//   2. Gửi kèm danh sách sản phẩm (đã stringify) trong system prompt.
//   3. Gemini phân tích + trả về:
//        - tin nhắn tư vấn (text).
//        - danh sách product IDs gợi ý.
//   4. Parse response -> trả về cho Flutter.
//
// Models: thử lần lượt các model mới nhất có free tier.
//   Ưu tiên: gemini-2.5-flash (Google khuyến nghị free tier).
//            gemini-2.5-flash-lite (nhẹ, quota rộng hơn).
//            gemini-flash-latest (alias luôn trỏ tới bản mới nhất).
// ============================================================

const { GoogleGenerativeAI } = require('@google/generative-ai');

// Khởi tạo client Gemini với API key từ .env.
const genAI = new GoogleGenerativeAI(process.env.GEMINI_API_KEY);

// Danh sách model ưu tiên (sẽ thử lần lượt nếu model trước bị quota 0).
const MODEL_FALLBACKS = [
  'gemini-2.5-flash',
  'gemini-2.5-flash-lite',
  'gemini-flash-latest',
];

/**
 * Gọi Gemini với retry + fallback model.
 *
 * @param {string} userMessage - Câu hỏi / yêu cầu của user.
 * @param {string} systemInstruction - Prompt hệ thống.
 * @returns {Promise<{text: string, model: string}>}
 */
async function generateWithFallback(userMessage, systemInstruction) {
  let lastError;
  for (const modelName of MODEL_FALLBACKS) {
    try {
      console.log(`🤖 [Gemini] Thử model: ${modelName}`);
      const model = genAI.getGenerativeModel({
        model: modelName,
        systemInstruction,
      });
      const result = await model.generateContent(userMessage);
      const text = result.response.text().trim();
      console.log(`✅ [Gemini] Thành công với model: ${modelName}`);
      return { text, model: modelName };
    } catch (err) {
      lastError = err;
      const status = err.status || err.response?.status;
      const msg = err.message || '';
      // Nếu lỗi quota (429) hoặc model không tồn tại (404) -> thử model tiếp.
      if (status === 429 || status === 404 || /quota|not found|404/i.test(msg)) {
        console.warn(`⚠️  [Gemini] ${modelName} lỗi (${status}), thử model tiếp...`);
        continue;
      }
      // Lỗi khác (auth, network...) -> ném ra luôn.
      throw err;
    }
  }
  throw lastError;
}

/**
 * Gọi Gemini để tư vấn sản phẩm.
 *
 * @param {string} userMessage - Câu hỏi / yêu cầu của user.
 * @param {Array}  products    - Danh sách sản phẩm từ DB (đã parsed).
 * @returns {Promise<{reply: string, suggestedIds: string[], model: string}>}
 */
async function askGemini(userMessage, products) {
  // Serialize sản phẩm thành text gọn gàng để nhét vào prompt.
  const productList = products
    .map(
      (p, i) =>
        `${i + 1}. [ID:${p._id || p.id}] ${p.name} | Giá: ${p.price}đ` +
        ` | Hãng: ${p.brand} | Loại: ${p.category}` +
        ` | Còn hàng: ${p.inStock ? 'Có' : 'Không'}` +
        (p.salePrice ? ` | Giảm còn: ${p.salePrice}đ` : ''),
    )
    .join('\n');

  const systemInstruction = `
Bạn là trợ lý mua sắm thông minh của cửa hàng ShopEase.
Nhiệm vụ: phân tích câu hỏi của khách hàng và gợi ý sản phẩm phù hợp nhất từ danh sách bên dưới.

**QUAN TRỌNG - LUẬT PHẢI TUÂN THỦ:**
1. Trả lời bằng **tiếng Việt**, thân thiện, tự nhiên.
2. Phân tích nhu cầu của khách (học tập, chơi game, làm việc, v.v.).
3. So sánh ngắn gọn 2-3 sản phẩm phù hợp nhất, giải thích TẠI SAO nên chọn.
4. Sau phần tư vấn, bạn PHẢI trả về danh sách ID theo định dạng:
   SUGGESTED_PRODUCT_IDS: id1,id2,id3
   (mỗi ID nằm trong dấu ngoặc vuông [ID:...] ở danh sách sản phẩm phía trên).
   Nếu không có sản phẩm phù hợp, ghi: SUGGESTED_PRODUCT_IDS:
5. KHÔNG bịa đặt thông tin sản phẩm (giá, thông số) nếu không có trong danh sách.
6. Nếu cần hỏi thêm, trả lời lịch sự và hỏi chi tiết hơn.

DANH SÁCH SẢN PHẨM:
${productList}
`.trim();

  const { text: rawText, model } = await generateWithFallback(
    userMessage,
    systemInstruction,
  );

  // Parse SUGGESTED_PRODUCT_IDS từ response.
  const match = rawText.match(/SUGGESTED_PRODUCT_IDS:\s*(.*)/i);
  const suggestedIds = match
    ? match[1]
        .split(',')
        .map((id) => id.trim())
        .filter((id) => id.length > 0)
    : [];

  // Trả về phần reply không chứa dòng SUGGESTED_PRODUCT_IDS.
  const reply = rawText.replace(/SUGGESTED_PRODUCT_IDS:.*/i, '').trim();

  return { reply, suggestedIds, model };
}

module.exports = { askGemini };
