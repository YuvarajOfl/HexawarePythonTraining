create database crime_management;

use crime_management;

CREATE TABLE Crime (     CrimeID INT PRIMARY KEY,     IncidentType VARCHAR(255),     IncidentDate DATE,     Location VARCHAR(255),     Description TEXT,     Status VARCHAR(20) ); 

CREATE TABLE Victim (     VictimID INT PRIMARY KEY,     CrimeID INT,     Name VARCHAR(255),     ContactInfo VARCHAR(255),     Injuries VARCHAR(255),     FOREIGN KEY (CrimeID) REFERENCES Crime(CrimeID) );

CREATE TABLE Suspect (     SuspectID INT PRIMARY KEY,     CrimeID INT,     Name VARCHAR(255),     Description TEXT,     CriminalHistory TEXT,     FOREIGN KEY (CrimeID) REFERENCES Crime(CrimeID) ); 

INSERT INTO Crime (CrimeID, IncidentType, IncidentDate, Location, Description, Status) VALUES     (1, 'Robbery', '2023-09-15', '123 Main St, Cityville', 'Armed robbery at a convenience store', 'Open'),     (2, 'Homicide', '2023-09-20', '456 Elm St, Townsville', 'Investigation into a murder case', 'Under Investigation'),     (3, 'Theft', '2023-09-10', '789 Oak St, Villagetown', 'Shoplifting incident at a mall', 'Closed'); 

INSERT INTO Victim (VictimID, CrimeID, Name, ContactInfo, Injuries) VALUES     (1, 1, 'John Doe', 'johndoe@example.com', 'Minor injuries'),     (2, 2, 'Jane Smith', 'janesmith@example.com', 'Deceased'), (3, 3, 'Alice Johnson', 'alicejohnson@example.com', 'None'); 

INSERT INTO Suspect (SuspectID, CrimeID, Name, Description, CriminalHistory) VALUES (1, 1, 'Robber 1', 'Armed and masked robber', 'Previous robbery convictions'), (2, 2, 'Unknown', 'Investigation ongoing', NULL), (3, 3, 'Suspect 1', 'Shoplifting suspect', 'Prior shoplifting arrests'); 

show tables;

select * from crime;

select * from victim;

select * from suspect;

alter table Suspect
add Age int;

alter table Victim
add Age int;

-- Update age values in Victim table
UPDATE Victim
SET Age = CASE
    WHEN VictimID = 1 THEN 35
    WHEN VictimID = 2 THEN 45
    WHEN VictimID = 3 THEN 30
END
WHERE VictimID IN (1, 2, 3);

-- Update age values in Suspect table
UPDATE Suspect
SET Age = CASE
    WHEN SuspectID = 1 THEN 40
    WHEN SuspectID = 2 THEN 25
    WHEN SuspectID = 3 THEN 32
END
WHERE SuspectID IN (1, 2, 3);


-- 1. Select all open incidents
select * from crime
where status='Open';

-- 2. Find the total number of incidents
select count(*) as Total_Incidents from crime;

-- 3. List all unique incident types
select distinct(IncidentType) from crime;

-- 4. Retrieve incidents between two dates
select * from crime
where IncidentDate between '2023-09-01' and '2023-09-10';

-- 5. List persons involved in incidents in descending order of age
select Name, Age from victim
union all
select Name, Age from suspect
order by Age desc;

-- 6. Find the average age of persons involved in incidents
select avg(age) as Average_age
from(select Age from victim
union all
select Age from suspect)
as Persons;

-- 7. List incident types and their counts for open cases
select IncidentType, Count(*) as Opencases from crime
where status='open'
group by IncidentType;

-- 8. Find persons with names containing 'Doe'
SELECT Name
FROM Victim
WHERE Name LIKE '%Doe%'

UNION

SELECT Name
FROM Suspect
WHERE Name LIKE '%Doe%';

-- 9. Retrieve persons involved in open and closed cases
select v.Name, c.Status
from Victim v
Join Crime c
On v.CrimeID=c.CrimeID
where c.Status in ('Open','Closed')

Union

select s.Name, c.Status
From Suspect s
Join Crime c
On s.CrimeID=c.CrimeID
where c.Status in ('Open','Closed');

