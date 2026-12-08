// DSPIC33EP512GM604 Configuration Bit Settings

// 'C' source line config statements

// FICD
#pragma config ICS = PGD1               // ICD Communication Channel Select bits (Communicate on PGEC1 and PGED1)
#pragma config JTAGEN = OFF             // JTAG Enable bit (JTAG is disabled)

// FPOR
#pragma config BOREN = ON               //  (BOR is enabled)
#pragma config ALTI2C1 = OFF            // Alternate I2C1 pins (I2C1 mapped to SDA1/SCL1 pins)
#pragma config ALTI2C2 = OFF            // Alternate I2C2 pins (I2C2 mapped to SDA2/SCL2 pins)
#pragma config WDTWIN = WIN25           // Watchdog Window Select bits (WDT Window is 25% of WDT period)

// FWDT
#pragma config WDTPOST = PS256          // Watchdog Timer Postscaler bits (1:32,768)
#pragma config WDTPRE = PR128           // Watchdog Timer Prescaler bit (1:128)
#pragma config PLLKEN = ON              // PLL Lock Enable bit (Clock switch to PLL source will wait until the PLL lock signal is valid.)
#pragma config WINDIS = OFF             // Watchdog Timer Window Enable bit (Watchdog Timer in Non-Window mode)
#pragma config FWDTEN = OFF             // Watchdog Timer Enable bit (Watchdog timer enabled/disabled by user software)

// FOSC
#pragma config POSCMD = XT              // Primary Oscillator Mode Select bits (XT Crystal Oscillator Mode)
#pragma config OSCIOFNC = OFF           // OSC2 Pin Function bit (OSC2 is clock output)
#pragma config IOL1WAY = ON             // Peripheral pin select configuration (Allow only one reconfiguration)
#pragma config FCKSM = CSECMD           // Clock Switching Mode bits (Clock switching is enabled,Fail-safe Clock Monitor is disabled)

// FOSCSEL
#pragma config FNOSC = PRI              // Oscillator Source Selection (Primary Oscillator (XT, HS, EC))
#pragma config PWMLOCK = OFF            // PWM Lock Enable bit (PWM registers may be written without key sequence)
#pragma config IESO = ON                // Two-speed Oscillator Start-up Enable bit (Start up device with FRC, then switch to user-selected oscillator source)

// FGS
#pragma config GWRP = OFF               // General Segment Write-Protect bit (General Segment may be written)
#pragma config GCP = OFF                // General Segment Code-Protect bit (General Segment Code protect is Disabled)

// #pragma config statements should precede project file includes.
// Use project enums instead of #define for ON and OFF.


#include "xc.h"
#include "AuK.h"
#include "AuK_config.h"
#include "AUK_structures.h"
#include <libpic30.h> // Needed for delay32
#include <stdio.h>

/* ------------------------------------------------------------------------
 *  PRÁCTICA: PROBLEMA DE LOS FILÓSOFOS CON AuK
 *
 *  - 5 tareas (una por filósofo), todas con la misma prioridad.
 *  - 5 semáforos binarios (uno por tenedor).
 *  - 1 semáforo "mesa" (exclusión mutua de la operación "coger tenedores").
 *  - 1 semáforo sem_print (printf no es reentrante).
 *
 *  Nota: AuK_config.h debe permitir al menos 5 tareas de usuario y
 *  7 semáforos (5 tenedores + mesa + sem_print).
 * ---------------------------------------------------------------------- */

#define N_FILOSOFOS   5
#define T_ACTIVIDAD   10      /* ticks bloqueado tras cada actividad (10 x 20 ms = 200 ms) */
#define STACK_TAREA   400     /* printf necesita más pila que el driver de la práctica anterior */
#define PRIORIDAD     2       /* misma prioridad para todos los filósofos */

void init_clock_signal(void)
{
    RCONbits.SWDTEN = 0; // Disable Watchdog Timer

    // This chip is taged with I-Temp stamp (-I/SP) then the temperature range
    // is -40ºC to 85ºC which implies a maximum of 70 MIPS (Fosc = 140 MHz)
    // Chapter 33.1 DC characteristics in dsPIC33EP512GM604 manual.

    // We take a conservative configuration

    // Fosc = Fin*M/(N1*N2), Fcy = Fosc/2
    // Fosc = 7.3728*65/(2*2) = 119.808 MHz
    // Fcy = Fosc/2 = 59.904 MHz

    // Configure PLL prescaler, PLL postscaler and PLL divisor

    PLLFBDbits.PLLDIV = 63; // M = PLLDIV + 2 = 65 -> PLLDIV = 65 - 2 = 63
    CLKDIVbits.PLLPOST = 0; // N2 = 2 (Output/2)
    CLKDIVbits.PLLPRE = 0;  // N1 = 2 (Input/2)

    // clock switching to incorporate PLL
    __builtin_write_OSCCONH(0x03); // Initiate Clock Switch to Primary
    __builtin_write_OSCCONL(0x01); // Start clock switching

    while (OSCCONbits.COSC != 0b011); // Wait for Clock switch to occur
    while (OSCCONbits.LOCK != 1) {};  // Wait for PLL to lock (If LOCK = 1 -> PLL start-up timer is satisfied)
}

