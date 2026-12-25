"
I check a family of functions. The expected values come from the examples in the documentation of Excel, or from mathematics.
"
Class {
	#name : 'SFDateFunctionsTest',
	#superclass : 'SFFormulaTestCase',
	#category : 'SpreadsheetFormulas-Tests-Functions',
	#package : 'SpreadsheetFormulas-Tests',
	#tag : 'Functions'
}

{ #category : 'tests' }
SFDateFunctionsTest >> testDates [

	self
		assert: '=DATE(2024,2,29)' gives: 45351;
		assert: '=DATE(2024,14,1)' gives: 45689;
		assert: '=DATE(108,1,2)' gives: 39449;
		assert: '=DATE(2024,3,0)' gives: 45351;
		assert: '=YEAR(45351)' gives: 2024;
		assert: '=MONTH(45351)' gives: 2;
		assert: '=DAY(45351)' gives: 29;
		assert: '=DATEVALUE("22-May-2011")' gives: 40685;
		assert: '=YEAR(-1)' isError: '#NUM!'
]

{ #category : 'tests' }
SFDateFunctionsTest >> testDaysBetween [

	self
		assert: '=DAYS("15-MAR-2021","1-FEB-2021")' gives: 42;
		assert: '=DAYS360(DATE(2011,1,30),DATE(2011,2,1))' gives: 1;
		assert: '=DAYS360(DATE(2011,1,1),DATE(2011,12,31))' gives: 360;
		assert: '=YEARFRAC(DATE(2012,1,1),DATE(2012,7,30))' isNear: 0.58055556 places: 8;
		assert: '=YEARFRAC(DATE(2012,1,1),DATE(2012,7,30),1)' isNear: 0.57650273 places: 8;
		assert: '=YEARFRAC(DATE(2012,1,1),DATE(2012,7,30),3)' isNear: 0.57808219 places: 8
]

{ #category : 'tests' }
SFDateFunctionsTest >> testMonths [

	self
		assert: '=EDATE(DATE(2024,1,31),1)' gives: 45351;
		assert: '=EOMONTH(DATE(2011,1,1),-3)' gives: 40482;
		assert: '=DATEDIF(DATE(2001,6,1),DATE(2002,8,15),"D")' gives: 440;
		assert: '=DATEDIF(DATE(2001,6,1),DATE(2002,8,15),"YD")' gives: 75;
		assert: '=DATEDIF(DATE(2001,1,1),DATE(2003,1,1),"Y")' gives: 2
]

{ #category : 'tests' }
SFDateFunctionsTest >> testTimes [

	self
		assert: '=TIME(12,0,0)' gives: 0.5;
		assert: '=TIME(27,0,0)' gives: 0.125;
		assert: '=TIMEVALUE("2:24 AM")' isNear: 0.1;
		assert: '=HOUR(0.75)' gives: 18;
		assert: '=MINUTE(0.78125)' gives: 45;
		assert: '=SECOND("4:48:18 PM")' gives: 18
]

{ #category : 'tests' }
SFDateFunctionsTest >> testWeeks [

	self
		assert: '=WEEKDAY(DATE(2008,2,14))' gives: 5;
		assert: '=WEEKDAY(DATE(2008,2,14),2)' gives: 4;
		assert: '=WEEKDAY(DATE(2008,2,14),3)' gives: 3;
		assert: '=WEEKNUM(DATE(2012,3,9))' gives: 10;
		assert: '=WEEKNUM(DATE(2012,3,9),2)' gives: 11;
		assert: '=ISOWEEKNUM(DATE(2012,3,9))' gives: 10;
		assert: '=WEEKDAY(1)' gives: 1
]

{ #category : 'tests' }
SFDateFunctionsTest >> testWorkingDays [

	self put: #( #( '=DATE(2008,11,26)' ) #( '=DATE(2008,12,4)' ) #( '=DATE(2009,1,21)' ) ).
	self
		assert: '=WORKDAY(DATE(2008,10,1),151)' gives: 39933;
		assert: '=WORKDAY(DATE(2008,10,1),151,A1:A3)' gives: 39938;
		assert: '=NETWORKDAYS(DATE(2012,10,1),DATE(2013,3,1))' gives: 110;
		assert: '=NETWORKDAYS.INTL(DATE(2006,1,1),DATE(2006,1,31))' gives: 22;
		assert: '=NETWORKDAYS.INTL(DATE(2006,1,1),DATE(2006,2,1),7,{"2006/1/2","2006/1/16"})' gives: 22;
		assert: '=WORKDAY.INTL(DATE(2012,1,1),30,"0000011")' gives: 40949
]
