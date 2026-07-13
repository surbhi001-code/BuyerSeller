import { Router } from 'express';
import { getProducts, getProduct, postProduct, putProduct, uploadMiddleware } from './products.controller.js';

const router = Router();

// GET /api/products?subcategoryId=mobile&categoryId=electronics&sellerId=1&search=...&status=active
router.get('/', getProducts);

// GET /api/products/:id
router.get('/:id', getProduct);

// POST /api/products  (multipart/form-data with optional photos[])
router.post('/', uploadMiddleware, postProduct);

// PUT /api/products/:id  (multipart/form-data with optional photos[])
router.put('/:id', uploadMiddleware, putProduct);

export default router;
