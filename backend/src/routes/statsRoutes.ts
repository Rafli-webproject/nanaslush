import { Router } from 'express';
import { getAdminStats, getChartData } from '../controllers/statsController';
import { verifyToken, authorizeRole } from '../middlewares/authMiddleware';

const router = Router();

router.get('/', verifyToken, authorizeRole(['admin']), getAdminStats);
router.get('/chart', verifyToken, authorizeRole(['admin']), getChartData);

export default router;