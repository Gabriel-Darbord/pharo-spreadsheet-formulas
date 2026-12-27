# Functions

This page is made from the code: do not change it by hand. [checks.md](checks.md) says how to make it again.

An argument between brackets can be left out. An argument followed by `...` can be repeated. A function marked with a star is volatile: it is computed again each time something changes.

## Bonds and other securities

| Function | What it gives |
| --- | --- |
| `ACCRINT(issue, first, settlement, rate, [par], frequency, [basis], [fromIssue])` | The interest of a security that pays regularly, from the issue to the settlement. When the last argument is FALSE, it starts with the first payment. |
| `ACCRINTM(issue, settlement, rate, [par], [basis])` | The interest of a security that pays only at the end. |
| `AMORDEGRC(cost, purchased, firstEnd, salvage, period, rate, [basis])` | The loss of value of a period by the declining method of France, in whole units. The first period may be shorter, and the last two share what is left. |
| `AMORLINC(cost, purchased, firstEnd, salvage, period, rate, [basis])` | The loss of value of a period by the linear method of France. The first period may be shorter, and the last one takes what is left. |
| `COUPDAYBS(settlement, maturity, frequency, [basis])` | The days from the last payment of interest to the settlement. |
| `COUPDAYS(settlement, maturity, frequency, [basis])` | The days of the period of interest with the settlement. |
| `COUPDAYSNC(settlement, maturity, frequency, [basis])` | The days from the settlement to the next payment of interest. |
| `COUPNCD(settlement, maturity, frequency, [basis])` | The day of the next payment of interest. |
| `COUPNUM(settlement, maturity, frequency, [basis])` | How many payments of interest are still to come. |
| `COUPPCD(settlement, maturity, frequency, [basis])` | The day of the last payment of interest before the settlement. |
| `DISC(settlement, maturity, price, redemption, [basis])` | The rate of the discount of a security. |
| `DURATION(settlement, maturity, rate, yield, frequency, [basis])` | The mean time until the payments of a security, weighted by their worth, in years. This is the duration of Macaulay. |
| `INTRATE(settlement, maturity, investment, redemption, [basis])` | The interest rate of a security that pays nothing before its end. |
| `MDURATION(settlement, maturity, rate, yield, frequency, [basis])` | The duration divided by the yield of one period: how much the price falls when the yield grows. |
| `ODDFPRICE(settlement, maturity, issue, first, rate, yield, redemption, frequency, [basis])` | The price for 100 of a security whose first period is shorter or longer than the others. |
| `ODDFYIELD(settlement, maturity, issue, first, rate, price, redemption, frequency, [basis])` | The yield of a security whose first period is shorter or longer than the others. |
| `ODDLPRICE(settlement, maturity, last, rate, yield, redemption, frequency, [basis])` | The price for 100 of a security whose last period is shorter or longer than the others. |
| `ODDLYIELD(settlement, maturity, last, rate, price, redemption, frequency, [basis])` | The yield of a security whose last period is shorter or longer than the others. |
| `PRICE(settlement, maturity, rate, yield, redemption, frequency, [basis])` | The price for 100 of a security that pays interest regularly. |
| `PRICEDISC(settlement, maturity, discount, redemption, [basis])` | The price for 100 of a security with a discount. |
| `PRICEMAT(settlement, maturity, issue, rate, yield, [basis])` | The price for 100 of a security that pays its interest at the end. |
| `RECEIVED(settlement, maturity, investment, discount, [basis])` | The amount that a security pays at its end. |
| `TBILLEQ(settlement, maturity, discount)` | The yield of a bond that is worth the same as a treasury bill. After half a year a bond pays interest once. |
| `TBILLPRICE(settlement, maturity, discount)` | The price for 100 of a treasury bill. |
| `TBILLYIELD(settlement, maturity, price)` | The yield of a treasury bill. |
| `YIELD(settlement, maturity, rate, price, redemption, frequency, [basis])` | The yield of a security that pays interest regularly. |
| `YIELDDISC(settlement, maturity, price, redemption, [basis])` | The yield of a year of a security with a discount. |
| `YIELDMAT(settlement, maturity, issue, rate, price, [basis])` | The yield of a security that pays its interest at the end. |

## Databases

| Function | What it gives |
| --- | --- |
| `DAVERAGE(database, field, criteria)` | The mean of a field over the records that meet the criteria. |
| `DCOUNT(database, [field], criteria)` | How many records that meet the criteria have a number in a field. Without a field, how many records. |
| `DCOUNTA(database, [field], criteria)` | How many records that meet the criteria have something in a field. Without a field, how many records. |
| `DGET(database, field, criteria)` | The value of a field in the only record that meets the criteria. #VALUE! when there is none, and #NUM! when there are several. |
| `DMAX(database, field, criteria)` | The largest number of a field in the records that meet the criteria. 0 when there is none. |
| `DMIN(database, field, criteria)` | The smallest number of a field in the records that meet the criteria. 0 when there is none. |
| `DPRODUCT(database, field, criteria)` | The product of a field over the records that meet the criteria. |
| `DSTDEV(database, field, criteria)` | The standard deviation of a field, when the records that meet the criteria are a sample. |
| `DSTDEVP(database, field, criteria)` | The standard deviation of a field, when the records that meet the criteria are the whole. |
| `DSUM(database, field, criteria)` | The sum of a field over the records that meet the criteria. |
| `DVAR(database, field, criteria)` | The variance of a field, when the records that meet the criteria are a sample. |
| `DVARP(database, field, criteria)` | The variance of a field, when the records that meet the criteria are the whole. |

## Dates and times

