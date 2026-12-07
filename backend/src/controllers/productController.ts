import { Request, Response } from 'express';
import { db } from '../db';
import { products, orders } from '../db/schema';
import { eq, desc, sql } from 'drizzle-orm';
import { z } from 'zod';
import { uploadToCloudinary } from '../utils/uploadImage';
import { formatZodError } from '../utils/validation';

const productSchema = z.object({
  name: z.string().min(3, 'Nama produk minimal 3 karakter'),
  description: z.string().optional(),
  price: z.string().regex(/^\d+(\.\d{1,2})?$/, 'Format harga tidak valid'),
  stock: z.string().regex(/^\d+$/, 'Stok harus berupa angka'),
});

export const createProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const validatedData = productSchema.parse(req.body);
    const file = req.file;
    let imageUrl = null;

    if (file) {
      imageUrl = await uploadToCloudinary(file.buffer);
    }

    const newProduct = await db.insert(products).values({
      name: validatedData.name,
      description: validatedData.description,
      price: validatedData.price,
      stock: parseInt(validatedData.stock),
      imageUrl: imageUrl,
      createdBy: req.user!.id,
    });

    res.status(201).json({ success: true, message: 'Produk berhasil ditambahkan', data: { id: newProduct[0].insertId } });
  } catch (error: any) {
    if (error instanceof z.ZodError) {
      res.status(400).json({ success: false, message: 'Validasi gagal', errors: formatZodError(error) });
      return;
    }
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};

export const getAllProducts = async (req: Request, res: Response): Promise<void> => {
  try {
    const allProducts = await db.select().from(products);
    res.status(200).json({ success: true, message: 'Daftar produk berhasil diambil', data: allProducts });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};

export const getProductById = async (req: Request, res: Response): Promise<void> => {
  try {
    const id = parseInt(req.params.id as string);
    const product = await db.select().from(products).where(eq(products.id, id));
    
    if (product.length === 0) {
      res.status(404).json({ success: false, message: 'Produk tidak ditemukan' });
      return;
    }
    res.status(200).json({ success: true, message: 'Detail produk berhasil diambil', data: product[0] });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};

export const updateProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const id = parseInt(req.params.id as string);
    const validatedData = productSchema.parse(req.body);
    const file = req.file;
    let imageUrl = undefined;

    if (file) {
      imageUrl = await uploadToCloudinary(file.buffer);
    }

    const updated = await db.update(products).set({
      name: validatedData.name,
      description: validatedData.description,
      price: validatedData.price,
      stock: parseInt(validatedData.stock),
      ...(imageUrl && { imageUrl }), 
    }).where(eq(products.id, id));

    res.status(200).json({ success: true, message: 'Produk berhasil diperbarui' });
  } catch (error: any) {
    if (error instanceof z.ZodError) {
      res.status(400).json({ success: false, message: 'Validasi gagal', errors: formatZodError(error) });
      return;
    }
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};

export const deleteProduct = async (req: Request, res: Response): Promise<void> => {
  try {
    const id = parseInt(req.params.id as string);
    
    await db.delete(products).where(eq(products.id, id));
    res.status(200).json({ success: true, message: 'Produk berhasil dihapus' });
  } catch (error: any) {
    if (error.code === 'ER_ROW_IS_REFERENCED_2' || error.message.includes('foreign key constraint fails')) {
      res.status(400).json({ success: false, message: 'Produk tidak bisa dihapus karena sudah ada dalam riwayat pesanan Customer.' });
      return;
    }
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};

// Endpoint Rekomendasi Terlaris (Berbasis SQL Aggregation)
export const getRecommendations = async (req: Request, res: Response): Promise<void> => {
  try {
    const topProducts = await db.select({
      id: products.id,
      name: products.name,
      description: products.description,
      price: products.price,
      imageUrl: products.imageUrl,
      stock: products.stock,
      totalSold: sql<number>`COALESCE(SUM(${orders.quantity}), 0)`.as('total_sold')
    })
    .from(products)
    .leftJoin(orders, eq(products.id, orders.productId))
    .groupBy(products.id)
    .orderBy(desc(sql`total_sold`))
    .limit(3);

    res.status(200).json({ success: true, message: 'Rekomendasi berhasil diambil', data: topProducts });
  } catch (error: any) {
    res.status(500).json({ success: false, message: 'Terjadi kesalahan pada server', error: error.message });
  }
};