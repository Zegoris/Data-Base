CREATE DATABASE IF NOT EXISTS Brichko_Team_IST05;
USE Brichko_Team_IST05;

CREATE TABLE IF NOT EXISTS Strana (
    idStrana INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Strani VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS Region (
    idRegion INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Regiona VARCHAR(255) NOT NULL,
    Strana_idStrana INT NOT NULL,
    FOREIGN KEY (Strana_idStrana) REFERENCES Strana (idStrana)
);

CREATE TABLE IF NOT EXISTS Gorod (
    idGorod INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Goroda VARCHAR(255) NOT NULL,
    Region_idRegion INT NOT NULL,
    FOREIGN KEY (Region_idRegion) REFERENCES Region (idRegion)
);

CREATE TABLE IF NOT EXISTS Ulitsa (
    idUlitsa INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Ulitsi VARCHAR(255) NOT NULL,
    Nomer_Ulitsi VARCHAR(255) NOT NULL,
    Gorod_idGorod INT NOT NULL,
    FOREIGN KEY (Gorod_idGorod) REFERENCES Gorod (idGorod)
);

CREATE TABLE IF NOT EXISTS Dom (
    idDom INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Doma VARCHAR(255) NOT NULL,
    Nomer_Doma VARCHAR(255) NOT NULL,
    Ulitsa_idUlitsa INT NOT NULL,
    FOREIGN KEY (Ulitsa_idUlitsa) REFERENCES Ulitsa (idUlitsa)
);

CREATE TABLE IF NOT EXISTS Kvartira (
    idKvartira INT AUTO_INCREMENT PRIMARY KEY,
    Nomer_Kvartiri VARCHAR(255) NOT NULL,
    Dom_idDom INT NOT NULL,
    FOREIGN KEY (Dom_idDom) REFERENCES Dom (idDom)
);

CREATE TABLE IF NOT EXISTS VUZ (
    idVUZ INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_VUZa VARCHAR(255) NOT NULL,
    Adres_VUZa VARCHAR(255) NOT NULL,
    Dom_idDom INT NOT NULL,
    FOREIGN KEY (Dom_idDom) REFERENCES Dom (idDom)
);

CREATE TABLE IF NOT EXISTS Dolzhnost (
    idDolzhnost INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Dolzhnosti VARCHAR(255) NOT NULL,
    Oklad INT NOT NULL
);

CREATE TABLE IF NOT EXISTS Sotrudnik (
    idSotrudnik INT AUTO_INCREMENT PRIMARY KEY,
    Familia VARCHAR(255) NOT NULL,
    Imia VARCHAR(255) NOT NULL,
    Otchestvo VARCHAR(255),
    Data_Rojdenia DATE NOT NULL,
    Pol_Sotrudnika TINYINT NOT NULL,
    Seria_Nomer VARCHAR(255) NOT NULL,
    Kem_Vidan_Pasport VARCHAR(255) NOT NULL,
    Kogda_Vidan_Pasport DATE NOT NULL,
    Data_Priema_Na_Rabotu DATE NOT NULL,
    Data_Uvolnenia DATE,
    Dolzhnost_idDolzhnost INT NOT NULL,
    Adres_Prozhivania_idKvartira INT NOT NULL,
    Adres_Registracii_idKvartira1 INT NOT NULL,
    FOREIGN KEY (Dolzhnost_idDolzhnost) REFERENCES Dolzhnost (idDolzhnost),
    FOREIGN KEY (Adres_Prozhivania_idKvartira) REFERENCES Kvartira (idKvartira),
    FOREIGN KEY (Adres_Registracii_idKvartira1) REFERENCES Kvartira (idKvartira)
);

CREATE TABLE IF NOT EXISTS Diplom (
    idDiplom INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Obrazovania VARCHAR(255) NOT NULL,
    Nomer_Diploma VARCHAR(255) NOT NULL,
    Seria_Diploma VARCHAR(255) NOT NULL,
    VUZ_idVUZ INT NOT NULL,
    Sotrudnik_idSotrudnik INT NOT NULL,
    FOREIGN KEY (VUZ_idVUZ) REFERENCES VUZ (idVUZ),
    FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik (idSotrudnik)
);

CREATE TABLE IF NOT EXISTS Klient (
    idKlient INT AUTO_INCREMENT PRIMARY KEY,
    Familia VARCHAR(255) NOT NULL,
    Imia VARCHAR(255) NOT NULL,
    Otchestvo VARCHAR(255),
    Data_Rojdenia DATE NOT NULL,
    Pol_Klienta TINYINT NOT NULL,
    Seria_Nomer VARCHAR(255) NOT NULL,
    Kem_Vidan_Pasport VARCHAR(255) NOT NULL,
    Kogda_Vidan_Pasport DATE NOT NULL,
    Nomer_Polisa_OMS VARCHAR(255) NOT NULL,
    Nomer_DMS VARCHAR(45),
    Kvartira_idKvartira INT NOT NULL,
    FOREIGN KEY (Kvartira_idKvartira) REFERENCES Kvartira (idKvartira)
);

CREATE TABLE IF NOT EXISTS Kontakti (
    idKontakti INT AUTO_INCREMENT PRIMARY KEY,
    Nomer_Telefona VARCHAR(255),
    Email VARCHAR(255),
    Ssilka_Na_Vk VARCHAR(255),
    Klient_idKlient INT,
    Sotrudnik_idSotrudnik INT,
    FOREIGN KEY (Klient_idKlient) REFERENCES Klient (idKlient),
    FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik (idSotrudnik)
);

CREATE TABLE IF NOT EXISTS Med_Karta (
    idMed_Karta INT AUTO_INCREMENT PRIMARY KEY,
    Nomer_Med_Karti VARCHAR(45) NOT NULL,
    Indiv_osob TEXT,
    Data_Sozdania DATE NOT NULL,
    Klient_idKlient INT NOT NULL,
    FOREIGN KEY (Klient_idKlient) REFERENCES Klient (idKlient)
);

CREATE TABLE IF NOT EXISTS Allergii (
    idAllergii INT AUTO_INCREMENT PRIMARY KEY,
    Nazvania_Allergii VARCHAR(255) NOT NULL
);

CREATE TABLE IF NOT EXISTS Allergii_has_Med_Karta (
    Allergii_idAllergii INT NOT NULL,
    Med_Karta_idMed_Karta INT NOT NULL,
    PRIMARY KEY (Allergii_idAllergii, Med_Karta_idMed_Karta),
    FOREIGN KEY (Allergii_idAllergii) REFERENCES Allergii (idAllergii),
    FOREIGN KEY (Med_Karta_idMed_Karta) REFERENCES Med_Karta (idMed_Karta)
);

CREATE TABLE IF NOT EXISTS Kabineti (
    idKabineti INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Kabineta VARCHAR(255) NOT NULL,
    Nomer_Kabineta INT NOT NULL
);

CREATE TABLE IF NOT EXISTS Nomenklatura (
    idNomenklatura INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie VARCHAR(255) NOT NULL,
    Usluga TINYINT NOT NULL,
    Opisanie TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS Price_List (
    idPrice_List INT AUTO_INCREMENT PRIMARY KEY,
    Nazvanie_Uslugi VARCHAR(255) NOT NULL,
    Data_Ceni DATE NOT NULL,
    Cena VARCHAR(45) NOT NULL,
    Nomenklatura_idNomenklatura INT NOT NULL,
    FOREIGN KEY (Nomenklatura_idNomenklatura) REFERENCES Nomenklatura (idNomenklatura)
);

CREATE TABLE IF NOT EXISTS Inventar (
    idInventar INT AUTO_INCREMENT PRIMARY KEY,
    Stoimost_Inventaria INT NOT NULL,
    Data_Priobritenia DATE NOT NULL,
    Data_Spisania DATE,
    Sotrudnik_idSotrudnik INT NOT NULL,
    Nomenklatura_idNomenklatura INT NOT NULL,
    FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik (idSotrudnik),
    FOREIGN KEY (Nomenklatura_idNomenklatura) REFERENCES Nomenklatura (idNomenklatura)
);

CREATE TABLE IF NOT EXISTS Istoria_Obrasheni (
    idIstoria_Obrasheni INT AUTO_INCREMENT PRIMARY KEY,
    Data_Obrashenia DATE NOT NULL,
    Zhalobi_Pacienta TEXT NOT NULL,
    Kabinet INT NOT NULL,
    Zakluchenie_Vracha TEXT,
    Med_Karta_idMed_Karta INT NOT NULL,
    Sotrudnik_idSotrudnik INT NOT NULL,
    Kabineti_idKabineti INT NOT NULL,
    Summa_Obrashenia DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (Med_Karta_idMed_Karta) REFERENCES Med_Karta (idMed_Karta),
    FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik (idSotrudnik),
    FOREIGN KEY (Kabineti_idKabineti) REFERENCES Kabineti (idKabineti)
);

CREATE TABLE IF NOT EXISTS Price_List_has_Istoria_Obrasheni (
    Istoria_Obrasheni_idIstoria_Obrasheni INT NOT NULL,
    Price_List_idPrice_List INT NOT NULL,
    PRIMARY KEY (Istoria_Obrasheni_idIstoria_Obrasheni, Price_List_idPrice_List),
    FOREIGN KEY (Istoria_Obrasheni_idIstoria_Obrasheni) REFERENCES Istoria_Obrasheni (idIstoria_Obrasheni),
    FOREIGN KEY (Price_List_idPrice_List) REFERENCES Price_List (idPrice_List)
);

CREATE TABLE IF NOT EXISTS Reestr_Uslug (
    idReestr INT AUTO_INCREMENT PRIMARY KEY,
    Istoria_Obrasheni_idIstoria_Obrasheni INT NOT NULL,
    Price_List_idPrice_List INT NOT NULL,
    Nomenklatura_idNomenklatura INT NOT NULL,
    Inventar_idInventar INT NULL,
    Data_Obrashenia DATE NOT NULL,
    Sotrudnik_idSotrudnik INT NOT NULL,
    Cena_Bazovaya DECIMAL(12,2) NOT NULL,
    Procent_Skidki DECIMAL(5,2) NOT NULL,
    Summa_Skidki DECIMAL(12,2) NOT NULL,
    Summa_K_Oplate DECIMAL(12,2) NOT NULL,
    Data_Provedenia DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_obr_price (Istoria_Obrasheni_idIstoria_Obrasheni, Price_List_idPrice_List)
);

CREATE TABLE IF NOT EXISTS Zhurnal_Oshibok (
    idZhurnal INT AUTO_INCREMENT PRIMARY KEY,
    Zapusk_ID VARCHAR(36) NOT NULL,
    Data_Zapisi DATETIME DEFAULT CURRENT_TIMESTAMP,
    Tip_Zapisi VARCHAR(20) NOT NULL,
    Kod_Oshibki VARCHAR(20) NOT NULL,
    Istoria_Obrasheni_idIstoria_Obrasheni INT NULL,
    Soobshenie TEXT NOT NULL
);