| Function | What it gives |
| --- | --- |
| `DATE(year, month, day)` | The number of a day. A month above 12 and a day above the end of the month count on. |
| `DATEDIF(start, end, unit)` | The time between two dates in whole years (`y`), months (`m`) or days (`d`), or what is left of it: days without months (`md`), months without years (`ym`), days without years (`yd`). |
| `DATEVALUE(text)` | The number of the day that a text stands for. |
| `DAY(date)` | The day of a date in its month, from 1 to 31. |
| `DAYS(end, start)` | The number of days between two dates. |
| `DAYS360(start, end, [european])` | The number of days between two dates, when each month has 30 days. |
| `EDATE(date, months)` | The same day some months later, or earlier for a negative number. The last day of the month when it has no such day. |
| `EOMONTH(date, months)` | The last day of the month some months later. |
| `HOUR(time)` | The hour of a time, from 0 to 23. |
| `ISOWEEKNUM(date)` | The number of the week in the year as ISO 8601 has it: weeks start on Monday, and week 1 has the first Thursday. |
| `MINUTE(time)` | The minute of a time, from 0 to 59. |
| `MONTH(date)` | The month of a date, from 1 to 12. |
| `NETWORKDAYS(start, end, [holidays], [workdays])` | How many days from Monday to Friday are between two dates, both counted, without the holidays. LibreOffice takes seven values as a fourth argument: 1 for each day from Sunday on when nobody works. |
| `NETWORKDAYS.INTL(start, end, [weekend], [holidays])` | How many workdays are between two dates, both counted. The weekend is a number (1 for Saturday and Sunday, 11 for Sunday only) or a text with seven signs from Monday on, such as `0000011`. |
| `NOW()` * | The date and the time of the computation. |
| `SECOND(time)` | The second of a time, from 0 to 59. A part of a second is rounded. |
| `TIME(hours, minutes, seconds)` | A time as a part of a day. Whole days are left out. |
| `TIMEVALUE(text)` | The part of a day that the time in a text stands for. |
| `TODAY()` * | The date of the computation. |
| `WEEKDAY(date, [type])` | The number of the day in its week. The type says which day is 1: 1 for Sunday, 2 for Monday, 3 for Monday as 0, and 11 to 17 for Monday to Sunday. |
| `WEEKNUM(date, [type])` | The number of the week in the year. Week 1 is the one with 1 January. The type says on which day a week starts, as for WEEKDAY; 21 counts as ISOWEEKNUM. |
| `WORKDAY(start, count, [holidays], [workdays])` | The day that is so many workdays later. A negative number goes back. |
| `WORKDAY.INTL(start, count, [weekend], [holidays])` | The day that is so many workdays later, with a weekend as in NETWORKDAYS.INTL. |
| `YEAR(date)` | The year of a date. |
| `YEARFRAC(start, end, [basis])` | The time between two dates in years. The basis says how days are counted. |

## Distributions and tests

| Function | What it gives |
| --- | --- |
| `B(trials, probability, low, [high])` | The probability of a count of successes, or of a count between two numbers. |
| `BETA.DIST(x, alpha, beta, isCumulative, [low], [high])` | The beta distribution between two limits: the share below x, or the density. |
| `BETA.INV(share, alpha, beta, [low], [high])` | The number below which a share of a beta distribution lies. |
| `BETADIST(x, alpha, beta, [low], [high], [isCumulative])` | The beta distribution between two limits: the share below x. |
| `BETAINV(share, alpha, beta, [low], [high])` | The number below which a share of a beta distribution lies. |
| `BINOM.DIST(count, trials, probability, isCumulative)` | The binomial distribution: the probability of up to a count of successes, or of exactly that count. |
| `BINOM.DIST.RANGE(trials, probability, low, [high])` | The probability of a count of successes, or of a count between two numbers. |
| `BINOM.INV(trials, probability, share)` | The smallest count of successes whose binomial distribution reaches a share. |
| `BINOMDIST(count, trials, probability, isCumulative)` | The binomial distribution: the probability of up to a count of successes, or of exactly that count. |
| `CHIDIST(x, degrees)` | The share of the chi-square distribution above x. |
| `CHIINV(share, degrees)` | The number above which a share of the chi-square distribution lies. |
| `CHISQ.DIST(x, degrees, [isCumulative])` | The chi-square distribution: the share below x, or the density. |
| `CHISQ.DIST.RT(x, degrees)` | The share of the chi-square distribution above x. |
| `CHISQ.INV(share, degrees)` | The number below which a share of the chi-square distribution lies. |
| `CHISQ.INV.RT(share, degrees)` | The number above which a share of the chi-square distribution lies. |
| `CHISQ.TEST(actual, expected)` | The probability that the differences between the actual and the expected numbers are chance, by the chi-square distribution. |
| `CHISQDIST(x, degrees, [isCumulative])` | The chi-square distribution of OpenFormula: the share below x, or the density. |
| `CHITEST(actual, expected)` | The probability that the differences between the actual and the expected numbers are chance, by the chi-square distribution. |
| `CONFIDENCE(alpha, deviation, size)` | Half of the width of the confidence interval of a mean, for a normal distribution. |
| `CONFIDENCE.NORM(alpha, deviation, size)` | Half of the width of the confidence interval of a mean, for a normal distribution. |
| `CONFIDENCE.T(alpha, deviation, size)` | Half of the width of the confidence interval of a mean, for the distribution of Student. |
| `CRITBINOM(trials, probability, share)` | The smallest count of successes whose binomial distribution reaches a share. |
| `EXPON.DIST(x, rate, isCumulative)` | The exponential distribution: the share below x, or the density. |
| `EXPONDIST(x, rate, isCumulative)` | The exponential distribution: the share below x, or the density. |
| `F.DIST(x, first, second, [isCumulative])` | The F distribution: the share below x, or the density. |
| `F.DIST.RT(x, first, second)` | The share of the F distribution above x. |
| `F.INV(share, first, second)` | The number below which a share of the F distribution lies. |
| `F.INV.RT(share, first, second)` | The number above which a share of the F distribution lies. |
| `F.TEST(first, second)` | The probability that the variances of two samples do not differ, by the F distribution. |
| `FDIST(x, first, second)` | The share of the F distribution above x. |
| `FINV(share, first, second)` | The number above which a share of the F distribution lies. |
| `FTEST(first, second)` | The probability that the variances of two samples do not differ, by the F distribution. |
| `GAMMA(number)` | The gamma function, which is the factorial of the number before for an integer. |
| `GAMMA.DIST(x, shape, scale, isCumulative)` | The gamma distribution: the share below x, or the density. |
| `GAMMA.INV(share, shape, scale)` | The number below which a share of a gamma distribution lies. |
| `GAMMADIST(x, shape, scale, isCumulative)` | The gamma distribution: the share below x, or the density. |
| `GAMMAINV(share, shape, scale)` | The number below which a share of a gamma distribution lies. |
| `GAMMALN(number)` | The natural logarithm of the gamma function. |
| `GAMMALN.PRECISE(number)` | The natural logarithm of the gamma function. |
| `GAUSS(x)` | The share of the standard normal distribution between 0 and x. |
| `HYPGEOM.DIST(count, sample, successes, population, isCumulative)` | The probability of a count of successes in a sample that is not put back, or of up to that count. |
| `HYPGEOMDIST(count, sample, successes, population, [isCumulative])` | The probability of a count of successes in a sample that is not put back, or of up to that count. |
| `LOGINV(share, [mean], [deviation])` | The number below which a share of a lognormal distribution lies. |
| `LOGNORM.DIST(x, mean, deviation, isCumulative)` | The distribution of a number whose logarithm has a normal distribution. |
| `LOGNORM.INV(share, [mean], [deviation])` | The number below which a share of a lognormal distribution lies. |
| `LOGNORMDIST(x, [mean], [deviation], [isCumulative])` | The distribution of a number whose logarithm has a normal distribution. |
| `NEGBINOM.DIST(failures, successes, probability, isCumulative)` | The probability of up to a count of failures before so many successes, or of exactly that count. |
| `NEGBINOMDIST(failures, successes, probability)` | The probability of a count of failures before so many successes. |
| `NORM.DIST(x, mean, deviation, isCumulative)` | The normal distribution: the share below x, or the density. |
| `NORM.INV(share, mean, deviation)` | The number below which a share of a normal distribution lies. |
| `NORM.S.DIST(x, isCumulative)` | The normal distribution with the mean 0 and the deviation 1. |
| `NORM.S.INV(share)` | The number below which a share of the standard normal distribution lies. |
| `NORMDIST(x, mean, deviation, [isCumulative])` | The normal distribution: the share below x, or the density. |
| `NORMINV(share, mean, deviation)` | The number below which a share of a normal distribution lies. |
| `NORMSDIST(x)` | The share of the standard normal distribution below x. |
| `NORMSINV(share)` | The number below which a share of the standard normal distribution lies. |
| `PHI(x)` | The density of the standard normal distribution. |
| `POISSON(count, mean, [isCumulative])` | The distribution of Poisson: the probability of up to a count, or of exactly that count. |
| `POISSON.DIST(count, mean, isCumulative)` | The distribution of Poisson: the probability of up to a count, or of exactly that count. |
| `T.DIST(x, degrees, isCumulative)` | The distribution of Student: the share below x, or the density. |
| `T.DIST.2T(x, degrees)` | The share of the distribution of Student below -x and above x. |
| `T.DIST.RT(x, degrees)` | The share of the distribution of Student above x. |
| `T.INV(share, degrees)` | The number below which a share of the distribution of Student lies. |
| `T.INV.2T(share, degrees)` | The number that leaves a share of the distribution of Student in both tails. |
| `T.TEST(first, second, tails, type)` | The probability that the means of two samples do not differ, by the distribution of Student. Type 1: pairs, 2: the same variance, 3: another variance. |
| `TDIST(x, degrees, tails)` | The share of the distribution of Student in one or in both tails. |
| `TINV(share, degrees)` | The number that leaves a share of the distribution of Student in both tails. |
| `TTEST(first, second, tails, type)` | The probability that the means of two samples do not differ, by the distribution of Student. Type 1: pairs, 2: the same variance, 3: another variance. |
| `WEIBULL(x, shape, scale, isCumulative)` | The distribution of Weibull: the share below x, or the density. |
| `WEIBULL.DIST(x, shape, scale, isCumulative)` | The distribution of Weibull: the share below x, or the density. |
| `Z.TEST(numbers, x, [deviation])` | The probability to find a mean that is above the one of the sample, when the true mean is x. |
| `ZTEST(numbers, x, [deviation])` | The probability to find a mean that is above the one of the sample, when the true mean is x. |

