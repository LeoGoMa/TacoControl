package org.lasalle.tacocontrol.model;

public class OrderItem {
    private String id;
    private String dishId;
    private String dishName;
    private int unitPriceCents;
    private int quantity;
    private int lineTotalCents;

    public OrderItem() {
    }

    public OrderItem(String id, String dishId, String dishName, int unitPriceCents, int quantity, int lineTotalCents) {
        this.id = id;
        this.dishId = dishId;
        this.dishName = dishName;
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

    public String getDishId() {
        return dishId;
    }

    public void setDishId(String dishId) {
        this.dishId = dishId;
    }

    public String getDishName() {
        return dishName;
    }

    public void setDishName(String dishName) {
        this.dishName = dishName;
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
