use Activiteiten;

-- Wat is het gemiddeld betaalde bedrag per activiteit
select titel, max(bet_ontvangen) as max_bedrag, avg(bet_ontvangen) as gemm_bedrag from Aanmeldingen group by titel;

-- Hoeveel deelnemers per type
select type, count(*) as aantal from Aanmeldingen group by type;

-- Wat is de gemiddelde leeftijd van alle studenten?
select avg(datediff(year, geboortadatum, getdate())) as gemm_leeftijd from Aanmeldingen where type = 'Student';

-- Hoeveel aanmeldingen van medewerkers van het bedrijf "TechNova BV"
select count(*) as aantal from Aanmeldingen where organisatie = 'TechNova BV';

-- Welke activiteiten hebben meer dan 2 bevestigde aanmeldingen
select act_code, titel, count(*) as aantal_aanmeldingen from Aanmeldingen where aanm_status = 'Bevestigd' group by act_code, titel having count(*) > 2;
    
-- Welke deelnemers hebben zich voor meer dan 1 activiteit aangemeld
select dnr, concat(voornaam, ' ', achternaam) as naam, count(*) aantal_aanmeldingen from Aanmeldingen group by dnr, voornaam, achternaam having count(*) > 1;

-- "Where" wordt in query's 3 & 5 gebruikt. "Having" wordt in query's 5 & 6 gebruikt.