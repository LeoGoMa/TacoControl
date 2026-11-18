package org.lasalle.tacocontrol.model;

public class OrderItem {
    private String id;
    private String productId;
    private String productName;
    private int unitPriceCents;
    private int quantity;
    private int lineTotalCents;

    public OrderItem() {
    }

    public OrderItem(String id, String productId, String productName, int unitPriceCents, int quantity, int lineTotalCents) {
        this.id = id;
        this.productId = productId;
        this.productName = productName;
        this.unitPriceCents = unitPriceCents;
        this.quantity = quantity;
        this.lineTotalCents = lineTotalCents;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getProductId() {
        return productId;
    }

    public void setProductId(String productId) {
        this.productId = productId;
    }

    public String getProductName() {
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public int getUnitPriceCents() {
        return unitPriceCents;
    }

    public void setUnitPriceCents(int unitPriceCents) {
        this.unitPriceCents = unitPriceCents;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public int getLineTotalCents() {
        return lineTotalCents;
    }

    public void setLineTotalCents(int lineTotalCents) {
        this.lineTotalCents = lineTotalCents;
    }
}
