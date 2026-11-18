package org.lasalle.tacocontrol.model;

import java.util.List;

public class Order {
    private String id;
    private String customerName;
    private String status;
    private int totalCents;
    private String createdAt;
    private String deliveredAt;
    private List<OrderItem> items;

    public Order() {
    }

    public Order(String id, String customerName, String status, int totalCents, String createdAt, String deliveredAt, List<OrderItem> items) {
        this.id = id;
        this.customerName = customerName;
        this.status = status;
        this.totalCents = totalCents;
        this.createdAt = createdAt;
        this.deliveredAt = deliveredAt;
        this.items = items;
    }

    public String getId() {
        return id;
    }

    public void setId(String id) {
        this.id = id;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public int getTotalCents() {
        return totalCents;
    }

    public void setTotalCents(int totalCents) {
        this.totalCents = totalCents;
    }

    public String getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(String createdAt) {
        this.createdAt = createdAt;
    }

    public String getDeliveredAt() {
        return deliveredAt;
    }

    public void setDeliveredAt(String deliveredAt) {
        this.deliveredAt = deliveredAt;
    }

    public List<OrderItem> getItems() {
        return items;
    }

    public void setItems(List<OrderItem> items) {
        this.items = items;
    }
}
