# Zabbix Triggers

Both triggers are enabled on `campus-web` with High severity.

## VIP ICMPv6 unreachable on campus-web

```text
max(/campus-web/icmpping[,3,200,,1000],#3)=0
```

The trigger fires when the maximum value across the latest three ICMPv6 check results is zero. In practice, all three recent probes must report the VIP as unreachable.

## HTTP-via-DNS outage on web.campus.test

```text
count(/campus-web/web.campus.test.http,#3,"like","200 OK")=0
```

The trigger fires when none of the latest three HTTP response values contains `200 OK`. An HTTP 503 response is therefore collected by the Text item and causes the trigger to enter PROBLEM after three failed polls.

No real external notification recipients were configured for this exercise.
