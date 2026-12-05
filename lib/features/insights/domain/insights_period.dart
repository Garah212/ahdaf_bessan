/// The time filter of the completion chart.
///
/// * [daily]   – the last 7 days, one bar per day.
/// * [weekly]  – the last 8 weeks, one bar per week.
/// * [monthly] – the last 6 months, one bar per calendar month.
///
/// The current day, week or month is always the last (partial) bar.
enum InsightsPeriod { daily, weekly, monthly }