## Dynamic arrays

| Function | What it gives |
| --- | --- |
| `CHOOSECOLS(array, indexes...)` | Only these columns, in this order. |
| `CHOOSEROWS(array, indexes...)` | Only these rows, in this order. |
| `DROP(array, [rows], [columns])` | The array without the first rows and columns, or without the last ones when the number is negative. |
| `EXPAND(array, [rows], [columns], [pad])` | The array with more rows and columns. The new values are #N/A, or another value. |
| `FILTER(array, include, [otherwise])` | The rows, or the columns, for which the condition is true. |
| `HSTACK(arrays...)` | The arrays beside each other. |
| `RANDARRAY([rows], [columns], [lowest], [highest], [areIntegers])` * | Random numbers between two limits. |
| `SEQUENCE([rows], [columns], [start], [step])` | Numbers that go up by the same step, along the rows. |
| `SORT(array, [indexes], [orders], [isAcross])` | The rows, sorted by one or more columns. The order is 1 for up and -1 for down. Or the columns, sorted by rows. |
| `SORTBY(array, keysAndOrders...)` | The rows, or the columns, sorted by the values of other arrays. After each array comes its order, 1 for up and -1 for down. |
| `TAKE(array, [rows], [columns])` | The first rows and columns, or the last ones when the number is negative. |
| `TOCOL(array, [ignore], [isDown])` | All values in one column, along the rows, or down the columns. |
| `TOROW(array, [ignore], [isDown])` | All values in one row, along the rows, or down the columns. |
| `UNIQUE(array, [isAcross], [comeOnce])` | The different rows, or the different columns. Or only those that come once. |
| `VSTACK(arrays...)` | The arrays below each other. |
| `WRAPCOLS(vector, count, [pad])` | Cut a row or a column into columns with so many values. |
| `WRAPROWS(vector, count, [pad])` | Cut a row or a column into rows with so many values. |

## Engineering

| Function | What it gives |
| --- | --- |
| `BESSELI(number, order)` | The modified Bessel function of the first kind. |
| `BESSELJ(number, order)` | The Bessel function of the first kind. |
| `BESSELK(number, order)` | The modified Bessel function of the second kind. |
| `BESSELY(number, order)` | The Bessel function of the second kind. |
| `BIN2DEC(number)` | The number that binary digits mean. |
| `BIN2HEX(number, [places])` | The hexadecimal digits of a binary number. |
| `BIN2OCT(number, [places])` | The octal digits of a binary number. |
| `BITAND(number, other)` | The bits that both numbers have. |
| `BITLSHIFT(number, amount)` | The bits of a number moved to the left, or to the right by a negative amount. |
| `BITOR(number, other)` | The bits that at least one of the numbers has. |
| `BITRSHIFT(number, amount)` | The bits of a number moved to the right, or to the left by a negative amount. |
| `BITXOR(number, other)` | The bits that only one of the numbers has. |
| `COMPLEX(real, imaginary, [unit])` | The complex number with these two parts, as a text. |
| `CONVERT(number, from, to)` | A number in another unit, such as `mi` and `km`. #N/A when the units are unknown or do not measure the same. |
| `DEC2BIN(number, [places])` | The binary digits of a number. |
| `DEC2HEX(number, [places])` | The hexadecimal digits of a number. |
| `DEC2OCT(number, [places])` | The octal digits of a number. |
| `DELTA(number, [other])` | 1 when both numbers are equal, and 0 when they are not. |
| `ERF(low, [high])` | The error function between 0 and a number, or between two numbers. |
| `ERF.PRECISE(number)` | The error function between 0 and a number. |
| `ERFC(number)` | 1 minus the error function. |
| `ERFC.PRECISE(number)` | 1 minus the error function. |
| `GESTEP(number, [step])` | 1 when the number is not below the step, and 0 when it is. |
| `HEX2BIN(number, [places])` | The binary digits of a hexadecimal number. |
| `HEX2DEC(number)` | The number that hexadecimal digits mean. |
| `HEX2OCT(number, [places])` | The octal digits of a hexadecimal number. |
| `IMABS(number)` | The absolute value of a complex number. |
| `IMAGINARY(number)` | The imaginary part of a complex number. |
| `IMARGUMENT(number)` | The angle of a complex number, in radians. |
| `IMCONJUGATE(number)` | The complex number with the other sign of the imaginary part. |
| `IMCOS(number)` | The cosine of a complex number. |
| `IMCOSH(number)` | The hyperbolic cosine of a complex number. |
| `IMCOT(number)` | The cotangent of a complex number. |
| `IMCSC(number)` | The cosecant of a complex number. |
| `IMCSCH(number)` | The hyperbolic cosecant of a complex number. |
| `IMDIV(number, divisor)` | A complex number divided by another one. |
| `IMEXP(number)` | The number e raised to a complex power. |
| `IMLN(number)` | The natural logarithm of a complex number. |
| `IMLOG10(number)` | The logarithm of a complex number to the base 10. |
| `IMLOG2(number)` | The logarithm of a complex number to the base 2. |
| `IMPOWER(number, power)` | A complex number raised to a power. |
| `IMPRODUCT(number...)` | The product of complex numbers. |
| `IMREAL(number)` | The real part of a complex number. |
| `IMSEC(number)` | The secant of a complex number. |
| `IMSECH(number)` | The hyperbolic secant of a complex number. |
| `IMSIN(number)` | The sine of a complex number. |
| `IMSINH(number)` | The hyperbolic sine of a complex number. |
| `IMSQRT(number)` | The square root of a complex number. |
| `IMSUB(number, other)` | The difference of two complex numbers. |
| `IMSUM(number...)` | The sum of complex numbers. |
| `IMTAN(number)` | The tangent of a complex number. |
| `OCT2BIN(number, [places])` | The binary digits of an octal number. |
| `OCT2DEC(number)` | The number that octal digits mean. |
| `OCT2HEX(number, [places])` | The hexadecimal digits of an octal number. |

