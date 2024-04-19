library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

use std.TextIO.all;

package std_definitions is

    subtype slv32 is std_logic_vector(31 downto 0);

    --============================
    -- Constants
    --============================
    
    constant VERSION_NUMBER       : integer      := 1;
    constant SUBVERSION_NUMBER    : integer      := 1;
    constant BUILD_NUMBER         : integer      := 5; -- version 1.01 build 0005
    
    constant C_VERSION_NUMBER     : slv32        := std_logic_vector(to_unsigned(VERSION_NUMBER, 8) & to_unsigned(SUBVERSION_NUMBER, 8) & to_unsigned(BUILD_NUMBER, 16));

    --============================
    -- synthesis translate_off
    --============================
    procedure write_to_file(file_name : string; dw : string);
    procedure write_to_file(file_name : string; dw : integer);
    procedure write_to_file(file_name : string; dw : real);
    --============================
    -- synthesis translate_on
    --============================

    function to_bstring(sl : std_logic)
    return string;

    function to_bstring(slv : std_logic_vector)
    return string;

    --============================
    -- to_string and echo
    --============================

    function to_string(a : std_logic_vector)
    return string;
    
    function to_string(a : std_ulogic_vector)
    return string;

    function to_string(a : std_logic)
    return character;

    procedure echo(arg : in string := ""; newline : in boolean := TRUE);

    --============================
    -- log2
    --============================
    function srlInteger(arg: integer; s:natural)
    return integer;
    
    function log2ceil (L: POSITIVE)
    return natural;

    function log2floor (L: POSITIVE)
    return natural;

end package std_definitions;

package body std_definitions is

    --============================
    -- synthesis translate_off
    --============================
    procedure write_to_file(file_name : string;
                            dw        : string) is
        file data_file : text open append_mode is file_name;
        variable L     : line;
    begin
        write(L, dw);
        writeline(data_file, L);
    end write_to_file;

    procedure write_to_file(file_name : string;
                            dw        : integer) is
        file data_file : text open append_mode is file_name;
        variable L     : line;
    begin
        write(L, integer'image(dw));
        writeline(data_file, L);
    end write_to_file;

    procedure write_to_file(file_name : string;
                            dw        : real) is
        file data_file : text open append_mode is file_name;
        variable L     : line;
    begin
        write(L, dw);
        writeline(data_file, L);
        file_close(data_file);
    end write_to_file;
    --============================
    -- synthesis translate_on
    --============================

    function to_bstring(sl : std_logic) return string is
        variable sl_str_v : string(1 to 3); -- std_logic image with quotes around
    begin
        sl_str_v := std_logic'image(sl);
        return "" & sl_str_v(2);        --  & character to get string
    end function;

    function to_bstring(slv : std_logic_vector) return string is
        alias slv_norm    : std_logic_vector(1 to slv'length) is slv;
        variable sl_str_v : string(1 to 1); -- String of std_logic
        variable res_v    : string(1 to slv'length);
    begin
        for idx in slv_norm'range loop
            sl_str_v   := to_bstring(slv_norm(idx));
            res_v(idx) := sl_str_v(1);
        end loop;
        return res_v;
    end function;
    
    --============================
    -- to_string and echo
    --============================
    function to_string(a : std_logic_vector) return string is
        variable b : string (a'length downto 1) := (others => NUL);
    begin
        for i in a'length-1 downto 0 loop
            b(i+1) := std_logic'image(a((i)))(2);
        end loop;
        return b;
    end function;

    function to_string(a : std_ulogic_vector) return string is
        variable b : string (a'length-1 downto 1) := (others => NUL);
    begin
        for i in a'length-1 downto 1 loop
            b(i) := std_ulogic'image(a((i-1)))(2);
        end loop;
        return b;
    end function;

    function to_string(a : std_logic) return character is
        variable b : character;
    begin
        case a is
            when 'U' => b:= 'U';
            when 'X' => b:= 'X';
            when '0' => b:= '0';
            when '1' => b:= '1';
            when 'Z' => b:= 'Z';
            when 'W' => b:= 'W';
            when 'L' => b:= 'L';
            when 'H' => b:= 'H';
            when '-' => b:= '-';
        end case;
        return b;
    end function;

    procedure echo(arg : in string := ""; newline : in boolean := TRUE) is
    begin
        if (newline) then
            std.textio.write(std.textio.output, arg & LF);
        else
            std.textio.write(std.textio.output, arg);
        end if;
    end procedure echo;
    
    --============================
    -- log2
    --============================
    function srlInteger(arg: integer; s:natural) return integer is
    begin
        return to_integer(SHIFT_RIGHT(to_UNSIGNED(arg,32), s));
    end srlInteger;

    function log2ceil (L: POSITIVE) return NATURAL is
        variable i, bitCount : natural;
    begin
        i := L-1;
        bitCount:=0;
        while (i > 0) loop
            bitCount := bitCount + 1;
            i:=srlInteger(i,1);
        end loop;
        return bitCount;
    end log2ceil;

    function log2floor (L: POSITIVE) return NATURAL is
        variable i, bitCount : natural;
    begin
        i := L;
        bitCount:=0;
        while (i > 1) loop
            bitCount := bitCount + 1;
            i:=srlInteger(i,1);
        end loop;
        return bitCount;
    end log2floor;

end package body;
