// WooCommerce API Response Types

export interface WCImage {
    id: number
    src: string
    name: string
    alt: string
}

export interface WCCategory {
    id: number
    name: string
    slug: string
    parent: number
    description: string
    display: string
    image: WCImage | null
    menu_order: number
    count: number
}

export interface WCProduct {
    id: number
    name: string
    slug: string
    permalink: string
    date_created: string
    date_modified: string
    type: 'simple' | 'grouped' | 'external' | 'variable'
    status: 'draft' | 'pending' | 'private' | 'publish'
    featured: boolean
    catalog_visibility: 'visible' | 'catalog' | 'search' | 'hidden'
    description: string
    short_description: string
    sku: string
    price: string
    regular_price: string
    sale_price: string
    on_sale: boolean
    purchasable: boolean
    total_sales: number
    virtual: boolean
    downloadable: boolean
    tax_status: string
    tax_class: string
    manage_stock: boolean
    stock_quantity: number | null
    stock_status: 'instock' | 'outofstock' | 'onbackorder'
    backorders: string
    sold_individually: boolean
    weight: string
    dimensions: {
        length: string
        width: string
        height: string
    }
    shipping_required: boolean
    reviews_allowed: boolean
    average_rating: string
    rating_count: number
    categories: WCProductCategory[]
    tags: WCProductTag[]
    images: WCImage[]
    attributes: WCAttribute[]
    brands?: WCBrand[]
    meta_data: WCMetaData[]
}

export interface WCProductCategory {
    id: number
    name: string
    slug: string
}

export interface WCProductTag {
    id: number
    name: string
    slug: string
}

export interface WCAttribute {
    id: number
    name: string
    position: number
    visible: boolean
    variation: boolean
    options: string[]
}

export interface WCBrand {
    id: number
    name: string
    slug: string
}

export interface WCMetaData {
    id: number
    key: string
    value: string | number | boolean | object
}

export interface WCOrder {
    id: number
    parent_id: number
    status: 'pending' | 'processing' | 'on-hold' | 'completed' | 'cancelled' | 'refunded' | 'failed'
    currency: string
    date_created: string
    date_modified: string
    total: string
    customer_id: number
    billing: WCBillingAddress
    shipping: WCShippingAddress
    payment_method: string
    payment_method_title: string
    line_items: WCLineItem[]
    customer_note: string
}

export interface WCBillingAddress {
    first_name: string
    last_name: string
    company: string
    address_1: string
    address_2: string
    city: string
    state: string
    postcode: string
    country: string
    email: string
    phone: string
}

export interface WCShippingAddress {
    first_name: string
    last_name: string
    company: string
    address_1: string
    address_2: string
    city: string
    state: string
    postcode: string
    country: string
}

export interface WCLineItem {
    id: number
    name: string
    product_id: number
    variation_id: number
    quantity: number
    tax_class: string
    subtotal: string
    subtotal_tax: string
    total: string
    total_tax: string
    sku: string
    price: number
    image: WCImage
}

export interface WCCustomer {
    id: number
    date_created: string
    date_modified: string
    email: string
    first_name: string
    last_name: string
    role: string
    username: string
    billing: WCBillingAddress
    shipping: WCShippingAddress
    is_paying_customer: boolean
    avatar_url: string
    orders_count: number
    total_spent: string
}

export interface WCCoupon {
    id: number
    code: string
    amount: string
    status: string
    date_created: string
    date_expires: string | null
    discount_type: 'percent' | 'fixed_cart' | 'fixed_product'
    description: string
    usage_count: number
    usage_limit: number | null
    usage_limit_per_user: number | null
    limit_usage_to_x_items: number | null
    free_shipping: boolean
    minimum_amount: string
    maximum_amount: string
}
