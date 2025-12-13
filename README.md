# API Endpoints

Base URL: `http://165.232.178.223:2300` (and `https://grocery-dev.greendomains.in` for some admin/promotion calls)

## Authentication

- **Login**: `POST /api/login`
- **Register**: `POST /api/register`
- **Validate Mobile**: `POST /api/validate-mobile`

## Products & Categories

- **Get Categories**: `GET /api/product-categories`
- **Get Products**: `GET /api/products`
- **Get Popular Products**: `GET /api/products/popular`
- **Get Promotions**: `GET /api/promotions`

## Cart

- **Add to Cart**: `POST /api/carts`
- **Get Cart**: `GET /api/carts`
- **Remove from Cart**: `POST /api/carts/remove`

## Orders

- **Place Order**: `POST /api/orders`
- **Get Admin Orders**: `GET /api/admin/orders`
- **Assign Staff to Order**: `POST /api/admin/orders/staff`

## Staff

- **Get Staff**: `GET /api/admin/staffs`
