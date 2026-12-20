#!/usr/bin/env python3
"""Print 'light' between local sunrise and sunset, 'dark' otherwise.
Usage: sun.py LAT LON   (NOAA / Almanac algorithm, no network, no dependencies)"""
import sys, math, datetime as dt

def _event(date, lat, lon, rising):
    n = date.timetuple().tm_yday
    lng_hour = lon / 15.0
    t = n + ((6 if rising else 18) - lng_hour) / 24.0
    m = 0.9856 * t - 3.289
    l = (m + 1.916 * math.sin(math.radians(m)) + 0.020 * math.sin(math.radians(2 * m)) + 282.634) % 360
    ra = math.degrees(math.atan(0.91764 * math.tan(math.radians(l)))) % 360
    ra += (math.floor(l / 90) - math.floor(ra / 90)) * 90
    ra /= 15.0
    sin_dec = 0.39782 * math.sin(math.radians(l))
    cos_dec = math.cos(math.asin(sin_dec))
    cos_h = (math.cos(math.radians(90.833)) - sin_dec * math.sin(math.radians(lat))) / (
        cos_dec * math.cos(math.radians(lat)))
    if cos_h > 1:
        return "never"      # polar night
    if cos_h < -1:
        return "always"     # midnight sun
    h = (360 - math.degrees(math.acos(cos_h))) if rising else math.degrees(math.acos(cos_h))
    h /= 15.0
    ut = (h + ra - 0.06571 * t - 6.622 - lng_hour) % 24
    return ut

def main():
    lat, lon = float(sys.argv[1]), float(sys.argv[2])
    now = dt.datetime.now(dt.timezone.utc)
    for offset in (-1, 0, 1):
        day = now.date() + dt.timedelta(days=offset)
        r, s = _event(day, lat, lon, True), _event(day, lat, lon, False)
        if "always" in (r, s):
            print("light"); return
        if "never" in (r, s):
            print("dark"); return
        base = dt.datetime(day.year, day.month, day.day, tzinfo=dt.timezone.utc)
        rise, sett = base + dt.timedelta(hours=r), base + dt.timedelta(hours=s)
        if sett < rise:
            sett += dt.timedelta(days=1)
        if rise <= now < sett:
            print("light"); return
    print("dark")

if __name__ == "__main__":
    try:
        main()
    except Exception:
        h = dt.datetime.now().hour
        print("light" if 7 <= h < 19 else "dark")
