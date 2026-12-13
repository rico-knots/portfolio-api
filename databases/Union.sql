use EventDesk;

-- deelnemers, met waarde is studentnr, organisatie of functie afhankelijk van type
select voornaam, achternaam, cast(studentnr as varchar(20)) as waarde from Deelnemer
where type = 'Student'
union
select voornaam, achternaam, organisatie as waarde from Deelnemer
where type = 'Extern'
union
select voornaam, achternaam, functie as waarde from Deelnemer
where type = 'Medewerker';

-- lijst met iedereen die is aangemeld voor een workshop of voor een gastlezing, waarbij niemand dubbel op de lijst staat
select d.voornaam, d.achternaam
from Activiteit a
join Aanmelding m on a.act_code = m.act_code
join Deelnemer d on m.dnr = d.dnr
where a.activiteitsvorm = 'Workshop'
union
select d.voornaam, d.achternaam
from Activiteit a
join Aanmelding m on a.act_code = m.act_code
join Deelnemer d on m.dnr = d.dnr
where a.activiteitsvorm = 'Gastlezing'

-- capaciteit/wachtlijst status per activiteit
SELECT a.act_code,a.titel,a.startmoment, a.act_capaciteit, 'Activiteit is vol' AS reden_aandacht
FROM Activiteit a
         JOIN Aanmelding am ON a.act_code = am.act_code
WHERE am.aanm_status = 'Bevestigd'
GROUP BY a.act_code, a.titel, a.startmoment, a.act_capaciteit
HAVING COUNT(am.dnr) = a.act_capaciteit

UNION ALL

SELECT a.act_code, a.titel,a.startmoment,a.act_capaciteit,'Er staat iemand op de wachtlijst' AS reden_aandacht
FROM Activiteit a
         JOIN Aanmelding am ON a.act_code = am.act_code
WHERE am.aanm_status = 'Wachtlijst'
GROUP BY a.act_code, a.titel, a.startmoment, a.act_capaciteit

UNION ALL

SELECT a.act_code,a.titel, a.startmoment, a.act_capaciteit, 'Nog geen enkele aanmelding' AS reden_aandacht
FROM Activiteit a
         LEFT JOIN Aanmelding am ON a.act_code = am.act_code
WHERE am.dnr IS NULL