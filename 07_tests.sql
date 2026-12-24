USE Brichko_IST05_test;
SET NAMES utf8mb4;
-- 07_tests.sql | Стоматологическая клиника | 9 объектов, 18 сценариев
-- DBeaver: новая сессия без открытой транзакции. Выберите схему и выполните
-- ВЕСЬ файл как SQL-скрипт с поддержкой DELIMITER. MySQL 8+ / MariaDB с оконными функциями.
-- Нужны CREATE ROUTINE, ALTER ROUTINE, EXECUTE, CREATE TEMPORARY TABLES и доступ к таблицам.
-- Для полного прогона выполните 04, 05 и 06 по порядку. Используйте схему
-- Brichko_IST05_test. При переносе замените квалификатор схемы
-- в CREATE PROCEDURE. Не подключайте к копии рабочие таблицы.
-- П2 сохраняет один тестовый визит (COMMIT); П3 запускается только в RASCET,
-- но может создавать служебные таблицы. Т2–Т4 откатываются (нужен InnoDB).
-- В Brichko_IST05 выполняются только З1–З3 и П1; остальные получат SKIP.
-- Создаётся и удаляется служебная процедура. Если CREATE не удался, остановитесь.
-- Итог — последние две выборки. PASS = ожидание выполнено, FAIL = расхождение,
-- SKIP = нет подходящих данных или выбрана не тестовая копия.
-- Для SELECT отрицательный тест означает отсутствие неподходящих строк.
-- Нумерация Т2–Т4 соответствует исходным файлам, Т1 относится к кадрам.

SELECT DATABASE() AS selected_schema, VERSION() AS server_version;
DELIMITER $$
CREATE PROCEDURE qa07_br_18_6f4a91()
SQL SECURITY INVOKER
BEGIN
 DECLARE err CHAR(5);
 DECLARE msg TEXT;
 DECLARE ok_flag BOOLEAN;
 DECLARE full_run BOOLEAN;
 DECLARE EXIT HANDLER FOR SQLEXCEPTION
 BEGIN
   ROLLBACK;
   RESIGNAL;
 END;
 SET full_run = (BINARY DATABASE() = BINARY 'Brichko_IST05_test');
 IF DATABASE() NOT IN ('Brichko_IST05','Brichko_IST05_test') THEN
   SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Выберите Brichko_IST05 или Brichko_IST05_test';
 END IF;
 DROP TEMPORARY TABLE IF EXISTS qa07_results;
 CREATE TEMPORARY TABLE qa07_results (
   seq INT AUTO_INCREMENT PRIMARY KEY, test_id VARCHAR(12), expected VARCHAR(180),
   result VARCHAR(8), details VARCHAR(512)
 ) ENGINE=MEMORY;
 SET @qa_day=CURDATE();
 SET @qa_name=(SELECT Familia FROM Klient WHERE TRIM(Familia)<>'' ORDER BY idKlient LIMIT 1);

-- З1+ | Есть обращение с картой и сотрудником
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Med_Karta.Nomer_Med_Karti AS "Мед. карта",
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Сотрудника",
    Istoria_Obrasheni.Data_Obrashenia AS "Дата обращения",
    Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
