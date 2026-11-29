USE [master]
GO
/****** Objeto: Database [ALCOHONTROLv0] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
CREATE DATABASE [ALCOHONTROLv0]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'ALCOHONTROLv0', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.ISOF26\MSSQL\DATA\ALCOHONTROLv0.mdf' , SIZE = 8192KB , MAXSIZE = UNLIMITED, FILEGROWTH = 65536KB )
 LOG ON 
( NAME = N'ALCOHONTROLv0_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.ISOF26\MSSQL\DATA\ALCOHONTROLv0_log.ldf' , SIZE = 8192KB , MAXSIZE = 2048GB , FILEGROWTH = 65536KB )
 WITH CATALOG_COLLATION = DATABASE_DEFAULT, LEDGER = OFF
GO
ALTER DATABASE [ALCOHONTROLv0] SET COMPATIBILITY_LEVEL = 160
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [ALCOHONTROLv0].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [ALCOHONTROLv0] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ARITHABORT OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET AUTO_CLOSE OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [ALCOHONTROLv0] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [ALCOHONTROLv0] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET  DISABLE_BROKER 
GO
ALTER DATABASE [ALCOHONTROLv0] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [ALCOHONTROLv0] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET RECOVERY SIMPLE 
GO
ALTER DATABASE [ALCOHONTROLv0] SET  MULTI_USER 
GO
ALTER DATABASE [ALCOHONTROLv0] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [ALCOHONTROLv0] SET DB_CHAINING OFF 
GO
ALTER DATABASE [ALCOHONTROLv0] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [ALCOHONTROLv0] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [ALCOHONTROLv0] SET DELAYED_DURABILITY = DISABLED 
GO
ALTER DATABASE [ALCOHONTROLv0] SET ACCELERATED_DATABASE_RECOVERY = OFF  
GO
ALTER DATABASE [ALCOHONTROLv0] SET QUERY_STORE = ON
GO
ALTER DATABASE [ALCOHONTROLv0] SET QUERY_STORE (OPERATION_MODE = READ_WRITE, CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30), DATA_FLUSH_INTERVAL_SECONDS = 900, INTERVAL_LENGTH_MINUTES = 60, MAX_STORAGE_SIZE_MB = 1000, QUERY_CAPTURE_MODE = AUTO, SIZE_BASED_CLEANUP_MODE = AUTO, MAX_PLANS_PER_QUERY = 200, WAIT_STATS_CAPTURE_MODE = ON)
GO
USE [ALCOHONTROLv0]
GO
/****** Objeto: UserDefinedFunction [dbo].[FN_EstadoStock] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================
-- PASO 4B: FUNCIONES (5)
-- ============================================================================

CREATE   FUNCTION [dbo].[FN_EstadoStock] (@Existencias INT)
RETURNS VARCHAR(15)
AS
BEGIN
    IF @Existencias <= 0
        RETURN 'Agotado';
    IF @Existencias <= 30
        RETURN 'Stock bajo';
    RETURN 'Disponible';
END;
GO
/****** Objeto: UserDefinedFunction [dbo].[FN_TotalVenta] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[FN_TotalVenta] (@IdVenta INT)
RETURNS DECIMAL(10, 2)
AS
BEGIN
    DECLARE @Total DECIMAL(10, 2);

    SELECT @Total = ISNULL(SUM(Cantidad * PrecioUnitario), 0)
    FROM dbo.DetalleVenta
    WHERE IdVenta = @IdVenta;

    RETURN ISNULL(@Total, 0);
END;
GO
/****** Objeto: UserDefinedFunction [dbo].[FN_ValorInventarioTotal] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[FN_ValorInventarioTotal] ()
RETURNS DECIMAL(12, 2)
AS
BEGIN
    DECLARE @Total DECIMAL(12, 2);

    SELECT @Total = ISNULL(SUM(Precio * Existencias), 0)
    FROM dbo.Productos;

    RETURN ISNULL(@Total, 0);
END;
GO
/****** Objeto: Table [dbo].[Categorias] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Categorias](
	[IdCategorias] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Categorias] PRIMARY KEY CLUSTERED 
(
	[IdCategorias] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Proveedores] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Proveedores](
	[IdProveedor] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](30) NOT NULL,
	[Telefono] [varchar](15) NULL,
 CONSTRAINT [PK_Proveedores] PRIMARY KEY CLUSTERED 
(
	[IdProveedor] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Productos] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Productos](
	[IdProducto] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](30) NOT NULL,
	[IdCategorias] [int] NOT NULL,
	[Precio] [decimal](10, 2) NOT NULL,
	[Existencias] [int] NOT NULL,
	[IdProveedor] [int] NOT NULL,
 CONSTRAINT [PK_Productos] PRIMARY KEY CLUSTERED 
(
	[IdProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: View [dbo].[Vista_Reporte_Productos] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- ============================================================================
-- PASO 4A: VISTAS (5)
-- ============================================================================

CREATE   VIEW [dbo].[Vista_Reporte_Productos]
AS
SELECT
    P.IdProducto,
    P.Nombre AS Producto,
    C.Nombre AS Categoria,
    PR.Nombre AS Proveedor,
    P.Precio,
    P.Existencias,
    (P.Precio * P.Existencias) AS ValorTotalInventario
FROM dbo.Productos P
INNER JOIN dbo.Categorias C ON P.IdCategorias = C.IdCategorias
INNER JOIN dbo.Proveedores PR ON P.IdProveedor = PR.IdProveedor;
GO
/****** Objeto: Table [dbo].[Empleados] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Empleados](
	[IdEmpleado] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](100) NOT NULL,
	[Puesto] [varchar](30) NOT NULL,
	[Telefono] [varchar](15) NULL,
 CONSTRAINT [PK_Empleados] PRIMARY KEY CLUSTERED 
(
	[IdEmpleado] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[Ventas] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Ventas](
	[IdVenta] [int] IDENTITY(1,1) NOT NULL,
	[FechaVenta] [date] NOT NULL,
	[IdEmpleado] [int] NOT NULL,
 CONSTRAINT [PK_Ventas] PRIMARY KEY CLUSTERED 
(
	[IdVenta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: Table [dbo].[DetalleVenta] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[DetalleVenta](
	[IdDetalle] [int] IDENTITY(1,1) NOT NULL,
	[IdVenta] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL,
	[PrecioUnitario] [decimal](10, 2) NOT NULL,
 CONSTRAINT [PK_DetalleVenta] PRIMARY KEY CLUSTERED 
(
	[IdDetalle] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Objeto: View [dbo].[Vista_Reporte_Ventas] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[Vista_Reporte_Ventas]
AS
SELECT
    V.IdVenta,
    V.FechaVenta,
    E.Nombre AS Empleado,
    ISNULL(SUM(DV.Cantidad), 0) AS TotalArticulosVendidos,
    ISNULL(SUM(DV.Cantidad * DV.PrecioUnitario), 0) AS TotalVenta
FROM dbo.Ventas V
INNER JOIN dbo.Empleados E ON V.IdEmpleado = E.IdEmpleado
LEFT JOIN dbo.DetalleVenta DV ON V.IdVenta = DV.IdVenta
GROUP BY V.IdVenta, V.FechaVenta, E.Nombre;
GO
/****** Objeto: View [dbo].[Vista_Reporte_DetalleVenta] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[Vista_Reporte_DetalleVenta]
AS
SELECT
    DV.IdDetalle,
    DV.IdVenta,
    V.FechaVenta,
    P.Nombre AS Producto,
    DV.Cantidad,
    DV.PrecioUnitario,
    (DV.Cantidad * DV.PrecioUnitario) AS Subtotal
FROM dbo.DetalleVenta DV
INNER JOIN dbo.Ventas V ON DV.IdVenta = V.IdVenta
INNER JOIN dbo.Productos P ON DV.IdProducto = P.IdProducto;
GO
/****** Objeto: View [dbo].[Vista_Productos_StockBajo] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[Vista_Productos_StockBajo]
AS
SELECT
    P.IdProducto,
    P.Nombre AS Producto,
    C.Nombre AS Categoria,
    PR.Nombre AS Proveedor,
    PR.Telefono AS TelefonoProveedor,
    P.Precio,
    P.Existencias
FROM dbo.Productos P
INNER JOIN dbo.Categorias C ON P.IdCategorias = C.IdCategorias
INNER JOIN dbo.Proveedores PR ON P.IdProveedor = PR.IdProveedor
WHERE P.Existencias <= 30;
GO
/****** Objeto: View [dbo].[Vista_Ventas_Por_Empleado] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   VIEW [dbo].[Vista_Ventas_Por_Empleado]
AS
SELECT
    E.IdEmpleado,
    E.Nombre AS Empleado,
    E.Puesto,
    COUNT(DISTINCT V.IdVenta) AS TotalVentas,
    ISNULL(SUM(DV.Cantidad), 0) AS TotalArticulosVendidos,
    ISNULL(SUM(DV.Cantidad * DV.PrecioUnitario), 0) AS MontoTotalVendido
FROM dbo.Empleados E
LEFT JOIN dbo.Ventas V ON E.IdEmpleado = V.IdEmpleado
LEFT JOIN dbo.DetalleVenta DV ON V.IdVenta = DV.IdVenta
GROUP BY E.IdEmpleado, E.Nombre, E.Puesto;
GO
/****** Objeto: UserDefinedFunction [dbo].[FN_CorteVentasPorRango] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[FN_CorteVentasPorRango] (
    @Desde DATE,
    @Hasta DATE
)
RETURNS TABLE
AS
RETURN (
    SELECT
        VR.IdVenta,
        VR.FechaVenta,
        V.IdEmpleado,
        VR.Empleado,
        VR.TotalArticulosVendidos,
        VR.TotalVenta
    FROM dbo.Vista_Reporte_Ventas VR
    INNER JOIN dbo.Ventas V ON VR.IdVenta = V.IdVenta
    WHERE VR.FechaVenta >= @Desde
      AND VR.FechaVenta <= @Hasta
);
GO
/****** Objeto: UserDefinedFunction [dbo].[FN_RendimientoEmpleadosPorRango] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   FUNCTION [dbo].[FN_RendimientoEmpleadosPorRango] (
    @Desde DATE,
    @Hasta DATE
)
RETURNS TABLE
AS
RETURN (
    SELECT
        E.IdEmpleado,
        E.Nombre AS Empleado,
        E.Puesto,
        COUNT(DISTINCT V.IdVenta) AS TotalVentas,
        ISNULL(SUM(DV.Cantidad), 0) AS TotalArticulosVendidos,
        ISNULL(SUM(DV.Cantidad * DV.PrecioUnitario), 0) AS MontoTotalVendido
    FROM dbo.Ventas V
    INNER JOIN dbo.Empleados E ON V.IdEmpleado = E.IdEmpleado
    LEFT JOIN dbo.DetalleVenta DV ON V.IdVenta = DV.IdVenta
    WHERE V.FechaVenta >= @Desde
      AND V.FechaVenta <= @Hasta
    GROUP BY E.IdEmpleado, E.Nombre, E.Puesto
);
GO
SET IDENTITY_INSERT [dbo].[Categorias] ON 

INSERT [dbo].[Categorias] ([IdCategorias], [Nombre]) VALUES (1, N'Cervezas')
INSERT [dbo].[Categorias] ([IdCategorias], [Nombre]) VALUES (2, N'Sabritas')
INSERT [dbo].[Categorias] ([IdCategorias], [Nombre]) VALUES (3, N'Cigarros')
SET IDENTITY_INSERT [dbo].[Categorias] OFF
GO
SET IDENTITY_INSERT [dbo].[DetalleVenta] ON 

INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (1, 1, 1, 6, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (2, 1, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (3, 2, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (4, 2, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (5, 3, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (6, 3, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (7, 4, 2, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (8, 5, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (9, 5, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (10, 6, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (11, 6, 1, 2, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (12, 7, 3, 12, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (13, 7, 5, 3, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (14, 8, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (15, 9, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (16, 9, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (17, 9, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (18, 10, 1, 12, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (19, 10, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (20, 11, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (21, 11, 8, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (22, 12, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (23, 12, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (24, 13, 2, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (25, 13, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (26, 14, 3, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (27, 15, 1, 4, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (28, 15, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (29, 16, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (30, 16, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (31, 17, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (32, 17, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (33, 17, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (34, 18, 2, 12, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (35, 19, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (36, 19, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (37, 20, 1, 6, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (38, 20, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (39, 21, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (40, 22, 5, 4, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (41, 22, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (42, 23, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (43, 23, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (44, 24, 3, 8, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (45, 24, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (46, 25, 1, 24, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (47, 26, 4, 5, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (48, 26, 6, 3, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (49, 27, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (50, 28, 2, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (51, 28, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (52, 29, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (53, 29, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (54, 30, 1, 6, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (55, 30, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (56, 30, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (57, 31, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (58, 31, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (59, 32, 2, 8, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (60, 32, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (61, 33, 3, 12, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (62, 34, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (63, 34, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (64, 35, 1, 6, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (65, 35, 2, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (66, 36, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (67, 36, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (68, 37, 5, 3, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (69, 37, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (70, 38, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (71, 39, 3, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (72, 39, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (73, 40, 1, 12, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (74, 40, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (75, 41, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (76, 41, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (77, 42, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (78, 42, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (79, 43, 8, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (80, 44, 3, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (81, 44, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (82, 45, 1, 18, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (83, 46, 2, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (84, 46, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (85, 47, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (86, 47, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (87, 48, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (88, 48, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (89, 48, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (90, 49, 3, 12, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (91, 49, 1, 6, CAST(18.33 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (92, 50, 2, 12, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (93, 50, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (94, 50, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (95, 51, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (96, 51, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (97, 51, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (98, 52, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (99, 52, 5, 2, CAST(25.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (100, 53, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (101, 53, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (102, 54, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (103, 54, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (104, 54, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (105, 55, 11, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (106, 55, 12, 1, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (107, 56, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (108, 56, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (109, 57, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (110, 57, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (111, 57, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (112, 58, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (113, 58, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (114, 59, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (115, 59, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (116, 60, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (117, 60, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (118, 60, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (119, 61, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (120, 61, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (121, 62, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (122, 62, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (123, 63, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (124, 63, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (125, 63, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (126, 64, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (127, 64, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (128, 65, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (129, 65, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (130, 66, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (131, 66, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (132, 66, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (133, 67, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (134, 67, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (135, 68, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (136, 68, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (137, 69, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (138, 69, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (139, 69, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (140, 70, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (141, 70, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (142, 71, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (143, 71, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (144, 72, 12, 1, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (145, 72, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (146, 72, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (147, 73, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (148, 73, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (149, 74, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (150, 74, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (151, 75, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (152, 75, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (153, 75, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (154, 76, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (155, 76, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (156, 77, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (157, 77, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (158, 78, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (159, 78, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (160, 78, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (161, 79, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (162, 79, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (163, 80, 12, 1, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (164, 80, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (165, 81, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (166, 81, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (167, 81, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (168, 82, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (169, 82, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (170, 83, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (171, 83, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (172, 84, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (173, 84, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (174, 84, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (175, 85, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (176, 85, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (177, 86, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (178, 86, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (179, 87, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (180, 87, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (181, 87, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (182, 88, 12, 1, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (183, 88, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (184, 89, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (185, 89, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (186, 90, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (187, 90, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (188, 90, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (189, 91, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (190, 91, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (191, 92, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (192, 92, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (193, 93, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (194, 93, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (195, 93, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (196, 94, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (197, 94, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (198, 95, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (199, 95, 10, 1, CAST(115.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (200, 96, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (201, 96, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (202, 96, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (203, 97, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (204, 97, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (205, 98, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (206, 98, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (207, 99, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (208, 99, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (209, 99, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (210, 100, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (211, 100, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (212, 101, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (213, 101, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (214, 102, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (215, 102, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (216, 102, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (217, 103, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (218, 103, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (219, 104, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (220, 104, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (221, 105, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (222, 105, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (223, 105, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (224, 106, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (225, 106, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (226, 107, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (227, 107, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (228, 108, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (229, 108, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (230, 108, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (231, 109, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (232, 109, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (233, 110, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (234, 110, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (235, 111, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (236, 111, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (237, 111, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (238, 112, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (239, 112, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (240, 113, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (241, 113, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (242, 114, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (243, 114, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (244, 114, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (245, 115, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (246, 115, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (247, 116, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (248, 116, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (249, 117, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (250, 117, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (251, 117, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (252, 118, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (253, 118, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (254, 119, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (255, 119, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (256, 120, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (257, 120, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (258, 120, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (259, 121, 13, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (260, 121, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (261, 122, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (262, 122, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (263, 123, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (264, 123, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (265, 123, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (266, 124, 1, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (267, 124, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (268, 125, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (269, 125, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (270, 126, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (271, 126, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (272, 126, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (273, 127, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (274, 127, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (275, 128, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (276, 128, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (277, 129, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (278, 129, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (279, 129, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (280, 130, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (281, 130, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (282, 131, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (283, 131, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (284, 132, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (285, 132, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (286, 132, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (287, 133, 3, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (288, 133, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (289, 134, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (290, 134, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (291, 135, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (292, 135, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (293, 135, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (294, 136, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (295, 136, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (296, 137, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (297, 137, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (298, 138, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (299, 138, 15, 2, CAST(22.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (300, 138, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (301, 139, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (302, 139, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (303, 140, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (304, 140, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (305, 141, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (306, 141, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (307, 141, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (308, 142, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (309, 142, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (310, 143, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (311, 143, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (312, 144, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (313, 144, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (314, 144, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (315, 145, 12, 2, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (316, 145, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (317, 146, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (318, 146, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (319, 147, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (320, 147, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (321, 147, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (322, 148, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (323, 148, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (324, 149, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (325, 149, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (326, 150, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (327, 150, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (328, 150, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (329, 151, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (330, 151, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (331, 152, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (332, 152, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (333, 153, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (334, 153, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (335, 153, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (336, 154, 14, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (337, 154, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (338, 155, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (339, 155, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (340, 156, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (341, 156, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (342, 156, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (343, 157, 2, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (344, 157, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (345, 158, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (346, 158, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (347, 159, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (348, 159, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (349, 159, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (350, 160, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (351, 160, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (352, 161, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (353, 161, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (354, 162, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (355, 162, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (356, 162, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (357, 163, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (358, 163, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (359, 164, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (360, 164, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (361, 165, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (362, 165, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (363, 165, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (364, 166, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (365, 166, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (366, 167, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (367, 167, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (368, 168, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (369, 168, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (370, 168, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (371, 169, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (372, 169, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (373, 170, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (374, 170, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (375, 171, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (376, 171, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (377, 171, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (378, 172, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (379, 172, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (380, 173, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (381, 173, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (382, 174, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (383, 174, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (384, 174, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (385, 175, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (386, 175, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (387, 176, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (388, 176, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (389, 177, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (390, 177, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (391, 177, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (392, 178, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (393, 178, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (394, 179, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (395, 179, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (396, 180, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (397, 180, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (398, 180, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (399, 181, 1, 2, CAST(20.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (400, 181, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (401, 182, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (402, 182, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (403, 183, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (404, 183, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (405, 183, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (406, 184, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (407, 184, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (408, 185, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (409, 185, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (410, 186, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (411, 186, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (412, 186, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (413, 187, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (414, 187, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (415, 188, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (416, 188, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (417, 189, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (418, 189, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (419, 189, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (420, 190, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (421, 190, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (422, 191, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (423, 191, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (424, 192, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (425, 192, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (426, 192, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (427, 193, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (428, 193, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (429, 194, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (430, 194, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (431, 195, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (432, 195, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (433, 195, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (434, 196, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (435, 196, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (436, 197, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (437, 197, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (438, 198, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (439, 198, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (440, 198, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (441, 199, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (442, 199, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (443, 200, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (444, 200, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (445, 201, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (446, 201, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (447, 201, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (448, 202, 4, 3, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (449, 202, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (450, 203, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (451, 203, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (452, 204, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (453, 204, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (454, 204, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (455, 205, 11, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (456, 205, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (457, 206, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (458, 206, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (459, 207, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (460, 207, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (461, 207, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (462, 208, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (463, 208, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (464, 209, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (465, 209, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (466, 210, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (467, 210, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (468, 210, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (469, 211, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (470, 211, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (471, 212, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (472, 212, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (473, 213, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (474, 213, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (475, 213, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (476, 214, 13, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (477, 214, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (478, 215, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (479, 215, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (480, 216, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (481, 216, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (482, 216, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (483, 217, 1, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (484, 217, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (485, 218, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (486, 218, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (487, 219, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (488, 219, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (489, 219, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (490, 220, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (491, 220, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (492, 221, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (493, 221, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (494, 222, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (495, 222, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (496, 222, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (497, 223, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (498, 223, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (499, 224, 17, 1, CAST(25.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (500, 224, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (501, 225, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (502, 225, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (503, 225, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (504, 226, 3, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (505, 226, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (506, 227, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (507, 227, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (508, 228, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (509, 228, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (510, 228, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (511, 229, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (512, 229, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (513, 230, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (514, 230, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (515, 231, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (516, 231, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (517, 231, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (518, 232, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (519, 232, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (520, 233, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (521, 233, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (522, 234, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (523, 234, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (524, 234, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (525, 235, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (526, 235, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (527, 236, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (528, 236, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (529, 237, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (530, 237, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (531, 237, 11, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (532, 238, 12, 3, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (533, 238, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (534, 239, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (535, 239, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (536, 240, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (537, 240, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (538, 240, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (539, 241, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (540, 241, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (541, 242, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (542, 242, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (543, 243, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (544, 243, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (545, 243, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (546, 244, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (547, 244, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (548, 245, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (549, 245, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (550, 246, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (551, 246, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (552, 246, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (553, 247, 14, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (554, 247, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (555, 248, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (556, 248, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (557, 249, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (558, 249, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (559, 249, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (560, 250, 2, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (561, 250, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (562, 251, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (563, 251, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (564, 252, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (565, 252, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (566, 252, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (567, 253, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (568, 253, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (569, 254, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (570, 254, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (571, 255, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (572, 255, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (573, 255, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (574, 256, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (575, 256, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (576, 257, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (577, 257, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (578, 258, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (579, 258, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (580, 258, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (581, 259, 4, 4, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (582, 259, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (583, 260, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (584, 260, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (585, 261, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (586, 261, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (587, 261, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (588, 262, 11, 3, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (589, 262, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (590, 263, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (591, 263, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (592, 264, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (593, 264, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (594, 264, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (595, 265, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (596, 265, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (597, 266, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (598, 266, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (599, 267, 3, 4, CAST(20.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (600, 267, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (601, 267, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (602, 268, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (603, 268, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (604, 269, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (605, 269, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (606, 270, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (607, 270, 11, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (608, 270, 12, 1, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (609, 271, 13, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (610, 271, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (611, 272, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (612, 272, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (613, 273, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (614, 273, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (615, 273, 19, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (616, 274, 1, 3, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (617, 274, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (618, 275, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (619, 275, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (620, 276, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (621, 276, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (622, 276, 7, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (623, 277, 8, 2, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (624, 277, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (625, 278, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (626, 278, 11, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (627, 279, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (628, 279, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (629, 279, 14, 2, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (630, 280, 15, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (631, 280, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (632, 281, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (633, 281, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (634, 282, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (635, 282, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (636, 282, 2, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (637, 283, 3, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (638, 283, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (639, 284, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (640, 284, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (641, 285, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (642, 285, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (643, 285, 9, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (644, 286, 10, 1, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (645, 286, 11, 4, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (646, 287, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (647, 287, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (648, 288, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (649, 288, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (650, 288, 16, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (651, 289, 17, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (652, 289, 18, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (653, 290, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (654, 290, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (655, 291, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (656, 291, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (657, 291, 4, 2, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (658, 292, 5, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (659, 292, 6, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (660, 293, 7, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (661, 293, 8, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (662, 294, 9, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (663, 294, 10, 2, CAST(115.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (664, 294, 11, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (665, 295, 12, 4, CAST(15.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (666, 295, 13, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (667, 296, 14, 1, CAST(17.50 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (668, 296, 15, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (669, 297, 16, 2, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (670, 297, 17, 1, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (671, 297, 18, 2, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (672, 298, 19, 1, CAST(100.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (673, 298, 1, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (674, 299, 2, 4, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (675, 299, 3, 1, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (676, 300, 4, 1, CAST(50.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (677, 300, 5, 2, CAST(25.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (678, 300, 6, 1, CAST(22.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (681, 302, 3, 6, CAST(20.00 AS Decimal(10, 2)))
INSERT [dbo].[DetalleVenta] ([IdDetalle], [IdVenta], [IdProducto], [Cantidad], [PrecioUnitario]) VALUES (682, 302, 12, 1, CAST(15.00 AS Decimal(10, 2)))
SET IDENTITY_INSERT [dbo].[DetalleVenta] OFF
GO
SET IDENTITY_INSERT [dbo].[Empleados] ON 

INSERT [dbo].[Empleados] ([IdEmpleado], [Nombre], [Puesto], [Telefono]) VALUES (1, N'Jose Andres', N'Admin', N'6671234567')
INSERT [dbo].[Empleados] ([IdEmpleado], [Nombre], [Puesto], [Telefono]) VALUES (2, N'Edu Ibarra', N'Cajero', N'6679876543')
SET IDENTITY_INSERT [dbo].[Empleados] OFF
GO
SET IDENTITY_INSERT [dbo].[Productos] ON 

INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (1, N'Pacifico Suave', 1, CAST(20.00 AS Decimal(10, 2)), 240, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (2, N'Michelob Ultra', 1, CAST(20.00 AS Decimal(10, 2)), 240, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (3, N'Modelo Especial', 1, CAST(20.00 AS Decimal(10, 2)), 174, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (4, N'Pacifico Clara', 1, CAST(50.00 AS Decimal(10, 2)), 96, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (5, N'Takis Fuego', 2, CAST(25.00 AS Decimal(10, 2)), 30, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (6, N'Chips Fuego', 2, CAST(22.00 AS Decimal(10, 2)), 40, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (7, N'Big Max', 2, CAST(25.00 AS Decimal(10, 2)), 20, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (8, N'Runners', 2, CAST(20.00 AS Decimal(10, 2)), 30, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (9, N'Marlboro Tokyo', 3, CAST(100.00 AS Decimal(10, 2)), 30, 3)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (10, N'Marlboro Sandia', 3, CAST(115.00 AS Decimal(10, 2)), 40, 3)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (11, N'Pacifico Light', 1, CAST(17.50 AS Decimal(10, 2)), 96, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (12, N'Bud Light', 1, CAST(15.00 AS Decimal(10, 2)), 71, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (13, N'Corona Light', 1, CAST(17.50 AS Decimal(10, 2)), 72, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (14, N'Corona Extra', 1, CAST(17.50 AS Decimal(10, 2)), 96, 1)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (15, N'Chips Jalapeño', 2, CAST(22.00 AS Decimal(10, 2)), 30, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (16, N'Chips Sal', 2, CAST(22.00 AS Decimal(10, 2)), 15, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (17, N'Takis Original', 2, CAST(25.00 AS Decimal(10, 2)), 30, 2)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (18, N'Marlboro Artic Fusion', 3, CAST(100.00 AS Decimal(10, 2)), 10, 3)
INSERT [dbo].[Productos] ([IdProducto], [Nombre], [IdCategorias], [Precio], [Existencias], [IdProveedor]) VALUES (19, N'Marlboro Blossom Mist', 3, CAST(100.00 AS Decimal(10, 2)), 10, 3)
SET IDENTITY_INSERT [dbo].[Productos] OFF
GO
SET IDENTITY_INSERT [dbo].[Proveedores] ON 

INSERT [dbo].[Proveedores] ([IdProveedor], [Nombre], [Telefono]) VALUES (1, N'Grupo Modelo', N'1234567890')
INSERT [dbo].[Proveedores] ([IdProveedor], [Nombre], [Telefono]) VALUES (2, N'Barcel', N'1234567890')
INSERT [dbo].[Proveedores] ([IdProveedor], [Nombre], [Telefono]) VALUES (3, N'Marlboro', N'1234567890')
SET IDENTITY_INSERT [dbo].[Proveedores] OFF
GO
SET IDENTITY_INSERT [dbo].[Ventas] ON 

INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (1, CAST(N'2026-09-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (2, CAST(N'2026-09-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (3, CAST(N'2026-09-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (4, CAST(N'2026-09-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (5, CAST(N'2026-09-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (6, CAST(N'2026-09-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (7, CAST(N'2026-09-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (8, CAST(N'2026-09-03' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (9, CAST(N'2026-09-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (10, CAST(N'2026-09-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (11, CAST(N'2026-09-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (12, CAST(N'2026-09-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (13, CAST(N'2026-09-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (14, CAST(N'2026-09-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (15, CAST(N'2026-09-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (16, CAST(N'2026-09-06' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (17, CAST(N'2026-09-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (18, CAST(N'2026-09-06' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (19, CAST(N'2026-09-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (20, CAST(N'2026-09-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (21, CAST(N'2026-09-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (22, CAST(N'2026-09-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (23, CAST(N'2026-09-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (24, CAST(N'2026-09-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (25, CAST(N'2026-09-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (26, CAST(N'2026-09-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (27, CAST(N'2026-09-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (28, CAST(N'2026-09-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (29, CAST(N'2026-09-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (30, CAST(N'2026-09-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (31, CAST(N'2026-09-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (32, CAST(N'2026-09-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (33, CAST(N'2026-09-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (34, CAST(N'2026-09-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (35, CAST(N'2026-09-12' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (36, CAST(N'2026-09-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (37, CAST(N'2026-09-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (38, CAST(N'2026-09-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (39, CAST(N'2026-09-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (40, CAST(N'2026-09-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (41, CAST(N'2026-09-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (42, CAST(N'2026-09-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (43, CAST(N'2026-09-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (44, CAST(N'2026-09-15' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (45, CAST(N'2026-09-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (46, CAST(N'2026-09-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (47, CAST(N'2026-09-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (48, CAST(N'2026-09-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (49, CAST(N'2026-09-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (50, CAST(N'2026-09-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (51, CAST(N'2026-10-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (52, CAST(N'2026-10-01' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (53, CAST(N'2026-10-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (54, CAST(N'2026-10-01' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (55, CAST(N'2026-10-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (56, CAST(N'2026-10-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (57, CAST(N'2026-10-02' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (58, CAST(N'2026-10-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (59, CAST(N'2026-10-02' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (60, CAST(N'2026-10-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (61, CAST(N'2026-10-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (62, CAST(N'2026-10-03' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (63, CAST(N'2026-10-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (64, CAST(N'2026-10-03' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (65, CAST(N'2026-10-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (66, CAST(N'2026-10-04' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (67, CAST(N'2026-10-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (68, CAST(N'2026-10-04' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (69, CAST(N'2026-10-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (70, CAST(N'2026-10-04' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (71, CAST(N'2026-10-05' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (72, CAST(N'2026-10-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (73, CAST(N'2026-10-05' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (74, CAST(N'2026-10-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (75, CAST(N'2026-10-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (76, CAST(N'2026-10-06' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (77, CAST(N'2026-10-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (78, CAST(N'2026-10-06' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (79, CAST(N'2026-10-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (80, CAST(N'2026-10-07' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (81, CAST(N'2026-10-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (82, CAST(N'2026-10-07' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (83, CAST(N'2026-10-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (84, CAST(N'2026-10-07' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (85, CAST(N'2026-10-08' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (86, CAST(N'2026-10-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (87, CAST(N'2026-10-08' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (88, CAST(N'2026-10-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (89, CAST(N'2026-10-08' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (90, CAST(N'2026-10-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (91, CAST(N'2026-10-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (92, CAST(N'2026-10-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (93, CAST(N'2026-10-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (94, CAST(N'2026-10-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (95, CAST(N'2026-10-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (96, CAST(N'2026-10-10' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (97, CAST(N'2026-10-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (98, CAST(N'2026-10-10' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (99, CAST(N'2026-10-10' AS Date), 1)
GO
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (100, CAST(N'2026-10-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (101, CAST(N'2026-10-11' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (102, CAST(N'2026-10-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (103, CAST(N'2026-10-11' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (104, CAST(N'2026-10-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (105, CAST(N'2026-10-12' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (106, CAST(N'2026-10-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (107, CAST(N'2026-10-12' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (108, CAST(N'2026-10-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (109, CAST(N'2026-10-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (110, CAST(N'2026-10-13' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (111, CAST(N'2026-10-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (112, CAST(N'2026-10-13' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (113, CAST(N'2026-10-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (114, CAST(N'2026-10-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (115, CAST(N'2026-10-14' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (116, CAST(N'2026-10-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (117, CAST(N'2026-10-14' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (118, CAST(N'2026-10-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (119, CAST(N'2026-10-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (120, CAST(N'2026-10-15' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (121, CAST(N'2026-10-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (122, CAST(N'2026-10-15' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (123, CAST(N'2026-10-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (124, CAST(N'2026-10-16' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (125, CAST(N'2026-10-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (126, CAST(N'2026-10-16' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (127, CAST(N'2026-10-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (128, CAST(N'2026-10-16' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (129, CAST(N'2026-10-17' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (130, CAST(N'2026-10-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (131, CAST(N'2026-10-17' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (132, CAST(N'2026-10-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (133, CAST(N'2026-10-17' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (134, CAST(N'2026-10-18' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (135, CAST(N'2026-10-18' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (136, CAST(N'2026-10-18' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (137, CAST(N'2026-10-18' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (138, CAST(N'2026-10-18' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (139, CAST(N'2026-10-19' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (140, CAST(N'2026-10-19' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (141, CAST(N'2026-10-19' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (142, CAST(N'2026-10-19' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (143, CAST(N'2026-10-20' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (144, CAST(N'2026-10-20' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (145, CAST(N'2026-10-20' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (146, CAST(N'2026-10-20' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (147, CAST(N'2026-10-20' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (148, CAST(N'2026-10-21' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (149, CAST(N'2026-10-21' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (150, CAST(N'2026-10-21' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (151, CAST(N'2026-10-21' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (152, CAST(N'2026-10-21' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (153, CAST(N'2026-10-22' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (154, CAST(N'2026-10-22' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (155, CAST(N'2026-10-22' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (156, CAST(N'2026-10-22' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (157, CAST(N'2026-10-22' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (158, CAST(N'2026-10-23' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (159, CAST(N'2026-10-23' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (160, CAST(N'2026-10-23' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (161, CAST(N'2026-10-23' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (162, CAST(N'2026-10-23' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (163, CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (164, CAST(N'2026-10-24' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (165, CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (166, CAST(N'2026-10-24' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (167, CAST(N'2026-10-24' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (168, CAST(N'2026-10-25' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (169, CAST(N'2026-10-25' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (170, CAST(N'2026-10-25' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (171, CAST(N'2026-10-25' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (172, CAST(N'2026-10-26' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (173, CAST(N'2026-10-26' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (174, CAST(N'2026-10-26' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (175, CAST(N'2026-10-26' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (176, CAST(N'2026-10-26' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (177, CAST(N'2026-10-27' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (178, CAST(N'2026-10-27' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (179, CAST(N'2026-10-27' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (180, CAST(N'2026-10-27' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (181, CAST(N'2026-10-27' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (182, CAST(N'2026-10-28' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (183, CAST(N'2026-10-28' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (184, CAST(N'2026-10-28' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (185, CAST(N'2026-10-28' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (186, CAST(N'2026-10-28' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (187, CAST(N'2026-10-29' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (188, CAST(N'2026-10-29' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (189, CAST(N'2026-10-29' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (190, CAST(N'2026-10-29' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (191, CAST(N'2026-10-29' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (192, CAST(N'2026-10-30' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (193, CAST(N'2026-10-30' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (194, CAST(N'2026-10-30' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (195, CAST(N'2026-10-30' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (196, CAST(N'2026-10-31' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (197, CAST(N'2026-10-31' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (198, CAST(N'2026-10-31' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (199, CAST(N'2026-10-31' AS Date), 1)
GO
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (200, CAST(N'2026-10-31' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (201, CAST(N'2026-11-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (202, CAST(N'2026-11-01' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (203, CAST(N'2026-11-01' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (204, CAST(N'2026-11-01' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (205, CAST(N'2026-11-02' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (206, CAST(N'2026-11-02' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (207, CAST(N'2026-11-02' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (208, CAST(N'2026-11-03' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (209, CAST(N'2026-11-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (210, CAST(N'2026-11-03' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (211, CAST(N'2026-11-03' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (212, CAST(N'2026-11-04' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (213, CAST(N'2026-11-04' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (214, CAST(N'2026-11-04' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (215, CAST(N'2026-11-05' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (216, CAST(N'2026-11-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (217, CAST(N'2026-11-05' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (218, CAST(N'2026-11-05' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (219, CAST(N'2026-11-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (220, CAST(N'2026-11-06' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (221, CAST(N'2026-11-06' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (222, CAST(N'2026-11-07' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (223, CAST(N'2026-11-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (224, CAST(N'2026-11-07' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (225, CAST(N'2026-11-07' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (226, CAST(N'2026-11-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (227, CAST(N'2026-11-08' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (228, CAST(N'2026-11-08' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (229, CAST(N'2026-11-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (230, CAST(N'2026-11-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (231, CAST(N'2026-11-09' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (232, CAST(N'2026-11-09' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (233, CAST(N'2026-11-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (234, CAST(N'2026-11-10' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (235, CAST(N'2026-11-10' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (236, CAST(N'2026-11-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (237, CAST(N'2026-11-11' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (238, CAST(N'2026-11-11' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (239, CAST(N'2026-11-11' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (240, CAST(N'2026-11-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (241, CAST(N'2026-11-12' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (242, CAST(N'2026-11-12' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (243, CAST(N'2026-11-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (244, CAST(N'2026-11-13' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (245, CAST(N'2026-11-13' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (246, CAST(N'2026-11-13' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (247, CAST(N'2026-11-14' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (248, CAST(N'2026-11-14' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (249, CAST(N'2026-11-14' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (250, CAST(N'2026-11-15' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (251, CAST(N'2026-11-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (252, CAST(N'2026-11-15' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (253, CAST(N'2026-11-15' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (254, CAST(N'2026-11-16' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (255, CAST(N'2026-11-16' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (256, CAST(N'2026-11-16' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (257, CAST(N'2026-11-17' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (258, CAST(N'2026-11-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (259, CAST(N'2026-11-17' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (260, CAST(N'2026-11-17' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (261, CAST(N'2026-11-18' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (262, CAST(N'2026-11-18' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (263, CAST(N'2026-11-18' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (264, CAST(N'2026-11-19' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (265, CAST(N'2026-11-19' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (266, CAST(N'2026-11-19' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (267, CAST(N'2026-11-19' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (268, CAST(N'2026-11-20' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (269, CAST(N'2026-11-20' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (270, CAST(N'2026-11-20' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (271, CAST(N'2026-11-21' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (272, CAST(N'2026-11-21' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (273, CAST(N'2026-11-21' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (274, CAST(N'2026-11-21' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (275, CAST(N'2026-11-22' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (276, CAST(N'2026-11-22' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (277, CAST(N'2026-11-22' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (278, CAST(N'2026-11-23' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (279, CAST(N'2026-11-23' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (280, CAST(N'2026-11-23' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (281, CAST(N'2026-11-23' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (282, CAST(N'2026-11-24' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (283, CAST(N'2026-11-24' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (284, CAST(N'2026-11-24' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (285, CAST(N'2026-11-25' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (286, CAST(N'2026-11-25' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (287, CAST(N'2026-11-25' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (288, CAST(N'2026-11-25' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (289, CAST(N'2026-11-26' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (290, CAST(N'2026-11-26' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (291, CAST(N'2026-11-26' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (292, CAST(N'2026-11-26' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (293, CAST(N'2026-11-27' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (294, CAST(N'2026-11-27' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (295, CAST(N'2026-11-27' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (296, CAST(N'2026-11-27' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (297, CAST(N'2026-11-28' AS Date), 1)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (298, CAST(N'2026-11-28' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (299, CAST(N'2026-11-28' AS Date), 1)
GO
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (300, CAST(N'2026-11-28' AS Date), 2)
INSERT [dbo].[Ventas] ([IdVenta], [FechaVenta], [IdEmpleado]) VALUES (302, CAST(N'2026-11-28' AS Date), 1)
SET IDENTITY_INSERT [dbo].[Ventas] OFF
GO
ALTER TABLE [dbo].[DetalleVenta] ADD  CONSTRAINT [DF_DetalleVenta_Cantidad]  DEFAULT ((1)) FOR [Cantidad]
GO
ALTER TABLE [dbo].[Productos] ADD  CONSTRAINT [DF_Productos_Existencias]  DEFAULT ((0)) FOR [Existencias]
GO
ALTER TABLE [dbo].[Ventas] ADD  CONSTRAINT [DF_Ventas_FechaVenta]  DEFAULT (getdate()) FOR [FechaVenta]
GO
ALTER TABLE [dbo].[DetalleVenta]  WITH CHECK ADD  CONSTRAINT [FK_DetalleVenta_IdProducto] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO
ALTER TABLE [dbo].[DetalleVenta] CHECK CONSTRAINT [FK_DetalleVenta_IdProducto]
GO
ALTER TABLE [dbo].[DetalleVenta]  WITH CHECK ADD  CONSTRAINT [FK_DetalleVenta_IdVenta] FOREIGN KEY([IdVenta])
REFERENCES [dbo].[Ventas] ([IdVenta])
GO
ALTER TABLE [dbo].[DetalleVenta] CHECK CONSTRAINT [FK_DetalleVenta_IdVenta]
GO
ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [FK_Productos_IdCategoria] FOREIGN KEY([IdCategorias])
REFERENCES [dbo].[Categorias] ([IdCategorias])
GO
ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [FK_Productos_IdCategoria]
GO
ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [FK_Productos_IdProveedor] FOREIGN KEY([IdProveedor])
REFERENCES [dbo].[Proveedores] ([IdProveedor])
GO
ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [FK_Productos_IdProveedor]
GO
ALTER TABLE [dbo].[Ventas]  WITH CHECK ADD  CONSTRAINT [FK_Ventas_IdEmpleado] FOREIGN KEY([IdEmpleado])
REFERENCES [dbo].[Empleados] ([IdEmpleado])
GO
ALTER TABLE [dbo].[Ventas] CHECK CONSTRAINT [FK_Ventas_IdEmpleado]
GO
ALTER TABLE [dbo].[DetalleVenta]  WITH CHECK ADD  CONSTRAINT [CK_DetalleVenta_Cantidad] CHECK  (([Cantidad]>(0)))
GO
ALTER TABLE [dbo].[DetalleVenta] CHECK CONSTRAINT [CK_DetalleVenta_Cantidad]
GO
ALTER TABLE [dbo].[DetalleVenta]  WITH CHECK ADD  CONSTRAINT [CK_DetalleVenta_PrecioUnitario] CHECK  (([PrecioUnitario]>(0)))
GO
ALTER TABLE [dbo].[DetalleVenta] CHECK CONSTRAINT [CK_DetalleVenta_PrecioUnitario]
GO
ALTER TABLE [dbo].[Empleados]  WITH CHECK ADD  CONSTRAINT [CK_Empleados_Telefono] CHECK  (([Telefono] like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'))
GO
ALTER TABLE [dbo].[Empleados] CHECK CONSTRAINT [CK_Empleados_Telefono]
GO
ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [CK_Productos_Existencias] CHECK  (([Existencias]>=(0)))
GO
ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [CK_Productos_Existencias]
GO
ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [CK_Productos_Precio] CHECK  (([Precio]>(0)))
GO
ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [CK_Productos_Precio]
GO
ALTER TABLE [dbo].[Proveedores]  WITH CHECK ADD  CONSTRAINT [CK_Proveedores_Telefono] CHECK  (([Telefono] like '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'))
GO
ALTER TABLE [dbo].[Proveedores] CHECK CONSTRAINT [CK_Proveedores_Telefono]
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_Categorias] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================
-- PASO 4C: PROCEDIMIENTOS ALMACENADOS (6)
-- Convención @Accion: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar
-- ============================================================================

CREATE   PROCEDURE [dbo].[PA_CRUD_Categorias]
    @Accion INT,
    @IdCategorias INT = NULL,
    @Nombre VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdCategorias IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Categorias WHERE IdCategorias = @IdCategorias)
        BEGIN
            UPDATE dbo.Categorias
            SET Nombre = ISNULL(@Nombre, Nombre)
            WHERE IdCategorias = @IdCategorias;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdCategorias AS IdCategorias;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Categorias (Nombre)
            VALUES (@Nombre);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdCategorias;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdCategorias, Nombre
        FROM dbo.Categorias
        WHERE @IdCategorias IS NULL OR IdCategorias = @IdCategorias
        ORDER BY IdCategorias;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.Categorias
        WHERE IdCategorias = @IdCategorias;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_DetalleVenta] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PA_CRUD_DetalleVenta]
    @Accion INT,
    @IdDetalle INT = NULL,
    @IdVenta INT = NULL,
    @IdProducto INT = NULL,
    @Cantidad INT = NULL,
    @PrecioUnitario DECIMAL(10, 2) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdDetalle IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.DetalleVenta WHERE IdDetalle = @IdDetalle)
        BEGIN
            UPDATE dbo.DetalleVenta
            SET IdVenta = ISNULL(@IdVenta, IdVenta),
                IdProducto = ISNULL(@IdProducto, IdProducto),
                Cantidad = ISNULL(@Cantidad, Cantidad),
                PrecioUnitario = ISNULL(@PrecioUnitario, PrecioUnitario)
            WHERE IdDetalle = @IdDetalle;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdDetalle AS IdDetalle;
        END
        ELSE
        BEGIN
            DECLARE @PrecioFinal DECIMAL(10, 2) = @PrecioUnitario;

            IF @PrecioFinal IS NULL
            BEGIN
                SELECT @PrecioFinal = Precio
                FROM dbo.Productos
                WHERE IdProducto = @IdProducto;
            END;

            INSERT INTO dbo.DetalleVenta (IdVenta, IdProducto, Cantidad, PrecioUnitario)
            VALUES (@IdVenta, @IdProducto, ISNULL(@Cantidad, 1), @PrecioFinal);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdDetalle;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdDetalle, IdVenta, IdProducto, Cantidad, PrecioUnitario
        FROM dbo.DetalleVenta
        WHERE (@IdDetalle IS NULL OR IdDetalle = @IdDetalle)
          AND (@IdVenta IS NULL OR IdVenta = @IdVenta)
        ORDER BY IdDetalle;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.DetalleVenta
        WHERE IdDetalle = @IdDetalle;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_Empleados] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PA_CRUD_Empleados]
    @Accion INT,
    @IdEmpleado INT = NULL,
    @Nombre VARCHAR(100) = NULL,
    @Puesto VARCHAR(30) = NULL,
    @Telefono VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdEmpleado IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Empleados WHERE IdEmpleado = @IdEmpleado)
        BEGIN
            UPDATE dbo.Empleados
            SET Nombre = ISNULL(@Nombre, Nombre),
                Puesto = ISNULL(@Puesto, Puesto),
                Telefono = ISNULL(@Telefono, Telefono)
            WHERE IdEmpleado = @IdEmpleado;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdEmpleado AS IdEmpleado;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Empleados (Nombre, Puesto, Telefono)
            VALUES (@Nombre, @Puesto, @Telefono);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdEmpleado;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdEmpleado, Nombre, Puesto, Telefono
        FROM dbo.Empleados
        WHERE @IdEmpleado IS NULL OR IdEmpleado = @IdEmpleado
        ORDER BY IdEmpleado;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.Empleados
        WHERE IdEmpleado = @IdEmpleado;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_Productos] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PA_CRUD_Productos]
    @Accion INT,
    @IdProducto INT = NULL,
    @Nombre VARCHAR(30) = NULL,
    @IdCategorias INT = NULL,
    @Precio DECIMAL(10, 2) = NULL,
    @Existencias INT = NULL,
    @IdProveedor INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdProducto IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Productos WHERE IdProducto = @IdProducto)
        BEGIN
            UPDATE dbo.Productos
            SET Nombre = ISNULL(@Nombre, Nombre),
                IdCategorias = ISNULL(@IdCategorias, IdCategorias),
                Precio = ISNULL(@Precio, Precio),
                Existencias = ISNULL(@Existencias, Existencias),
                IdProveedor = ISNULL(@IdProveedor, IdProveedor)
            WHERE IdProducto = @IdProducto;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdProducto AS IdProducto;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Productos (Nombre, IdCategorias, Precio, Existencias, IdProveedor)
            VALUES (@Nombre, @IdCategorias, @Precio, ISNULL(@Existencias, 0), @IdProveedor);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdProducto;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdProducto, Nombre, IdCategorias, Precio, Existencias, IdProveedor
        FROM dbo.Productos
        WHERE @IdProducto IS NULL OR IdProducto = @IdProducto
        ORDER BY IdProducto;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.Productos
        WHERE IdProducto = @IdProducto;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_Proveedores] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PA_CRUD_Proveedores]
    @Accion INT,
    @IdProveedor INT = NULL,
    @Nombre VARCHAR(30) = NULL,
    @Telefono VARCHAR(15) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdProveedor IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Proveedores WHERE IdProveedor = @IdProveedor)
        BEGIN
            UPDATE dbo.Proveedores
            SET Nombre = ISNULL(@Nombre, Nombre),
                Telefono = ISNULL(@Telefono, Telefono)
            WHERE IdProveedor = @IdProveedor;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdProveedor AS IdProveedor;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Proveedores (Nombre, Telefono)
            VALUES (@Nombre, @Telefono);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdProveedor;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdProveedor, Nombre, Telefono
        FROM dbo.Proveedores
        WHERE @IdProveedor IS NULL OR IdProveedor = @IdProveedor
        ORDER BY IdProveedor;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.Proveedores
        WHERE IdProveedor = @IdProveedor;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: StoredProcedure [dbo].[PA_CRUD_Ventas] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[PA_CRUD_Ventas]
    @Accion INT,
    @IdVenta INT = NULL,
    @FechaVenta DATE = NULL,
    @IdEmpleado INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Accion = 1
    BEGIN
        IF @IdVenta IS NOT NULL AND EXISTS (SELECT 1 FROM dbo.Ventas WHERE IdVenta = @IdVenta)
        BEGIN
            UPDATE dbo.Ventas
            SET FechaVenta = ISNULL(@FechaVenta, FechaVenta),
                IdEmpleado = ISNULL(@IdEmpleado, IdEmpleado)
            WHERE IdVenta = @IdVenta;

            SELECT N'ACTUALIZADO' AS AccionRealizada, @IdVenta AS IdVenta;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Ventas (FechaVenta, IdEmpleado)
            VALUES (ISNULL(@FechaVenta, CAST(GETDATE() AS DATE)), @IdEmpleado);

            SELECT N'INSERTADO' AS AccionRealizada, CAST(SCOPE_IDENTITY() AS INT) AS IdVenta;
        END
    END
    ELSE IF @Accion = 2
    BEGIN
        SELECT IdVenta, FechaVenta, IdEmpleado
        FROM dbo.Ventas
        WHERE @IdVenta IS NULL OR IdVenta = @IdVenta
        ORDER BY IdVenta;
    END
    ELSE IF @Accion = 3
    BEGIN
        DELETE FROM dbo.Ventas
        WHERE IdVenta = @IdVenta;

        SELECT @@ROWCOUNT AS FilasEliminadas;
    END
    ELSE
    BEGIN
        ;THROW 50010, N'Acción no válida. Use: 1 = Guardar (Insert/Update), 2 = Consultar, 3 = Eliminar.', 1;
    END
END;
GO
/****** Objeto: Trigger [dbo].[TR_DetalleVenta_Delete_DevolverStock] Fecha de script: 29/11/2026 12:23:44 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   TRIGGER [dbo].[TR_DetalleVenta_Delete_DevolverStock]
ON [dbo].[DetalleVenta]
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM deleted)
        RETURN;

    UPDATE P
    SET P.Existencias = P.Existencias + del.TotalCantidad
    FROM dbo.Productos P
    INNER JOIN (
        SELECT IdProducto, SUM(Cantidad) AS TotalCantidad
        FROM deleted
        GROUP BY IdProducto
    ) del ON P.IdProducto = del.IdProducto;
END;
GO
ALTER TABLE [dbo].[DetalleVenta] ENABLE TRIGGER [TR_DetalleVenta_Delete_DevolverStock]
GO
/****** Objeto: Trigger [dbo].[TR_DetalleVenta_Insert_DescontarStock] Fecha de script: 29/11/2026 12:23:45 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================
-- PASO 4D: TRIGGERS (3)
-- ============================================================================

CREATE   TRIGGER [dbo].[TR_DetalleVenta_Insert_DescontarStock]
ON [dbo].[DetalleVenta]
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM dbo.Productos P
        INNER JOIN (
            SELECT IdProducto, SUM(Cantidad) AS TotalCantidad
            FROM inserted
            GROUP BY IdProducto
        ) ins ON P.IdProducto = ins.IdProducto
        WHERE P.Existencias < ins.TotalCantidad
    )
    BEGIN
        ROLLBACK TRANSACTION;
        ;THROW 50001, N'Stock insuficiente para completar la venta.', 1;
    END;

    UPDATE P
    SET P.Existencias = P.Existencias - ins.TotalCantidad
    FROM dbo.Productos P
    INNER JOIN (
        SELECT IdProducto, SUM(Cantidad) AS TotalCantidad
        FROM inserted
        GROUP BY IdProducto
    ) ins ON P.IdProducto = ins.IdProducto;
END;
GO
ALTER TABLE [dbo].[DetalleVenta] ENABLE TRIGGER [TR_DetalleVenta_Insert_DescontarStock]
GO
/****** Objeto: Trigger [dbo].[TR_DetalleVenta_Update_AjustarStock] Fecha de script: 29/11/2026 12:23:45 a. m. ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   TRIGGER [dbo].[TR_DetalleVenta_Update_AjustarStock]
ON [dbo].[DetalleVenta]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT (UPDATE(Cantidad) OR UPDATE(IdProducto)) OR NOT EXISTS (SELECT 1 FROM inserted)
        RETURN;

    IF EXISTS (
        SELECT 1
        FROM dbo.Productos P
        INNER JOIN (
            SELECT IdProducto, SUM(Delta) AS Delta
            FROM (
                SELECT IdProducto, Cantidad AS Delta FROM deleted
                UNION ALL
                SELECT IdProducto, -Cantidad AS Delta FROM inserted
            ) movimientos
            GROUP BY IdProducto
        ) D ON P.IdProducto = D.IdProducto
        WHERE P.Existencias + D.Delta < 0
    )
    BEGIN
        ROLLBACK TRANSACTION;
        ;THROW 50002, N'Stock insuficiente para actualizar el detalle de venta.', 1;
    END;

    UPDATE P
    SET P.Existencias = P.Existencias + D.Delta
    FROM dbo.Productos P
    INNER JOIN (
        SELECT IdProducto, SUM(Delta) AS Delta
        FROM (
            SELECT IdProducto, Cantidad AS Delta FROM deleted
            UNION ALL
            SELECT IdProducto, -Cantidad AS Delta FROM inserted
        ) movimientos
        GROUP BY IdProducto
    ) D ON P.IdProducto = D.IdProducto
    WHERE D.Delta <> 0;
END;
GO
ALTER TABLE [dbo].[DetalleVenta] ENABLE TRIGGER [TR_DetalleVenta_Update_AjustarStock]
GO
USE [master]
GO
ALTER DATABASE [ALCOHONTROLv0] SET  READ_WRITE 
GO
