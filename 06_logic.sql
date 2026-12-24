USE Brichko_Team_IST05;

-- З1
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Med_Karta.Nomer_Med_Karti AS "Мед. карта",
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Сотрудника",
    Istoria_Obrasheni.Data_Obrashenia AS "Дата обращения",
    Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
FROM Brichko_Team_IST05.Istoria_Obrasheni
JOIN Brichko_Team_IST05.Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
JOIN Brichko_Team_IST05.Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
JOIN Brichko_Team_IST05.Klient ON Med_Karta.Klient_idKlient = Klient.idKlient;


-- З2
SELECT 
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Врача",
    Dolzhnost.Nazvanie_Dolzhnosti AS "Должность",
    COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) AS "Кол-во приемов",
    SUM(Price_List.Cena) AS "Выручка врача",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Brichko_Team_IST05.Price_List_has_Istoria_Obrasheni 
     JOIN Brichko_Team_IST05.Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List) AS "Общая выручка клиники",
     
    ROUND((SUM(Price_List.Cena) / (SELECT SUM(Price_List.Cena) FROM Brichko_Team_IST05.Price_List_has_Istoria_Obrasheni JOIN Brichko_Team_IST05.Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List)) * 100, 2) AS "Доля в выручке, %",
    
    DENSE_RANK() OVER (ORDER BY SUM(Price_List.Cena) DESC) AS "Место в рейтинге",
    
    CASE 
        WHEN SUM(Price_List.Cena) >= 7000 THEN 'Топ-специалист'
        WHEN SUM(Price_List.Cena) >= 4000 THEN 'Стабильный доход'
        ELSE 'Низкая выручка'
    END AS "Категория врача"
FROM Brichko_Team_IST05.Sotrudnik
JOIN Brichko_Team_IST05.Dolzhnost ON Sotrudnik.Dolzhnost_idDolzhnost = Dolzhnost.idDolzhnost
LEFT JOIN Brichko_Team_IST05.Istoria_Obrasheni ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
LEFT JOIN Brichko_Team_IST05.Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
LEFT JOIN Brichko_Team_IST05.Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
GROUP BY Sotrudnik.idSotrudnik, Sotrudnik.Familia, Sotrudnik.Imia, Sotrudnik.Otchestvo, Dolzhnost.Nazvanie_Dolzhnosti
ORDER BY SUM(Price_List.Cena) DESC, COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) DESC;


-- З3
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Klient.Data_Rojdenia AS "Дата рождения",
    GROUP_CONCAT(Allergii.Nazvania_Allergii SEPARATOR ', ') AS "Список аллергий",
    COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) AS "Кол-во аллергий",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Brichko_Team_IST05.Istoria_Obrasheni
     JOIN Brichko_Team_IST05.Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
     JOIN Brichko_Team_IST05.Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
     JOIN Brichko_Team_IST05.Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
     WHERE Med_Karta.Klient_idKlient = Klient.idKlient) AS "Общие траты на услуги (руб.)",
     
    CONCAT(Strana.Nazvanie_Strani, ', ', Region.Nazvanie_Regiona, ', ', Gorod.Nazvanie_Goroda, ', ул. ', Ulitsa.Nazvanie_Ulitsi, ', д. ', Dom.Nomer_Doma, ', кв. ', Kvartira.Nomer_Kvartiri) AS "Полный адрес проживания"
 
FROM Brichko_Team_IST05.Klient
JOIN Brichko_Team_IST05.Med_Karta ON Klient.idKlient = Med_Karta.Klient_idKlient
JOIN Brichko_Team_IST05.Allergii_has_Med_Karta ON Med_Karta.idMed_Karta = Allergii_has_Med_Karta.Med_Karta_idMed_Karta
JOIN Brichko_Team_IST05.Allergii ON Allergii_has_Med_Karta.Allergii_idAllergii = Allergii.idAllergii
 
JOIN Brichko_Team_IST05.Kvartira ON Klient.Kvartira_idKvartira = Kvartira.idKvartira
JOIN Brichko_Team_IST05.Dom ON Kvartira.Dom_idDom = Dom.idDom
JOIN Brichko_Team_IST05.Ulitsa ON Dom.Ulitsa_idUlitsa = Ulitsa.idUlitsa
JOIN Brichko_Team_IST05.Gorod ON Ulitsa.Gorod_idGorod = Gorod.idGorod
JOIN Brichko_Team_IST05.Region ON Gorod.Region_idRegion = Region.idRegion
JOIN Brichko_Team_IST05.Strana ON Region.Strana_idStrana = Strana.idStrana
 
GROUP BY Klient.idKlient, Klient.Familia, Klient.Imia, Klient.Otchestvo, Klient.Data_Rojdenia,
         Strana.Nazvanie_Strani, Region.Nazvanie_Regiona, Gorod.Nazvanie_Goroda, Ulitsa.Nazvanie_Ulitsi, Dom.Nomer_Doma, Kvartira.Nomer_Kvartiri
 
