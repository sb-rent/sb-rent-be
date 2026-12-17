package com.sbrent;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;

@SpringBootApplication
@EntityScan(basePackages = "com.sbrent.entity")
@EnableJpaRepositories(basePackages = "com.sbrent.repository")
public class SbRentBeApplication {

	public static void main(String[] args) {
		SpringApplication.run(SbRentBeApplication.class, args);
	}

}
