-- ==========================================================
-- Smart Inventory & Stock Management Database (SQL Server)
-- Author: Batool Alqahtani
-- ==========================================================

CREATE DATABASE SmartInventoryDB;
GO
USE SmartInventoryDB;
GO

-- 1. جدول التصنيفات
CREATE TABLE Categories (
    CategoryID INT PRIMARY KEY IDENTITY(1,1),
    CategoryName NVARCHAR(100) NOT NULL UNIQUE
);

-- 2. جدول المنتجات (D1)
CREATE TABLE Products (
    ProductID INT PRIMARY KEY IDENTITY(1,1),
    SKU VARCHAR(30) NOT NULL UNIQUE,
    ProductName NVARCHAR(150) NOT NULL,
    CategoryID INT FOREIGN KEY REFERENCES Categories(CategoryID),
    CurrentQuantity INT NOT NULL DEFAULT 0 CHECK (CurrentQuantity >= 0),
    MinThreshold INT NOT NULL DEFAULT 5 CHECK (MinThreshold >= 1),
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- 3. جدول سجل حركة المخزون (D2)
CREATE TABLE InventoryLogs (
    LogID INT PRIMARY KEY IDENTITY(1,1),
    ProductID INT FOREIGN KEY REFERENCES Products(ProductID),
    ChangeType VARCHAR(20) CHECK (ChangeType IN ('IN', 'OUT', 'ADJUSTMENT')),
    QuantityChanged INT NOT NULL,
    Notes NVARCHAR(255),
    LoggedAt DATETIME DEFAULT GETDATE()
);

-- بيانات تجريبية
INSERT INTO Categories (CategoryName) VALUES (N'إلكترونيات'), (N'ملحقات حاسب'), (N'شبكات');

INSERT INTO Products (SKU, ProductName, CategoryID, CurrentQuantity, MinThreshold)
VALUES 
('PRD-101', N'شاشة Dell 27 بوصة 4K', 1, 18, 5),
('PRD-102', N'لوحة مفاتيح ميكانيكية', 2, 4, 6),
('PRD-103', N'راوتر Wi-Fi 6 عالي السرعة', 3, 0, 3);

-- استعلام عرض المنتجات ذات المخزون المنخفض أو المنتهي
SELECT 
    SKU,
    ProductName,
    CurrentQuantity,
    MinThreshold,
    CASE 
        WHEN CurrentQuantity = 0 THEN N'نفدت الكمية'
        WHEN CurrentQuantity <= MinThreshold THEN N'مخزون منخفض'
        ELSE N'متوفر'
    END AS StockStatus
FROM Products
WHERE CurrentQuantity <= MinThreshold;