HAVING COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) >= 2
 
ORDER BY COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) DESC;

DELIMITER $$

-- Поиск клиента
CREATE PROCEDURE IF NOT EXISTS Brichko_Team_IST05.`Poisk_Klientov`(
    IN p_Familia VARCHAR(50),
    IN p_Pol TINYINT,
    OUT p_Kolichestvo INT
)
BEGIN
    DECLARE v_Familia VARCHAR(50);
    
    IF p_Pol IS NOT NULL AND p_Pol NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Ошибка: параметр p_Pol должен принимать значения 0, 1 или NULL';
    END IF;

    SET v_Familia = NULLIF(TRIM(p_Familia), '');

    SELECT COUNT(*) INTO p_Kolichestvo
    FROM Klient
    WHERE (v_Familia IS NULL OR Klient.Familia LIKE CONCAT('%', v_Familia, '%'))
      AND (p_Pol IS NULL OR Klient.Pol_Klienta = p_Pol);

    SELECT 
        Klient.idKlient AS "ID Клиента",
        CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Клиента",
        Klient.Data_Rojdenia AS "Дата рождения",
        TIMESTAMPDIFF(YEAR, Klient.Data_Rojdenia, CURDATE()) AS "Возраст",
        CASE 
            WHEN Klient.Pol_Klienta = 1 THEN 'Мужской'
            WHEN Klient.Pol_Klienta = 0 THEN 'Женский'
            ELSE 'Не указан'
        END AS "Пол",
        COALESCE(NULLIF(Klient.Nomer_Polisa_OMS, ''), 'Полис ОМС не указан') AS "Полис ОМС",
        COALESCE(NULLIF(Klient.Nomer_DMS, ''), 'Полис ДМС не указан') AS "Полис ДМС",
        COALESCE(Med_Karta.Nomer_Med_Karti, 'Карта не заведена') AS "Номер мед. карты"
    FROM Klient
    LEFT JOIN Med_Karta ON Klient.idKlient = Med_Karta.Klient_idKlient
    WHERE (v_Familia IS NULL OR Klient.Familia LIKE CONCAT('%', v_Familia, '%'))
      AND (p_Pol IS NULL OR Klient.Pol_Klienta = p_Pol)
    ORDER BY Klient.Familia, Klient.Imia, Klient.Otchestvo;

END$$

