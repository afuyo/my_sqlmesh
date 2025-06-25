We simply keep the latest record max(kafka_offset), below:
forsident,sagsbehandler,sagsbehandlerdato,sagsbehandlertid,ts_src,aktivitettype,system,t1,tekst,kafka_offset
6800010372337,OPCM,20250423,2224502,202504232224502,AFGA,PREP,20250423202450206903,{1:Omtegnet,2:Policenr:8804003338705,3:Afgangsdato:23.04.2025},53752948
6800010372337,OPCM,20250423,2224502,202504232224502,AFGA,PREP,20250423202450206903,{1:Omtegnet,2:Policenr:8804003338705,3:Afgangsdato:23.04.2025},53752950

Somtimes the record are not identical, but we still keep only the latest record since history is questionable.

forsident,sagsbehandler,sagsbehandlerdato,sagsbehandlertid,ts_src,aktivitettype,system,t1,tekst,kafka_offset
          6200020257554,NATSTC,20250325,1546573,202503251546573,AFGA,POLI,20250325232315201981,{1:Fortrydelsesret,2:Afgangsdato:01.04.2025},26566959
          6200020257554,NATSTC,20250325,1546573,202503251546573,AFGA,POLI,20250325232315201981,{22:null,23:null,24:null,25:null,26:null,10:null,11:null,12:null,13:null,14:null,15:null,16:null,17:null,18:null,19:null,1:Fortrydelsesret,2:Afgangsdato:01.04.2025,3:null,4:null,5:null,6:null,7:null,8:null,9:null,20:null,21:null},26637783
