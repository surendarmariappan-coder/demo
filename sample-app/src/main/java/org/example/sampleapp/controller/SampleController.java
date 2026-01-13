package org.example.sampleapp.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class SampleController {

    @GetMapping("/api/hello")
    public String hello() {
        return "Hello from Sample Application!";
    }

    @GetMapping("/api/status")
    public String status() {
        return "Sample Application is running";
    }

    @GetMapping("/api/health")
    public String health() {
        return "{\"status\": \"UP\"}";
    }
}

