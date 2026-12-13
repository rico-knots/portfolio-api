use EventDesk;
go;

create or alter procedure wachtlijst_omzetten
    @act_code int,
    @dnr      int,
    @bedrag   decimal(10,2),
    @bet_vorm varchar(20)
AS
begin
    set transaction isolation level serializable;
    DECLARE @betaling_id INT;
    
    begin try
        begin transaction
    
            insert into Betaling (bet_datum, bet_ontvangen, bet_vorm)
            values (cast(getdate() as date), @bedrag, @bet_vorm);
            set @betaling_id = scope_identity(); -- pakt de betaling_id van de net aangemaakte betaling row
    
            update Aanmelding
            set aanm_status = 'Bevestigd', wachtlijst_pos = NULL, betaling_id = @betaling_id
            where act_code = @act_code and dnr = @dnr and aanm_status = 'Wachtlijst';
    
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
    end catch;
end;
go;

-- checkt na een insert of update, controleert voor alle geraakte activiteit of de capaciteit overschreden is
create or alter trigger trg_aanmelding_capaciteit
    on Aanmelding
    after insert, update
    as
begin
    if exists (
        select 1
        from Activiteit a
        where a.act_code in (select act_code from inserted where aanm_status = 'Bevestigd')
          and a.act_capaciteit < (select count(*)
                                  from Aanmelding m
                                  where m.act_code = a.act_code
                                    and m.aanm_status = 'Bevestigd')
    )
    begin
        throw 50010, 'Capaciteit overschreden: er zijn meer gevestigde aanmeldingen als plekken.', 1;
    end;
end;
go;

-- uit de testdate, dit heb ik gewoon aan claude gevraagd, ik leer niets van willekeurig namen kiezen.
DECLARE @act_gev       INT = (SELECT act_code FROM Activiteit WHERE titel = 'Gevorderde SQL');
DECLARE @act_master    INT = (SELECT act_code FROM Activiteit WHERE titel = 'Masterclass Data Science');
DECLARE @act_meerdaags INT = (SELECT act_code FROM Activiteit WHERE titel = 'Meerdaagse Data Training');
DECLARE @dnr_hugo INT = (SELECT dnr FROM Deelnemer WHERE voornaam = 'Hugo' AND achternaam = 'de Boer');
DECLARE @dnr_iris INT = (SELECT dnr FROM Deelnemer WHERE voornaam = 'Iris' AND achternaam = 'van Dijk');
DECLARE @dnr_bram INT = (SELECT dnr FROM Deelnemer WHERE voornaam = 'Bram' AND achternaam = 'Jansen');
DECLARE @dnr_jan  INT = (SELECT dnr FROM Deelnemer WHERE voornaam = 'Jan'  AND achternaam = 'Peters');
DECLARE @dnr_rosa INT = (SELECT dnr FROM Deelnemer WHERE achternaam = 'Kok');

-- testgevallen

-- 1: procedure slaagt
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_gev and m.dnr in (@dnr_hugo, @dnr_iris);

exec wachtlijst_omzetten @act_code = @act_gev, @dnr = @dnr_hugo, @bedrag = 25.00, @bet_vorm = 'Wero';

select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where m.act_code = @act_gev and m.dnr in (@dnr_hugo, @dnr_iris);
    
-- 2: procedure faalt
select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where act_code = @act_gev and m.dnr = @dnr_bram;

exec wachtlijst_omzetten @act_code = @act_gev, @dnr = @dnr_bram, @bedrag = 25.00, @bet_vorm = 'Wero';

select d.voornaam, m.aanm_status, m.wachtlijst_pos, m.betaling_id
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where act_code = @act_gev and m.dnr = @dnr_bram;
    
-- 3: trigger slaagt
select d.voornaam, m.aanm_status, m.wachtlijst_pos
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where act_code = @act_gev and m.dnr = @dnr_iris;

begin try
    update Aanmelding
    set aanm_status = 'Bevestigd', wachtlijst_pos = null
    where act_code = @act_gev and dnr = @dnr_iris
    print 'wijziging toegelaten'
end try
begin catch
    print 'wijziging geweigerd: ' + error_message();
end catch

select d.voornaam, m.aanm_status, m.wachtlijst_pos
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where act_code = @act_gev and m.dnr = @dnr_iris;

-- 4: trigger faalt, 2 rijen, 1 fout, hele wijziging moet ongedaan
select d.voornaam, m.act_code, m.aanm_status, m.wachtlijst_pos
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where (m.act_code = @act_meerdaags and m.dnr = @dnr_jan)
or (m.act_code = @act_master and m.dnr = @dnr_rosa);

begin try 
    update Aanmelding
    set aanm_status = 'Bevestigd', wachtlijst_pos = null
    where aanm_status = 'Wachtlijst'
    and ((act_code = @act_meerdaags and dnr = @dnr_jan)
        or (act_code = @act_master and dnr = @dnr_rosa))
    print 'weiziging toegelaten'
    end try
begin catch
    print 'weiziging geweigerd: ' + error_message();
end catch

select d.voornaam, m.act_code, m.aanm_status, m.wachtlijst_pos
from Aanmelding m join Deelnemer d on d.dnr = m.dnr
where (m.act_code = @act_meerdaags and m.dnr = @dnr_jan)
   or (m.act_code = @act_master and m.dnr = @dnr_rosa);