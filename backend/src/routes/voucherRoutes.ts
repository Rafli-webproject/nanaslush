import { Router } from 'express';
import { checkVoucher } from '../controllers/voucherController';
import { verifyToken } from '../middlewares/authMiddleware';

const router = Router();
router.get('/:code', verifyToken, checkVoucher);
export default router;