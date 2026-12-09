library ieee;
use ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

LIBRARY altera_mf;
USE altera_mf.all;
use work.project_params.all; 

LIBRARY altera; 
USE altera.altera_primitives_components.all; 


entity LKT is --EP2C5T144I8N (144-pin TQFP)
port(
	A0,A1,A2,A3,A4:out std_logic; -- Adres commutatora signalov datchikov k ADC
	I_EN:out std_logic; -- Vkluchenie commutatora signalov datchikov k ADC
	S_ADC:out std_logic; -- Start ADC
	nCS:out std_logic; -- nChip Select of ADC
	EOC:in std_logic; -- End of convert of ADC
	B0, B1, B2, B3, B4, B5, B6, B7, B8, B9, B10, B11:in std_logic; -- 12 bits ADC
	PW1,PW2,PW3,PW4:out std_logic; -- SHIM MStN (HIN1/LIN1/HIN2/LIN2)
	PW_Off:out std_logic; -- Otkluchenie SHIM MStN
	R0_PW:out std_logic; -- SHIM Rekuperatora
	CLK40 : in std_logic; -- Generator 40MHz
	PS0_On:out std_logic; -- Vkluchenie cepi podzarayda C_in (VT2)
	OK_1:out std_logic;-- Chuntirovanie cepi podzaryada C_in (VT3)
	OK_2:out std_logic;-- Vkluchenie VT_out (VT4)
	DATA_ON:out std_logic;-- Kommutaciya U_out k datchiku DAT_Uout
	KZ_IN:in std_logic;-- Indicator KZ po vhodu
	KZ_OUT:in std_logic;-- Indicator KZ po vihodu
	G0, G1, G2, G3, G4 :in std_logic;--	CrossAdrMStN
	GP:in std_logic;-- Indicator Osn/Rezerv PK
    ------------------------------------------------------------------------------------
    
   
    D_Iout: out std_logic_vector(11 downto 0);
	DAT_Uout: out std_logic_vector(11 downto 0);
	
    TXD_start_A_out:out std_logic;--   
    TXD_start_B_out:out std_logic;-- 
    TXD_data_out:out std_logic_vector(7 downto 0);-- 

	
    TXD_busy_A_in:in std_logic;--сигнал для запрета работы приёмника (nRE<=not TXD_busy) 
    TXD_busy_B_in:in std_logic;--сигнал для запрета работы приёмника (nRE<=not TXD_busy) 
    nRE_A:out std_logic;--сигнал разрешения работы приёмника (nRE) - 0 
    nRE_B:out std_logic;--сигнал разрешения работы приёмника (nRE) - 0
    RXD_data_ready_A_in:in std_logic;--сигнал, по которому можно считывать данные (nRE на микросхеме ADM3485)
    RXD_data_ready_B_in:in std_logic;--сигнал, по которому можно считывать данные (nRE на микросхеме ADM3485)
    RXD_data_A_in:in std_logic_vector(7 downto 0);--данные с приёмника по RS-485   (RO на микросхеме ADM3485)
    RXD_data_B_in:in std_logic_vector(7 downto 0);--данные с приёмника по RS-485   (RO на микросхеме ADM3485)
    ------------------------------------------------------------------------------------ 
	data_in_CRC_RX:out std_logic_vector(7 downto 0);--данные для расчёта КС приёмника  
    CRC_RX_out:in std_logic_vector(7 downto 0);--расчитанная КС приёмника 
    EN_CRC8_RX:out std_logic;--разрешение на расчёт КС приёмника 
	Reset_CRC8_RX:out std_logic;--сброс регистра КС приёмника 
    ------------------------------------------------------------------------------------  
	data_in_CRC_TX:out std_logic_vector(7 downto 0);--данные для расчёта КС передатчика   
    CRC_TX_out:in std_logic_vector(7 downto 0);--расчитанная КС передатчика
    EN_CRC8_TX:out std_logic;--разрешение на расчёт КС передатчика
	Reset_CRC8_TX:out std_logic;--сброс регистра КС передатчика
    ------------------------------------------------------------------------------------
	RXD_EN_A:out std_logic;--резрешение на работу Приёмника
    RXD_EN_B:out std_logic;--резрешение на работу Приёмника
    
    DE_A:out std_logic;--сигнал разрешения работы передатчика (DE) - 1 	
	DE_B:out std_logic;--сигнал разрешения работы передатчика (DE) - 1 
	Parity_error_A_in:in std_logic;--ошибка бита чётности (1-ошибка)
	Parity_error_B_in:in std_logic;--ошибка бита чётности (1-ошибка)
	RxDA_A:in std_logic;
	RxDA_B:in std_logic;
	TxDA_B:in std_logic;
	
	pid_KP_out    : out signed(11 downto 0);
	pid_error_out    : out signed(11 downto 0);
	pid_error_pref_out : out signed(11 downto 0);
	pid_error_pref2_out : out signed(11 downto 0);
	pid_delta_error_in : in signed(11 downto 0);
    pid_p_result_in  : in  signed(27 downto 0);
    pid_i_result_in  : in  signed(27 downto 0);
    dINT_out     : out signed(15 downto 0);
    

    

    
--потом убрать: 

    F_RS_Error_test : out std_logic;
	EN_kvin_TXD_test : out std_logic;
	EN_TMI_TXD_test : out std_logic;
	crc_tmi_capture_test : out std_logic;
	CRC_TX_test : out std_logic_vector(7 downto 0)

---------------
	);
end LKT;

