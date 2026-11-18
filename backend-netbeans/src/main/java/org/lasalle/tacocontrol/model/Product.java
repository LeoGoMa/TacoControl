package org.lasalle.tacocontrol.model;

public class Product {
    private String id;
    private String name;
    private int priceCents;
    private boolean isActive;

    public Product() {
    }

    public Product(String id, String name, int priceCents, boolean isActive) {
        this.id = id;
        this.name = name;
        this.priceCents = priceCents;
        this.isActive = isActive;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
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

    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean isActive) {
        this.isActive = isActive;
    }
}
