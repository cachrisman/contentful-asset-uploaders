package com.contentful.uploader;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.*;

class AppConfigTest {
    @Test
    void parsesFiles() {
        AppConfig config = AppConfig.fromOptions("space", "env", "token", null, "a.txt,b.txt", 2, false, false, false, 1);
        assertEquals(2, config.files().size());
    }
}
