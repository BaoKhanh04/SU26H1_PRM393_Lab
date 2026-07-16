// ============================================================
// File: aiRoutes.js
// Mô tả: Route cho AI Shopping Assistant.
//
// POST /api/ai/ask - Gửi câu hỏi, nhận tư vấn + sản phẩm gợi ý.
// ============================================================

const express = require('express');
const router = express.Router();
const { askAI } = require('../controllers/aiController');

// Không cần protect vì AI assistant là tính năng công khai (xem sản phẩm).
router.post('/ask', askAI);

module.exports = router;