-- Регистрация обращения
CREATE PROCEDURE IF NOT EXISTS Brichko_Team_IST05.`Registracia_Obrashenia`(
    IN p_idMed_Karta INT,
    IN p_idSotrudnik INT,
    IN p_idKabineti INT,
    IN p_Data_Obrashenia DATE,
    IN p_Zhalobi TEXT,
    IN p_Zakluchenie VARCHAR(100),
    IN p_idNomenklatura INT,
    OUT p_idObrashenia INT,
    OUT p_Cena_Uslugi DECIMAL(12,2),
    OUT p_Kol_Za_Mesiac INT
)
BEGIN
    DECLARE v_Data DATE;
    DECLARE v_Data_Priema DATE;
    DECLARE v_Data_Uvolnenia DATE;
    DECLARE v_Nomer_Kabineta INT;
    DECLARE v_Usluga TINYINT;
    DECLARE v_idPrice_List INT;
    DECLARE v_Cena_Str VARCHAR(45);
    DECLARE v_Proverka INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_Data = COALESCE(p_Data_Obrashenia, CURDATE());

    IF v_Data > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Дата обращения не может превышать текущую дату';
    END IF;
    IF p_Zhalobi IS NULL OR TRIM(p_Zhalobi) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Жалобы пациента не могут быть пустыми';
    END IF;
    IF p_Zakluchenie IS NULL OR TRIM(p_Zakluchenie) = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Заключение врача не может быть пустым';
    END IF;

    SELECT COUNT(*) INTO v_Proverka FROM Med_Karta WHERE idMed_Karta = p_idMed_Karta;
    IF v_Proverka = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Медицинская карта с указанным кодом не найдена';
    END IF;

    SELECT COUNT(*) INTO v_Proverka FROM Sotrudnik WHERE idSotrudnik = p_idSotrudnik;
    IF v_Proverka = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Сотрудник с указанным кодом не найден';
    END IF;

    SELECT Data_Priema_Na_Rabotu, Data_Uvolnenia INTO v_Data_Priema, v_Data_Uvolnenia
    FROM Sotrudnik WHERE idSotrudnik = p_idSotrudnik;

    IF v_Data < v_Data_Priema OR (v_Data_Uvolnenia IS NOT NULL AND v_Data > v_Data_Uvolnenia) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Сотрудник не состоял в штате';
    END IF;

    SELECT COUNT(*) INTO v_Proverka FROM Diplom WHERE Sotrudnik_idSotrudnik = p_idSotrudnik;
    IF v_Proverka = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'У сотрудника отсутствуют сведения об образовании';
    END IF;

    SELECT Nomer_Kabineta INTO v_Nomer_Kabineta FROM Kabineti WHERE idKabineti = p_idKabineti;
    IF v_Nomer_Kabineta IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Кабинет с указанным кодом не найден';
    END IF;

    SELECT usluga INTO v_Usluga FROM Nomenklatura WHERE idNomenklatura = p_idNomenklatura;
    IF v_Usluga IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Номенклатурная позиция не найдена';
    END IF;
    IF v_Usluga <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Позиция не является услугой';
    END IF;

    SELECT idPrice_List, Cena INTO v_idPrice_List, v_Cena_Str
    FROM Price_List
    WHERE Nomenklatura_idNomenklatura = p_idNomenklatura
      AND Data_Ceni <= v_Data
    ORDER BY Data_Ceni DESC, idPrice_List DESC
    LIMIT 1;

    IF v_idPrice_List IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'На дату приёма не установлена цена услуги';
    END IF;

    IF TRIM(v_Cena_Str) NOT REGEXP '^[0-9]+([.,][0-9]{1,2})?$' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Некорректный формат цены в прейскуранте';
    END IF;

    SET p_Cena_Uslugi = CAST(REPLACE(TRIM(v_Cena_Str), ',', '.') AS DECIMAL(12,2));
    IF p_Cena_Uslugi <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Цена услуги должна быть положительной';
    END IF;

    SELECT COUNT(*) INTO v_Proverka
    FROM Istoria_Obrasheni
    WHERE Med_Karta_idMed_Karta = p_idMed_Karta
      AND Sotrudnik_idSotrudnik = p_idSotrudnik
      AND Data_Obrashenia = v_Data;

    IF v_Proverka > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Обращение уже зарегистрировано';
    END IF;

    START TRANSACTION;

    INSERT INTO Istoria_Obrasheni (
        Data_Obrashenia, Zhalobi_Pacienta, Kabinet, Zakluchenie_Vracha,
        Med_Karta_idMed_Karta, Sotrudnik_idSotrudnik, Kabineti_idKabineti
    ) VALUES (
        v_Data, TRIM(p_Zhalobi), v_Nomer_Kabineta, TRIM(p_Zakluchenie),
        p_idMed_Karta, p_idSotrudnik, p_idKabineti
    );

    SET p_idObrashenia = LAST_INSERT_ID();

    INSERT INTO Price_List_has_Istoria_Obrasheni (
        Price_List_idPrice_List, Istoria_Obrasheni_idIstoria_Obrasheni
    ) VALUES (
        v_idPrice_List, p_idObrashenia
    );

    COMMIT;

    SELECT COUNT(*) INTO p_Kol_Za_Mesiac
    FROM Istoria_Obrasheni
    WHERE Med_Karta_idMed_Karta = p_idMed_Karta
      AND YEAR(Data_Obrashenia) = YEAR(v_Data)
      AND MONTH(Data_Obrashenia) = MONTH(v_Data);

    SELECT 
        Istoria_Obrasheni.idIstoria_Obrasheni AS "Код обращения",
        Istoria_Obrasheni.Data_Obrashenia AS "Дата приёма",
        CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "Пациент",
        CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "Врач",
        Istoria_Obrasheni.Kabinet AS "Кабинет",
        Price_List.Nazvanie_Uslugi AS "Оказанная услуга",
        p_Cena_Uslugi AS "Стоимость (руб.)",
        Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
    FROM Istoria_Obrasheni
    JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
    JOIN Klient ON Med_Karta.Klient_idKlient = Klient.idKlient
    JOIN Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
    JOIN Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
    JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
    WHERE Istoria_Obrasheni.idIstoria_Obrasheni = p_idObrashenia;

END$$

