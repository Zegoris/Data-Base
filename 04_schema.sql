
CREATE DATABASE Brichko_IST05_test CHARACTER SET utf8mb4;
USE Brichko_IST05_test;
SET NAMES utf8mb4;

CREATE TABLE Strana (
  idStrana INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Strani VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Region (
  idRegion INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Regiona VARCHAR(50) NOT NULL,
  Strana_idStrana INT NOT NULL,
  FOREIGN KEY (Strana_idStrana) REFERENCES Strana(idStrana)
) ENGINE=InnoDB;

CREATE TABLE Gorod (
  idGorod INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Goroda VARCHAR(50) NOT NULL,
  Region_idRegion INT NOT NULL,
  FOREIGN KEY (Region_idRegion) REFERENCES Region(idRegion)
) ENGINE=InnoDB;

CREATE TABLE Ulitsa (
  idUlitsa INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Ulitsi VARCHAR(50) NOT NULL,
  Nomer_Ulitsi VARCHAR(5) NOT NULL,
  Gorod_idGorod INT NOT NULL,
  FOREIGN KEY (Gorod_idGorod) REFERENCES Gorod(idGorod)
) ENGINE=InnoDB;

CREATE TABLE Dom (
  idDom INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Doma VARCHAR(50) NOT NULL,
  Nomer_Doma VARCHAR(5) NOT NULL,
  Ulitsa_idUlitsa INT NOT NULL,
  FOREIGN KEY (Ulitsa_idUlitsa) REFERENCES Ulitsa(idUlitsa)
) ENGINE=InnoDB;

CREATE TABLE Kvartira (
  idKvartira INT AUTO_INCREMENT PRIMARY KEY,
  Nomer_Kvartiri VARCHAR(50) NOT NULL,
  Dom_idDom INT NOT NULL,
  FOREIGN KEY (Dom_idDom) REFERENCES Dom(idDom)
) ENGINE=InnoDB;

CREATE TABLE Dolzhnost (
  idDolzhnost INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Dolzhnosti VARCHAR(50) NOT NULL,
  Oklad INT NOT NULL CHECK(Oklad>0)
) ENGINE=InnoDB;

CREATE TABLE Kabineti (
  idKabineti INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Kabineta VARCHAR(50) NOT NULL,
  Nomer_Kabineta INT NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE Sotrudnik (
  idSotrudnik INT AUTO_INCREMENT PRIMARY KEY,
  Familia VARCHAR(50) NOT NULL,
  Imia VARCHAR(50) NOT NULL,
  Otchestvo VARCHAR(50) NOT NULL,
  Data_Rojdenia DATE NOT NULL,
  Pol_Sotrudnika TINYINT NOT NULL,
  Seria_Nomer VARCHAR(10) NOT NULL,
  Kem_Vidan_Pasport VARCHAR(100) NOT NULL,
  Kogda_Vidan_Pasport DATE NOT NULL,
  Data_Priema_Na_Rabotu DATE NOT NULL,
  Data_Uvolnenia DATE,
  Dolzhnost_idDolzhnost INT NOT NULL,
  Adres_Prozhivania_idKvartira INT NOT NULL,
  Adres_Registracii_idKvartira1 INT NOT NULL,
  FOREIGN KEY (Dolzhnost_idDolzhnost) REFERENCES Dolzhnost(idDolzhnost),
  FOREIGN KEY (Adres_Prozhivania_idKvartira) REFERENCES Kvartira(idKvartira),
  FOREIGN KEY (Adres_Registracii_idKvartira1) REFERENCES Kvartira(idKvartira)
) ENGINE=InnoDB;

CREATE TABLE Klient (
  idKlient INT AUTO_INCREMENT PRIMARY KEY,
  Familia VARCHAR(50) NOT NULL,
  Imia VARCHAR(50) NOT NULL,
  Otchestvo VARCHAR(50) NOT NULL,
  Data_Rojdenia DATE NOT NULL,
  Pol_Klienta TINYINT NOT NULL,
  Seria_Nomer VARCHAR(10) NOT NULL,
  Kem_Vidan_Pasport VARCHAR(100) NOT NULL,
  Kogda_Vidan_Pasport DATE NOT NULL,
  Nomer_Polisa_OMS VARCHAR(45) NOT NULL,
  Nomer_DMS VARCHAR(45),
  Kvartira_idKvartira INT NOT NULL,
  FOREIGN KEY (Kvartira_idKvartira) REFERENCES Kvartira(idKvartira)
) ENGINE=InnoDB;

CREATE TABLE Kontakti (
  idKontakti INT AUTO_INCREMENT PRIMARY KEY,
  Nomer_Telefona VARCHAR(13) NOT NULL,
  Email VARCHAR(100) NOT NULL,
  Ssilka_Na_Vk VARCHAR(50),
  Klient_idKlient INT,
  Sotrudnik_idSotrudnik INT,
  CHECK ((Klient_idKlient IS NULL) <> (Sotrudnik_idSotrudnik IS NULL)),
  FOREIGN KEY (Klient_idKlient) REFERENCES Klient(idKlient),
  FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik(idSotrudnik)
) ENGINE=InnoDB;

CREATE TABLE VUZ (
  idVUZ INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_VUZa VARCHAR(50) NOT NULL,
  Adres_VUZa VARCHAR(50) NOT NULL,
  Dom_idDom INT NOT NULL,
  FOREIGN KEY (Dom_idDom) REFERENCES Dom(idDom)
) ENGINE=InnoDB;

CREATE TABLE Diplom (
  idDiplom INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Obrazovania VARCHAR(50) NOT NULL,
  Nomer_Diploma VARCHAR(50) NOT NULL,
  Seria_Diploma VARCHAR(50) NOT NULL,
  VUZ_idVUZ INT NOT NULL,
  Sotrudnik_idSotrudnik INT NOT NULL,
  FOREIGN KEY (VUZ_idVUZ) REFERENCES VUZ(idVUZ),
  FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik(idSotrudnik)
) ENGINE=InnoDB;

CREATE TABLE Med_Karta (
  idMed_Karta INT AUTO_INCREMENT PRIMARY KEY,
  Nomer_Med_Karti VARCHAR(10) NOT NULL,
  Indiv_osob LONGTEXT NOT NULL,
  Data_Sozdania DATE NOT NULL,
  Klient_idKlient INT NOT NULL,
  FOREIGN KEY (Klient_idKlient) REFERENCES Klient(idKlient), UNIQUE(Nomer_Med_Karti)
) ENGINE=InnoDB;

CREATE TABLE Allergii (
  idAllergii INT AUTO_INCREMENT PRIMARY KEY,
  Nazvania_Allergii VARCHAR(45) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Allergii_has_Med_Karta (
  Allergii_idAllergii INT NOT NULL,
  Med_Karta_idMed_Karta INT NOT NULL,
  FOREIGN KEY (Allergii_idAllergii) REFERENCES Allergii(idAllergii),
  FOREIGN KEY (Med_Karta_idMed_Karta) REFERENCES Med_Karta(idMed_Karta), PRIMARY KEY(Allergii_idAllergii,Med_Karta_idMed_Karta)
) ENGINE=InnoDB;

CREATE TABLE Nomenklatura (
  idNomenklatura INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie VARCHAR(45) NOT NULL,
  Usluga TINYINT NOT NULL,
  Opisanie VARCHAR(45) NOT NULL, CHECK(Usluga IN (0,1))
) ENGINE=InnoDB;

CREATE TABLE Price_List (
  idPrice_List INT AUTO_INCREMENT PRIMARY KEY,
  Nazvanie_Uslugi VARCHAR(45) NOT NULL,
  Data_Ceni DATE NOT NULL,
  Cena VARCHAR(45) NOT NULL,
  Nomenklatura_idNomenklatura INT NOT NULL,
  FOREIGN KEY (Nomenklatura_idNomenklatura) REFERENCES Nomenklatura(idNomenklatura)
) ENGINE=InnoDB;

CREATE TABLE Inventar (
  idInventar INT AUTO_INCREMENT PRIMARY KEY,
  Stoimost_Inventaria INT NOT NULL,
  Data_Priobritenia DATE NOT NULL,
  Data_Spisania DATE,
  Sotrudnik_idSotrudnik INT NOT NULL,
  Nomenklatura_idNomenklatura INT NOT NULL,
  FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik(idSotrudnik),
  FOREIGN KEY (Nomenklatura_idNomenklatura) REFERENCES Nomenklatura(idNomenklatura), CHECK(Data_Spisania IS NULL OR Data_Spisania>=Data_Priobritenia)
) ENGINE=InnoDB;

CREATE TABLE Istoria_Obrasheni (
  idIstoria_Obrasheni INT AUTO_INCREMENT PRIMARY KEY,
  Data_Obrashenia DATE NOT NULL,
  Zhalobi_Pacienta LONGTEXT NOT NULL,
  Kabinet INT NOT NULL,
  Zakluchenie_Vracha VARCHAR(100) NOT NULL,
  Med_Karta_idMed_Karta INT NOT NULL,
  Sotrudnik_idSotrudnik INT NOT NULL,
  Kabineti_idKabineti INT NOT NULL,
  Summa_Obrashenia DECIMAL(12,2) NOT NULL DEFAULT 0,
  INDEX idx_visit_day (Data_Obrashenia),
  FOREIGN KEY (Med_Karta_idMed_Karta) REFERENCES Med_Karta(idMed_Karta),
  FOREIGN KEY (Sotrudnik_idSotrudnik) REFERENCES Sotrudnik(idSotrudnik),
  FOREIGN KEY (Kabineti_idKabineti) REFERENCES Kabineti(idKabineti)
) ENGINE=InnoDB;

CREATE TABLE Price_List_has_Istoria_Obrasheni (
  Istoria_Obrasheni_idIstoria_Obrasheni INT NOT NULL,
  Price_List_idPrice_List INT NOT NULL,
  FOREIGN KEY (Istoria_Obrasheni_idIstoria_Obrasheni) REFERENCES Istoria_Obrasheni(idIstoria_Obrasheni),
  FOREIGN KEY (Price_List_idPrice_List) REFERENCES Price_List(idPrice_List), PRIMARY KEY(Istoria_Obrasheni_idIstoria_Obrasheni,Price_List_idPrice_List)
) ENGINE=InnoDB;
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

    