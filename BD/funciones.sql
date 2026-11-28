USE [alcohontrol]
GO

/****** Función escalar: Estado del stock de un producto ******/
CREATE OR ALTER FUNCTION [dbo].[FN_EstadoStock] (@Existencias INT)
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

/****** Función escalar: Total monetario de una venta ******/
CREATE OR ALTER FUNCTION [dbo].[FN_TotalVenta] (@IdVenta INT)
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

/****** Función escalar: Valor total del inventario actual ******/
CREATE OR ALTER FUNCTION [dbo].[FN_ValorInventarioTotal] ()
RETURNS DECIMAL(12, 2)
AS
BEGIN
    DECLARE @Total DECIMAL(12, 2);

    SELECT @Total = ISNULL(SUM(Precio * Existencias), 0)
    FROM dbo.Productos;

    RETURN ISNULL(@Total, 0);
END;
GO

/****** Función de tabla: Ventas dentro de un rango de fechas ******/
CREATE OR ALTER FUNCTION [dbo].[FN_CorteVentasPorRango] (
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

/****** Función de tabla: Rendimiento por empleado en un rango de fechas ******/
CREATE OR ALTER FUNCTION [dbo].[FN_RendimientoEmpleadosPorRango] (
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
