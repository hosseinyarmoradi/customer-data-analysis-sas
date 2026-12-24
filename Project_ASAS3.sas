DATA mydata6;
    INFILE 'H:\College\SAS_A\Project_ASAS\New_Wireless_Fixed.txt' 
           DLM=' ' MISSOVER DSD FIRSTOBS=1;
/* Missover:When SAS reads a line of data that doesn't have enough values for all the variables in your 
		   code, MISSOVER ensures that SAS fills the missing values with blanks or missing data (.), 
		   instead of trying to go to the next line to find the missing values.
Without MISSOVER, SAS might continue reading from the next line, which could mess up your data.*/
/* The DSD option in the INFILE statement helps SAS properly read data that is separated by commas or
		   other delimiters. It stands for Delimiter-Sensitive Data.
		   DSD makes it easier to work with CSV files (comma-separated values) or other delimited text files
		   that might have missing values or text with commas inside quotes.*/


    INPUT 
        Acctno        $ 1-14       
        Actdt         : MMDDYY10. /* With the colon, SAS will still read the date even 
		                          if it's not perfectly aligned or is shorter (e.g., 1/1/22).*/
        Deactdt       : MMDDYY10.  
        DeactReason    $ 36-52      
        GoodCredit     $ 51-61      
        RatePlan       $ 62-64      
        DealerType     $ 65-73     
        Age            74-79         
        Province       $ 80-84      
        Sales          DOLLAR8.2;  

    FORMAT Actdt MMDDYY10. Deactdt MMDDYY10. Sales DOLLAR8.2; 
RUN;

proc print data=mydata6 (obs=10);
run;

proc contents data=mydata6;run; 


/* 1.1 */


/* Q1 - part1 */
proc sql; 
    create table duplicate_counts as
    select count(*) as Count
    from (
        select Acctno
        from mydata6
        group by Acctno
        having count(*) > 1
    );
quit;
data result_message;
    set duplicate_counts;    
    if Count = 0 then 
        message = "There are no duplicates. The Acctno is unique.";
    else 
        message = "There are duplicate Acctno.";
run;
proc print data=result_message noobs;
    var message;
run;


/* Q1 - part2 */

/* Step 1: Count total accounts, deactivated accounts, and calculate active accounts */
proc sql;
    create table account_status as
    select 
        count(*) as Total_Accounts,   /* Total number of accounts */
        count(Deactdt) as Deactivated_Accounts,  /* Count non-missing deactivation dates */
        count(*) - count(Deactdt) as Activated_Accounts /* Active accounts = Total - Deactivated */
    from mydata6;
quit;

/* Step 2: Transpose the data to prepare for visualization */
proc transpose data=account_status out=account_status_t;
    var Total_Accounts Deactivated_Accounts Activated_Accounts;
run;

/* Step 3: Create a bar chart */
proc sgplot data=account_status_t;
    vbar _name_ / response=col1 datalabel;
    xaxis label="Account Status";
    yaxis label="Number of Accounts";
    title "Comparison of Total, Activated, and Deactivated Accounts";
run;

/* Q1 - part 3 */

proc sql;
    create table date_ranges as
    select 
        min(Actdt) as Earliest_Activation format=date9.,   
        max(Actdt) as Latest_Activation format=date9.,     
        min(Deactdt) as Earliest_Deactivation format=date9.,   
        max(Deactdt) as Latest_Deactivation format=date9.      
    from mydata6;
quit;

/* Step 2: Transpose the data for easier visualization */
proc transpose data=date_ranges out=date_ranges_t;
    var Earliest_Activation Latest_Activation Earliest_Deactivation Latest_Deactivation;
run;

/* Step 3: Visualize the dates using a bar chart */
proc sgplot data=date_ranges_t;
    hbar _name_ / response=col1 datalabel;
    xaxis label="Dates";
    yaxis label="Event";
    title "Earliest and Latest Activation/Deactivation Dates";
run;


proc means data=mydata6 n mean std min max;
    var Age Sales; /* Specify numeric variables */
run;





