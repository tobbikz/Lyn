# Dates and time zones (#812)

`std/date.lyn` keeps a date as seconds from 1970-01-01 00:00:00 UTC. A zone is `UTC`, `Z`, `UTC+H`, `UTC-H`, `UTC+H:MM`, `UTC-H:MM`, or a name the system knows, as `America/Mexico_City`.

```lyn
m/dates
i/date
f/main()>U/io,ffi{
  t:=date.at(2026,12,26,15,0,0,"UTC")
  print(date.across(t,"UTC-6"))
  print(date.show(t,"UTC"))
}
```

```text
2026-12-26 09:00:00
2026-12-26 15:00:00
```

`date.at` of a day that is not on the calendar, as 29 February 2023, gives `-1`. `date.show` of a zone it cannot read gives `""`. `tests/language/dates.lyn` printed:

```text
2026-12-26 09:00:00
2026-12-26 15:00:00
2026-12-26 09:00:00
2024-02-29 00:00:00
-1
```

The third line is the same instant in `America/Mexico_City`.
