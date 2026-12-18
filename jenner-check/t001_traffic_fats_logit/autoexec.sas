options obs=100; /* cap input rows for the captured run */

/* stand-in for OUT.PED_FATS: 100 illustrative rows with the FARS column names the script reads */
libname out '.';
proc format; value sexf 1='Male' 2='Female' 8='Not Reported' 9='Unknown'; run; /* SEX carries a display format, as the model's ref='Male' needs */
data out.ped_fats;
  do i = 1 to 100;
    r1 = mod(i*37 + 11, 101);
    r2 = mod(i*53 + 7, 97);
    r3 = mod(i*29 + 3, 89);
    year = 2001 + mod(i*7, 17);
    age = 5 + mod(i*13, 80);
    sex = 1 + (mod(i*5, 7) < 3);
    if i in (14, 57) then sex = 9;
    if r1 < 80 then per_typ = 5; else if r1 < 90 then per_typ = 6; else per_typ = 1;
    if mod(i, 11) = 0 then per_typ = 2;
    rcat = 1;
    if r2 < 38 then rcat = 2; else if r2 < 52 then rcat = 4; else if r2 < 60 then rcat = 3;
    if mod(i, 23) = 0 then rcat = 8;
    if mod(i, 4) = 0 then hrace = 2; else hrace = 3;
    if rcat = 1 then hrace = 2;
    if r3 < 12 then hrace = 1;
    if mod(i, 2) = 0 then road_fnc = 1 + mod(i, 6); else road_fnc = 11 + mod(i, 6);
    if mod(i, 19) = 0 then road_fnc = 99;
    trav_sp = 15 + 5*mod(i*3, 10);
    if mod(i, 17) = 0 then trav_sp = 999;
    alc_res = mod(i*9, 40);
    if mod(i, 13) = 0 then alc_res = 99;
    spd_lim = 25 + 5*mod(i, 8);
    if mod(i, 29) = 0 then spd_lim = 99;
    weather = 1 + mod(i, 5);
    if mod(i, 31) = 0 then weather = 9;
    lgt_cond = 1 + mod(i*r2, 3);
    if mod(i, 9) = 0 then lgt_cond = 5;
    body_typ = 1 + mod(i*3, 12);
    if mod(i, 6) = 0 then body_typ = 30;
    if mod(i, 10) = 0 then body_typ = 64;
    tow_veh = 0;
    output;
  end;
  format sex sexf.;
  drop i r1 r2 r3;
run;
