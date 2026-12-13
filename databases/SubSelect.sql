use EventDesk;

-- WHERE, FROM en SELECT, minimaal 1 subselect met IN, minimaal 1 met NOT IN of een correct alternatief dat rekening houdt met NULL, en minimaal 1 subselect die één waarde oplevert.

-- where, in -> welke deelnemers zijn aangemeld voor een workshop
select voornaam, achternaam
from Deelnemer
where dnr in (select dnr from Aanmelding where act_code in (select act_code from Activiteit where activiteitsvorm = 'Workshop'))

-- not in -> Welke deelnemers zijn NIET aangemeld voor een workshop
select voornaam, achternaam
from Deelnemer
where dnr not in (select dnr from Aanmelding where act_code in (select act_code from Activiteit where activiteitsvorm = 'Workshop'))

-- in -> welke deelnemers hebben een Email contact kanaal
select voornaam
from Deelnemer
where dnr in (select dnr from ContactKanaal where kanaal = 'Email')

-- EEN waarde -> Wie heeft 10 euro betaald voor activiteit "Hybride Meetup Data"
select voornaam
from Deelnemer
where dnr = (select dnr from Aanmelding where act_code = (select act_code from Activiteit where titel = 'Hybride Meetup Data') and betaling_id = (select betaling_id from Betaling where bet_ontvangen = 10.00))
group by voornaam

-- from -> gemm betaald bedrag betaald met wero
SELECT AVG(t.bet_ontvangen) AS gem_bedrag
FROM (SELECT bet_ontvangen
      FROM Betaling
      WHERE bet_vorm = 'Wero') AS t

-- select -> hoeveel aanmeldingen heeft elke activiteit
select a.titel,
       (select count(*) from Aanmelding m where m.act_code = a.act_code) as aantal_aanmeldingen
from Activiteit a