## Finance

| Function | What it gives |
| --- | --- |
| `CUMIPMT(rate, periods, present, first, last, type)` | The interest that is paid from one period to another. |
| `CUMPRINC(rate, periods, present, first, last, type)` | How much smaller a loan becomes from one period to another. |
| `DB(cost, salvage, life, period, [months])` | The loss of value of a period, with a fixed rate of three digits. The first year may be shorter. |
| `DDB(cost, salvage, life, period, [factor])` | The loss of value of a period, at a rate that is a multiple of the one of equal amounts. |
| `DOLLARDE(number, fraction)` | A price such as 1.02, which means 1 and 2/16, as a decimal number. |
| `DOLLARFR(number, fraction)` | A decimal price as a price with a fraction, so that 1.125 becomes 1.02 for 16. |
| `EFFECT(rate, periods)` | The rate of a year, from a nominal rate whose interest is added several times a year. |
| `FV(rate, periods, [payment], [present], [type])` | What a loan or a saving with equal payments is worth at the end. Money that you pay is negative. |
| `FVSCHEDULE(principal, rates)` | The value after periods with different rates. An empty cell is a rate of 0. |
| `IPMT(rate, period, periods, present, [future], [type])` | The part of a payment that is interest. |
| `IRR(numbers, [guess])` | The rate at which payments at the same distance are worth nothing now. There must be payments in both directions. |
| `ISPMT(rate, period, periods, present)` | The interest of a period, when the loan becomes smaller by the same amount each time. |
| `MIRR(numbers, financeRate, investRate)` | The rate of return, when the money that is paid costs one rate and the money that comes in earns another. |
| `NOMINAL(rate, periods)` | The nominal rate, from the effective rate of a year. |
| `NPER(rate, payment, present, [future], [type])` | How many periods it takes until a loan is paid, or a saving is reached. |
| `NPV(rate, numbers...)` | What payments at the end of each period are worth now. |
| `PDURATION(rate, present, future)` | How many periods a value needs to become another one. |
| `PMT(rate, periods, present, [future], [type])` | The equal payment for each period of a loan. |
| `PPMT(rate, period, periods, present, [future], [type])` | The part of a payment that makes the loan smaller. |
| `PV(rate, periods, [payment], [future], [type])` | What equal payments in the future are worth now. |
| `RATE(periods, payment, present, [future], [type], [guess])` | The interest rate of one period of a loan with equal payments. It is found by trying, from the guess on. |
| `RRI(periods, present, future)` | The equal rate with which a value grows to another one. |
| `SLN(cost, salvage, life)` | The loss of value of each period, when all are equal. |
| `SYD(cost, salvage, life, period)` | The loss of value of a period, when it falls by the same amount each time. |
| `VDB(cost, salvage, life, start, end, [factor], [withoutSwitch])` | The loss of value between two times, by a declining rate. It becomes the one of equal amounts as soon as this is larger, unless the last argument is TRUE. A part of a period loses the same part of its amount. |
| `XIRR(values, dates, [guess])` | The rate at which payments at any dates are worth nothing at the first date. |
| `XNPV(rate, values, dates)` | What payments at any dates are worth at the first date. |

## Information

| Function | What it gives |
| --- | --- |
| `CELL(name, [reference])` | Something about a cell: `address`, `col`, `row`, `contents`, `type`, `sheet`. What only a format can tell is no part of this library. |
| `ERROR.TYPE(value)` | The number of an error: 1 for #NULL!, 2 for #DIV/0!, 3 for #VALUE!, 4 for #REF!, 5 for #NAME?, 6 for #NUM!, 7 for #N/A. #N/A when the value is no error. |
| `INFO(name)` | Something about the program. Only the answers that do not depend on the machine are given: `recalc`, `numfile`, `release` and `system`. |
| `ISBLANK(value)` | Whether a cell has no content. A formula with an empty text is a content. |
| `ISERR(value)` | Whether the value is an error, but not #N/A. |
| `ISERROR(value)` | Whether the value is an error. |
| `ISEVEN(number)` | Whether the integer part of the number is even. |
| `ISFORMULA(reference)` | Whether the cell has a formula. |
| `ISLOGICAL(value)` | Whether the value is TRUE or FALSE. |
| `ISNA(value)` | Whether the value is #N/A. |
| `ISNONTEXT(value)` | Whether the value is anything but a text. An empty cell is no text. |
| `ISNUMBER(value)` | Whether the value is a number. A date is one. |
| `ISODD(number)` | Whether the integer part of the number is odd. |
| `ISREF(value)` | Whether the argument is a reference to cells. |
| `ISTEXT(value)` | Whether the value is a text. |
| `N(value)` | The number, 1 for TRUE, and 0 for a text or an empty cell. Of an area it is the first cell. |
| `NA()` | The error #N/A. |
| `SHEET([value])` | The number of the sheet of a reference, or of the sheet with this name. Without an argument, of the sheet with the formula. |
| `SHEETS([reference])` | How many sheets the reference has. Without an argument, how many the workbook has. |
| `TYPE(value)` | 1 for a number, 2 for a text, 4 for a logical value, 16 for an error, 64 for an array and 128 for a LAMBDA. |

