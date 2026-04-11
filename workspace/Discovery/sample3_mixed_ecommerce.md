# E-Commerce Platform Authorization Requirements

## From: Product Requirements Document v2.3 (excerpt)

### Seller Management
Sellers who have completed identity verification can list products on the marketplace. New sellers (less than 30 days on platform) are limited to listing 10 products. Sellers with a trust score below 3.0 (out of 5) are restricted from listing items in the Electronics and Jewelry categories due to high fraud rates in these categories.

Sellers can edit and delete their own listings but cannot modify listings belonging to other sellers. Price changes of more than 50% on any listing should require a cooling-off period of 24 hours before taking effect.

### Buyer Experience
Any registered user can browse and search the catalogue. Purchasing requires a verified email address and at least one saved payment method. Buyers can leave reviews only for products they have actually purchased, and only within 90 days of delivery.

Guest users (not logged in) can browse the catalogue but cannot purchase, add items to a wishlist, or leave reviews.

### Order Management
Buyers can view their own order history and track active orders. They can cancel orders that haven't shipped yet. Refund requests can be submitted within 30 days of delivery but must be approved by customer service.

Sellers can view orders for their own products and update order status (processing, shipped, delivered). They cannot cancel orders — only buyers or customer service can do that.

### Content Moderation
The content moderation team can review, edit, or remove any product listing, review, or seller profile. Automated moderation flags listings that contain prohibited keywords but does not remove them — a human moderator must confirm removal.

Sellers can appeal a moderation decision within 7 days. During appeal, the listing remains hidden but is not deleted.

---

## From: Security Team Email (2026-01-20)

Hey team,

A few things from the security review:

1. We need to rate-limit login attempts — lock accounts after 5 failed attempts in 10 minutes
2. Password changes should require re-authentication within the last 15 minutes
3. Admin accounts must use MFA, no exceptions
4. Buyer accounts flagged for payment fraud should be suspended from purchasing immediately but can still browse
5. API keys for seller integrations should expire after 90 days and sellers need to rotate them

Also, I noticed we don't have any geo-restrictions. Can we block purchases from sanctioned countries? Use the OFAC list as reference.

— Marcus

---

## From: Cedar Policy Fragment (existing prototype)

```cedar
// Premium sellers bypass the new seller product limit
permit(
    principal is Seller,
    action == Action::"ListProduct",
    resource is Catalogue
) when {
    principal.account_type == "premium" &&
    principal.identity_verified == true
};

// Customer service can process refunds up to $500 without manager approval
permit(
    principal is CustomerServiceAgent,
    action == Action::"ProcessRefund",
    resource is Order
) when {
    resource.refund_amount <= 500
};

// Customer service managers can process any refund
permit(
    principal is CustomerServiceManager,
    action == Action::"ProcessRefund",
    resource is Order
);
```
