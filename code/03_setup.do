* One control list for all tables.
global CONTROLS ///
    sesex seage seedu seexperience pgdp2 ts govingdp govexgdp investgdp2 ///
    employerdensity sgdpgdp tgdpgdp fisgap ntaxincome

global MAYOR_CONTROLS ///
    mayorsex mayorage mayoredu mayorexperience pgdp2 ts govingdp govexgdp ///
    investgdp2 employerdensity sgdpgdp tgdpgdp fisgap ntaxincome

* Three historical instruments times three plan periods.
global IVS X1fyp* delta2fyp* rail1933fp*
global WINSOR_CONTROLS ///
    pgdp2 ts govingdp govexgdp investgdp2 employerdensity sgdpgdp tgdpgdp ///
    fisgap ntaxincome