## LET and LAMBDA

| Function | What it gives |
| --- | --- |
| `BYCOL(array, function)` | Call the function with each column. |
| `BYROW(array, function)` | Call the function with each row. |
| `ISOMITTED(argument)` | Whether a LAMBDA was called without this optional parameter. |
| `LAMBDA(parametersAndFormula...)` | A function: its parameters, and the formula that it computes. A name that is a LAMBDA is a function of the workbook. |
| `LET(namesAndValues...)` | Give names to values, and compute the last argument with them: LET(x, A1*2, x + x). |
| `MAKEARRAY(rows, columns, function)` | Call the function with the row and the column of each value. |
| `MAP(arraysAndFunction...)` | Call the function with the values at the same place of one or more arrays. |
| `REDUCE([initial], array, function)` | Call the function with the result until now and the next value. |
| `SCAN([initial], array, function)` | As REDUCE, with an array of all results. |

## Logic

| Function | What it gives |
| --- | --- |
| `AND(values...)` | TRUE when all the values are TRUE. |
| `FALSE()` | The logical value FALSE. |
| `IF(condition, [then], [else])` | The second argument when the condition is TRUE, and the third one when it is not. Only that argument is computed. |
| `IFERROR(value, other)` | The value, or the second argument when the value is an error. |
| `IFNA(value, other)` | The value, or the second argument when the value is #N/A. |
| `IFS(condition..., value...)` | The value after the first condition that is TRUE. |
| `NOT(value)` | The opposite of a logical value. |
| `OR(values...)` | TRUE when at least one of the values is TRUE. |
| `SWITCH(expression, cases...)` | The value that follows the first case that is equal to the expression. A last argument alone is for all others. |
| `TRUE()` | The logical value TRUE. |
| `XOR(values...)` | TRUE when an odd number of the values are TRUE. |

## Lookup and references

| Function | What it gives |
| --- | --- |
| `ADDRESS(row, column, [kind], [isA1], [sheet])` | The text of an address. The kind is 1 for $A$1, 2 for A$1, 3 for $A1 and 4 for A1. |
| `AREAS(reference)` | How many areas a reference has. |
| `CHOOSE(index, values...)` | One of the values, by its place. Only this value is computed. |
| `COLUMN([reference])` | The number of the column. Of several columns an array of all numbers. Without an argument, the column of the formula. |
| `COLUMNS(array)` | How many columns an area or an array has. |
| `FORMULATEXT(reference)` | The text of the formula in a cell, #N/A when it has none. |
| `HLOOKUP(value, table, index, [isSorted])` | Search the first row of a table, and give the value of another row in the same column. |
| `HYPERLINK(address, [text])` | The text of a link, or its address when it has no text. |
| `INDEX(array, [row], [column], [area])` | The value at a row and a column of an area or an array. With 0, all rows or all columns. A reference can have several areas. |
| `INDIRECT(text, [isA1])` | The cells that a text such as `Data!B3` names. |
| `LOOKUP(value, vector, [result])` | Search a sorted row or column, and give the value at the same place of the result. In a table, search the longer side, and give the value of its last row or column. |
| `MATCH(value, vector, [kind])` | The place of a value: 0 for an equal one, 1 for the largest that is not larger in values that go up, -1 for the smallest that is not smaller in values that go down. |
| `OFFSET(reference, rows, columns, [height], [width])` | The area that is some rows and columns away from another one. It may have another size. |
| `ROW([reference])` | The number of the row. Of several rows an array of all numbers. Without an argument, the row of the formula. |
| `ROWS(array)` | How many rows an area or an array has. |
| `VLOOKUP(value, table, index, [isSorted])` | Search the first column of a table, and give the value of another column in the same row. |
| `XLOOKUP(value, vector, result, [otherwise], [match], [search])` | Search a row or a column, and give the row or the column of the result at the same place. The other numbers are those of XMATCH. |
| `XMATCH(value, vector, [match], [search])` | The place of a value. The match is 0 for an equal value, -1 for the next smaller, 1 for the next larger and 2 for wildcards. The search is 1 from the first, -1 from the last, 2 or -2 in sorted values. |

## Mathematics

