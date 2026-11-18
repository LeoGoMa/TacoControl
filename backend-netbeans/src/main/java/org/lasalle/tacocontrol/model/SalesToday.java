package org.lasalle.tacocontrol.model;

public class SalesToday {
    private String date;
    private String timeZone;
    private int deliveredOrders;
    private int totalCents;

    public SalesToday() {
    }

    public SalesToday(String date, String timeZone, int deliveredOrders, int totalCents) {
        this.date = date;
        this.timeZone = timeZone;
        this.deliveredOrders = deliveredOrders;
        this.totalCents = totalCents;
    }

    public String getDate() {
        return date;
    }

    public void setDate(String date) {
        this.date = date;
    }

    public String getTimeZone() {
        return timeZone;
    }

    public void setTimeZone(String timeZone) {
        this.timeZone = timeZone;
    }

    public int getDeliveredOrders() {
        return deliveredOrders;
    }

    public void setDeliveredOrders(int deliveredOrders) {
        this.deliveredOrders = deliveredOrders;
    }

    public int getTotalCents() {
        return totalCents;
    }

    public void setTotalCents(int totalCents) {
        this.totalCents = totalCents;
    }
}