/* ????? ????? ???? ?? ??????? ???? ?? ????? ??????? */
data customers_status;
    set mydata6;
    if missing(Deactdt) then status = 'active';
    else status = 'inactive';
run;

/* ????? ?? ???? ??????? ???? ? ??????? */
proc sql;
    select status,
           Age,
           count(*) as customer_count
    from customers_status
    group by status, Age
    order by status, Age;
quit;

/* ????? ????? ???? ??????? ???? ? ??????? */
proc sql;
    select status,
           Province,
           count(*) as customer_count
    from customers_status
    group by status, Province
    order by status, Province;
quit;




/* ????? ????? ???? ?? ??????? ???? ?? ????? ??????? */
data customers_status;
    set mydata6;
    if missing(Deactdt) then status = 'active';
    else status = 'inactive';
run;

/* ????? ?????? ?? ? ????? ???? ??????? ???? ? ??????? */
proc sql;
    select status,
           Province,
           Age,
           count(*) as customer_count
    from customers_status
    group by status, Province, Age
    order by status, Province, Age;
quit;






/* ????? ????? ???? ?? ??????? ???? ?? ????? ??????? */
data customers_status;
    set mydata6;
    if missing(Deactdt) then status = 'active';
    else status = 'inactive';
run;

/* ????? ?? ?????? ?? ? ????? ?? ???? ???????? ???? ? ??????? */
proc freq data=customers_status;
    tables Age*Province*status / chisq norow nocol nopercent;
run;


/* ????? ????? ???? ?? ??????? ???? ?? ????? ??????? ? ???? ??? ????? ??????? */
data customers_status;
    set mydata6;
    
    /* ????? ????? ???? */
    if missing(Deactdt) then status = 'active';
    else status = 'inactive';
    
    /* ????????? ??? */
    if Age < 20 then age_group = 'Under 20';
    else if 20 <= Age < 30 then age_group = '20-29';
    else if 30 <= Age < 40 then age_group = '30-39';
    else if 40 <= Age < 50 then age_group = '40-49';
    else if 50 <= Age < 60 then age_group = '50-59';
    else if 60 <= Age < 70 then age_group = '60-69';
    else if 70 <= Age < 80 then age_group = '70-79';
    else age_group = '80 and above';
run;

/* ????? ???????? ??? ? ????? ?? ???? ???????? ???? ? ??????? */
proc freq data=customers_status;
    tables age_group*Province*status / chisq norow nocol nopercent;
run;



/* ????? ????? ???? ?? ??????? ???? ?? ????? ??????? ? ???? ??? ????? ??????? */
data customers_status;
    set mydata6;
    
    /* ????? ????? ???? */
    if missing(Deactdt) then status = 'active';
    else status = 'inactive';
    
    /* ????????? ??? */
    if Age < 20 then age_group = 'Under 20';
    else if 20 <= Age < 30 then age_group = '20-29';
    else if 30 <= Age < 40 then age_group = '30-39';
    else if 40 <= Age < 50 then age_group = '40-49';
    else if 50 <= Age < 60 then age_group = '50-59';
    else if 60 <= Age < 70 then age_group = '60-69';
    else if 70 <= Age < 80 then age_group = '70-79';
    else age_group = '80 and above';
run;

/* ????? ?????? ???? ??? ? ????? ???? ???????? ???? ? ??????? */
proc sql;
    select status,
           age_group,
           Province,
           count(*) as customer_count
    from customers_status
    group by status, age_group, Province
    order by status, age_group, Province;
quit;






data customer_status;
    set mydata6;
    if Deactdt = . then Status = "Active     ";
    else Status = "Deactivated";
run;
proc print data=customer_status (obs=10);
run;

/* Visualize the age distribution for active and deactivated customers */
proc sgplot data=customer_status;
    histogram Age / group=Status transparency=0.5 binwidth=5;
    xaxis label="Age";
    yaxis label="Frequency";
    title "Age Distribution of Active and Deactivated Customers";
run;

/* Visualize the province distribution for active and deactivated customers */
proc sgplot data=customer_status;
    vbar Province / group=Status datalabel;
    xaxis label="Province";
    yaxis label="Frequency";
    title "Province Distribution of Active and Deactivated Customers";
