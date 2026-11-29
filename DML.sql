use EventDesk;
    
delete from Locatie
where loc_adres = 'Johanna Westerdijkplein 75'

-- insert 1, nieuwe locatie
insert into Locatie(loc_naam, loc_adres, loc_cap)
values ('SL 7.62', 'Johanna Westerdijkplein 75', '30')

select * from Locatie where loc_naam = 'SL 7.62'

-- insert 2, subselect in values om activiteit Alumni Netwerkborrel en deelnemer Eva te zoeken
insert into Aanmelding (act_code, dnr, aanm_status)
values (
        (select act_code from Activiteit where titel = 'Alumni Netwerkborrel'),
        (select dnr from Deelnemer where voornaam = 'Eva'),
        'Bevestigd'
       )

select * from Aanmelding where act_code = (select act_code from Activiteit where titel = 'Alumni Netwerkborrel') and dnr = (select dnr from Deelnemer where voornaam = 'Eva')

-- update 1, Daan gaat samen wonen met Gina, dus zijn adres veranderd
update Deelnemer
set adres = 'Molenpad 2, Hoorn'
where voornaam = 'Daan'

select * from Deelnemer where adres = 'Molenpad 2, Hoorn'

-- update 2, Eva wilt toch wel nog aanmelden voor activiteit "Gastlezing AI in Onderwijs"
update Aanmelding
set aanm_status = 'Wachtlijst', wachtlijst_pos = 3
where dnr = (select dnr from Deelnemer where voornaam = 'Eva')
and act_code = (select act_code from Activiteit where titel = 'Gastlezing AI in Onderwijs')

select * from Aanmelding where act_code = (select act_code from Activiteit where titel = 'Gastlezing AI in Onderwijs')

-- delete 1 Verwijder alle betalingen die geen FK zijn in Aanmelding
delete from Betaling
where betaling_id not in (select betaling_id from Aanmelding where betaling_id is not null)
    
select * from Betaling

-- delete 2 Anna wilt niet meer bereikbaar zijn via telefoon
delete from ContactKanaal
where dnr = (select dnr from Deelnemer where voornaam = 'Anna')
and kanaal = 'Telefoon'

select * from ContactKanaal where dnr = (select dnr from Deelnemer where voornaam = 'Anna')