architecture behavior of LKT is	

	signal Count_ADC:integer range 0 to ADC_COUNTER_MAX+1; -- Counter ADC cycle
	signal Count_N:integer range 0 to ADC_CHANNEL_MAX;--
	
	signal Count_Reset:integer  range 0 to RESET_COUNTER_MAX; -- Counter reset after start
	
	--signal Count_Control: integer range 0 to CONTROL_PERIOD;
	
	signal N_KZ_IN:integer range 0 to N_KZ_MAX;--
	signal N_KZ_OUT:integer range 0 to N_KZ_MAX;--
	
	signal E_Iin: std_logic;
	signal flagEOC: std_logic;
	signal F_Uin: std_logic;--
	signal Count_SHIM:integer range 0 to PWM_COUNTER_MAX;--

	signal STOP, F_KZ1, F_KZ2: std_logic :='0'; 
	signal Reset: std_logic; 
	signal abs_gt_5: std_logic; 
	signal F_Iout, F_RS_Error, F_Work, F_Break: std_logic;--
	signal F_Recup: std_logic;--
	signal F_LS: std_logic :='0';
	signal F_Uust_new: std_logic :='0';
	signal F_InHyst: std_logic :='0';
	signal Count_Iin:integer range 0 to IIN_PERIOD+1;--
	signal SN0_PW:integer range 0 to MAX_SN;--
	
	signal SN0_PW_new:integer range -256 to 256; --MAX_SN;--Берем диапазон больше, и знаковый. т.к. записывается промежуточное число как менее 0 так и более MAX_SN!
	signal SN0_PW_prev:integer range -256 to 256;--z
	signal Number_Control:integer range 0 to 11;--
	signal Time_KZ:integer range 0 to TIME_KZ_MAX;--
	signal X0,X1,X2,X3,X4,X5,X6,X7,X8,X9,X10,X11,X12,X13,X14,X15: std_logic;--
	
	signal diff_reg_Uout1:integer range -2047 to 2047;
	signal delta_p_limit, delta_i_limit, delta_limit_buff, delta_limit:integer range -32767 to 32768 := 0;
	signal diff_reg_Uin1 :integer range -2047 to 2047;  
	signal notdiff_reg_Uout1:integer range -2047 to 2047;
	
	signal diff_reg_Uout:signed(11 downto 0);
	signal diff_reg_Uin :signed(11 downto 0);   
	signal notdiff_reg_Uout:signed(11 downto 0); 
	
	signal new_val:  std_logic_vector(11 downto 0);
	signal Uout_ust:std_logic_vector(11 downto 0):= Uout_Ust_Const;
	
	
	signal Uout_ust_SN:std_logic_vector(11 downto 0):= Uout_Ust_Const;
	signal Uout_ust_R:std_logic_vector(11 downto 0):= Uout_Ust_Const;
	signal DAT_Uin:std_logic_vector(11 downto 0) := (others => '0');
	signal D_Iin:  std_logic_vector(11 downto 0) := (others => '0');
	signal RX_Uout_ust:std_logic_vector(11 downto 0);
	signal Uout_ust_new:std_logic_vector(11 downto 0) := std_logic_vector(unsigned(Uout_ust_Const));
	signal dU_prev:signed(11 downto 0) := (others => '0'); 
	signal INK:integer range -2047 to 2047;
	signal dU_prev2:signed(11 downto 0) := (others => '0');
	signal D_Iout_sig:integer range -2047 to 2047;
	signal DAT_RK: std_logic_vector(11 downto 0) := (others => '0');
	signal Uin_min: std_logic_vector(11 downto 0):= std_logic_vector(unsigned(Uout_ust_Const) + Uin_Diff_const);
	signal DIR_SN, DIR_R: std_logic; --
	signal R_data_ready: std_logic;--
	signal Count_delay_TX: integer range 0 to DELAY_TX+1;--
	signal Count_RX_byte: integer range 0 to RX_BYTE_MAX;--
	signal start: std_logic_vector(7 downto 0);--
	signal flag: std_logic_vector(7 downto 0);--
	signal identif: std_logic_vector(7 downto 0);--
	signal inform: std_logic_vector(7 downto 0):="00001010";--3,4V
	signal RX_inform: std_logic_vector(7 downto 0):="00001010";
	signal adr_mstn: std_logic_vector(7 downto 0);--
	signal size_inf1: std_logic_vector(7 downto 0);--
	signal size_inf2: std_logic_vector(7 downto 0);--
	signal check_summ: std_logic_vector(7 downto 0);--
	signal adr_cross: std_logic_vector(7 downto 0);--
	signal CRC_RX: std_logic_vector(7 downto 0);
	signal CRC_TX: std_logic_vector(7 downto 0);
	 
	signal EN_TXD, nCS1: std_logic;
	signal Count_TXD: integer range 0 to 639;
	signal k,k_hh: integer range 0 to 23 := 0;
	signal Count_TX_byte: integer range 0 to TX_BYTE_MAX;	
	signal RS_F_Iout: std_logic;--
	signal flagOK2: std_logic;--
	signal flag_SHIM: std_logic;--
	signal Adr_COM: std_logic_vector(4 downto 0);
	signal Count_CRC: integer range 0 to CRC_COUNTER_MAX;
	signal EN_kvin_TXD: std_logic;--
	signal EN_TMI_TXD: std_logic;--
	signal EN_TXD_A: std_logic;--
	signal EN_TXD_B: std_logic;--
	signal low_end: integer range 0 to PWM_COUNTER_MAX;
	signal cmp_high, cmp_low : std_logic;
	signal R0_PW_Count, R0_PW_Schet : integer range 0 to MAX_RECUP;
	signal hist0, hist1, hist2 : std_logic_vector(11 downto 0) := (others => '0');
    signal uin_hist0, uin_hist1, uin_hist2 : std_logic_vector(11 downto 0) := (others => '0');
	signal iout_hist0, iout_hist1, iout_hist2 : std_logic_vector(11 downto 0) := (others => '0');
	signal uout_hist0, uout_hist1, uout_hist2 : std_logic_vector(11 downto 0) := (others => '0');
	signal dat_hist0, dat_hist1, dat_hist2 : std_logic_vector(11 downto 0) := (others => '0');
	signal iin_filtered,uin_filtered, iout_filtered, uout_filtered, dat_filtered : std_logic_vector(11 downto 0);
	signal KZ_IN_sync1, KZ_IN_sync2, KZ_IN_sync3 : std_logic;
	signal KZ_OUT_sync1, KZ_OUT_sync2, KZ_OUT_sync3 : std_logic;
	signal adc_input_reg : std_logic_vector(11 downto 0);
	signal dINT  : integer range -32000 to 32000;
	signal SUM8_dU : integer range -32000 to 32000;
	type arrayOf3 is array (0 to 3) of integer range -2048 to 2047;
	signal error_buf : arrayOf3;
	signal sd : std_logic := '1';
	signal test_ADC_signal : std_logic_vector(7 downto 0) := (others => '0');

    signal shim_reg   : integer range 0 to PWM_COUNTER_MAX;
	signal sn_reg     : integer range 0 to MAX_SN;
	signal bound1, bound2, bound3, bound4 : integer;
	signal bound5, bound6, bound7          : integer;
	signal state_reg  : integer range 0 to 7;
	signal Uin_low_count   : integer range 0 to 3 := 0;
	signal rs_pwm_enable   : std_logic := '0';
	signal GP_prev         : std_logic := '0';
	signal rs_cmd_received : std_logic := '0';
	
	signal Reset_ADC       : std_logic := '0';
	signal Count_Reset_ADC : integer range 0 to RESET_COUNTER_MAX := 0;

--потом убрать: 	
	signal test_crc_tmi_capture : std_logic := '0';
	signal Uout_TXS, Uin_TXS, Iout_TXS, Iin_TXS, RK_TXS: std_logic_vector(11 downto 0):= (others => '0');
	

begin
	I_EN    <= '1';
	DATA_ON <= '1';
    F_Recup<='0';
    PW_Off <= sd;
    PW1 <= cmp_high; 
	PW4 <= cmp_high;
    PW2 <= cmp_low;  
    PW3 <= cmp_low;

	pid_error_out <= signed(notdiff_reg_Uout);
	pid_error_pref_out <= signed(dU_prev);
	pid_error_pref2_out <= signed(dU_prev2);
	dINT_out <= to_signed(dINT,16);

--потом убрать: 
	F_RS_Error_test <= F_RS_Error;
	EN_kvin_TXD_test <= EN_kvin_TXD;
	EN_TMI_TXD_test <= EN_TMI_TXD;
	crc_tmi_capture_test <= F_Iout;
	CRC_TX_test <= test_ADC_signal;

  --_____________________________________CYCLE 2 KZ________________________________________________________	
  