-- Расчёт и проведение периода
CREATE PROCEDURE IF NOT EXISTS Brichko_Team_IST05.`Zakrytie_Perioda`(
    IN p_Data_Nachala DATE,
    IN p_Data_Okonchania DATE,
    IN p_idSotrudnik INT,
    IN p_idKabineti INT,
    IN p_idGorod INT,
    IN p_Rezhim VARCHAR(12),
    OUT p_Kol_Obrasheniy INT,
    OUT p_Kol_Strok INT,
    OUT p_Summa_Bazovaya DECIMAL(12,2),
    OUT p_Summa_Skidki DECIMAL(12,2),
    OUT p_Summa_K_Oplate DECIMAL(12,2),
    OUT p_Kol_Oshibok INT
)
BEGIN
    DECLARE v_Rezhim VARCHAR(12);
    DECLARE v_Zapusk_ID VARCHAR(36);
    DECLARE v_SQL TEXT;
    DECLARE v_Done INT DEFAULT 0;

    DECLARE v_idObr INT;
    DECLARE v_Data_Obr DATE;
    DECLARE v_idSotr INT;
    DECLARE v_Data_Priema DATE;
    DECLARE v_Data_Uvoln DATE;
    DECLARE v_Data_Rozhd DATE;
    DECLARE v_Polis_DMS VARCHAR(45);

    DECLARE v_Kol_Uslug INT;
    DECLARE v_Plohih_Cen INT;
    DECLARE v_Uzhe_V_Reestre INT;
    DECLARE v_Vozrast INT;
    DECLARE v_Procent_Skidki DECIMAL(5,2);

    DECLARE cur_Obrashenia CURSOR FOR
        SELECT idIstoria_Obrasheni, Data_Obrashenia, Sotrudnik_idSotrudnik,
               Data_Priema_Na_Rabotu, Data_Uvolnenia, Data_Rojdenia, Nomer_DMS
        FROM tmp_Obrashenia
        ORDER BY Data_Obrashenia, idIstoria_Obrasheni;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;

    SET v_Rezhim = UPPER(COALESCE(NULLIF(TRIM(p_Rezhim), ''), 'RASCET'));
    IF v_Rezhim NOT IN ('RASCET', 'PROVEDENIE') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Режим должен быть RASCET или PROVEDENIE';
    END IF;

    IF p_Data_Nachala IS NULL OR p_Data_Okonchania IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Границы периода обязательны';
    END IF;
    IF p_Data_Nachala > p_Data_Okonchania THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Дата начала не может превышать дату окончания';
    END IF;
    IF p_Data_Okonchania > CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Дата окончания не может быть в будущем';
    END IF;
    IF DATEDIFF(p_Data_Okonchania, p_Data_Nachala) > 366 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Продолжительность периода не может превышать 366 дней';
    END IF;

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

    DROP TEMPORARY TABLE IF EXISTS tmp_Obrashenia;
    CREATE TEMPORARY TABLE tmp_Obrashenia (
        idIstoria_Obrasheni INT PRIMARY KEY,
        Data_Obrashenia DATE,
        Sotrudnik_idSotrudnik INT,
        Data_Priema_Na_Rabotu DATE,
        Data_Uvolnenia DATE,
        Data_Rojdenia DATE,
        Nomer_DMS VARCHAR(45)
    );

    DROP TEMPORARY TABLE IF EXISTS tmp_Reestr;
    CREATE TEMPORARY TABLE tmp_Reestr (
        idTemp INT AUTO_INCREMENT PRIMARY KEY,
        Istoria_Obrasheni_idIstoria_Obrasheni INT,
        Price_List_idPrice_List INT,
        Nomenklatura_idNomenklatura INT,
        Inventar_idInventar INT NULL,
        Usluga TINYINT,
        Data_Obrashenia DATE,
        Sotrudnik_idSotrudnik INT,
        Cena_Bazovaya DECIMAL(12,2),
        Procent_Skidki DECIMAL(5,2),
        Summa_Skidki DECIMAL(12,2),
        Summa_K_Oplate DECIMAL(12,2)
    );

    DROP TEMPORARY TABLE IF EXISTS tmp_Zhurnal;
    CREATE TEMPORARY TABLE tmp_Zhurnal (
        idTemp INT AUTO_INCREMENT PRIMARY KEY,
        Tip_Zapisi VARCHAR(20),
        Kod_Oshibki VARCHAR(20),
        Istoria_Obrasheni_idIstoria_Obrasheni INT NULL,
        Soobshenie TEXT
    );

    SET v_Zapusk_ID = UUID();
    SET p_Kol_Obrasheniy = 0;
    SET p_Kol_Strok = 0;
    SET p_Summa_Bazovaya = 0.00;
    SET p_Summa_Skidki = 0.00;
    SET p_Summa_K_Oplate = 0.00;
    SET p_Kol_Oshibok = 0;

    SET v_SQL = CONCAT(
        'INSERT INTO tmp_Obrashenia ',
        'SELECT Istoria_Obrasheni.idIstoria_Obrasheni, Istoria_Obrasheni.Data_Obrashenia, ',
        'Istoria_Obrasheni.Sotrudnik_idSotrudnik, Sotrudnik.Data_Priema_Na_Rabotu, ',
        'Sotrudnik.Data_Uvolnenia, Klient.Data_Rojdenia, Klient.Nomer_DMS ',
        'FROM Istoria_Obrasheni ',
        'JOIN Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik ',
        'JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta ',
        'JOIN Klient ON Med_Karta.Klient_idKlient = Klient.idKlient '
    );

    IF p_idGorod IS NOT NULL THEN
        SET v_SQL = CONCAT(
            v_SQL,
            'JOIN Kvartira ON Klient.Kvartira_idKvartira = Kvartira.idKvartira ',
            'JOIN Dom ON Kvartira.Dom_idDom = Dom.idDom ',
            'JOIN Ulitsa ON Dom.Ulitsa_idUlitsa = Ulitsa.idUlitsa '
        );
    END IF;

    SET v_SQL = CONCAT(v_SQL, 'WHERE Istoria_Obrasheni.Data_Obrashenia BETWEEN ? AND ? ');

    IF p_idSotrudnik IS NOT NULL THEN
        SET v_SQL = CONCAT(v_SQL, 'AND Istoria_Obrasheni.Sotrudnik_idSotrudnik = ', CAST(p_idSotrudnik AS SIGNED), ' ');
    END IF;
    IF p_idKabineti IS NOT NULL THEN
        SET v_SQL = CONCAT(v_SQL, 'AND Istoria_Obrasheni.Kabineti_idKabineti = ', CAST(p_idKabineti AS SIGNED), ' ');
    END IF;
    IF p_idGorod IS NOT NULL THEN
        SET v_SQL = CONCAT(v_SQL, 'AND Ulitsa.Gorod_idGorod = ', CAST(p_idGorod AS SIGNED), ' ');
    END IF;

    SET @br_sql = v_SQL;
    PREPARE stmt_Otbor FROM @br_sql;
    SET @d_nach = p_Data_Nachala;
    SET @d_kon = p_Data_Okonchania;
    EXECUTE stmt_Otbor USING @d_nach, @d_kon;
    DEALLOCATE PREPARE stmt_Otbor;

    START TRANSACTION;

    OPEN cur_Obrashenia;

    cikl_obrasheniy: LOOP
        FETCH cur_Obrashenia INTO v_idObr, v_Data_Obr, v_idSotr, v_Data_Priema, v_Data_Uvoln, v_Data_Rozhd, v_Polis_DMS;
        IF v_Done = 1 THEN
            LEAVE cikl_obrasheniy;
        END IF;

        SAVEPOINT sp_Obrashenie;

        SELECT COUNT(*) INTO v_Uzhe_V_Reestre
        FROM Reestr_Uslug
        WHERE Istoria_Obrasheni_idIstoria_Obrasheni = v_idObr;

        IF v_Uzhe_V_Reestre > 0 THEN
            ROLLBACK TO SAVEPOINT sp_Obrashenie;
            INSERT INTO tmp_Zhurnal (Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
            VALUES ('ПРЕДУПРЕЖДЕНИЕ', 'DUBL', v_idObr, 'Обращение уже включено в реестр ранее');
            ITERATE cikl_obrasheniy;
        END IF;

        IF v_Data_Obr < v_Data_Priema OR (v_Data_Uvoln IS NOT NULL AND v_Data_Obr > v_Data_Uvoln) THEN
            ROLLBACK TO SAVEPOINT sp_Obrashenie;
            INSERT INTO tmp_Zhurnal (Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
            VALUES ('ОШИБКА', 'DOPUSK', v_idObr, 'Сотрудник не состоял в штате на дату обращения');
            SET p_Kol_Oshibok = p_Kol_Oshibok + 1;
            ITERATE cikl_obrasheniy;
        END IF;

        SELECT COUNT(*) INTO v_Kol_Uslug
        FROM Price_List_has_Istoria_Obrasheni
        WHERE Istoria_Obrasheni_idIstoria_Obrasheni = v_idObr;

        IF v_Kol_Uslug = 0 THEN
            ROLLBACK TO SAVEPOINT sp_Obrashenie;
            INSERT INTO tmp_Zhurnal (Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
            VALUES ('ПРЕДУПРЕЖДЕНИЕ', 'PUSTO', v_idObr, 'Обращение без строк услуг не включено в реестр');
            ITERATE cikl_obrasheniy;
        END IF;

        SELECT COUNT(*) INTO v_Plohih_Cen
        FROM Price_List_has_Istoria_Obrasheni
        JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
        WHERE Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni = v_idObr
          AND (Price_List.Data_Ceni > v_Data_Obr
               OR TRIM(Price_List.Cena) NOT REGEXP '^[0-9]+([.,][0-9]{1,2})?$');

        IF v_Plohih_Cen > 0 THEN
            ROLLBACK TO SAVEPOINT sp_Obrashenie;
            INSERT INTO tmp_Zhurnal (Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
            VALUES ('ОШИБКА', 'CENA', v_idObr, 'Некорректная цена либо дата цены превышает дату обращения');
            SET p_Kol_Oshibok = p_Kol_Oshibok + 1;
            ITERATE cikl_obrasheniy;
        END IF;

        SET v_Vozrast = TIMESTAMPDIFF(YEAR, v_Data_Rozhd, v_Data_Obr);
        SET v_Procent_Skidki = 0.00;

        IF v_Vozrast < 18 THEN
            SET v_Procent_Skidki = 15.00;
        ELSEIF v_Vozrast >= 65 THEN
            SET v_Procent_Skidki = 12.00;
        END IF;

        IF v_Polis_DMS IS NOT NULL AND TRIM(v_Polis_DMS) <> '' AND v_Procent_Skidki < 10.00 THEN
            SET v_Procent_Skidki = 10.00;
        END IF;

        INSERT INTO tmp_Reestr (
            Istoria_Obrasheni_idIstoria_Obrasheni, Price_List_idPrice_List,
				Nomenklatura_idNomenklatura, Usluga, Data_Obrashenia, Sotrudnik_idSotrudnik,
				Cena_Bazovaya, Procent_Skidki, Summa_Skidki, Summa_K_Oplate
			)
	SELECT
		v_idObr,
		Price_List.idPrice_List,
		Price_List.Nomenklatura_idNomenklatura,
		Nomenklatura.Usluga,
		v_Data_Obr,
		v_idSotr,
		CAST(REPLACE(TRIM(Price_List.Cena), ',', '.') AS DECIMAL(12,2)),
		v_Procent_Skidki,
		ROUND(CAST(REPLACE(TRIM(Price_List.Cena), ',', '.') AS DECIMAL(12,2)) * v_Procent_Skidki / 100, 2),
		CAST(REPLACE(TRIM(Price_List.Cena), ',', '.') AS DECIMAL(12,2)) - ROUND(CAST(REPLACE(TRIM(Price_List.Cena), ',', '.') AS DECIMAL(12,2)) * v_Procent_Skidki / 100, 2)
	FROM Price_List_has_Istoria_Obrasheni
	JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
	JOIN Nomenklatura ON Price_List.Nomenklatura_idNomenklatura = Nomenklatura.idNomenklatura
	WHERE Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni = v_idObr;
	SET p_Kol_Obrasheniy = p_Kol_Obrasheniy + 1;
	END LOOP cikl_obrasheniy;
	CLOSE cur_Obrashenia;

	DROP TEMPORARY TABLE IF EXISTS tmp_Spros;
	CREATE TEMPORARY TABLE tmp_Spros AS
	
	SELECT
		idTemp,
		Nomenklatura_idNomenklatura,
		Data_Obrashenia,
		ROW_NUMBER() OVER (
		PARTITION BY Nomenklatura_idNomenklatura
		ORDER BY Data_Obrashenia ASC, Istoria_Obrasheni_idIstoria_Obrasheni ASC, idTemp ASC
		) AS Nomer_FIFO
	FROM tmp_Reestr
	WHERE Usluga = 0;
	DROP TEMPORARY TABLE IF EXISTS tmp_Predlozhenie;
	CREATE TEMPORARY TABLE tmp_Predlozhenie AS
	
	SELECT
		idInventar,
		Nomenklatura_idNomenklatura,
		ROW_NUMBER() OVER (
		PARTITION BY Nomenklatura_idNomenklatura
		ORDER BY Data_Priobritenia ASC, idInventar ASC
		) AS Nomer_FIFO
	FROM Inventar
	WHERE Data_Spisania IS NULL
		AND Data_Priobritenia <= p_Data_Okonchania;
	UPDATE tmp_Reestr
	JOIN tmp_Spros ON tmp_Reestr.idTemp = tmp_Spros.idTemp
	JOIN tmp_Predlozhenie ON tmp_Spros.Nomenklatura_idNomenklatura = tmp_Predlozhenie.Nomenklatura_idNomenklatura
		AND tmp_Spros.Nomer_FIFO = tmp_Predlozhenie.Nomer_FIFO
	SET tmp_Reestr.Inventar_idInventar = tmp_Predlozhenie.idInventar;
	INSERT INTO tmp_Zhurnal (Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
	
	SELECT
		'ПРЕДУПРЕЖДЕНИЕ',
		'DEFICIT',
		tmp_Reestr.Istoria_Obrasheni_idIstoria_Obrasheni,
		CONCAT('Дефицит материала на складе: ', Nomenklatura.Nazvanie)
	FROM tmp_Reestr
	JOIN Nomenklatura ON tmp_Reestr.Nomenklatura_idNomenklatura = Nomenklatura.idNomenklatura
	WHERE tmp_Reestr.Usluga = 0 AND tmp_Reestr.Inventar_idInventar IS NULL;

	SELECT
	COUNT(*),
	COALESCE(SUM(Cena_Bazovaya), 0.00),
	COALESCE(SUM(Summa_Skidki), 0.00),
	COALESCE(SUM(Summa_K_Oplate), 0.00)
	INTO p_Kol_Strok, p_Summa_Bazovaya, p_Summa_Skidki, p_Summa_K_Oplate
	FROM tmp_Reestr;

	IF v_Rezhim = 'PROVEDENIE' THEN
		INSERT INTO Reestr_Uslug (
		Istoria_Obrasheni_idIstoria_Obrasheni, Price_List_idPrice_List,
		Nomenklatura_idNomenklatura, Inventar_idInventar, Data_Obrashenia,
		Sotrudnik_idSotrudnik, Cena_Bazovaya, Procent_Skidki, Summa_Skidki, Summa_K_Oplate
		)
		
		SELECT
			Istoria_Obrasheni_idIstoria_Obrasheni, Price_List_idPrice_List,
			Nomenklatura_idNomenklatura, Inventar_idInventar, Data_Obrashenia,
			Sotrudnik_idSotrudnik, Cena_Bazovaya, Procent_Skidki, Summa_Skidki, Summa_K_Oplate
		FROM tmp_Reestr;
		UPDATE Inventar
		JOIN tmp_Reestr ON Inventar.idInventar = tmp_Reestr.Inventar_idInventar
		SET Inventar.Data_Spisania = tmp_Reestr.Data_Obrashenia;
		INSERT INTO Zhurnal_Oshibok (Zapusk_ID, Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie)
		SELECT v_Zapusk_ID, Tip_Zapisi, Kod_Oshibki, Istoria_Obrasheni_idIstoria_Obrasheni, Soobshenie
		FROM tmp_Zhurnal;
	END IF;
	COMMIT;
	
	SELECT
		tmp_Reestr.Istoria_Obrasheni_idIstoria_Obrasheni AS "Код обращения",
		tmp_Reestr.Data_Obrashenia AS "Дата приёма",
		CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "Врач",
		Nomenklatura.Nazvanie AS "Услуга / Материал",
		CASE WHEN tmp_Reestr.Usluga = 1 THEN 'Услуга' ELSE 'Материал' END AS "Тип",
		COALESCE(CAST(tmp_Reestr.Inventar_idInventar AS CHAR), '-') AS "Списанный инвентарь №",
		tmp_Reestr.Cena_Bazovaya AS "Базовая цена",
		tmp_Reestr.Procent_Skidki AS "Скидка (%)",
		tmp_Reestr.Summa_Skidki AS "Сумма скидки",
		tmp_Reestr.Summa_K_Oplate AS "К оплате"
	FROM tmp_Reestr
	JOIN Sotrudnik ON tmp_Reestr.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
	JOIN Nomenklatura ON tmp_Reestr.Nomenklatura_idNomenklatura = Nomenklatura.idNomenklatura
	ORDER BY tmp_Reestr.Data_Obrashenia, tmp_Reestr.Istoria_Obrasheni_idIstoria_Obrasheni, tmp_Reestr.idTemp;
	
	SELECT
		CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "Врач",
		COUNT(DISTINCT tmp_Reestr.Istoria_Obrasheni_idIstoria_Obrasheni) AS "Обращений",
		COUNT(*) AS "Строк реестра",
		SUM(tmp_Reestr.Cena_Bazovaya) AS "Базовая сумма",
		SUM(tmp_Reestr.Summa_Skidki) AS "Сумма скидок",
		SUM(tmp_Reestr.Summa_K_Oplate) AS "Итого к оплате",
		ROUND(SUM(tmp_Reestr.Summa_K_Oplate) / NULLIF(SUM(SUM(tmp_Reestr.Summa_K_Oplate)) OVER (), 0) * 100, 2) AS "Доля в выручке (%)",
		RANK() OVER (ORDER BY SUM(tmp_Reestr.Summa_K_Oplate) DESC) AS "Ранг"
	FROM tmp_Reestr
	JOIN Sotrudnik ON tmp_Reestr.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
	GROUP BY Sotrudnik.idSotrudnik, Sotrudnik.Familia, Sotrudnik.Imia, Sotrudnik.Otchestvo
	ORDER BY RANK() OVER (ORDER BY SUM(tmp_Reestr.Summa_K_Oplate) DESC);
	
	SELECT
		Tip_Zapisi AS "Тип события",
		Kod_Oshibki AS "Код",
		COALESCE(CAST(Istoria_Obrasheni_idIstoria_Obrasheni AS CHAR), '-') AS "Код обращения",
		Soobshenie AS "Описание"
	FROM tmp_Zhurnal
	ORDER BY idTemp;
	
END$$

-- Приёмка инвентаря
CREATE TRIGGER IF NOT EXISTS Brichko_Team_IST05.`trg_Inventar_BeforeInsert`
BEFORE INSERT ON `Inventar`
FOR EACH ROW
BEGIN
    DECLARE v_Usluga TINYINT;
    DECLARE v_Cena_Str VARCHAR(45);
    DECLARE v_Cena_Num DECIMAL(12,2);

    IF NEW.Data_Spisania IS NOT NULL AND NEW.Data_Spisania < NEW.Data_Priobritenia THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: дата списания не может быть раньше даты приобретения';
    END IF;

    SELECT `Usluga` INTO v_Usluga
    FROM `Nomenklatura`
    WHERE `idNomenklatura` = NEW.Nomenklatura_idNomenklatura;

    IF v_Usluga IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: указанная номенклатура не найдена';
    END IF;

    IF v_Usluga = 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: услугу нельзя поставить на учёт как инвентарь';
    END IF;

    SELECT `Cena` INTO v_Cena_Str
    FROM `Price_List`
    WHERE `Nomenklatura_idNomenklatura` = NEW.Nomenklatura_idNomenklatura
      AND `Data_Ceni` <= NEW.Data_Priobritenia
    ORDER BY `Data_Ceni` DESC, `idPrice_List` DESC
    LIMIT 1;

    IF v_Cena_Str IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: в прайс-листе отсутствует цена на дату приобретения';
    END IF;

    IF TRIM(v_Cena_Str) NOT REGEXP '^[0-9]+([.,][0-9]+)?$' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: некорректный числовой формат цены в прайс-листе';
    END IF;

    SET v_Cena_Num = CAST(REPLACE(TRIM(v_Cena_Str), ',', '.') AS DECIMAL(12,2));

    IF v_Cena_Num <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: цена в прайс-листе должна быть больше нуля';
    END IF;

    SET NEW.Stoimost_Inventaria = ROUND(v_Cena_Num);
END$$

-- Контроль списания
CREATE TRIGGER IF NOT EXISTS Brichko_Team_IST05.`trg_Inventar_BeforeUpdate`
BEFORE UPDATE ON `Inventar`
FOR EACH ROW
BEGIN
    DECLARE v_Usluga TINYINT;
    DECLARE v_Cena_Str VARCHAR(45);
    DECLARE v_Cena_Num DECIMAL(12,2);

    IF NEW.Data_Spisania IS NOT NULL AND NEW.Data_Spisania < NEW.Data_Priobritenia THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: дата списания не может быть раньше даты приобретения';
    END IF;

    SELECT `Usluga` INTO v_Usluga
    FROM `Nomenklatura`
    WHERE `idNomenklatura` = NEW.Nomenklatura_idNomenklatura;

    IF v_Usluga IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: указанная номенклатура не найдена';
    END IF;

    IF v_Usluga = 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: услугу нельзя поставить на учёт как инвентарь';
    END IF;

    SELECT `Cena` INTO v_Cena_Str
    FROM `Price_List`
    WHERE `Nomenklatura_idNomenklatura` = NEW.Nomenklatura_idNomenklatura
      AND `Data_Ceni` <= NEW.Data_Priobritenia
    ORDER BY `Data_Ceni` DESC, `idPrice_List` DESC
    LIMIT 1;

    IF v_Cena_Str IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: в прайс-листе отсутствует цена на дату приобретения';
    END IF;

    IF TRIM(v_Cena_Str) NOT REGEXP '^[0-9]+([.,][0-9]+)?$' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: некорректный числовой формат цены в прайс-листе';
    END IF;

    SET v_Cena_Num = CAST(REPLACE(TRIM(v_Cena_Str), ',', '.') AS DECIMAL(12,2));

    IF v_Cena_Num <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: цена в прайс-листе должна быть больше нуля';
    END IF;

    SET NEW.Stoimost_Inventaria = ROUND(v_Cena_Num);
END$$

-- Пересчёт суммы обращения
CREATE TRIGGER IF NOT EXISTS Brichko_Team_IST05.`trg_Istoria_Obrasheni_BeforeUpdate`
BEFORE UPDATE ON `Istoria_Obrasheni`
FOR EACH ROW
BEGIN
    DECLARE v_Bad_Count INT DEFAULT 0;
    DECLARE v_Itogo DECIMAL(12,2) DEFAULT 0.00;

    SELECT COUNT(*) INTO v_Bad_Count
    FROM `Price_List_has_Istoria_Obrasheni` AS pl_io
    JOIN `Price_List` AS pl ON pl_io.`Price_List_idPrice_List` = pl.`idPrice_List`
    WHERE pl_io.`Istoria_Obrasheni_idIstoria_Obrasheni` = OLD.`idIstoria_Obrasheni`
      AND (
          pl.`Data_Ceni` > NEW.`Data_Obrashenia`
          OR TRIM(pl.`Cena`) NOT REGEXP '^[+-]?[0-9]+([.,][0-9]+)?$'
      );

    IF v_Bad_Count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ошибка: в перечне услуг есть нечисловая цена или цена с датой позже даты обращения';
    END IF;

    SELECT COALESCE(SUM(CAST(REPLACE(TRIM(pl.`Cena`), ',', '.') AS DECIMAL(12,2))), 0.00)
    INTO v_Itogo
    FROM `Price_List_has_Istoria_Obrasheni` AS pl_io
    JOIN `Price_List` AS pl ON pl_io.`Price_List_idPrice_List` = pl.`idPrice_List`
    WHERE pl_io.`Istoria_Obrasheni_idIstoria_Obrasheni` = OLD.`idIstoria_Obrasheni`;

    SET NEW.`Summa_Obrashenia` = v_Itogo;
END$$
DELIMITER ;
