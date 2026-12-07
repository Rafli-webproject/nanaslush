import { Router } from 'express';
import { addToCart, getCart, removeFromCart } from '../controllers/cartController';
import { verifyToken } from '../middlewares/authMiddleware';

const router = Router();
router.use(verifyToken);

router.post('/', addToCart);
router.get('/', getCart);
router.delete('/:id', removeFromCart);

export default router;