FROM Istoria_Obrasheni
JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
JOIN Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
JOIN Klient ON Med_Karta.Klient_idKlient = Klient.idKlient
 ) AS r WHERE TRIM(r.`Мед. карта`)<> '' AND r.`ФИО Сотрудника` IS NOT NULL;
   END;
   SET ok_flag=(err='00000' AND (@qa_n>0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З1+','Есть обращение с картой и сотрудником',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З1+','Есть обращение с картой и сотрудником','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- З1- | Нет строк с пустым номером карты или датой
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Med_Karta.Nomer_Med_Karti AS "Мед. карта",
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Сотрудника",
    Istoria_Obrasheni.Data_Obrashenia AS "Дата обращения",
    Istoria_Obrasheni.Zakluchenie_Vracha AS "Заключение"
FROM Istoria_Obrasheni
JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
JOIN Sotrudnik ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
JOIN Klient ON Med_Karta.Klient_idKlient = Klient.idKlient
 ) AS r WHERE NULLIF(TRIM(r.`Мед. карта`),'') IS NULL OR r.`Дата обращения` IS NULL;
   END;
   SET ok_flag=(err='00000' AND (@qa_n=0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З1-','Нет строк с пустым номером карты или датой',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З1-','Нет строк с пустым номером карты или датой','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- З2+ | Лидер с положительной выручкой имеет ранг 1
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Врача",
    Dolzhnost.Nazvanie_Dolzhnosti AS "Должность",
    COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) AS "Кол-во приемов",
    SUM(Price_List.Cena) AS "Выручка врача",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Price_List_has_Istoria_Obrasheni 
     JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List) AS "Общая выручка клиники",
     
    ROUND((SUM(Price_List.Cena) / (SELECT SUM(Price_List.Cena) FROM Price_List_has_Istoria_Obrasheni JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List)) * 100, 2) AS "Доля в выручке, %",
    
    DENSE_RANK() OVER (ORDER BY SUM(Price_List.Cena) DESC) AS "Место в рейтинге",
    
    CASE 
        WHEN SUM(Price_List.Cena) >= 7000 THEN 'Топ-специалист'
        WHEN SUM(Price_List.Cena) >= 4000 THEN 'Стабильный доход'
        ELSE 'Низкая выручка'
    END AS "Категория врача"
FROM Sotrudnik
JOIN Dolzhnost ON Sotrudnik.Dolzhnost_idDolzhnost = Dolzhnost.idDolzhnost
LEFT JOIN Istoria_Obrasheni ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
LEFT JOIN Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
LEFT JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
GROUP BY Sotrudnik.idSotrudnik, Sotrudnik.Familia, Sotrudnik.Imia, Sotrudnik.Otchestvo, Dolzhnost.Nazvanie_Dolzhnosti
ORDER BY SUM(Price_List.Cena) DESC, COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) DESC
 ) AS r WHERE r.`Место в рейтинге`=1 AND r.`Выручка врача`>0;
   END;
   SET ok_flag=(err='00000' AND (@qa_n>0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З2+','Лидер с положительной выручкой имеет ранг 1',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З2+','Лидер с положительной выручкой имеет ранг 1','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- З2- | Нет долей вне 0–100 % и неверных категорий
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Sotrudnik.Familia, ' ', Sotrudnik.Imia, ' ', Sotrudnik.Otchestvo) AS "ФИО Врача",
    Dolzhnost.Nazvanie_Dolzhnosti AS "Должность",
    COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) AS "Кол-во приемов",
    SUM(Price_List.Cena) AS "Выручка врача",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Price_List_has_Istoria_Obrasheni 
     JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List) AS "Общая выручка клиники",
     
    ROUND((SUM(Price_List.Cena) / (SELECT SUM(Price_List.Cena) FROM Price_List_has_Istoria_Obrasheni JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List)) * 100, 2) AS "Доля в выручке, %",
    
    DENSE_RANK() OVER (ORDER BY SUM(Price_List.Cena) DESC) AS "Место в рейтинге",
    
    CASE 
        WHEN SUM(Price_List.Cena) >= 7000 THEN 'Топ-специалист'
        WHEN SUM(Price_List.Cena) >= 4000 THEN 'Стабильный доход'
        ELSE 'Низкая выручка'
    END AS "Категория врача"
