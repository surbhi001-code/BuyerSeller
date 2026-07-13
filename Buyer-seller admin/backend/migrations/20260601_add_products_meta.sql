-- Migration: add meta JSON column to products for custom/dynamic fields
ALTER TABLE products
  ADD COLUMN meta JSON DEFAULT NULL;