process (CLK40)
begin
    if rising_edge(CLK40) then
        if EN_TXD='1' then
            rs_cmd_received <= '1';
        end if;
        if GP='0' and GP_prev='1' then
            rs_pwm_enable <= '0';
        elsif rs_cmd_received='1' then
            if inform="10100000" then
                rs_pwm_enable <= '0';      
            elsif inform="00001010" then
                rs_pwm_enable <= '1';      
            end if;
        end if;
        GP_prev <= GP;
    end if;
end process;

process (CLK40, Reset)
begin
    if Reset='0' then
        sd <= '1';
    elsif rising_edge(CLK40) then
        if GP='1' then
            sd <= '0';                       
        elsif rs_pwm_enable='1' then
            sd <= '0';                       
        else
            sd <= '1';
        end if;
    end if;
end process;
 
 process (CLK40,Reset) 
	  begin	
		if Reset='0' then 
			Time_KZ<=0;	
			adr_cross(7 downto 0) <="000"&G4&G3&G2&G1&G0;	
		elsif (CLK40'event and CLK40='1') then 	
			if N_KZ_IN>0 or N_KZ_OUT>0 then
				if Time_KZ >= TIME_KZ_MIN then 
					Time_KZ <= 0;
				else Time_KZ <= Time_KZ+1;
				end if;
			elsif Time_KZ >= TIME_KZ_MAX then 
				Time_KZ <= 0;
			else Time_KZ <= Time_KZ+1;
			end if;
		end if;				
 end process;		
 

process (CLK40, Reset)
begin
    if Reset = '0' then
        KZ_IN_sync1 <= '0';
        KZ_IN_sync2 <= '0';
        KZ_IN_sync3 <= '0';
        KZ_OUT_sync1 <= '0';
        KZ_OUT_sync2 <= '0';
        KZ_OUT_sync3 <= '0';
    elsif rising_edge(CLK40) then
        KZ_IN_sync1 <= KZ_IN;
        KZ_IN_sync2 <= KZ_IN_sync1;
        KZ_IN_sync3 <= KZ_IN_sync2;
        KZ_OUT_sync1 <= KZ_OUT;
        KZ_OUT_sync2 <= KZ_OUT_sync1;
        KZ_OUT_sync3 <= KZ_OUT_sync2;
    end if;
end process;
 
 process (CLK40,Reset) 
	  begin	
		if Reset='0' then 
			N_KZ_IN<=0;		
		elsif (CLK40'event and CLK40='1') then 	
			if Time_KZ = 1 then
				if KZ_IN_sync3='1' then
					N_KZ_IN<=N_KZ_IN+1;
				else N_KZ_IN<=0;
				end if;
			end if;
		end if;				
 end process;

  	
 
  process (CLK40,Reset) 
	  begin	
		if Reset='0' then 
			N_KZ_OUT<=0;		
		elsif (CLK40'event and CLK40='1') then 	
			if Time_KZ = 1 then
				if KZ_OUT_sync3='1' then
					N_KZ_OUT<=N_KZ_OUT+1;
				else N_KZ_OUT<=0;
				end if;
			end if; 
		end if;				
 end process;
   --_________________________________________STOP____________________________________________________	
 process (CLK40,Reset) 
begin	
    if Reset='0' then 
       
        if inform = "10100000" then
            STOP<='1';                       
        elsif F_KZ1='0' and F_KZ2='0' then
            STOP<='0';                       
        end if;
    elsif (CLK40'event and CLK40='1') then
        if  N_KZ_OUT=N_KZ_MAX then
            F_KZ1<='1'; STOP<='1';           
        elsif N_KZ_IN=N_KZ_MAX then
            F_KZ2<='1'; STOP<='1';
        elsif inform = "10100000" then
            STOP<='1';
        elsif F_KZ1='0' and F_KZ2='0' then
            STOP<='0';
        end if;
    end if;				
end process;
 --__________________________________________RESET____________________________________________________					
process(CLK40)
begin
    if (CLK40'event and CLK40='1') then
        if STOP = '1' then --Uslovie perehoda v rezhim sbrosa
            Reset <= '0';
            Count_Reset <= 0;
        else
            if Count_Reset < RESET_COUNTER_MAX then
                Count_Reset <= Count_Reset + 1;
                Reset <= '0'; 
            else  
                Reset <= '1'; 
            end if;
        end if;
    end if;
end process;

process(CLK40)
begin
    if (CLK40'event and CLK40='1') then
        if Count_Reset_ADC < RESET_COUNTER_MAX then
            Count_Reset_ADC <= Count_Reset_ADC + 1;
            Reset_ADC <= '0';
        else
            Reset_ADC <= '1';
        end if;
    end if;
end process;
 
 --_________________________________________CYCLE 9 ADC____________________________________________________	
 
process (CLK40, Reset_ADC)
begin
    if Reset_ADC = '0' then
        Count_ADC <= ADC_COUNTER_MAX;
    elsif rising_edge(CLK40) then
        if Count_ADC = ADC_COUNTER_MAX then
            if sd = '0' then
                if SN0_PW > 8 then
                    if Count_SHIM = SN0_PW - 4 then
                        Count_ADC <= 0;
                    end if;
                else
                    Count_ADC <= 0;
                end if;
            else
                Count_ADC <= 0;
            end if;
        else
            Count_ADC <= Count_ADC + 1;
        end if;
    end if;
end process;

 process (CLK40,Reset_ADC) --signal zapuska preobrazovaniya
	  begin	
		if Reset_ADC='0' then  
			S_ADC<='1';		
		elsif (CLK40'event and CLK40='1') then 	
				if Count_ADC = S_ADC_START0 or Count_ADC = S_ADC_START1 or Count_ADC = S_ADC_START2
				or Count_ADC = US_ADC_START0 or Count_ADC = US_ADC_START1 or Count_ADC = US_ADC_START2 then  
					S_ADC <= '0';	
				elsif Count_ADC = S_ADC_STOP0 or Count_ADC = S_ADC_STOP1 or Count_ADC = S_ADC_STOP2
				or 	Count_ADC = US_ADC_STOP0 or Count_ADC = US_ADC_STOP1 or Count_ADC = US_ADC_STOP2 then  
					S_ADC <= '1'; 
				end if;	
		end if;		
 end process;
 
    
 process (CLK40, Reset_ADC)	--zashelka dannih ADC
begin
    if Reset_ADC = '0' then
        nCS<='1';
        DAT_RK     <= (others => '0');
        hist0  <= (others => '0');
        hist1  <= (others => '0');
        hist2  <= (others => '0');
    elsif (CLK40'event and CLK40='1') then
		   case Count_ADC is
				when CS_ADC_START0|
					 CS_ADC_START1|
					 CS_ADC_START2|
					 UCS_ADC_START0|
					 UCS_ADC_START1|
					 UCS_ADC_START2 =>  -- nachalo preobrazovaniya 94
						nCS<='0'; 
				when ADC_newval0| 
					 ADC_newval1|
					 ADC_newval2|
					 UADC_newval0| 
					 UADC_newval1|
					 UADC_newval2=>
						adc_input_reg(0)  <= '0'; --B0;
						adc_input_reg(1)  <= '0'; --B1;
						adc_input_reg(2)  <= B2;
						adc_input_reg(3)  <= B3;
						adc_input_reg(4)  <= B4;
						adc_input_reg(5)  <= B5;
						adc_input_reg(6)  <= B6;
						adc_input_reg(7)  <= B7;
						adc_input_reg(8)  <= B8;
						adc_input_reg(9)  <= B9;
						adc_input_reg(10) <= B10;
						adc_input_reg(11) <= B11;
				when ADC_hist0=>
						hist0 <= adc_input_reg;
				when ADC_hist1=>
						hist1 <= adc_input_reg;
				when ADC_hist2=>
						hist2 <= adc_input_reg;
				when ADC_filter=>
						case Count_N is -- proveryaem s kakogo kanala dannie
							when 0 =>  
								uin_filtered <= (hist0 and hist1) or (hist0 and hist2) or (hist1 and hist2);
							when 1 => 
								iout_filtered <= (hist0 and hist1) or (hist0 and hist2) or (hist1 and hist2);
							when 2 =>
								iin_filtered <= (hist0 and hist1) or (hist0 and hist2) or (hist1 and hist2);
							when 3 =>	
								dat_filtered <= (hist0 and hist1) or (hist0 and hist2) or (hist1 and hist2);
							when others =>
						end case;
				when DATA_ADC =>
						D_Iin <= iin_filtered; --iin_filtered;
						DAT_Uin <= uin_filtered;--uin_filtered
						D_Iout <= iout_filtered ;
						DAT_RK<=dat_filtered;
						nCS<='1';
				when ADC_diff =>
						D_Iout_sig <= to_integer(signed(iout_filtered));
						diff_reg_Uin<=signed(DAT_Uin)-signed(Uin_min);
				when ADC_int =>
						diff_reg_Uin1<=to_integer(diff_reg_Uin);		
				when UADC_hist0=> 
						hist0 <= adc_input_reg;
				when UADC_hist1=>
						hist1 <= adc_input_reg;
				when UADC_hist2=>
						hist2 <= adc_input_reg;
				when CS_ADC_STOP0|
					 CS_ADC_STOP1|
					 UCS_ADC_STOP0|
					 UCS_ADC_STOP1 =>  -- nachalo preobrazovaniya 94
						nCS<='1';
				when UADC_filter =>
							uout_filtered <= (hist0 and hist1) or (hist0 and hist2) or (hist1 and hist2);
							
							if Uout_ust_new /= Uout_ust then
								F_Uust_new <='1';
								Uout_ust <= Uout_ust_new;
								Uout_ust_SN <= Uout_ust_new;
								if (GP='1') then
									Uout_ust_R <= std_logic_vector(signed(Uout_ust_new) + 10);
								else
									Uout_ust_R <= std_logic_vector(signed(Uout_ust_new) + 20);
								end if;
							else
								Uout_ust_SN <= Uout_ust;
								if F_LS = '1' then
									F_Uust_new <='0';
								end if;
								if (GP='1') then
									Uout_ust_R <= std_logic_vector(signed(Uout_ust) + 10);
								else
									Uout_ust_R <= std_logic_vector(signed(Uout_ust) + 20);
								end if;
							end if;
								
				when UDATA_ADC =>
							DAT_Uout <= uout_filtered;
							nCS<='1';
				when UADC_diff =>
							notdiff_reg_Uout<=signed(Uout_ust_SN)-signed(uout_filtered);
							diff_reg_Uout<=signed(uout_filtered)-signed(Uout_ust_R);
				when UADC_int =>
							notdiff_reg_Uout1<=to_integer(notdiff_reg_Uout);
							diff_reg_Uout1<=to_integer(diff_reg_Uout);
				when others=>
			end case;
    end if;
end process;
 
 
  process (CLK40,Reset_ADC) --upravlenie kommutatorom
	  begin	
		if Reset_ADC='0' then  
			A0<='1';
			A1<='0';
			A2<='0';
			A3<='0';
			A4<='0';
			Adr_COM<="00001";
			Count_N<=0;
		elsif (CLK40'event and CLK40='1') then 
			if Count_ADC=ADC_int then --
				if Count_N=ADC_CHANNEL_MAX then
					Count_N<=0;
				else Count_N<=Count_N+1;
				end if; 	
			elsif Count_ADC=ADC_N  then
				case Count_N is
					when 0 => Adr_COM(4 downto 0) <= "00001";
					when 1 => Adr_COM(4 downto 0) <= "00010";
					when 2 => Adr_COM(4 downto 0) <= "00000";
					when 3 => Adr_COM(4 downto 0) <= "00100";
					when others => 
				end case;
			elsif Count_ADC=UADC_chanel then	
				A0<=Adr_COM(0);
				A1<=Adr_COM(1);
				A2<=Adr_COM(2); 
				A3<=Adr_COM(3);
				A4<=Adr_COM(4); 
			elsif Count_ADC=ADC_chanel then	
				A0<='1';
				A1<='1';
				A2<='0'; 
				A3<='0';
				A4<='0'; 
			end if;	
		end if;			    				
 end process;
 
   --_____________________________________________________________________________________________		
--          												CYCLE 8 RS-485
process (CLK40, Reset)
begin	
    if Reset = '0'  and STOP='0'then  
        EN_TXD_A <= '0';
        EN_TXD_B <= '0'; 
        RXD_EN_A <= '1';  
        RXD_EN_B <= '1';
    elsif rising_edge(CLK40) then
        if EN_TXD = '1' then
            RXD_EN_A <= '1';
            RXD_EN_B <= '1';
        else
            RXD_EN_A <= '0';
            RXD_EN_B <= '0';
        end if;
        if EN_TXD = '0' then
            if RXD_data_ready_A_in = '1' and Parity_error_A_in = '0' then
                EN_TXD_A <= '1';
                EN_TXD_B <= '0';
            end if;
            if RXD_data_ready_B_in = '1' and Parity_error_B_in = '0' then
                EN_TXD_A <= '0';
                EN_TXD_B <= '1';
            end if;
        end if;
    end if;	
end process	;

 
  process (CLK40,Reset) --Schet byte priema
	  begin	
		if Reset='0'  and STOP='0'then 
			Count_RX_byte<=0;
		elsif (CLK40'event and CLK40='1') then  
			if (EN_TXD = '0') then --Gotov k priemu
				if ((RXD_data_ready_A_in='1' and Parity_error_A_in='0') or (RXD_data_ready_B_in='1' and Parity_error_B_in='0')) then
					Count_RX_byte<=Count_RX_byte+1;			
				end if;																
			end if;
			if Count_delay_TX=DELAY_TX or (Count_RX_byte=2 and start /= "10101010" ) then                        
				Count_RX_byte<=0;
			end if;	
		end if;	
 end process;	
 

 process (CLK40,Reset) --Priem bite
	  begin	
		if Reset='0'  and STOP='0'then 
			start<="00000000";
			flag<="00000000";
			adr_mstn<="00000000";
			size_inf1<="00000000";
			size_inf2<="00000000";
			identif<="00000000";
			check_summ<="00000000";
		elsif (CLK40'event and CLK40='1') then 
			if (EN_TXD='0') then
				if RXD_data_ready_A_in='1' and Parity_error_A_in='0' then--запись данных из Приёмника А
					case Count_RX_byte is 
						when 0 => start<= RXD_data_A_in; 
						when 1 => flag<= RXD_data_A_in; 
						when 2 => adr_mstn<= RXD_data_A_in;
						when 3 => size_inf1<= RXD_data_A_in; 	
						when 4 => size_inf2<= RXD_data_A_in; 
						when 5 => identif<= RXD_data_A_in; 
						when 6 => if flag="11000100" then 
									RX_inform<= RXD_data_A_in;
								  elsif flag="10000100" then 
									check_summ<= RXD_data_A_in;
								  end if;
						when 7 => if flag="11000100" then
									RX_Uout_ust(7 downto 0)<= RXD_data_A_in;
								  end if;
						when 8 => if flag="11000100" then
										RX_Uout_ust(11 downto 8)<=  RXD_data_A_in(3 downto 0);
									end if;	
						when 9 => if flag="11000100" then
									check_summ<= RXD_data_A_in;
								end if;
						when others =>
					end case;	
				elsif RXD_data_ready_B_in='1' and Parity_error_B_in='0' then--запись данных из Приёмника В
					case Count_RX_byte is 
						when 0 => start<= RXD_data_B_in; 
						when 1 => flag<= RXD_data_B_in; 
						when 2 => adr_mstn<= RXD_data_B_in;
						when 3 => size_inf1<= RXD_data_B_in; 	
						when 4 => size_inf2<= RXD_data_B_in; 
						when 5 => identif<= RXD_data_B_in; 
						when 6 => if flag="11000100" then 
									RX_inform<= RXD_data_B_in;
								  elsif flag="10000100" then 
									check_summ<= RXD_data_B_in;
								  end if;
						when 7 =>  if flag="11000100" then 
									RX_Uout_ust(7 downto 0) <= RXD_data_B_in; 
									end if;
						when 8 =>  if flag="11000100" then 
										RX_Uout_ust(11 downto 8 )<=  RXD_data_B_in(3 downto 0);
								   end if;			
						when 9 => if flag="11000100" then 
										check_summ<= RXD_data_B_in;
									end if;
						when others =>
					end case;								
				end if;	
			end if;	
		end if;				
 end process;
 
 
 process (CLK40, Reset)
begin	
    if Reset='0' and STOP='0' then	-- ????? ?????? ??? ??????, ?? ??? ??????????
        Count_delay_TX<=0;
    elsif (CLK40'event and CLK40='1') then 
        if Count_RX_byte=1 then
            Count_delay_TX<=0;
        elsif Count_RX_byte=10 or (Count_RX_byte=7 and flag="10000100") then   
            if Count_delay_TX<DELAY_TX then
                Count_delay_TX<=Count_delay_TX+1;
            end if;
        elsif Count_RX_byte=0 then
            Count_delay_TX<=0;
        end if;								
    end if;				
end process;
  
  
 process (CLK40,Reset) 
	  begin	
		if Reset='0' and STOP='0' then --aneio?iiiue NA?IN neaiaeia 	
			EN_CRC8_RX<='0';
			Reset_CRC8_RX<='1';--na?in ?aaeno?a EN
			CRC_RX<="00000000";
			data_in_CRC_RX<="00000000";
		elsif (CLK40'event and CLK40='1') then 						
				case Count_delay_TX is
					when 1 =>Reset_CRC8_RX<='1';--na?in ?aaeno?a EN i?e?iieea	
					when 2 =>Reset_CRC8_RX<='0';
					when 3 =>	
						EN_CRC8_RX<='1';
						data_in_CRC_RX<=flag;				
					when 4 =>data_in_CRC_RX<=adr_mstn;
					when 5 => data_in_CRC_RX<=size_inf1;
					when 6 => data_in_CRC_RX<=size_inf2;
					when 7 => data_in_CRC_RX<=identif;
					when 8 => if flag="11000100" then 
								data_in_CRC_RX<=RX_inform;
							  elsif flag="10000100" then 
								EN_CRC8_RX<='0';
							  end if;
					when 9 => if flag="11000100" then 
								data_in_CRC_RX<=RX_Uout_ust(7 downto 0);
							  elsif flag="10000100" then 
								CRC_RX<=CRC_RX_out;
							  end if;
					when 10 => if flag="11000100" then 
								data_in_CRC_RX<="0000"&RX_Uout_ust(11 downto 8);
							   end if;
					when 11 => if flag="11000100" then 
								EN_CRC8_RX<='0';
							   end if;
					when 12 => if flag="11000100" then 
								CRC_RX<=CRC_RX_out;  
							   end if;
							   test_ADC_signal <= CRC_RX_out;
							         
					when others=>
				end case;                       																					
			end if;				
 end process;

 
 
process (CLK40,Reset) --Formirovanie EN_MSTN,F_RS_Error, EN_kvin_TXD, EN_TMI_TXD, vipolnenie Uust
	  begin	
		if Reset='0'  and STOP='0'then 
			F_RS_Error<='0';--Flag oshibky v size/flag/inform	
			EN_kvin_TXD <='0';
			EN_TMI_TXD <='0';
			EN_TXD<='0';
		elsif (CLK40'event and CLK40='1') then 
			if EN_TXD='0' then	
				if Count_delay_TX=13  then
					if  adr_mstn=adr_cross  and start="10101010" and check_summ=CRC_RX then  -- and check_summ=CRC_RX then --
						EN_TXD<='1';
						if flag="11000100" then
							if size_inf1="00000011" and size_inf2="00000000" and (RX_inform="00001010" or RX_inform="10100000") then		
								EN_kvin_TXD <='1';--flag kvitancii
								F_RS_Error<='0';
								inform <= RX_inform;
								if RX_Uout_ust="000000000000" then
									Uout_ust_new<=Uout_ust_const;
								else
									Uout_ust_new<=RX_Uout_ust;
								end if;			
							else
								F_RS_Error<='1';
							end if;
						elsif flag="10000100" then
							if size_inf1="00000001" and size_inf2="00000000" and identif="11111010" then
								EN_TMI_TXD <='1';--flag TMI
								F_RS_Error<='0';
							else
								F_RS_Error<='1';
							end if;
						else
							F_RS_Error<='1';
						end if;
					end if;
				end if;
			elsif Count_TX_byte=18 or (EN_kvin_TXD='1' and Count_TX_byte=8) then --18
				EN_TMI_TXD <='0';--
				EN_kvin_TXD <='0';
				EN_TXD<='0';
			end if;	
		end if;
 end process;		
		
  
 process (CLK40,Reset) 
	  begin	
		if Reset='0'  and STOP='0'then --	
			DE_A<='0';		--Driver A off
			nRE_A<='0';		--Priemnik A ON
			DE_B<='0';
			nRE_B<='0';
		elsif (CLK40'event and CLK40='1') then
			if EN_TXD='1' then --Razreshena peredacha
				if EN_TXD_A='1' then 
					DE_A<='1';--Driver ON
					nRE_A<='1';		--Priemnik OFF																		
				elsif  EN_TXD_B= '1' then 
					DE_B<='1';
					nRE_B<='1'; 	
				end if;																							
			else       
				DE_A<='0';
				nRE_A<='0';
				DE_B<='0';
				nRE_B<='0';
			end if;
		end if;				
 end process; 

 process (CLK40,Reset) --COUNT_TXD
	  begin	
		if Reset='0'  and STOP='0' then  	
			Count_TXD<=0;
		elsif (CLK40'event and CLK40='1') then
			if EN_TXD='1' then
				if (Count_TXD=548 or (Count_TX_byte=18) or (EN_kvin_TXD='1' and Count_TX_byte=8))  then	--tx 18
					Count_TXD<=0;
				else Count_TXD<=Count_TXD+1;
			end if;
			end if;
		end if;				
 end process; 
 
 		
 process (CLK40,Reset) --COUNT_TX_BYTE
	begin	
		if Reset='0'   and STOP='0' then  	
			Count_TX_byte<=0;
		elsif (CLK40'event and CLK40='1') then				
			if EN_TXD='0'  then	                                               
				Count_TX_byte<=0;
			elsif Count_TXD=5 then
				Count_TX_byte<=Count_TX_byte+1;
			end if;
		end if;				
 end process;
 

 process (CLK40,Reset) --TXD_start_A_out
	  begin	
		if Reset='0'  and STOP='0' then  	
			TXD_start_A_out<='0';
			TXD_start_B_out<='0';
		elsif (CLK40'event and CLK40='1') then
			 if Count_TXD = 10 then --Start strob
				if EN_TXD_A='1' then
					TXD_start_A_out<='1';
					TXD_start_B_out<='0'; 
				end if;	 																				
				if EN_TXD_B='1' then
					TXD_start_B_out<='1'; 
					TXD_start_A_out<='0';
				end if;
			elsif Count_TXD=55 then	-- Stop strob																											
				TXD_start_A_out<='0';
				TXD_start_B_out<='0';
			end if;
		end if;				
 end process; 

 
 
 process (CLK40,Reset) --Vydacha inform po bite
 
	  begin	
		if Reset='0'  and STOP='0'then  	
			TXD_data_out<="00000000";	
		elsif (CLK40'event and CLK40='1') then
			 case Count_TX_byte is
				when 1=> TXD_data_out<="10101010";
				when 2=>
						if F_RS_Error='1' then
							 TXD_data_out<="01100100";
						elsif F_KZ1='1' then
							TXD_data_out<="10000001"; 
						elsif F_KZ2='1' then
							TXD_data_out<="00000001"; 
						elsif F_Uin='1' then
							TXD_data_out<="00000010"; 
						elsif RS_F_Iout='1'  then
							TXD_data_out<="00000011"; 
						elsif F_Iout='1' then
							TXD_data_out<="00000111";
						elsif E_Iin = '0' then
							TXD_data_out<="00001111";
						elsif EN_TMI_TXD = '1' then 
							TXD_data_out<="00000100";
						elsif EN_kvin_TXD = '1' then 
							TXD_data_out<="01000100";
						end if;
				when 3=> 
						TXD_data_out<=adr_mstn;
				when 4=> 
						if F_RS_Error='1' then
							 TXD_data_out<="00000000";
						elsif EN_kvin_TXD = '1' then 
							TXD_data_out<="00000001";
						elsif EN_TMI_TXD = '1'then
							TXD_data_out<="00001011";
						end if;
				when 5=> 
						TXD_data_out<="00000000";
				when 6=> 
						if F_Uin='1' then
							TXD_data_out<="10111011";
						elsif F_KZ1='1' then
							TXD_data_out<="00111010";
						elsif F_KZ2='1' then
							TXD_data_out<="11001010";
						elsif EN_TMI_TXD = '1' then 
							TXD_data_out<="11111010";
						elsif EN_kvin_TXD = '1' then
							TXD_data_out<="11110000";
						end if;
				when 7=> 
						if EN_TMI_TXD='1' then 
							TXD_data_out<=Uout_TXS(7 downto 0);       -- LSB Uout
						else TXD_data_out<= CRC_TX ; 
						end if;
				when 8=> 
						if EN_TMI_TXD='1' then 
							TXD_data_out<="0000"&Uout_TXS(11 downto 8); 
						end if;  -- MSB Uout
				when 9=> 
						if EN_TMI_TXD='1' then 
							TXD_data_out<=Iout_TXS(7 downto 0); 
						end if;            -- LSB Iout
				when 10=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<="0000"&Iout_TXS(11 downto 8); 
						end if;    -- MSB Iout
				when 11=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<=Uin_TXS(7 downto 0); 
						end if;                  -- LSB Uin
				when 12=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<="0000"&Uin_TXS(11 downto 8); 
						end if;          -- MSB Uin
				when 13=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<=Iin_TXS(7 downto 0); 
						end if;                    -- LSB Iin
				when 14=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<="0000"&Iin_TXS(11 downto 8); 
						end if;            -- MSB Iin
				when 15=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<=RK_TXS(7 downto 0); 
						end if;                   -- LSB RK
				when 16=>
						if EN_TMI_TXD='1' then 
							TXD_data_out<="0000"&RK_TXS(11 downto 8); 
						end if;           -- MSB RK
				when 17=>
						if EN_TMI_TXD = '1' then
							TXD_data_out<= CRC_TX ;--172
						end if;
				when others=>
			end case;
		end if;				
 end process; 	


process (CLK40,Reset) 
	begin
	if Reset='0'  and STOP='0' then --aneio?iiiue NA?IN neaiaeia 
		EN_CRC8_TX<='0';
		Reset_CRC8_TX<='1';--na?in ?aaeno?a EN
		data_in_CRC_TX<="00000000";
		CRC_TX<="00000000"; --a ia?aeuiue iiiaio EN ?aaia "41"	
	elsif (CLK40'event and CLK40='1') then --ii caaiaio o?iioo
			case Count_Delay_TX is
				when 15=> Reset_CRC8_TX<='1';--na?in ?aaeno?a EN
						  Uout_TXS <= uout_filtered;
						  Iout_TXS <= iout_filtered;
						  Uin_TXS <= DAT_Uin;
						  Iin_TXS <= D_Iin;
						  RK_TXS <= DAT_RK;
						
				when 16=> Reset_CRC8_TX<='0';
				when 17=>
						EN_CRC8_TX<='1';
						if F_RS_Error='1' then
							 data_in_CRC_TX<="01100100";
						elsif F_KZ1='1' then
							data_in_CRC_TX<="10000001"; 
						elsif F_KZ2='1' then
							data_in_CRC_TX<="00000001"; 
						elsif F_Uin='1' then
							data_in_CRC_TX<="00000010"; 
						elsif RS_F_Iout='1'  then
							data_in_CRC_TX<="00000011"; 
						elsif F_Iout='1' then
							data_in_CRC_TX<="00000111";
						elsif E_Iin = '0' then
							data_in_CRC_TX<="00001111";
						elsif EN_TMI_TXD = '1' then 
							data_in_CRC_TX<="00000100";
						elsif EN_kvin_TXD = '1' then 
							data_in_CRC_TX<="01000100";
						end if;
						
						
				when 18=> data_in_CRC_TX<=adr_mstn;
				when 19=>
						if F_RS_Error='1' then
							 data_in_CRC_TX<="00000000";
						elsif EN_kvin_TXD = '1' then 
							data_in_CRC_TX<="00000001";
						elsif EN_TMI_TXD = '1'then
							data_in_CRC_TX<="00001011";
						end if;
				when 20=> data_in_CRC_TX<="00000000";--no.aaeo eioi?iaoeiiiie ?anoe 
				when 21=>
						if F_RS_Error='1' then
							 EN_CRC8_TX<='0';
						elsif EN_kvin_TXD = '1' or EN_TMI_TXD = '1' then
							if F_Uin='1' then
								data_in_CRC_TX<="10111011";
							elsif F_KZ1='1' then
								data_in_CRC_TX<="00111010";
							elsif F_KZ2='1' then
								data_in_CRC_TX<="11001010";
							elsif EN_TMI_TXD = '1' then 
								data_in_CRC_TX<="11111010";
							elsif EN_kvin_TXD = '1' then
								data_in_CRC_TX<="11110000";
							end if;
						else EN_CRC8_TX<='0';
						end if;
				when 22=>
						if F_RS_Error='1' then 
							CRC_TX<=CRC_TX_out;
						elsif EN_kvin_TXD='1' then 
							EN_CRC8_TX<='0';
						elsif EN_TMI_TXD='1' then 
							data_in_CRC_TX<=Uout_TXS(7 downto 0);

						end if;
						         -- LSB Uout
				when 23=> 
						if EN_kvin_TXD='1' then 
							CRC_TX<=CRC_TX_out;
						elsif EN_TMI_TXD='1' then 
							data_in_CRC_TX<="0000"&Uout_TXS(11 downto 8);

						end if;  -- MSB Uout
					
				when 24=> 
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<=Iout_TXS(7 downto 0);

						end if;          -- LSB Iout
				when 25=> 
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<="0000"&Iout_TXS(11 downto 8);

						end if;  -- MSB Iout
				
				when 26=> 
						
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<=Uin_TXS(7 downto 0);

						end if;              -- LSB Uin
				when 27=> 
						
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<="0000"&Uin_TXS(11 downto 8);

						end if;      -- MSB Uin
				when 28 =>
						if EN_TMI_TXD='1' then
							data_in_CRC_TX <= Iin_TXS(7 downto 0);
	
						end if;
				when 29 =>
						if EN_TMI_TXD='1' then
							data_in_CRC_TX <= "0000" & Iin_TXS(11 downto 8);

						end if;
				when 30=> 
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<=RK_TXS(7 downto 0);

						end if;                 -- LSB RK
				when 31=> 
						if EN_TMI_TXD='1' then 
							data_in_CRC_TX<="0000"&RK_TXS(11 downto 8);

						end if;         -- MSB RK
				
				when 32=>
						if EN_TMI_TXD = '1' then 
							EN_CRC8_TX<='0';
						end if;
					
				when 33=>
						if EN_TMI_TXD = '1' then 
							CRC_TX<=CRC_TX_out;--EN anao ecia?aiee
						end if;
				when others =>
			end case;
	end if;
end process;
 		
  --_____________________________________________________________________________________________		
--          												CYCLE 1 RECUPERATOR
 process (CLK40,Reset) --schet perioda po taktam
	  begin	
		if Reset='0' then 	
			R0_PW_Schet<=0;
		elsif (CLK40'event and CLK40='1') then 
			if (F_Recup='1') then
				if R0_PW_Schet<PWM_COUNTER_MAX then
					R0_PW_Schet<=R0_PW_Schet+1; 
				else
					R0_PW_Schet<=0;
				end if;
			end if;						
		end if;				
 end process; 

 
  process (CLK40,Reset) --Vihod recuperatora
	  begin	
		if Reset='0' then 	
			R0_PW<='0';
		elsif (CLK40'event and CLK40='1') then 
			if (F_Recup='1') then
				if R0_PW_Schet<R0_PW_Count then
					R0_PW<='1';	 
				else
					R0_PW<='0';
				end if;		
			end if;				
		end if;				
 end process; 
 

 
 process (CLK40,Reset) --Znachenie 
	  begin	
		if Reset='0' then 	
			R0_PW_Count<=0;-- Isprav na 0
		elsif (CLK40'event and CLK40='1') then 
			if (F_Recup='1') then
				if  Count_ADC=UADC_N then
					if diff_reg_Uout > R_Uout_Diff1	then
						if R0_PW_Count=0 then
							R0_PW_Count<=MIN_RECUP;
						elsif R0_PW_Count<MAX_RECUP then 
							R0_PW_Count<=R0_PW_Count+1;	 
						end if; 
					elsif  not(diff_reg_Uout > R_Uout_Diff2) then
						if R0_PW_Count>MIN_RECUP then
							R0_PW_Count<= R0_PW_Count-1;
						else R0_PW_Count<=0;
						end if;
					end if;
				end if;
			end if;
		end if;				
 end process; 



  --_________________________________________SHIM CYCLE 3, 4, 5, 6, ____________________________________________________	

	process(CLK40, Reset)
	begin
		if (Reset = '0') then
			F_LS <= '0';
			k <= 0;
			error_buf <= (others => 0);
			dINT<= 0;
			SUM8_dU<= 0;
			F_InHyst <= '0';
		elsif rising_edge(CLK40) then
			if Count_ADC = UADC_N+100 then
				if F_Uust_new = '1' then
					F_LS <= '0';
				elsif (notdiff_reg_Uout1 < 15 and F_LS = '0') then
					F_LS <= '1';
				end if;
				if (notdiff_reg_Uout1 < 15 and notdiff_reg_Uout1 > -15) then
					F_InHyst <= '1';
				else
					F_InHyst <= '0';
				end if;
			elsif Count_ADC = UADC_N+101 and k > 4 then
				dINT <= SUM8_dU - error_buf(k-5);
			elsif Count_ADC = UADC_N+102 and k > 4 then
				error_buf(k-5) <= notdiff_reg_Uout1;
				SUM8_dU <= dINT + notdiff_reg_Uout1;
			elsif Count_ADC = UADC_N+104 and k > 4 then
				dINT <= dINT + error_buf(k-5);
			elsif Count_ADC = UADC_N+106 then
				if sd = '1' or F_Uin = '1' then
					k <= 0;
					error_buf <= (others => 0);
					dINT<= 0;
					SUM8_dU <= 0;
				else
					if k < 8 then	
						k <= k+1;
					else						
						k<=0;
						error_buf <= (others => 0);
						dINT<= 0;
						SUM8_dU <= 0;
					end if;
				end if;
			end if; 
		end if;
	end process;
    
    process(CLK40, Reset)
    begin
        if Reset = '0' then
			k_hh<=0;
			delta_limit<=0;
			delta_limit_buff<=0;
			delta_p_limit<= 0;
			delta_i_limit<= 0;
		elsif rising_edge(CLK40) then
			if Count_ADC = UADC_N+116 then
				delta_p_limit<=to_integer(signed(pid_p_result_in)(27 downto 12));
				delta_i_limit<=to_integer(signed(pid_i_result_in)(27 downto 12));
			elsif Count_ADC = UADC_N+120 then
				if F_InHyst = '1' then
					delta_limit_buff <= delta_i_limit;
				else
					delta_limit_buff <= delta_p_limit+delta_i_limit;				
				end if;

			elsif Count_ADC = UADC_N+125 then
				if (F_LS = '0' and delta_limit_buff > 1) then
					delta_limit_buff <= 1;
				elsif (signed(iout_filtered)) < 40 then --Esli blizko k XX:
					if k_hh = 16 then
						delta_limit_buff <= delta_i_limit;
					else
						delta_limit_buff <= 0;
					end if;
				elsif (delta_limit_buff > 20) then
					delta_limit_buff <= 20;
				elsif (delta_limit_buff <-20) then
					delta_limit_buff <= -20;
				end if;
			elsif Count_ADC = UADC_N+130 then
				if (sd = '1') then -- or (notdiff_reg_Uout1 > -15 and notdiff_reg_Uout1 < 10)) then
					delta_limit<= 0;
				else
					delta_limit<=delta_limit_buff;
				end if;
				
				if sd = '1' or F_Uin = '1' or F_InHyst = '1' then
					k_hh <= 0;
				else
					if k_hh < 16 then	
						k_hh <= k_hh+1;
					else						
						k_hh<=0;
					end if;
				end if;
			end if;
		end if;
    end process;
    
    process(CLK40, Reset)
    begin
        if Reset = '0' then
            F_Iout <= '0';
            RS_F_Iout <= '0';
            F_Uin <= '0';
            SN0_PW_new <= 0;
            INK<=0;
			dU_prev<= (others => '0');
			dU_prev2<= (others => '0');
        elsif rising_edge(CLK40) then
			if Count_ADC = ADC_N then
				if Count_N = 1 then
					if diff_reg_Uin1 < 0 then
						if Uin_low_count >= 2 then
							F_Uin <= '1';
							Uin_low_count <= 3;
						else
							Uin_low_count <= Uin_low_count + 1;
						end if;
					else
						Uin_low_count <= 0;
						F_Uin <= '0';
					end if;
				elsif Count_N = 2 then
					if D_Iout_sig > D_Iout_MAX then
						F_Iout <= '1';
						if SN0_PW > MIN_SN then 
							SN0_PW_new <= SN0_PW - 1;
						else
							if SN0_PW <= MIN_SN then 
								RS_F_Iout <= '1'; 
							end if;
						end if;
					else
						F_Iout <= '0';
--						RS_F_Iout <= '0';
					end if;
				end if;
            elsif Count_ADC = UADC_N+210 then
                if F_Uin = '0' then -- and  E_Iin = '1' and F_Iout = '0'then -- 
					SN0_PW_new <= SN0_PW + delta_limit;
				end if;
			elsif Count_ADC = UADC_N+220 then
				if F_Uin = '0' and F_Iout = '0' then -- and F_Iout = '0' then		
					if SN0_PW_new > MAX_SN then 
						SN0_PW_new <= MAX_SN;
					elsif SN0_PW_new < MIN_SN then 
						SN0_PW_new <= MIN_SN; 
					end if;
				elsif (F_Uin = '1' or F_Iout = '1') then
					SN0_PW_new <= 0;
				end if;
			elsif Count_ADC = UADC_N+230 then
				dU_prev2 <= dU_prev;
			elsif Count_ADC = UADC_N+235 then
				dU_prev <= notdiff_reg_Uout;
			elsif Count_ADC = UADC_N+240 then
				if sd = '1' then
					dU_prev <= (others => '0');
					dU_prev2 <= (others => '0');
				end if;            
            end if;
        end if;
    end process;
 	 
 process (CLK40, Reset) 
	begin	
		if Reset='0' then
			Count_SHIM<=0;
			SN0_PW <= 0;
		elsif (CLK40'event and CLK40='1') then --
			if sd = '1' or E_Iin = '0' or RS_F_Iout = '1' then
				Count_SHIM<=0;
				SN0_PW <= 0;
			elsif Count_SHIM = PWM_COUNTER_MAX then
				Count_SHIM<=0;
				SN0_PW <= SN0_PW_new;
			else 
				Count_SHIM<=Count_SHIM+1;
			end if;	
		end if;  				
 end process; 


process (CLK40, Reset)
begin
    if Reset = '0' then
        low_end   <= 0;
    elsif (CLK40'event and CLK40='1') then
			low_end   <= SN0_PW + PWM_COUNTER_MAX_DIV2;
    end if;
end process;

process (CLK40, Reset)
begin
    if Reset = '0' then
        cmp_high <= '0';
        cmp_low  <= '0';
    elsif (CLK40'event and CLK40='1')then
    --	if flag_SHIM='1'then
		if sd = '0' then
			if Count_SHIM < SN0_PW then 
				cmp_high <= '1'; 
				cmp_low  <= '0';
			elsif Count_SHIM >  PWM_COUNTER_MAX_DIV2 and Count_SHIM < low_end then 
				cmp_low  <= '1';
				cmp_high <='0';
			else
				cmp_high <='0';
				cmp_low  <= '0';
			end if;
		else			
			cmp_high <='0';
			cmp_low  <= '0';
		end if;
    end if;
end process; 
   --______________________________________ Osnovnoy Cycle 0_______________________________________________________					

  process (CLK40,Reset) 
	  begin	
		if Reset='0' then  
			E_Iin<='0';		
		elsif (CLK40'event and CLK40='1') then 
			if Count_Iin = IIN_PERIOD then
				E_Iin<='1';	
			else
				E_Iin<='0';
			end if;
		end if;				
 end process;
 
  process (CLK40,Reset) 
	  begin	
		if Reset='0' then  
			 Count_Iin<=0;		
		elsif (CLK40'event and CLK40='1') then 
			if Count_Iin < IIN_PERIOD  and GP='1' then
				Count_Iin<=Count_Iin+1;
			elsif GP='0' then
				Count_Iin<=0;
			end if;
		end if;				
 end process;				 					
	
  process (CLK40,Reset) 
	  begin	
		if Reset='0' then  
			OK_1<='0';		
		elsif (CLK40'event and CLK40='1') then 
			if E_Iin ='1' then
				OK_1<='1';
			else
				OK_1<='0';
			end if;
		end if;				
 end process;
 
  process (CLK40,Reset) 
	  begin	
		if Reset='0' then 
			PS0_On<='0';		
		elsif (CLK40'event and CLK40='1') then
			if E_Iin='1' or GP='0' then
				PS0_On<='0';
			else PS0_On<='1';
			end if;
		end if;				
 end process;

	process (CLK40,Reset) 
	  begin	
		if Reset='0' then 
			OK_2<='0';		
		elsif (CLK40'event and CLK40='1') then 
			if R0_PW_Count=0 then
				if inform="10100000" then
					OK_2<='0';
				else 
					OK_2<='1';	
				end if;
			else 
				OK_2<='1';	
			end if;	
		end if;
	end process;		
						
--_____________________________________________________________________________________________		
end behavior;
																	

								