run;










/* Step 1: Create a custom format for Age Groups */
proc format;
    value agefmt
        1 = "<20"
        2 = "20-29"
        3 = "30-39"
        4 = "40-49"
        5 = "50-59"
        6 = "60 and above";
run;

/* Step 2: Prepare the Data with Numeric Ordering */
data customer_status;
    set mydata6; /* Use your existing dataset */
    
    /* Create a new variable for account status */
    if Deactdt = . then Status = "Active";
    else Status = "Deactivated";
    
    /* Create Age Groups */
    if Age < 20 then AgeGroup = 1; /* Use numeric value for ordering */
    else if Age >= 20 and Age < 30 then AgeGroup = 2;
    else if Age >= 30 and Age < 40 then AgeGroup = 3;
    else if Age >= 40 and Age < 50 then AgeGroup = 4;
    else if Age >= 50 and Age < 60 then AgeGroup = 5;
    else if Age >= 60 then AgeGroup = 6;
    
    /* Apply the custom format to AgeGroup */
    format AgeGroup agefmt.; /* Format the numeric variable */
run;

/* Step 3: Create a Bar Chart for Age Group Distribution */
proc sgplot data=customer_status;
    vbar AgeGroup / group=Status groupdisplay=cluster datalabel; /* Bar chart for AgeGroup */
    xaxis label="Age Group"; /* X-axis label */
    yaxis label="Count of Customers"; /* Y-axis label */
    title "Age Group Distribution of Active and Deactivated Customers"; /* Title */
run;

/* Visualize the province distribution for active and deactivated customers */
proc sgplot data=customer_status;
    vbar Province / group=Status groupdisplay=cluster datalabel; /* ??????? ???? ?? */
    xaxis label="Province";
    yaxis label="Count of Customers";
    title "Province Distribution of Active and Deactivated Customers";
run;






proc sql;
    select max(Age) as MaxAge
    from mydata6
    where Age is not null; /* ??????? ?? ????? ?????? ????? ?? ??? ????? ????? */
quit;









/* Create age groups */
data customer_status;
    set mydata6;
    if Deactdt = . then Status = "Active     ";
    else Status = "Deactivated";

    /* Grouping age into 5 categories */
    if Age < 20 then AgeGroup = "Under 20";
    else if Age < 40 then AgeGroup = "20-39";
    else if Age < 60 then AgeGroup = "40-59";
    else if Age < 80 then AgeGroup = "60-79";
    else if Age <= 100 then AgeGroup = "80-100";
    else AgeGroup = "Over 100"; /* Optional, for ages above 100 */
run;

/* Visualize the age group distribution for active and deactivated customers */
proc sgplot data=customer_status;
    vbar AgeGroup / group=Status groupdisplay=cluster datalabel; /* ??????? ?? AgeGroup */
    xaxis label="Age Group";
    yaxis label="Frequency";
    title "Age Group Distribution of Active and Deactivated Customers";
run;

/* Visualize the province distribution for active and deactivated customers */
proc sgplot data=customer_status;
    vbar Province / group=Status groupdisplay=cluster datalabel; /* ??????? ???? ?? */
    xaxis label="Province";
    yaxis label="Frequency";
    title "Province Distribution of Active and Deactivated Customers";
run;



/* Create age groups */
data customer_status;
    set mydata6;
    if Deactdt = . then Status = "Active     ";
    else Status = "Deactivated";

    /* Grouping age into 5 categories */
    if Age < 20 then AgeGroup = "Under 20";
    else if Age < 40 then AgeGroup = "20-39";
    else if Age < 60 then AgeGroup = "40-59";
    else if Age < 80 then AgeGroup = "60-79";
    else if Age <= 100 then AgeGroup = "80-100";
    else AgeGroup = "Over 100"; /* Optional */
run;

/* Sort the data by AgeGroup */
proc sort data=customer_status;
    by AgeGroup;
run;

