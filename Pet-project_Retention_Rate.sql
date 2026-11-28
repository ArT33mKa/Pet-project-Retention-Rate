-- Очищена та зформатована дата когорти користувачів.
with users_parsed as (
	select 
		u.user_id, 
		u.promo_signup_flag,
		case
			when replace(trim(u.signup_datetime), '.', '-') not like '__-__-____'
			then to_date(replace(trim(u.signup_datetime), '.', '-'), 'DD-MM-YY')
			else to_date(replace(trim(u.signup_datetime), '.', '-'), 'DD-MM-YY')
		end as signup_ts
	from project.cohort_users_raw u
),
-- Очищена та зформатована дата когорти подій.
events_parsed as (
	select 
		e.user_id,
		e.event_type,
		case
			when replace(trim(e.event_datetime), '.', '-') not like '__-__-____'
			then to_date(replace(trim(e.event_datetime), '.', '-'), 'DD-MM-YY')
			else to_date(replace(trim(e.event_datetime), '.', '-'), 'DD-MM-YY')
		end as events_ts
	from project.cohort_events_raw e
),
-- Очищена та розділена активність користувачів на різні типи місяців, по айді.
users_activity as (
	select 
		u.user_id, 
		to_char(signup_ts, 'YYYY-MM') as cohort_month,
		to_char(events_ts, 'YYYY-MM') as activity_month,
		u.promo_signup_flag,
		extract(month from e.events_ts) - extract(month from u.signup_ts) as month_offset
	from users_parsed u
	join events_parsed e
	on u.user_id = e.user_id
	where u.signup_ts is not null and e.events_ts is not null and e.event_type is not null and e.event_type <> 'test_event'
)
-- Останні крок перед аналізом
-- Фільтрація з січня по червень, підрахунок користувачів по когортам місяця, і місяця активності.
select 
	promo_signup_flag,
	cohort_month,
	month_offset,
	count(distinct user_id) as users_total	
from users_activity ua
where ua.activity_month between '2025-01' and '2025-06'
group by promo_signup_flag, cohort_month, month_offset
order by promo_signup_flag, cohort_month, month_offset



select 
	u.user_id, 
	u.promo_signup_flag,
	case
		when replace(trim(u.signup_datetime), '.', '-') not like '__-__-____'
		then to_date(replace(trim(u.signup_datetime), '.', '-'), 'DD-MM-YY')
		else to_date(replace(trim(u.signup_datetime), '.', '-'), 'DD-MM-YY')
	end as signup_ts
from project.cohort_users_raw u

