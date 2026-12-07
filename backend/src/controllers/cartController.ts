import { Request, Response } from 'express';
import { db } from '../db';
import { cartItems, products } from '../db/schema';
import { eq, and } from 'drizzle-orm';

export const addToCart = async (req: Request, res: Response): Promise<void> => {
  try {
    const { productId, quantity } = req.body;
    const userId = req.user!.id;

    // Cek apakah produk sudah ada di keranjang user
    const existing = await db.select().from(cartItems).where(
      and(eq(cartItems.userId, userId), eq(cartItems.productId, productId))
    );

    if (existing.length > 0) {
      // Jika ada, update jumlahnya
      await db.update(cartItems)
        .set({ quantity: existing[0].quantity + quantity })
        .where(eq(cartItems.id, existing[0].id));
    } else {
      // Jika belum, masukkan baru
      await db.insert(cartItems).values({ userId, productId, quantity });
    }

    res.status(200).json({ success: true, message: 'Produk ditambahkan ke keranjang' });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Gagal menambah ke keranjang', error: error.message });
  }
};

export const getCart = async (req: Request, res: Response): Promise<void> => {
  try {
    const userId = req.user!.id;
    
    // Join dengan tabel produk untuk mendapatkan detail harga & gambar
    const cart = await db.select({
      id: cartItems.id,
      productId: cartItems.productId,
      quantity: cartItems.quantity,
      name: products.name,
      price: products.price,
      imageUrl: products.imageUrl,
      stock: products.stock,
    })
    .from(cartItems)
    .leftJoin(products, eq(cartItems.productId, products.id))
    .where(eq(cartItems.userId, userId));

    res.status(200).json({ success: true, data: cart });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Gagal mengambil keranjang', error: error.message });
  }
};

export const removeFromCart = async (req: Request, res: Response): Promise<void> => {
  try {
    const id = parseInt(req.params.id as string);
    await db.delete(cartItems).where(eq(cartItems.id, id));
    res.status(200).json({ success: true, message: 'Item dihapus dari keranjang' });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Gagal menghapus item', error: error.message });
  }
};