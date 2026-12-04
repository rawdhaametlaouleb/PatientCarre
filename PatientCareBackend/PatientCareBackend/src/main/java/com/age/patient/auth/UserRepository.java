package com.age.patient.auth;

import org.springframework.data.mongodb.repository.MongoRepository;
import java.util.List;

public interface UserRepository extends MongoRepository<User, String> {

    List<User> findAllByEmail(String email);

    boolean existsByEmail(String email);
}