void init_uart1(void)
{
    /* Specified pins for UART1 */

    /* RX RPI44 */
    RPINR18bits.U1RXR = 0b101100;
    TRISBbits.TRISB12 = 1;

    /* TX RP43 */
    RPOR4bits.RP43R = 0b000001;
    TRISBbits.TRISB11 = 0;

    /* Configure UART */
    U1MODEbits.USIDL = 0;
    U1MODEbits.IREN = 0;
    U1MODEbits.UEN = 0b00;
    U1MODEbits.WAKE = 0;
    U1MODEbits.LPBACK = 0;
    U1MODEbits.ABAUD = 0;
    U1MODEbits.URXINV = 0;
    U1MODEbits.BRGH = 0;
    U1MODEbits.PDSEL = 0b00;
    U1MODEbits.STSEL = 0;

    U1STAbits.URXISEL = 0b00;

    // U1BRG = (Fcy/(16*Baud_rate) -1)
    U1BRG = 390; // (59.904Mhz / (16*9600)-1)

    U1MODEbits.UARTEN = 1; // Enable UART operation
    U1STAbits.UTXEN = 1;   // Enable uart1 TX (must be done after UARTEN)

    /* It is needed to wait one transmision bit to ensure start bit detection
       in the connected receiver device.
       When 9600 Baud rate is selected it is necessary to wait 104 us */

    __delay32(5710);

    __C30_UART = 1; // Redirects printf output to UART1

    /* En esta práctica sólo se transmite: no se habilita la interrupción de
       recepción (no hay _U1RXInterrupt). */
}

//----------------------------------------------------------------------------

Tsemaphore sem_print;                 /* protege printf (servicio no reentrante) */
Tsemaphore tenedor[N_FILOSOFOS];      /* un semáforo binario por tenedor          */
Tsemaphore mesa;                      /* exclusión mutua al coger los tenedores   */

/* Traza protegida: "[t=<clock>] Filosofo <id>: <actividad>" */
static void traza(int id, const char *actividad)
{
    wait(&sem_print);
    printf("[t=%lu] Filosofo %d: %s\r\n", (unsigned long)clock(), id, actividad);
    signal(&sem_print);
}

/* Tenedor izquierdo = id ; tenedor derecho = (id+1) % N
 *
 * PREVENCIÓN DE INTERBLOQUEO E INANICIÓN
 * Los dos tenedores se piden de forma "atómica" respecto al resto de
 * filósofos: sólo el filósofo que tiene el semáforo 'mesa' puede estar
 * pidiendo tenedores. Así nunca existe un reparto en el que cada filósofo
 * tenga un tenedor y espere por el otro (no se cumple "retener y esperar"
 * entre filósofos que compiten), y mientras un filósofo espera sus tenedores
 * ningún vecino puede "colarse" y quitárselos: el filósofo intermedio no
 * puede ser dejado sin comer por los dos que tiene a los lados.
 * Quien retiene 'mesa' sólo espera por tenedores que están en manos de
 * filósofos que ya están comiendo, y éstos los sueltan sin necesitar 'mesa'.
 */
static void coger_tenedores(int id)
{
    wait(&mesa);
    wait(&tenedor[id]);
    wait(&tenedor[(id + 1) % N_FILOSOFOS]);
    signal(&mesa);
}

static void soltar_tenedores(int id)
{
    signal(&tenedor[id]);
    signal(&tenedor[(id + 1) % N_FILOSOFOS]);
}

static void filosofo(int id)
{
    while (1)
    {
        /* 1. Pensar */
        traza(id, "pensando");
        delay_until(clock() + T_ACTIVIDAD);

        /* 2. Coger tenedores */
        coger_tenedores(id);
        traza(id, "coge tenedores");
        delay_until(clock() + T_ACTIVIDAD);

        /* 3. Comer espagueti */
        traza(id, "comiendo");
        delay_until(clock() + T_ACTIVIDAD);

        /* 4. Dormir (los tenedores se liberan al principio de dormir) */
        soltar_tenedores(id);
        traza(id, "durmiendo");
        delay_until(clock() + T_ACTIVIDAD);
    }
}

/* Las tareas de AuK no reciben parámetros: una función por filósofo */
void p0(void) { filosofo(0); }
void p1(void) { filosofo(1); }
void p2(void) { filosofo(2); }
void p3(void) { filosofo(3); }
void p4(void) { filosofo(4); }

int main(void)
{
    int i;
    int x;

    init_clock_signal();
    init_uart1();

    init_semaphore(&sem_print, 1);
    init_semaphore(&mesa, 1);
    for (i = 0; i < N_FILOSOFOS; i++)
        init_semaphore(&tenedor[i], 1);

    init_AuK(59.904E6, 0.02); // tick de 20 ms

    x = create_task(__builtin_tblpage(p0), __builtin_tbloffset(p0), STACK_TAREA, PRIORIDAD);
    x = create_task(__builtin_tblpage(p1), __builtin_tbloffset(p1), STACK_TAREA, PRIORIDAD);
    x = create_task(__builtin_tblpage(p2), __builtin_tbloffset(p2), STACK_TAREA, PRIORIDAD);
    x = create_task(__builtin_tblpage(p3), __builtin_tbloffset(p3), STACK_TAREA, PRIORIDAD);
    x = create_task(__builtin_tblpage(p4), __builtin_tbloffset(p4), STACK_TAREA, PRIORIDAD);

    start_AuK();
    Sleep();

    return 0;
}