| Function | What it gives |
| --- | --- |
| `ABS(number)` | The number without its sign. |
| `ACOS(number)` | The angle that has this cosine. |
| `ACOSH(number)` | The number that has this hyperbolic cosine. |
| `ACOT(number)` | The angle that has this cotangent, between 0 and pi. |
| `ACOTH(number)` | The number that has this hyperbolic cotangent. |
| `AGGREGATE(function, options, arguments...)` | Like SUBTOTAL with more functions: 12 MEDIAN, 13 MODE.SNGL, and with a last argument 14 LARGE, 15 SMALL, 16 PERCENTILE.INC, 17 QUARTILE.INC, 18 PERCENTILE.EXC, 19 QUARTILE.EXC. The options leave out: 0 cells with a subtotal, 1 hidden rows too, 2 errors too, 3 all of them; 4 nothing, 5 hidden rows, 6 errors, 7 both. |
| `ARABIC(text)` | The number that a text in Roman digits means. |
| `ASIN(number)` | The angle that has this sine. |
| `ASINH(number)` | The number that has this hyperbolic sine. |
| `ATAN(number)` | The angle that has this tangent. |
| `ATAN2(x, y)` | The angle between the x axis and the line to a point. |
| `ATANH(number)` | The number that has this hyperbolic tangent. |
| `BASE(number, base, [length])` | The number written in a base from 2 to 36. |
| `CEILING(number, significance)` | The next multiple of the significance, away from zero. |
| `CEILING.MATH(number, [significance], [mode])` | Round up to a multiple. A mode other than 0 rounds a negative number away from zero. |
| `CEILING.PRECISE(number, [significance])` | Round up to a multiple. The sign of the significance does not count. |
| `COMBIN(number, count)` | In how many ways one can choose a number of things. |
| `COMBINA(number, count)` | In how many ways one can choose a number of things, each as often as one likes. |
| `COS(angle)` | The cosine of an angle in radians. |
| `COSH(number)` | The hyperbolic cosine. |
| `COT(angle)` | The cotangent of an angle in radians. |
| `COTH(number)` | The hyperbolic cotangent. |
| `CSC(angle)` | 1 divided by the sine. |
| `CSCH(number)` | 1 divided by the hyperbolic sine. |
| `DECIMAL(text, base)` | The number that a text means in a base from 2 to 36. |
| `DEGREES(angle)` | An angle in radians as degrees. |
| `EVEN(number)` | The next even integer, away from zero. |
| `EXP(number)` | The number e raised to a power. |
| `FACT(number)` | The product of the integers from 1 to the number. |
| `FACTDOUBLE(number)` | The product of the number and each second integer below it. |
| `FLOOR(number, significance)` | The next multiple of the significance, towards zero. |
| `FLOOR.MATH(number, [significance], [mode])` | Round down to a multiple. A mode other than 0 rounds a negative number towards zero. |
| `FLOOR.PRECISE(number, [significance])` | Round down to a multiple. The sign of the significance does not count. |
| `GCD(numbers...)` | The largest integer that divides all the numbers. |
| `INT(number)` | The integer below the number. |
| `ISO.CEILING(number, [significance])` | Round up to a multiple. The sign of the significance does not count. |
| `LCM(numbers...)` | The smallest integer that all the numbers divide. |
| `LN(number)` | The logarithm to the base e. |
| `LOG(number, [base])` | The logarithm to a base, which is 10 when it is not given. |
| `LOG10(number)` | The logarithm to the base 10. |
| `MOD(number, divisor)` | What is left after a division. It has the sign of the divisor. |
| `MROUND(number, multiple)` | The nearest multiple. |
| `MULTINOMIAL(numbers...)` | The factorial of the sum, divided by the factorials of the numbers. |
| `ODD(number)` | The next odd integer, away from zero. |
| `PERCENTOF(part, whole)` | The sum of some values divided by the sum of all. |
| `PERMUT(number, count)` | In how many ways one can choose a number of things, when the order counts. |
| `PERMUTATIONA(number, count)` | In how many ways one can choose a number of things, when the order counts and each may come again. |
| `PI()` | The number pi. |
| `POWER(number, power)` | The number raised to a power. |
| `PRODUCT(numbers...)` | The product of the numbers. |
| `QUOTIENT(number, divisor)` | The integer part of a division. |
| `RADIANS(angle)` | An angle in degrees as radians. |
| `RAND()` * | A random number from 0, and smaller than 1. |
| `RANDBETWEEN(lowest, highest)` * | A random integer between two numbers. |
| `ROMAN(number, [form])` | The number in Roman digits. The form, from 0 to 4, makes the text shorter. |
| `ROUND(number, [places])` | Round to a number of places after the point. A negative number rounds to tens or hundreds. |
| `ROUNDDOWN(number, [places])` | Cut the places after the given one. |
| `ROUNDUP(number, [places])` | Round away from zero. |
| `SEC(angle)` | 1 divided by the cosine. |
| `SECH(number)` | 1 divided by the hyperbolic cosine. |
| `SERIESSUM(x, power, step, coefficients)` | The sum of a power series: a1*x^n + a2*x^(n+m) + ... |
| `SIGN(number)` | 1 for a positive number, -1 for a negative one, and 0 for zero. |
| `SIN(angle)` | The sine of an angle in radians. |
| `SINH(number)` | The hyperbolic sine. |
| `SQRT(number)` | The square root. |
| `SQRTPI(number)` | The square root of the number times pi. |
| `SUBTOTAL(function, references...)` | A sum, a mean and so on of cells, without the cells that have a subtotal themselves. The rows of a filter do not count, and with 101 to 111 the hidden rows do not either. 1 AVERAGE, 2 COUNT, 3 COUNTA, 4 MAX, 5 MIN, 6 PRODUCT, 7 STDEV.S, 8 STDEV.P, 9 SUM, 10 VAR.S, 11 VAR.P. |
| `SUM(numbers...)` | The sum of the numbers. |
| `SUMPRODUCT(arrays...)` | Multiply the values at the same place of the arrays, and add the products. What is no number counts as zero. |
| `SUMSQ(numbers...)` | The sum of the squares of the numbers. |
| `SUMX2MY2(x, y)` | The sum of x^2-y^2 for the numbers at the same place. |
| `SUMX2PY2(x, y)` | The sum of x^2+y^2 for the numbers at the same place. |
| `SUMXMY2(x, y)` | The sum of (x-y)^2 for the numbers at the same place. |
| `TAN(angle)` | The tangent of an angle in radians. |
| `TANH(number)` | The hyperbolic tangent. |
| `TRUNC(number, [places])` | Cut the places after the given one. |

## Matrices

| Function | What it gives |
| --- | --- |
| `FOURIER(array, byColumns, [isInverse], [isPolar], [smallest])` | The discrete Fourier transform of numbers in one column, or of complex numbers in two. The first column of the value has the real parts and the second one the imaginary parts, or the sizes and the angles. Excel has no such function, only a tool. |
| `GROWTH(y, [x], [new], [hasConstant])` | The values of the exponential curve that fits the points best, for the given x or for new ones. |
| `LINEST(y, [x], [hasConstant], [withStatistics])` | The coefficients of the line, or of the plane, that fits the points best. The statistics are in four more rows: the errors of the coefficients; r2 and the error of y; F and the degrees of freedom; the sums of squares. |
| `LOGEST(y, [x], [hasConstant], [withStatistics])` | The factors of the curve y = b * m1^x1 * m2^x2 that fits the points best, with the statistics of its logarithms. |
| `MDETERM(matrix)` | The determinant of a square matrix. An empty cell in it is an error. |
| `MINVERSE(matrix)` | The matrix that multiplied with this one gives the unit matrix. |
| `MMULT(first, second)` | The product of two matrices. |
| `MUNIT(size)` | A matrix with 1 on its diagonal, and 0 elsewhere. |
| `TRANSPOSE(array)` | Rows become columns. |
| `TREND(y, [x], [new], [hasConstant])` | The values of the line that fits the points best, for the given x or for new ones. |

## Only in LibreOffice