FROM Sotrudnik
JOIN Dolzhnost ON Sotrudnik.Dolzhnost_idDolzhnost = Dolzhnost.idDolzhnost
LEFT JOIN Istoria_Obrasheni ON Istoria_Obrasheni.Sotrudnik_idSotrudnik = Sotrudnik.idSotrudnik
LEFT JOIN Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
LEFT JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
GROUP BY Sotrudnik.idSotrudnik, Sotrudnik.Familia, Sotrudnik.Imia, Sotrudnik.Otchestvo, Dolzhnost.Nazvanie_Dolzhnosti
ORDER BY SUM(Price_List.Cena) DESC, COUNT(DISTINCT Istoria_Obrasheni.idIstoria_Obrasheni) DESC
 ) AS r WHERE r.`Доля в выручке, %` NOT BETWEEN 0 AND 100 OR r.`Категория врача` <> CASE WHEN r.`Выручка врача`>=7000 THEN 'Топ-специалист' WHEN r.`Выручка врача`>=4000 THEN 'Стабильный доход' ELSE 'Низкая выручка' END;
   END;
   SET ok_flag=(err='00000' AND (@qa_n=0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З2-','Нет долей вне 0–100 % и неверных категорий',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З2-','Нет долей вне 0–100 % и неверных категорий','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- З3+ | В отчёте есть пациент с двумя или более аллергиями
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Klient.Data_Rojdenia AS "Дата рождения",
    GROUP_CONCAT(Allergii.Nazvania_Allergii SEPARATOR ', ') AS "Список аллергий",
    COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) AS "Кол-во аллергий",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Istoria_Obrasheni
     JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
     JOIN Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
     JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
     WHERE Med_Karta.Klient_idKlient = Klient.idKlient) AS "Общие траты на услуги (руб.)",
     
    CONCAT(Strana.Nazvanie_Strani, ', ', Region.Nazvanie_Regiona, ', ', Gorod.Nazvanie_Goroda, ', ул. ', Ulitsa.Nazvanie_Ulitsi, ', д. ', Dom.Nomer_Doma, ', кв. ', Kvartira.Nomer_Kvartiri) AS "Полный адрес проживания"
 
FROM Klient
JOIN Med_Karta ON Klient.idKlient = Med_Karta.Klient_idKlient
JOIN Allergii_has_Med_Karta ON Med_Karta.idMed_Karta = Allergii_has_Med_Karta.Med_Karta_idMed_Karta
JOIN Allergii ON Allergii_has_Med_Karta.Allergii_idAllergii = Allergii.idAllergii
 
JOIN Kvartira ON Klient.Kvartira_idKvartira = Kvartira.idKvartira
JOIN Dom ON Kvartira.Dom_idDom = Dom.idDom
JOIN Ulitsa ON Dom.Ulitsa_idUlitsa = Ulitsa.idUlitsa
JOIN Gorod ON Ulitsa.Gorod_idGorod = Gorod.idGorod
JOIN Region ON Gorod.Region_idRegion = Region.idRegion
JOIN Strana ON Region.Strana_idStrana = Strana.idStrana
 
GROUP BY Klient.idKlient, Klient.Familia, Klient.Imia, Klient.Otchestvo, Klient.Data_Rojdenia,
         Strana.Nazvanie_Strani, Region.Nazvanie_Regiona, Gorod.Nazvanie_Goroda, Ulitsa.Nazvanie_Ulitsi, Dom.Nomer_Doma, Kvartira.Nomer_Kvartiri
 
HAVING COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) >= 2
 
