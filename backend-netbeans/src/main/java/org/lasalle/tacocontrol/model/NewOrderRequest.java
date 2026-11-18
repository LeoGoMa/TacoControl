package org.lasalle.tacocontrol.model;

import java.util.List;

public class NewOrderRequest {
    private String id;
    private String customerName;
    private List<NewOrderItem> items;

    public NewOrderRequest() {
    }

    public NewOrderRequest(String id, String customerName, List<NewOrderItem> items) {
        this.id = id;
        this.customerName = customerName;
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

    public List<NewOrderItem> getItems() {
        return items;
    }

    public void setItems(List<NewOrderItem> items) {
        this.items = items;
    }
}
