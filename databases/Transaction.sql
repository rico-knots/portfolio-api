use EventDesk;

declare @act_code int = (select act_code from Activiteit where titel = 'Masterclass Data Science');
declare @dnr_mohamed int = (select dnr from Deelnemer where voornaam = 'Mohamed' and achternaam = 'Yilmaz');
declare @dnr_anna int = (select dnr from Deelnemer where voornaam = 'Anna' and achternaam = 'de Vries');
DECLARE @betaling_id INT;

-- Begin, Masterclass is vol, 3/3
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_code
order by m.aanm_status, m.wachtlijst_pos;

set transaction isolation level serializable;

-- anna heeft nog niet geannuleerd -> dit is de rollback
begin try
    begin transaction 
    
    insert into Betaling (bet_datum, bet_ontvangen, bet_vorm)
    values (cast(getdate() as date), 45.00, 'Wero');
    set @betaling_id = scope_identity(); -- pakt de betaling_id van de net aangemaakte betaling row
    
    update Aanmelding
    set aanm_status = 'Bevestigd', wachtlijst_pos = NULL, betaling_id = @betaling_id
    where act_code = @act_code and dnr = @dnr_mohamed and aanm_status = 'Wachtlijst';
    
    if @@rowcount = 0 -- aantal aangepaste rows van de vorige statement
        throw 50001, 'Deelnemer staat niet op de wachtlijst van deze activiteit.', 1;
    
    update Aanmelding
    set wachtlijst_pos = wachtlijst_pos - 1
    where act_code = @act_code and aanm_status = 'Wachtlijst';
    
    if (select count(*) from Aanmelding
                        where act_code = @act_code and aanm_status = 'Bevestigd')
        > (select act_capaciteit from Activiteit where act_code = @act_code)
    throw 50003, 'Capaciteit overschreden.', 1;
    
    commit transaction;
    print 'Success'
end try
begin catch
    if @@trancount > 0 rollback transaction;
    print 'Rollback: ' + error_message();
end catch

-- check
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_code
order by m.aanm_status, m.wachtlijst_pos;

-- anna annuleerd

update Aanmelding
set aanm_status = 'Geannuleerd'
where act_code = @act_code and dnr = @dnr_anna;

-- check
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_code
order by m.aanm_status, m.wachtlijst_pos;

-- anna geannuleerd -> dit is de commit
begin try
    begin transaction

        insert into Betaling (bet_datum, bet_ontvangen, bet_vorm)
        values (cast(getdate() as date), 45.00, 'Wero');
        set @betaling_id = scope_identity(); -- pakt de betaling_id van de net aangemaakte betaling row

        update Aanmelding
        set aanm_status = 'Bevestigd', wachtlijst_pos = NULL, betaling_id = @betaling_id
        where act_code = @act_code and dnr = @dnr_mohamed and aanm_status = 'Wachtlijst';

        if @@rowcount = 0 -- aantal aangepaste rows van de vorige statement
            throw 50001, 'Deelnemer staat niet op de wachtlijst van deze activiteit.', 1;

        update Aanmelding
        set wachtlijst_pos = wachtlijst_pos - 1
        where act_code = @act_code and aanm_status = 'Wachtlijst';

        if (select count(*) from Aanmelding
            where act_code = @act_code and aanm_status = 'Bevestigd')
            > (select act_capaciteit from Activiteit where act_code = @act_code)
            throw 50003, 'Capaciteit overschreden.', 1;

    commit transaction;
    print 'Success'
end try
begin catch
    if @@trancount > 0 rollback transaction;
    print 'Rollback: ' + error_message();
end catch

-- check
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_code
order by m.aanm_status, m.wachtlijst_pos;

set transaction isolation level read committed;