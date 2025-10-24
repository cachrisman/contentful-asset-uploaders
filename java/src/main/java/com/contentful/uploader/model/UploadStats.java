package com.contentful.uploader.model;

public class UploadStats {
    private int total = 0;
    private int successful = 0;
    private int failed = 0;
    private int skipped = 0;
    private double duration = 0.0;

    // Constructors
    public UploadStats() {}

    public UploadStats(int total, int successful, int failed, int skipped, double duration) {
        this.total = total;
        this.successful = successful;
        this.failed = failed;
        this.skipped = skipped;
        this.duration = duration;
    }

    // Getters and Setters
    public int getTotal() {
        return total;
    }

    public void setTotal(int total) {
        this.total = total;
    }

    public int getSuccessful() {
        return successful;
    }

    public void setSuccessful(int successful) {
        this.successful = successful;
    }

    public int getFailed() {
        return failed;
    }

    public void setFailed(int failed) {
        this.failed = failed;
    }

    public int getSkipped() {
        return skipped;
    }

    public void setSkipped(int skipped) {
        this.skipped = skipped;
    }

    public double getDuration() {
        return duration;
    }

    public void setDuration(double duration) {
        this.duration = duration;
    }
}