-- 10. List incident types involving persons aged 30 or 35

SELECT DISTINCT c.IncidentType
FROM Crime c
JOIN Victim v
ON c.CrimeID = v.CrimeID
WHERE v.Age IN (30, 35)

UNION

SELECT DISTINCT c.IncidentType
FROM Crime c
JOIN Suspect s
ON c.CrimeID = s.CrimeID
WHERE s.Age IN (30, 35);

-- 11. Find persons involved in incidents of the same type as Robbery

SELECT v.Name
FROM Victim v
JOIN Crime c
ON v.CrimeID = c.CrimeID
WHERE c.IncidentType IN
(
    SELECT IncidentType
    FROM Crime
    WHERE IncidentType = 'Robbery'
)

UNION

SELECT s.Name
FROM Suspect s
JOIN Crime c
ON s.CrimeID = c.CrimeID
WHERE c.IncidentType IN
(
    SELECT IncidentType
    FROM Crime
    WHERE IncidentType = 'Robbery'
);

-- 12. List incident types with more than one open case

SELECT IncidentType, COUNT(*) AS Total_Cases
FROM Crime
WHERE Status = 'Open'
GROUP BY IncidentType
HAVING COUNT(*) > 1;

-- 13. List incidents with suspects whose names appear as victims in other incidents

SELECT DISTINCT c.*, s.Name AS Suspect_Name
FROM Crime c
JOIN Suspect s
ON c.CrimeID = s.CrimeID
JOIN Victim v
ON s.Name = v.Name
WHERE s.CrimeID <> v.CrimeID;

-- 14. Retrieve all incidents with victim and suspect details

SELECT
    c.CrimeID,
    c.IncidentType,
    c.IncidentDate,
    c.Location,
    c.Status,
    v.VictimID,
    v.Name AS Victim_Name,
    v.ContactInfo,
    v.Injuries,
    s.SuspectID,
    s.Name AS Suspect_Name,
    s.Description AS Suspect_Description,
    s.CriminalHistory
FROM Crime c
LEFT JOIN Victim v
ON c.CrimeID = v.CrimeID
LEFT JOIN Suspect s
ON c.CrimeID = s.CrimeID;

-- 15. Find incidents where the suspect is older than at least one victim

SELECT DISTINCT
    c.CrimeID,
    c.IncidentType,
    s.Name AS Suspect_Name,
    s.Age AS Suspect_Age
FROM Crime c
JOIN Suspect s
ON c.CrimeID = s.CrimeID
WHERE s.Age > ANY
(
    SELECT v.Age
    FROM Victim v
    WHERE v.CrimeID = c.CrimeID
);

-- 16. Find suspects involved in multiple incidents

SELECT
    Name,
    COUNT(DISTINCT CrimeID) AS Total_Incidents
FROM Suspect
GROUP BY Name
HAVING COUNT(DISTINCT CrimeID) > 1;


-- 17. List incidents with no suspects involved

SELECT c.*
FROM Crime c
LEFT JOIN Suspect s
ON c.CrimeID = s.CrimeID
WHERE s.SuspectID IS NULL;

-- 18. Check for Homicide and Robbery incidents only

SELECT *
FROM Crime
WHERE EXISTS
(
    SELECT 1
    FROM Crime
    WHERE IncidentType = 'Homicide'
)
AND EXISTS
(
    SELECT 1
    FROM Crime
    WHERE IncidentType = 'Robbery'
)
AND NOT EXISTS
(
    SELECT 1
    FROM Crime
    WHERE IncidentType NOT IN ('Homicide', 'Robbery')
);

-- 19. Retrieve all incidents with suspects or No Suspect

SELECT
    c.CrimeID,
    c.IncidentType,
    c.IncidentDate,
    c.Location,
    COALESCE(s.Name, 'No Suspect') AS Suspect_Name
FROM Crime c
LEFT JOIN Suspect s
ON c.CrimeID = s.CrimeID;

-- 20. List all suspects involved in Robbery or Assault incidents

SELECT
    s.SuspectID,
    s.Name,
    s.CrimeID,
    c.IncidentType
FROM Suspect s
JOIN Crime c
ON s.CrimeID = c.CrimeID
WHERE c.IncidentType IN ('Robbery', 'Assault');