ORDER BY COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) DESC
 ) AS r WHERE r.`Кол-во аллергий`>=2 AND r.`Список аллергий` IS NOT NULL;
   END;
   SET ok_flag=(err='00000' AND (@qa_n>0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З3+','В отчёте есть пациент с двумя или более аллергиями',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З3+','В отчёте есть пациент с двумя или более аллергиями','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- З3- | Пациенты с одной аллергией не попадают в отчёт
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_n FROM (
SELECT 
    CONCAT(Klient.Familia, ' ', Klient.Imia, ' ', Klient.Otchestvo) AS "ФИО Пациента",
    Klient.Data_Rojdenia AS "Дата рождения",
    GROUP_CONCAT(Allergii.Nazvania_Allergii SEPARATOR ', ') AS "Список аллергий",
    COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) AS "Кол-во аллергий",
    
    (SELECT SUM(Price_List.Cena) 
     FROM Istoria_Obrasheni
     JOIN Med_Karta ON Istoria_Obrasheni.Med_Karta_idMed_Karta = Med_Karta.idMed_Karta
     JOIN Price_List_has_Istoria_Obrasheni ON Istoria_Obrasheni.idIstoria_Obrasheni = Price_List_has_Istoria_Obrasheni.Istoria_Obrasheni_idIstoria_Obrasheni
     JOIN Price_List ON Price_List_has_Istoria_Obrasheni.Price_List_idPrice_List = Price_List.idPrice_List
     WHERE Med_Karta.Klient_idKlient = Klient.idKlient) AS "Общие траты на услуги (руб.)",
     
    CONCAT(Strana.Nazvanie_Strani, ', ', Region.Nazvanie_Regiona, ', ', Gorod.Nazvanie_Goroda, ', ул. ', Ulitsa.Nazvanie_Ulitsi, ', д. ', Dom.Nomer_Doma, ', кв. ', Kvartira.Nomer_Kvartiri) AS "Полный адрес проживания"
 
FROM Klient
JOIN Med_Karta ON Klient.idKlient = Med_Karta.Klient_idKlient
JOIN Allergii_has_Med_Karta ON Med_Karta.idMed_Karta = Allergii_has_Med_Karta.Med_Karta_idMed_Karta
JOIN Allergii ON Allergii_has_Med_Karta.Allergii_idAllergii = Allergii.idAllergii
 
JOIN Kvartira ON Klient.Kvartira_idKvartira = Kvartira.idKvartira
JOIN Dom ON Kvartira.Dom_idDom = Dom.idDom
JOIN Ulitsa ON Dom.Ulitsa_idUlitsa = Ulitsa.idUlitsa
JOIN Gorod ON Ulitsa.Gorod_idGorod = Gorod.idGorod
JOIN Region ON Gorod.Region_idRegion = Region.idRegion
JOIN Strana ON Region.Strana_idStrana = Strana.idStrana
 
GROUP BY Klient.idKlient, Klient.Familia, Klient.Imia, Klient.Otchestvo, Klient.Data_Rojdenia,
         Strana.Nazvanie_Strani, Region.Nazvanie_Regiona, Gorod.Nazvanie_Goroda, Ulitsa.Nazvanie_Ulitsi, Dom.Nomer_Doma, Kvartira.Nomer_Kvartiri
 
HAVING COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) >= 2
 
ORDER BY COUNT(Allergii_has_Med_Karta.Allergii_idAllergii) DESC
 ) AS r WHERE r.`Кол-во аллергий`<2;
   END;
   SET ok_flag=(err='00000' AND (@qa_n=0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З3-','Пациенты с одной аллергией не попадают в отчёт',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк по условию: ',@qa_n),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('З3-','Пациенты с одной аллергией не попадают в отчёт','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- П1+ | Число найденных клиентов совпадает с контрольным подсчётом
 IF @qa_name IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     SELECT COUNT(*) INTO @qa_ref FROM Klient WHERE Familia LIKE CONCAT('%',TRIM(@qa_name),'%');
     CALL Poisk_Klientov(@qa_name,NULL,@qa_count);
   END;
   SET ok_flag=(err='00000' AND (@qa_count=@qa_ref AND @qa_count>0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П1+','Число найденных клиентов совпадает с контрольным подсчётом',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Ожидалось: ',@qa_ref,', найдено: ',@qa_count),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П1+','Число найденных клиентов совпадает с контрольным подсчётом','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- П1- | Пол 2 отклонён
 IF 1 THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     CALL Poisk_Klientov(NULL,2,@qa_count);
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%параметр p_Pol%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П1-','Пол 2 отклонён',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П1-','Пол 2 отклонён','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Подбор существующих ключей без предположений об их нумерации.
 SET @qa_card=NULL,@qa_doc=NULL,@qa_service=NULL,@qa_mat=NULL,@qa_visit=NULL,@qa_item=NULL;
 IF full_run THEN
   SET @qa_room=(SELECT MIN(idKabineti) FROM Kabineti WHERE Nomer_Kabineta IS NOT NULL);
   SELECT m.idMed_Karta,s.idSotrudnik INTO @qa_card,@qa_doc
   FROM Med_Karta m CROSS JOIN Sotrudnik s
   WHERE s.Data_Priema_Na_Rabotu<=@qa_day AND (s.Data_Uvolnenia IS NULL OR s.Data_Uvolnenia>=@qa_day)
   AND EXISTS(SELECT 1 FROM Diplom d WHERE d.Sotrudnik_idSotrudnik=s.idSotrudnik)
   AND NOT EXISTS(SELECT 1 FROM Istoria_Obrasheni i WHERE i.Med_Karta_idMed_Karta=m.idMed_Karta
      AND i.Sotrudnik_idSotrudnik=s.idSotrudnik AND i.Data_Obrashenia=@qa_day)
   ORDER BY m.idMed_Karta,s.idSotrudnik LIMIT 1;
   SET @qa_engine=(SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()
     AND table_name IN ('Inventar','Istoria_Obrasheni','Price_List_has_Istoria_Obrasheni') AND engine='InnoDB')=3;

SELECT n.idNomenklatura,p.idPrice_List,CAST(REPLACE(TRIM(p.Cena),',','.') AS DECIMAL(12,2)),p.Data_Ceni
   INTO @qa_service,@qa_service_id,@qa_service_price,@qa_service_day
   FROM Nomenklatura n JOIN Price_List p ON p.Nomenklatura_idNomenklatura=n.idNomenklatura
   WHERE n.Usluga=1 AND p.idPrice_List=(SELECT p2.idPrice_List FROM Price_List p2
     WHERE p2.Nomenklatura_idNomenklatura=n.idNomenklatura AND p2.Data_Ceni<=@qa_day
     ORDER BY p2.Data_Ceni DESC,p2.idPrice_List DESC LIMIT 1)
   AND CASE WHEN TRIM(p.Cena) REGEXP '^[0-9]+([.,][0-9]{1,2})?$'
     THEN CAST(REPLACE(TRIM(p.Cena),',','.') AS DECIMAL(12,2))>=1 ELSE 0 END
   ORDER BY n.idNomenklatura LIMIT 1;

SELECT n.idNomenklatura,p.idPrice_List,CAST(REPLACE(TRIM(p.Cena),',','.') AS DECIMAL(12,2)),p.Data_Ceni
   INTO @qa_mat,@qa_mat_id,@qa_mat_price,@qa_mat_day
   FROM Nomenklatura n JOIN Price_List p ON p.Nomenklatura_idNomenklatura=n.idNomenklatura
   WHERE n.Usluga=0 AND p.idPrice_List=(SELECT p2.idPrice_List FROM Price_List p2
     WHERE p2.Nomenklatura_idNomenklatura=n.idNomenklatura AND p2.Data_Ceni<=@qa_day
     ORDER BY p2.Data_Ceni DESC,p2.idPrice_List DESC LIMIT 1)
   AND CASE WHEN TRIM(p.Cena) REGEXP '^[0-9]+([.,][0-9]{1,2})?$'
     THEN CAST(REPLACE(TRIM(p.Cena),',','.') AS DECIMAL(12,2))>=1 ELSE 0 END
   ORDER BY n.idNomenklatura LIMIT 1;

END IF;

-- П2+ | Создан визит с одной услугой по действующему тарифу
 IF full_run AND @qa_engine AND @qa_card IS NOT NULL AND @qa_room IS NOT NULL AND @qa_service IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     CALL Registracia_Obrashenia(@qa_card,@qa_doc,@qa_room,@qa_day,'Тест 07','Тестовый осмотр',@qa_service,@qa_visit,@qa_price,@qa_month);
     SELECT COUNT(*) INTO @qa_links FROM Price_List_has_Istoria_Obrasheni
     WHERE Istoria_Obrasheni_idIstoria_Obrasheni=@qa_visit AND Price_List_idPrice_List=@qa_service_id;
   END;
   SET ok_flag=(err='00000' AND (@qa_links=1 AND @qa_price=@qa_service_price AND @qa_month>=1));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П2+','Создан визит с одной услугой по действующему тарифу',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Визит: ',@qa_visit,', цена: ',@qa_price,', визитов за месяц: ',@qa_month),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П2+','Создан визит с одной услугой по действующему тарифу','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- П2- | Будущая дата обращения отклонена
 IF full_run THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     CALL Registracia_Obrashenia(@qa_card,@qa_doc,@qa_room,DATE_ADD(@qa_day,INTERVAL 1 DAY),'Тест 07','Тестовый осмотр',@qa_service,@qa_bad,@qa_price,@qa_month);
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%Дата обращения не может превышать%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П2-','Будущая дата обращения отклонена',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П2-','Будущая дата обращения отклонена','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- П3+ | Расчёт за день: сумма к оплате равна базе за вычетом скидки
 IF full_run AND @qa_visit IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     CALL Zakrytie_Perioda(@qa_day,@qa_day,NULL,NULL,NULL,'RASCET',@qa_visits,@qa_rows,@qa_base,@qa_discount,@qa_due,@qa_errors);
   END;
   SET ok_flag=(err='00000' AND (@qa_visits>0 AND @qa_rows>=@qa_visits AND @qa_base-@qa_discount=@qa_due AND @qa_errors=0));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П3+','Расчёт за день: сумма к оплате равна базе за вычетом скидки',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Строк: ',@qa_rows,', база: ',@qa_base,', скидка: ',@qa_discount,', к оплате: ',@qa_due,', ошибок: ',@qa_errors),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П3+','Расчёт за день: сумма к оплате равна базе за вычетом скидки','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- П3- | Обратный интервал отклонён
 IF full_run THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     CALL Zakrytie_Perioda(@qa_day,DATE_SUB(@qa_day,INTERVAL 1 DAY),NULL,NULL,NULL,'RASCET',@qa_visits,@qa_rows,@qa_base,@qa_discount,@qa_due,@qa_errors);
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%Дата начала не может превышать дату окончания%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П3-','Обратный интервал отклонён',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('П3-','Обратный интервал отклонён','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Все изменения в проверках триггеров отменяются. Результаты остаются в MEMORY.
 IF full_run AND @qa_engine THEN
   SET @qa_staff=(SELECT MIN(idSotrudnik) FROM Sotrudnik);
   SET @qa_newid=(SELECT COALESCE(MAX(idInventar),0)+1 FROM Inventar);
   START TRANSACTION;
 END IF;

-- Т2+ | При поступлении стоимость установлена по прайсу
 IF full_run AND @qa_engine AND @qa_staff IS NOT NULL AND @qa_mat IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     INSERT INTO Inventar(idInventar,Stoimost_Inventaria,Data_Priobritenia,Data_Spisania,Sotrudnik_idSotrudnik,Nomenklatura_idNomenklatura)
     VALUES (@qa_newid,0,@qa_day,NULL,@qa_staff,@qa_mat);
     SELECT idInventar,Stoimost_Inventaria INTO @qa_item,@qa_cost FROM Inventar WHERE idInventar=@qa_newid;
   END;
   SET ok_flag=(err='00000' AND (@qa_item=@qa_newid AND @qa_cost=ROUND(@qa_mat_price)));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т2+','При поступлении стоимость установлена по прайсу',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Стоимость: ',@qa_cost,', ожидалось: ',ROUND(@qa_mat_price)),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т2+','При поступлении стоимость установлена по прайсу','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Т2- | Приёмка услуги как инвентаря отклонена
 IF full_run AND @qa_engine AND @qa_staff IS NOT NULL AND @qa_service IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     INSERT INTO Inventar(idInventar,Stoimost_Inventaria,Data_Priobritenia,Data_Spisania,Sotrudnik_idSotrudnik,Nomenklatura_idNomenklatura)
     VALUES (@qa_newid+1,0,@qa_day,NULL,@qa_staff,@qa_service);
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%услугу нельзя поставить%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т2-','Приёмка услуги как инвентаря отклонена',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т2-','Приёмка услуги как инвентаря отклонена','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Т3+ | Списание в день приобретения допускается
 IF full_run AND @qa_engine AND @qa_item IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     UPDATE Inventar SET Data_Spisania=@qa_day WHERE idInventar=@qa_item;
     SELECT Data_Spisania INTO @qa_date FROM Inventar WHERE idInventar=@qa_item;
   END;
   SET ok_flag=(err='00000' AND (DATE(@qa_date)=@qa_day));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т3+','Списание в день приобретения допускается',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Дата списания: ',@qa_date),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т3+','Списание в день приобретения допускается','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Т3- | Списание до приобретения отклонено
 IF full_run AND @qa_engine AND @qa_item IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     UPDATE Inventar SET Data_Spisania=DATE_SUB(@qa_day,INTERVAL 1 DAY) WHERE idInventar=@qa_item;
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%дата списания не может быть раньше%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т3-','Списание до приобретения отклонено',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т3-','Списание до приобретения отклонено','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Т4+ | Триггер заменил нулевую сумму стоимостью услуги
 IF full_run AND @qa_engine AND @qa_visit IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     UPDATE Istoria_Obrasheni SET Summa_Obrashenia=0 WHERE idIstoria_Obrasheni=@qa_visit;
     SELECT Summa_Obrashenia INTO @qa_total FROM Istoria_Obrasheni WHERE idIstoria_Obrasheni=@qa_visit;
   END;
   SET ok_flag=(err='00000' AND (@qa_total=@qa_service_price));
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т4+','Триггер заменил нулевую сумму стоимостью услуги',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000',CONCAT('Сумма: ',@qa_total,', тариф: ',@qa_service_price),LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т4+','Триггер заменил нулевую сумму стоимостью услуги','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