| Function | What it gives |
| --- | --- |
| `CEILING.ODF(number, [significance], [mode])` | Round up to a multiple. A mode other than 0 rounds a negative number away from zero. The significance has the sign of the number. |
| `COLOR(red, green, blue, [alpha])` | The number of a color. Each part is from 0 to 255. |
| `CONVERT.OOO(number, from, to)` | An amount in another currency that became the euro. The case counts. |
| `DAYSINMONTH(date)` | How many days the month of the date has. |
| `DAYSINYEAR(date)` | How many days the year of the date has. |
| `EASTERSUNDAY(year)` | The date of Easter Sunday in a year. |
| `ERRORTYPE(value)` | The number of an error in LibreOffice, such as 532 for a division by zero. #N/A when the value is no error. |
| `EUROCONVERT(number, from, to, [fullPrecision], [digits])` | An amount in another currency that became the euro, rounded to the decimals of that currency unless full precision is asked for. The digits are those of the amount in euros between both. |
| `FLOOR.ODF(number, [significance], [mode])` | Round down to a multiple. A mode other than 0 rounds a negative number towards zero. The significance has the sign of the number. |
| `FORMULA(reference)` | The text of the formula in a cell. #N/A when it has none. |
| `ISLEAPYEAR(date)` | 1 when the year of the date has 366 days, and 0 otherwise. |
| `MONTHS(start, end, type)` | The number of months between two dates. The type 0 counts whole months, and 1 counts the first days of months. |
| `RAWSUBTRACT(minuend, subtrahends...)` | A difference of numbers, without the correction of results that are nearly zero. |
| `REGEX(text, expression, [replacement], [flags])` | The part of the text that a regular expression describes. With a replacement, the text with this part replaced: all of them with the flag `g`. A number in place of the flag means the n-th part. |
| `ROT13(text)` | Each letter A to Z moved by 13 places in the alphabet. |
| `ROUNDSIG(number, digits)` | The number with so many significant digits. |
| `STYLE(name, [seconds], [other])` | 0. In LibreOffice it changes how the cell looks. |
| `WEEKS(start, end, type)` | The number of weeks between two dates. The type 0 counts whole weeks, and 1 counts Mondays. |
| `WEEKSINYEAR(date)` | How many weeks the year of the date has: 52 or 53. |
| `YEARS(start, end, type)` | The number of years between two dates. The type 0 counts whole years, and 1 counts the first days of years. |

## Statistics

| Function | What it gives |
| --- | --- |
| `AVEDEV(numbers...)` | The average of the distances to the mean. |
| `AVERAGE(numbers...)` | The sum of the numbers, divided by how many there are. |
| `AVERAGEA(values...)` | The average, where a text in a cell counts as 0 and TRUE as 1. |
| `CORREL(first, second)` | How well a line fits the points, from -1 to 1. |
| `COUNT(values...)` | How many numbers there are. |
| `COUNTA(values...)` | How many values there are, errors and empty texts too. |
| `COUNTBLANK(range)` | How many cells are empty, or have an empty text. |
| `COVAR(first, second)` | The average of the products of the distances to the means. |
| `COVARIANCE.P(first, second)` | The average of the products of the distances to the means. |
| `COVARIANCE.S(first, second)` | The covariance of a whole, estimated from a sample. |
| `DEVSQ(numbers...)` | The sum of the squares of the distances to the mean. |
| `FISHER(number)` | The transformation of Fisher. |
| `FISHERINV(number)` | The number that has this transformation of Fisher. |
| `FORECAST(number, y, x)` | The y that the line which fits the points best has for a new x. |
| `FORECAST.LINEAR(number, y, x)` | The y that the line which fits the points best has for a new x. |
| `FREQUENCY(numbers, classes)` | How many numbers are in each class: up to the first limit, up to the second one, and above the last one. |
| `GEOMEAN(numbers...)` | The root of the product of the numbers. |
| `HARMEAN(numbers...)` | The count of the numbers, divided by the sum of 1/number. |
| `INTERCEPT(y, x)` | Where the line that fits the points best meets the y axis. |
| `KURT(numbers...)` | How heavy the ends of the distribution are. |
| `LARGE(numbers, position)` | The largest number, the second largest, and so on. |
| `MAX(numbers...)` | The largest number, 0 when there is none. |
| `MAXA(values...)` | The largest number, where a text in a cell counts as 0 and TRUE as 1. |
| `MEDIAN(numbers...)` | The number in the middle, or the average of the two in the middle. |
| `MIN(numbers...)` | The smallest number, 0 when there is none. |
| `MINA(values...)` | The smallest number, where a text in a cell counts as 0 and TRUE as 1. |
| `MODE(numbers...)` | The number that comes most often. Of several, the first one. A text never counts, not even the text of a number. |
| `MODE.MULT(numbers...)` | All the numbers that come most often, below each other, in the order in which they come. |
| `MODE.SNGL(numbers...)` | The number that comes most often. Of several, the first one. A text never counts, not even the text of a number. |
| `PEARSON(first, second)` | How well a line fits the points, from -1 to 1. |
| `PERCENTILE(numbers, fraction)` | The number below which a part of the numbers are. 0 is the smallest one, and 1 the largest one. |
| `PERCENTILE.EXC(numbers, fraction)` | The number below which a part of the numbers are. 0 and 1 are not allowed. |
| `PERCENTILE.INC(numbers, fraction)` | The number below which a part of the numbers are. 0 is the smallest one, and 1 the largest one. |
| `PERCENTRANK(numbers, number, [digits])` | Which part of the numbers is below a number, from 0 to 1. |
| `PERCENTRANK.EXC(numbers, number, [digits])` | Which part of the numbers is below a number, without 0 and 1. |
| `PERCENTRANK.INC(numbers, number, [digits])` | Which part of the numbers is below a number, from 0 to 1. |
| `PROB(values, probabilities, lowest, [highest])` | The sum of the probabilities of the values between two limits. |
| `QUARTILE(numbers, quarter)` | The smallest number, one of the three that cut the numbers in four parts, or the largest number: 0 to 4. |
| `QUARTILE.EXC(numbers, quarter)` | One of the three numbers that cut the numbers in four parts: 1 to 3. |
| `QUARTILE.INC(numbers, quarter)` | The smallest number, one of the three that cut the numbers in four parts, or the largest number: 0 to 4. |
| `RANK(number, numbers, [order])` | The place of a number among others. The largest is 1, unless the order is not 0. Equal numbers have the same place. |
| `RANK.AVG(number, numbers, [order])` | The place of a number among others. Equal numbers have the average of their places. |
| `RANK.EQ(number, numbers, [order])` | The place of a number among others. The largest is 1, unless the order is not 0. Equal numbers have the same place. |
| `RSQ(y, x)` | The square of the correlation. |
| `SKEW(numbers...)` | How far the distribution leans to one side, estimated from a sample. |
| `SKEW.P(numbers...)` | How far the distribution leans to one side, for numbers that are the whole. |
| `SKEWP(numbers...)` | How far the distribution leans to one side, for numbers that are the whole. |
| `SLOPE(y, x)` | The slope of the line that fits the points best. |
| `SMALL(numbers, position)` | The smallest number, the second smallest, and so on. |
| `STANDARDIZE(number, mean, deviation)` | How many standard deviations a number is above the mean. |
| `STDEV(numbers...)` | The standard deviation of a whole, estimated from a sample. |
| `STDEV.P(numbers...)` | The standard deviation of numbers that are the whole. |
| `STDEV.S(numbers...)` | The standard deviation of a whole, estimated from a sample. |
| `STDEVA(values...)` | STDEV, where a text in a cell counts as 0 and TRUE as 1. |
| `STDEVP(numbers...)` | The standard deviation of numbers that are the whole. |
| `STDEVPA(values...)` | STDEVP, where a text in a cell counts as 0 and TRUE as 1. |
| `STEYX(y, x)` | The standard error of the y that the line gives for each x. |
| `TRIMMEAN(numbers, fraction)` | The average without a part of the largest and the smallest numbers. |
| `VAR(numbers...)` | The variance of a whole, estimated from a sample. |
| `VAR.P(numbers...)` | The variance of numbers that are the whole. |
| `VAR.S(numbers...)` | The variance of a whole, estimated from a sample. |
| `VARA(values...)` | VAR, where a text in a cell counts as 0 and TRUE as 1. |
| `VARP(numbers...)` | The variance of numbers that are the whole. |
| `VARPA(values...)` | VARP, where a text in a cell counts as 0 and TRUE as 1. |

