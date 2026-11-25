package org.lasalle.tacocontrol.model;

public class Dish {
    private String id;
    private String productId;
    private String meatId;
    private String name;
    private int priceCents;

    public Dish() {
    }

    public Dish(String id, String productId, String meatId, String name, int priceCents) {
        this.id = id;
        this.productId = productId;
        this.meatId = meatId;
        this.name = name;
        this.priceCents = priceCents;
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

    public String getMeatId() {
        return meatId;
    }

    public void setMeatId(String meatId) {
        this.meatId = meatId;
    }

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name;
    }

    public int getPriceCents() {
        return priceCents;
    }

    public void setPriceCents(int priceCents) {
        this.priceCents = priceCents;
    }
}