-- Т4- | Перенос визита на день до даты тарифа отклонён
 IF full_run AND @qa_engine AND @qa_visit IS NOT NULL THEN
   SET err='00000', msg=NULL, ok_flag=0;
   BEGIN
     DECLARE EXIT HANDLER FOR SQLEXCEPTION
     BEGIN
       GET DIAGNOSTICS CONDITION 1 err=RETURNED_SQLSTATE, msg=MESSAGE_TEXT;
     END;
     UPDATE Istoria_Obrasheni SET Data_Obrashenia=DATE_SUB(@qa_service_day,INTERVAL 1 DAY) WHERE idIstoria_Obrasheni=@qa_visit;
   END;
   SET ok_flag=(err='45000' AND msg LIKE '%цена с датой позже даты обращения%');
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т4-','Перенос визита на день до даты тарифа отклонён',IF(ok_flag,'PASS','FAIL'),
     IF(err='00000','Выполнено',LEFT(CONCAT(err,': ',msg),512)));
 ELSE
   INSERT INTO qa07_results(test_id,expected,result,details)
   VALUES ('Т4-','Перенос визита на день до даты тарифа отклонён','SKIP',IF(full_run,'Нет подходящих данных или таблиц InnoDB','Проверьте данные; запись разрешена только в Brichko_IST05_test'));
 END IF;

IF full_run AND @qa_engine THEN
   ROLLBACK;
 END IF;
END$$
DELIMITER ;
CALL qa07_br_18_6f4a91();
DROP PROCEDURE qa07_br_18_6f4a91;
SELECT test_id AS `Тест`, expected AS `Ожидание`, result AS `Статус`, details AS `Фактический результат`
FROM qa07_results ORDER BY seq;
SELECT COUNT(*) AS `Всего`, SUM(result='PASS') AS `Успешно`, SUM(result='FAIL') AS `Ошибки`,
 SUM(result='SKIP') AS `Пропущено`, @qa_visit AS `Сохранённый тестовый визит`
FROM qa07_results;
