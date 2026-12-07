----------------------------------------------------------------------------------
<<<<<<< HEAD
=======
-- Name: Riley Pogue  
-- Date: 7 September 2026
>>>>>>> 3b3db85 (put code in spots)
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.basicBuildingBlocks_package.all;

<<<<<<< HEAD

-- Defining the enhanced PWM Module!!
entity enhancedPwm is
    port (  clk         : in  std_logic;
            resetn      : in  std_logic;
            enb         : in  std_logic;
            dutyCycle   : in  std_logic_vector(8 downto 0);            
            pwmCount    : out std_logic_vector(7 downto 0);
            rollOver    : out std_logic;
            pwmSignal   : out std_logic

         );      		   
end enhancedPwm;


architecture structure of enhancedPwm is
    -- Signal definition!!
    signal counterControl   : std_logic_vector (1 downto 0); -- This is what controls the counter!
    signal pwmCount_int     : std_logic_vector (7 downto 0);
    signal dutyCycle_int    : std_logic_vector (8 downto 0);
    signal pwmCount_9bit    : std_logic_vector (8 downto 0); -- This one isn't liseted in the block diagram, but it will be the Y input to the dutyCompare comparator!!
    signal dutyGreaterCnt   : std_logic;
    signal E255             : std_logic;
   
       
    
begin

    --  Push internal PWM Count to output
    pwmCount <= pwmCount_int;
    -- Assign pwmCount_9bit the value it needs to work!!
    pwmCount_9bit <= '0' & pwmCount_int;
    
    -- COUNTER INSTANTIATION
    PWM_COUNTER: genericCounter
        generic map (8)
        port map(   clk     => clk,
                    resetn  => resetn,
                    c       => counterControl,
                    d       => x"00",
                    q       => pwmCount_int
               );
     
    -- DUTY COMPARATOR INSTANTION      
    DUTY_COMPARE: genericCompare
        generic map (9)
        port map (  x => dutyCycle_int,
                    y => pwmCount_9bit,
                    g => dutyGreaterCnt,
                    l => open,
                    e => open
        );
        
    -- ROLLOVER COMPARATOR INSTANTION      
    ROLL_COMPARE: genericCompare
        generic map (8)
        port map (  x => X"FF",
                    y => pwmCount_int,
                    g => open,
                    l => open,
                    e => E255
        );                

    -- DUTY CYCLE REGISTER -this prevents Willy Nilly
    DUTY_REGISTER: genericRegister 
        generic map (9)
        port map (  clk     => clk,
                    resetn  => resetn,
                    load    => E255,
                    d       => dutyCycle,
                    q       => dutyCycle_int
        );
                  
    -- PROCESS FLIPFLOP - This helps with glitching
    -- There was no generic building block for this, so I took this code from google AI!! Yippee!
    -- Start here for debugging!!!
    GLITCH_FLOP: genericFlipFlop
        generic map (1)
        port map (  clk     => clk,
                    resetn  => resetn,
                    d       => dutyGreaterCnt,
                    q       => pwmSignal
        );
        
    -- Counter Control logic!!
        counterControl <= "00" when enb = '0' and E255 = '0' else   -- Hold
                          "01" when enb = '1' and E255 = '1' else   -- load
                          "10" when enb = '1' and E255 = '0' else   -- increment
                          "11" when enb = '1' and E255 = '1' else   -- reset
         "11";
         
    -- Rollover Assignment
    rollOver <= '1' when enb = '1' and E255 = '1' else '0';

=======
entity enhancedPwm is
    PORT ( clk : in  STD_LOGIC;
           resetn : in STD_LOGIC;
           enb : in STD_LOGIC;
           dutyCycle : in STD_LOGIC_VECTOR(8 downto 0);
           pwmSignal : out STD_LOGIC;
           pwmCount : out STD_LOGIC_VECTOR(7 downto 0);
           rollover : out STD_LOGIC -- last one doesn't have semicolon

	);		   
end enhancedPwm;

architecture structure of enhancedPwm is
    signal pwmCount_int : STD_LOGIC_VECTOR(7 downto 0);
    signal pwmCount9_int : STD_LOGIC_VECTOR(8 downto 0);
    signal dutyCycle_int : STD_LOGIC_VECTOR(8 downto 0);
    signal E255 : STD_LOGIC;
    signal dutyGreaterCnt : STD_LOGIC;
    signal control : STD_LOGIC_VECTOR(1 downto 0);
    signal d : STD_LOGIC_VECTOR(7 downto 0);
    signal pwmSig_vector : STD_LOGIC_VECTOR(0 downto 0);

begin

    control <= enb & E255;

    counter : genericCounter
        generic map (N => 8) -- override to be 8 bit counter
        port map (clk => clk, resetn => resetn, c => control,
                 d => x"00", q => pwmCount_int);
     
    pwmCount9_int <= '0' & pwmCount_int;
    comparator9 : genericCompare
        generic map (N => 9)
        port map (x => dutyCycle_int, y => pwmCount9_int, 
                  g => dutyGreaterCnt, l => open, e => open);

    comparator8 : genericCompare
        generic map (N => 8)
        port map (x => x"FF", y => pwmCount_int, e => E255,
                  l => open, g => open);

    anti_glitch_reg : genericRegister
        generic map (N => 9)
        port map (d => dutyCycle, load => E255, clk => clk, resetn => resetn,
                  q => dutyCycle_int);

    rollover <= E255;
    pwmCount <= pwmCount_int;
    --pwmSignal <= '1' when dutyGreaterCnt = '1' else '0';
    -- add register to pwmSignal 
    pwm_sig : genericRegister
        generic map (N => 1)
        port map (clk => clk, resetn => resetn, 
                  load => '1', -- we always want to load new value if its rising clock edge
                  d(0)=>dutyGreaterCnt, -- had bug without using d(0), need that because register is expecting a vector and dutyGreaterCnt is just std logic
                  q=>pwmSig_vector); -- need signal vector thats 1 long because register is expecting q to be vector type not std_logic type

    pwmSignal <= pwmSig_vector(0);
    
>>>>>>> 3b3db85 (put code in spots)
    
end structure;
