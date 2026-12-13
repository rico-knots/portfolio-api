use EventDesk;

-- coalesce
    
-- van elke deelnemer, laat de email zien, of anders 'geen email'.
select d.voornaam, d.achternaam, coalesce(e.waarde, 'geen email') as email
from Deelnemer d
left join ContactKanaal e on e.dnr = d.dnr and e.kanaal = 'Email'

-- Voor elke aanmelding, geef hoogte van betaling of 'geen betaling'
select d.voornaam, ac.titel, coalesce(cast(b.bet_ontvangen as varchar(20)), 'geen betaling') as betaling
from Aanmelding a
left join Activiteit ac on a.act_code = ac.act_code
left join Deelnemer d on a.dnr = d.dnr
left join Betaling b on a.betaling_id = b.betaling_id;

-- iif

-- per aanmelding, laat weten of er betaald is
select d.voornaam, ac.titel, iif(a.betaling_id is null, 'ja', 'nee') as is_betaald
from Aanmelding a
         left join Activiteit ac on a.act_code = ac.act_code
         left join Deelnemer d on a.dnr = d.dnr;

-- per aanmelding, of die geannuleerd it
select d.voornaam, d.achternaam, ac.titel, iif(a.aanm_status = 'Geannuleerd', 'ja', 'nee') as geannuleerd
from Aanmelding a
         left join Activiteit ac on a.act_code = ac.act_code
         left join Deelnemer d on a.dnr = d.dnr;

-- case

-- in woorden, is hoe groot is de activiteit op basis van de capaciteit.
select titel,
       case
           when act_capaciteit <= 20 then 'Klein'
           when act_capaciteit between 20 and 50 then 'Gemiddeld'
           else 'Groot'
           end as Grootte
from Activiteit;

-- laat weten of er actie vereist is per aanmelding
select ac.titel,
       d.voornaam,
       d.achternaam,
       case
           when a.aanm_status = 'Geannuleerd' and a.betaling_id is not null
               then 'Geannuleerd: terugbetaling nodig'
           when a.aanm_status = 'Geannuleerd'
               then 'Geannuleerd: niets terug te betalen'
           when a.aanm_status = 'Wachtlijst'
               then 'Wachtlijst, plek ' + CAST(a.wachtlijst_pos as varchar(3))
           else 'Bevestigd'
           end as actie_status
from Aanmelding a
         join Activiteit ac on ac.act_code = a.act_code
         join Deelnemer d  on d.dnr = a.dnr
group by ac.titel, a.aanm_status, a.wachtlijst_pos, d.voornaam, d.achternaam, a.betaling_id;