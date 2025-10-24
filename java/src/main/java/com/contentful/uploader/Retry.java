package com.contentful.uploader;

import java.util.concurrent.Callable;

public final class Retry {
    private Retry() {}

    public static <T> T execute(Callable<T> callable, int retries) throws Exception {
        int attempt = 0;
        while (true) {
            try {
                return callable.call();
            } catch (Exception ex) {
                attempt++;
                if (attempt > retries) {
                    throw ex;
                }
                long delay = Math.min(30000, (long) (500 * Math.pow(2, attempt - 1)));
                Thread.sleep(delay);
            }
        }
    }
}
