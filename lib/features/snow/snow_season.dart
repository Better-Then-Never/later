/// Snow falls from 1 December to the end of February.
bool isSnowSeason(DateTime now) =>
    now.month == DateTime.december || now.month <= DateTime.february;