/* Visualize the age group distribution for active and deactivated customers */
proc sgplot data=customer_status;
    vbar AgeGroup / group=Status groupdisplay=cluster datalabel;
    xaxis label="Age Group" order=("Under 20" "20-39" "40-59" "60-79" "80-100" "Over 100");
    yaxis label="Frequency";
    title "Age Group Distribution of Active and Deactivated Customers";
run;





data segmented_customers;
    set mydata6; /* Use your existing dataset */
    
    /* Create Sales Segments */
    if Sales < 100 then Sales_Segment = "< $100           ";
    else if Sales >= 100 and Sales < 500 then Sales_Segment = "$100-$500";
    else if Sales >= 500 and Sales < 800 then Sales_Segment = "$500-$800";
    else Sales_Segment = "$800 and above";
    
    /* Create Age Segments */
    if Age < 20 then Age_Segment = "< 20         ";
    else if Age >= 20 and Age <= 40 then Age_Segment = "21-40";
    else if Age > 40 and Age <= 60 then Age_Segment = "41-60";
    else Age_Segment = "60 and above";
run;

proc print data=segmented_customers (obs=10); /* Print first 10 observations to check segments */
run;

proc freq data=segmented_customers;
    tables Sales_Segment Age_Segment / nocum;
    title "Customer Segmentation by Sales and Age";
run;

/* Step 2: Visualize the Sales Segmentation */
proc sgplot data=segmented_customers;
    vbar Sales_Segment / datalabel;
    xaxis label="Sales Segment";
    yaxis label="Number of Customers";
    title "Distribution of Customers by Sales Segment";
run;

/* Step 3: Visualize the Age Segmentation */
proc sgplot data=segmented_customers;
    vbar Age_Segment / datalabel;
    xaxis label="Age Segment";
    yaxis label="Number of Customers";
    title "Distribution of Customers by Age Segment";
run;





/* Step 1: Define age groups */
data mydata6_age_group;
    set mydata6;
    if Age < 20 then Age_Group = '< 20';
    else if 20 <= Age <= 40 then Age_Group = '21-40';
    else if 41 <= Age <= 60 then Age_Group = '41-60';
    else Age_Group = '60+';
run;

/* Step 2: Define sales groups */
data mydata6_sales_group;
    set mydata6_age_group;
    if Sales < 100 then Sales_Group = '< 100';
    else if 100 <= Sales <= 500 then Sales_Group = '100-500';
    else if 500 <= Sales <= 800 then Sales_Group = '500-800';
    else Sales_Group = '800+';
run;

/* Step 3: Print the final dataset with groups */
proc print data=mydata6_sales_group;
    var  Province Age_Group Sales_Group;
    title "Customer Segmentation by Age, Province, and Sales";
run;





/* Step 1: Define age groups */
data mydata6_age_group;
    set mydata6;
    if Age < 20 then Age_Group = '< 20';
    else if 20 <= Age <= 40 then Age_Group = '21-40';
    else if 41 <= Age <= 60 then Age_Group = '41-60';
    else Age_Group = '60+';
run;

/* Step 2: Define sales groups */
data mydata6_sales_group;
    set mydata6_age_group;
    if Sales < 100 then Sales_Group = '< 100';
    else if 100 <= Sales <= 500 then Sales_Group = '100-500';
    else if 500 <= Sales <= 800 then Sales_Group = '500-800';
    else Sales_Group = '800+';
run;

/* Step 3: Print the final dataset with groups */
proc print data=mydata6_sales_group;
    var Province Age_Group Sales_Group;
    title "Customer Segmentation by Age, Province, and Sales";
run;

/* Step 4: Visualize Age Group Distribution */
proc sgplot data=mydata6_sales_group;
    vbar Age_Group / response=Sales group=Sales_Group groupdisplay=cluster datalabel;
    xaxis label="Age Group";
    yaxis label="Total Sales";
    title "Sales Distribution by Age Group";
run;

/* Step 5: Visualize Sales Group Distribution by Province */
proc sgplot data=mydata6_sales_group;
    vbar Province / group=Sales_Group groupdisplay=cluster datalabel;
    xaxis label="Province";
    yaxis label="Frequency";
    title "Sales Group Distribution by Province";
run;
