package com.patientcare.soap;

import com.mongodb.client.MongoClient;
import com.mongodb.client.MongoClients;
import com.mongodb.client.MongoCollection;
import com.mongodb.client.model.Filters;
import org.bson.Document;

import jakarta.ejb.Stateless;
import jakarta.jws.WebMethod;
import jakarta.jws.WebParam;
import jakarta.jws.WebService;

@Stateless
@WebService(serviceName = "PatientService")
public class PatientSoapService {

    private MongoCollection<Document> getCollection(MongoClient client) {
        return client.getDatabase("test").getCollection("patient");
    }

    @WebMethod
    public long compterPatients() {
        try (MongoClient client =
                     MongoClients.create("mongodb://localhost:27017")) {

            return getCollection(client).countDocuments();
        }
    }

    @WebMethod
    public String rechercherPatientParEmail(
            @WebParam(name = "email") String email) {

        if (email == null || email.isEmpty()) {
            return "Email invalide";
        }

        try (MongoClient client =
                     MongoClients.create("mongodb://localhost:27017")) {

            Document patient = getCollection(client)
                    .find(Filters.eq("email", email))
                    .first();

            if (patient == null) {
                return "Patient introuvable";
            }

            return patient.getString("prenom") + " "
                    + patient.getString("nom");

        } catch (Exception e) {
            return "Erreur MongoDB: " + e.getMessage();
        }
    }
}
