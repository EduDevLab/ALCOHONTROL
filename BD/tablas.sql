CREATE DATABASE ALCOHONTROLv0;
GO

USE ALCOHONTROLv0;
GO

-- 1. Tabla Categorias
CREATE TABLE Categorias (
    IdCategorias INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL
);
GO

-- 2. Tabla Proveedores
CREATE TABLE Proveedores (
    IdProveedor INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(30) NOT NULL,
    Telefono VARCHAR(15) NULL,
    CONSTRAINT CK_Proveedores_Telefono CHECK (Telefono LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
);
GO

-- 3. Tabla Empleados
CREATE TABLE Empleados (
    IdEmpleado INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Puesto VARCHAR(30) NOT NULL,
    Telefono VARCHAR(15) NULL,
    CONSTRAINT CK_Empleados_Telefono CHECK (Telefono LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]')
);
GO

-- 4. Tabla Productos
CREATE TABLE Productos (
    IdProducto INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(30) NOT NULL,
    IdCategorias INT NOT NULL,
    Precio DECIMAL(10, 2) NOT NULL,
    Existencias INT NOT NULL DEFAULT 0,
    IdProveedor INT NOT NULL,
    CONSTRAINT FK_Productos_IdCategoria FOREIGN KEY (IdCategorias) REFERENCES Categorias(IdCategorias),
    CONSTRAINT FK_Productos_IdProveedor FOREIGN KEY (IdProveedor) REFERENCES Proveedores(IdProveedor),
    CONSTRAINT CK_Productos_Precio CHECK (Precio > 0),
    CONSTRAINT CK_Productos_Existencias CHECK (Existencias >= 0)
);
GO

-- 5. Tabla Ventas
CREATE TABLE Ventas (
    IdVenta INT IDENTITY(1,1) PRIMARY KEY,
    FechaVenta DATE NOT NULL DEFAULT GETDATE(),
    IdEmpleado INT NOT NULL,
    CONSTRAINT FK_Ventas_IdEmpleado FOREIGN KEY (IdEmpleado) REFERENCES Empleados(IdEmpleado)
);
GO

-- 6. Tabla DetalleVenta
CREATE TABLE DetalleVenta (
    IdDetalle INT IDENTITY(1,1) PRIMARY KEY,
    IdVenta INT NOT NULL,
    IdProducto INT NOT NULL,
    Cantidad INT NOT NULL DEFAULT 1,
    PrecioUnitario DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_DetalleVenta_IdVenta FOREIGN KEY (IdVenta) REFERENCES Ventas(IdVenta),
    CONSTRAINT FK_DetalleVenta_IdProducto FOREIGN KEY (IdProducto) REFERENCES Productos(IdProducto),
    CONSTRAINT CK_DetalleVenta_Cantidad CHECK (Cantidad > 0),
    CONSTRAINT CK_DetalleVenta_PrecioUnitario CHECK (PrecioUnitario > 0)
);
GO