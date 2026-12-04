package com.patientcare.patientcare;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.mongodb.repository.config.EnableMongoRepositories;

@SpringBootApplication(scanBasePackages = {
        "com.patientcare.patientcare",
        "com.age.patient"
})
@EnableMongoRepositories(basePackages = "com.age.patient")
public class PatientCareBackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(PatientCareBackendApplication.class, args);
    }
}