$ontext
CEE 6410 - Water Resources Systems Analysis

$offtext

* 1. DEFINE the SETS
SETS Bio Bioretention Area Components /Length, Width/
     Givens Design givens /Development_Length, Development_Width, Development_Area, Storm_Depth, Impervious_Area, Drawdown_time, Infiltration_Rate/;
*Devolopment size = Total development area, Storm Depth = 80th percent storm depth (in), Impervious Area = Total
*Impervious Area within the devolopment area, Drawdown time = Time for water to infiltrate into ground,
*Infiltration Rate = Infiltration rate of existing soils (in/hr)

* 2. DEFINE input data
PARAMETERS
   g(givens) Site specific givens: Development size (sf) Storm Depth (in) and Impervious Area (sf)
         /Development_Length 534,
         Development_Width 150,
         Development_Area 80150.4,
         Storm_Depth 0.5,
         Impervious_Area 67953.6,
         Drawdown_time 72,
         Infiltration_Rate 0.42/;


* 3. DEFINE the variables
VARIABLES X(Bio) Area Decision Values
          VArea  Bio swell Area (cf)
          VAmin Minimum Bio swell area (cf)
          VI Ratio of Impervious Area by Development Size
          VRV Reese Method for Volumetric runoff coefficient
          VStormVol Storm Volume ;

SCALAR Parking_Space_Length The length of one parking space (ft) /18/
       Lane_Width The width of one parking lot lane (ft) /24/;

* Non-negativity constraints
POSITIVE VARIABLES X;

INTEGER VARIABLE NCells;

* at least one cell and one foot of Length
NCells.LO = 1;
X.LO('Length') = 2;
X.LO('Width') = 2;
X.UP('Width') = 10;


* 4. COMBINE variables and data in equations
EQUATIONS
   AREA Total Bioretention Area
   I
   RV
   StormVol
   AMIN
   AREA_CONSTRAINT
   BRCellLength
   WIDTH_DISTRIBUTION;

*Objective Function
AREA..                 VAREA =E= X('Length') * X('Width')*NCells;

*80th Percentile Storm Volume Calcs
I..                    VI =E= g('Impervious_Area') / g('Development_Area');
RV..                   VRV =E= VI * 0.91-0.0204;
StormVol..             VStormVol=E= VRV * (g('Storm_Depth')/12) * g('Development_Area');

*Minimum Area Required Calcs
AMIN..                 VAmin =E= 12 * VStormVol / (g('Drawdown_time') * g('Infiltration_Rate'));         

*Main Area Constraint
AREA_CONSTRAINT..    VAMIN =L= VAREA;

*Bioretention Cell Length
BRCellLength..      X('Length') =L= g('Development_Length')- (2 * Lane_Width);
 
*Number of Cells and Width Constraint
WIDTH_DISTRIBUTION..               g('Development_Width') =G= NCells * X('Width') + 2 * NCells * Parking_Space_Length + NCells * Lane_Width;




* 5. DEFINE the MODEL from the EQUATIONS
MODEL BIORETENTION /ALL/;



* 6. SOLVE the MODEL
* Solve the BIORETENTION model using a Linear Programming Solver
*     to maximize VPROFIT
SOLVE BIORETENTION USING MINLP MINIMIZING VAREA;

* 6. CLick File menu => RUN (F9) or Solve icon and examine solution report in .LST file
