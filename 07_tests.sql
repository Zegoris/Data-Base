-- Запускать по одному блоку. После ошибки внутри транзакции выполнить ROLLBACK.
USE Brichko_Team_IST05;

-- З1 (+)  2 обращения
SELECT
        CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
        Med_Karta.Nomer_Med_Karti AS "Мед. карта",
        CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Сотрудника",
        Istoria_Obrasheni.Data_Obrashenia AS "Дата обращения",
        Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
    FROM Brichko_Team_IST05.Istoria_Obrasheni
    JOIN Brichko_Team_IST05.Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
    JOIN Brichko_Team_IST05.Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
    JOIN Brichko_Team_IST05.Klient ON Med_Karta.Klient_idKlient = Klient.idKlient
    WHERE Med_Karta.Nomer_Med_Karti = 'МК-2026-01';

-- З1 (-)  нет строк
SELECT
        CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
        Med_Karta.Nomer_Med_Karti AS "Мед. карта",
        CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Сотрудника",
        Istoria_Obrasheni.Data_Obrashenia AS "Дата обращения",
        Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
    FROM Brichko_Team_IST05.Istoria_Obrasheni
    JOIN Brichko_Team_IST05.Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
    JOIN Brichko_Team_IST05.Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
    JOIN Brichko_Team_IST05.Klient ON Med_Karta.Klient_idKlient = Klient.idKlient
    WHERE Med_Karta.Nomer_Med_Karti = 'МК-2026-99';

-- З2 (+)  лидер рейтинга
SELECT *
    FROM (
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
        ORDER BY SUM(Price_List.Cena) DESC, COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) DESC
    ) AS Reiting
    WHERE Reiting.`Место в рейтинге` = 1;

-- З2 (-)  нет строк
SELECT *
    FROM (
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
        ORDER BY SUM(Price_List.Cena) DESC, COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) DESC
    ) AS Reiting
    WHERE Reiting.`Место в рейтинге` = 99;

-- З3 (+)  1 пациент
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

    WHERE Klient.idKlient = 1
    GROUP BY Klient.idKlient, Klient.Familia, Klient.Imia, Klient.Otchestvo, Klient.Data_Rojdenia,
             Strana.Nazvanie_Strani, Region.Nazvanie_Regiona, Gorod.Nazvanie_Goroda, Ulitsa.Nazvanie_Ulitsi, Dom.Nomer_Doma, Kvartira.Nomer_Kvartiri

    HAVING COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) >= 2

    ORDER BY COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) DESC;

-- З3 (-)  нет строк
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

    WHERE Klient.idKlient = 4
    GROUP BY Klient.idKlient, Klient.Familia, Klient.Imia, Klient.Otchestvo, Klient.Data_Rojdenia,
             Strana.Nazvanie_Strani, Region.Nazvanie_Regiona, Gorod.Nazvanie_Goroda, Ulitsa.Nazvanie_Ulitsi, Dom.Nomer_Doma, Kvartira.Nomer_Kvartiri

    HAVING COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) >= 2

    ORDER BY COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) DESC;

-- П1 (+)  1 пациент
CALL Brichko_Team_IST05.Poisk_Klientov('Бричко', NULL, @Kolichestvo);

-- П1 (-)  недопустимый пол
CALL Brichko_Team_IST05.Poisk_Klientov('Бричко', 2, @Kolichestvo);

-- П2 (+)  новое обращение, 1500 руб. Запускать один раз
CALL Brichko_Team_IST05.Registracia_Obrashenia(1, 1, 1, '2026-04-02', 'Болит зуб', 'Проведён осмотр', 4, @Nomer, @Cena, @Kolichestvo);

-- П2 (-)  будущая дата
CALL Brichko_Team_IST05.Registracia_Obrashenia(1, 1, 1, CURDATE() + INTERVAL 1 DAY, 'Болит зуб', 'Проведён осмотр', 4, @Nomer, @Cena, @Kolichestvo);

-- П3 (+)  расчёт без проведения, 25470 руб. к оплате
CALL Brichko_Team_IST05.Zakrytie_Perioda('2026-03-01', '2026-03-31', NULL, NULL, NULL, 'RASCET', @Obrashenia, @Stroki, @Summa, @Skidka, @KOplate, @Oshibki);

-- П3 (-)  неверный порядок дат
CALL Brichko_Team_IST05.Zakrytie_Perioda('2026-03-31', '2026-03-01', NULL, NULL, NULL, 'RASCET', @Obrashenia, @Stroki, @Summa, @Skidka, @KOplate, @Oshibki);



-- Т1 (+)  25000 руб.
START TRANSACTION;
INSERT INTO Brichko_Team_IST05.Inventar
    (Stoimost_Inventaria, Data_Priobritenia, Sotrudnik_idSotrudnik, Nomenklatura_idNomenklatura)
VALUES (0, '2026-03-01', 1, 10);
SELECT idInventar, Stoimost_Inventaria, Data_Priobritenia
FROM Brichko_Team_IST05.Inventar WHERE idInventar = LAST_INSERT_ID();
ROLLBACK;

-- Т1 (-)  услуга вместо инвентаря
START TRANSACTION;
INSERT INTO Brichko_Team_IST05.Inventar
    (Stoimost_Inventaria, Data_Priobritenia, Sotrudnik_idSotrudnik, Nomenklatura_idNomenklatura)
VALUES (0, '2026-03-01', 1, 2);
ROLLBACK;

-- Т2 (+)  списание 02.03.2026
START TRANSACTION;
SELECT idInventar, Data_Priobritenia, Data_Spisania, Stoimost_Inventaria
FROM Brichko_Team_IST05.Inventar WHERE idInventar = 10;
UPDATE Brichko_Team_IST05.Inventar
SET Data_Priobritenia = '2026-03-01', Data_Spisania = '2026-03-02', Stoimost_Inventaria = 0
WHERE idInventar = 10;
SELECT idInventar, Data_Priobritenia, Data_Spisania, Stoimost_Inventaria
FROM Brichko_Team_IST05.Inventar WHERE idInventar = 10;
ROLLBACK;

-- Т2 (-)  списание раньше покупки
START TRANSACTION;
UPDATE Brichko_Team_IST05.Inventar
SET Data_Priobritenia = '2026-03-01', Data_Spisania = '2026-02-28'
WHERE idInventar = 10;
ROLLBACK;

-- Т3 (+)  4000 руб.
START TRANSACTION;
SELECT idIstoria_Obrasheni, Data_Obrashenia, Summa_Obrashenia
FROM Brichko_Team_IST05.Istoria_Obrasheni WHERE idIstoria_Obrasheni = 1;
UPDATE Brichko_Team_IST05.Istoria_Obrasheni
SET Data_Obrashenia = '2026-03-01', Summa_Obrashenia = 0
WHERE idIstoria_Obrasheni = 1;
SELECT idIstoria_Obrasheni, Data_Obrashenia, Summa_Obrashenia
FROM Brichko_Team_IST05.Istoria_Obrasheni WHERE idIstoria_Obrasheni = 1;
ROLLBACK;

-- Т3 (-)  тариф ещё не действует
START TRANSACTION;
UPDATE Brichko_Team_IST05.Istoria_Obrasheni
SET Data_Obrashenia = '2026-01-09'
WHERE idIstoria_Obrasheni = 1;
ROLLBACK;

