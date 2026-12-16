use Activiteiten;

-- Overzicht van alle deelnemers
create or alter view vw_deelnemers as
    select distinct dnr, concat(voornaam, ' ', achternaam) as naam,
    type, contactgegevens from Aanmeldingen;

select * from vw_deelnemers;

-- Overzicht van alle activiteiten met aantal aanmeldingen per activiteit
create or alter view vw_activiteiten as
    select act_code, titel, beschrijving, act_capaciteit, count(dnr) as aantal_aanmeldingen
from Aanmeldingen
group by act_code, titel, beschrijving, act_capaciteit;

select * from vw_activiteiten;