## Sums and counts with conditions

| Function | What it gives |
| --- | --- |
| `AVERAGEIF(range, criterion, [numbers])` | The average of the cells that meet a criterion, or of the cells at the same places of another area. |
| `AVERAGEIFS(numbers, range..., criterion...)` | The average of the cells at the places that meet all criteria. |
| `COUNTIF(range, criterion)` | How many cells meet a criterion. |
| `COUNTIFS(range..., criterion...)` | How many places meet all criteria. |
| `MAXIFS(numbers, range..., criterion...)` | The largest number at the places that meet all criteria. |
| `MINIFS(numbers, range..., criterion...)` | The smallest number at the places that meet all criteria. |
| `SUMIF(range, criterion, [numbers])` | The sum of the cells that meet a criterion, or of the cells at the same places of another area. |
| `SUMIFS(numbers, range..., criterion...)` | The sum of the cells at the places that meet all criteria. |

## Text

| Function | What it gives |
| --- | --- |
| `ARRAYTOTEXT(array, [kind])` | The values of an array as one text. The kind 1 writes it as in a formula. |
| `CHAR(number)` | The character with this number, from 1 to 255, in the character set Windows-1252. |
| `CLEAN(text)` | The text without the characters that control a printer: those with a number below 32. |
| `CODE(text)` | The number of the first character in the character set Windows-1252. 63, a question mark, when it has none. |
| `CONCAT(values...)` | The texts of all values, of areas too, behind each other. |
| `CONCATENATE(texts...)` | The texts behind each other. |
| `DOLLAR(number, [places])` | A number as an amount of dollars. A negative one is in parentheses. |
| `ENCODEURL(text)` | The text as a part of an address on the web. |
| `EXACT(first, second)` | Whether two texts are the same, with the same upper and lower case. |
| `FIND(part, text, [start])` | The place of a text in another one. Upper and lower case are different. |
| `FIXED(number, [places], [noCommas])` | A number as a text with so many places after the point, and commas between the thousands. |
| `LEFT(text, [count])` | The first characters. |
| `LEN(text)` | How many characters the text has. |
| `LOWER(text)` | All letters in lower case. |
| `MID(text, start, count)` | Some characters from a place on. The first place is 1. |
| `NUMBERVALUE(text, [decimal], [group])` | The number that a text stands for, with your own signs for the point and between the thousands. |
| `PROPER(text)` | The first letter of each word in upper case, and the others in lower case. |
| `REGEXEXTRACT(text, expression, [kind], [mode])` | The part of the text that a regular expression describes. The kind 1 gives all parts, and 2 the groups of the first part. |
| `REGEXREPLACE(text, expression, replacement, [occurrence], [mode])` | The text with the parts that a regular expression describes replaced: all of them, or only the n-th. A negative number counts from the end. |
| `REGEXTEST(text, expression, [mode])` | Whether a part of the text is as the regular expression says. The mode 1 makes upper and lower case the same. |
| `REPLACE(text, start, count, new)` | Put another text in the place of some characters. |
| `REPT(text, count)` | The text so many times. |
| `RIGHT(text, [count])` | The last characters. |
| `SEARCH(part, text, [start])` | The place of a text in another one. Upper and lower case are the same, and `*` and `?` stand for other characters. |
| `SUBSTITUTE(text, old, new, [instance])` | Put a text in the place of another one, everywhere or only where it comes for the n-th time. |
| `T(value)` | The value when it is a text, and an empty text otherwise. Of an area it is the first cell. |
| `TEXT(value, format)` | A number as a text, with a format such as `0.00` or `yyyy-mm-dd`. |
| `TEXTAFTER(text, delimiter, [instance], [mode], [matchEnd], [otherwise])` | What stands after a delimiter. A negative instance counts from the end. The mode 1 makes upper and lower case the same. |
| `TEXTBEFORE(text, delimiter, [instance], [mode], [matchEnd], [otherwise])` | What stands before a delimiter. A negative instance counts from the end. The mode 1 makes upper and lower case the same. |
| `TEXTJOIN(delimiters, [ignoreEmpty], values...)` | The texts of all values with a delimiter between them. Several delimiters take turns. |
| `TEXTSPLIT(text, [columnDelimiter], [rowDelimiter], [ignoreEmpty], [mode], [pad])` | Cut a text into columns, and into rows. Missing places are #N/A, or another value. |
| `TRIM(text)` | The text without spaces at its ends, and with single spaces between the words. |
| `UNICHAR(number)` | The character with this number in Unicode. |
| `UNICODE(text)` | The number of the first character in Unicode. |
| `UPPER(text)` | All letters in upper case. |
| `VALUE(value)` | The number that a text stands for. |
| `VALUETOTEXT(value, [kind])` | A value as a text. The kind 1 writes it as in a formula, with quotes around texts. |

## Text counted in bytes

| Function | What it gives |
| --- | --- |
| `ASC(text)` | The Japanese letters and the Latin signs of double width as letters and signs of single width. |
| `BAHTTEXT(number)` | The number as words in Thai, as an amount of baht and satang. |
| `DBCS(text)` | The Japanese letters and the Latin signs of single width as letters and signs of double width. |
| `FINDB(part, text, [start])` | The place of a text in another one, counted in bytes. Upper and lower case are different. |
| `JIS(text)` | The Japanese letters and the Latin signs of single width as letters and signs of double width. |
| `LEFTB(text, [count])` | The characters in the first bytes. |
| `LENB(text)` | How many bytes the text has. |
| `MIDB(text, start, count)` | The characters in some bytes from a place on. |
| `PHONETIC(reference)` | The text of the cell. A sheet has no reading for it here. |
| `REPLACEB(text, start, count, new)` | Put another text in the place of some bytes. |
| `RIGHTB(text, [count])` | The characters in the last bytes. |
| `SEARCHB(part, text, [start])` | The place of a text in another one, counted in bytes. Upper and lower case are the same, and `*` and `?` stand for other characters. |
