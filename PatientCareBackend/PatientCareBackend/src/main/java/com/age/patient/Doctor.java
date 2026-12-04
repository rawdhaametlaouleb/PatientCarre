package com.age.patient;

public class Doctor {

    private String id;
    private String nom;
    private String prenom;
    private String specialite;
    private String telephone;
    private String email;

    public Doctor() {
    }

    public Doctor(String id, String nom, String prenom,
                  String specialite, String telephone, String email) {
        this.id = id;
        this.nom = nom;
        this.prenom = prenom;
        this.specialite = specialite;
        this.telephone = telephone;
        this.email = email;
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }

    public String getSpecialite() { return specialite; }
    public void setSpecialite(String specialite) {
        this.specialite = specialite;
    }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) {
        this.telephone = telephone;
    }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
}