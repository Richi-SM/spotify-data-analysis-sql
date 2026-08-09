-- Advanced SQL Project -- Spotify Datasets 

DROP TABLE IF EXISTS spotify;
CREATE TABLE spotify (
    artist VARCHAR(255),
    track VARCHAR(255),
    album VARCHAR(255),
    album_type VARCHAR(50),
    danceability FLOAT,
    energy FLOAT,
    loudness FLOAT,
    speechiness FLOAT,
    acousticness FLOAT,
    instrumentalness FLOAT,
    liveness FLOAT,
    valence FLOAT,
    tempo FLOAT,
    duration_min FLOAT,
    title VARCHAR(255),
    channel VARCHAR(255),
    views FLOAT,
    likes BIGINT,
    comments BIGINT,
    licensed BOOLEAN,
    official_video BOOLEAN,
    stream BIGINT,
    energy_liveness FLOAT,
    most_played_on VARCHAR(50)
);

SELECT * FROM spotify;


-- EDA

select count(*) from spotify;

select count(distinct artist) from spotify;

select distinct album_type from spotify;

select max(duration_min) from spotify;
select min(duration_min) from spotify;

select * from spotify
where duration_min = 0;

delete from spotify
where duration_min = 0;

select distinct channel from spotify;

select distinct most_played_on from spotify;


-- QUESTIONS

-- 1. Retrieve the names of all tracks that have more than 1 billion streams.
select track, stream
from spotify
where stream > 1000000000
order by stream desc;

-- 2. List all albums along with their respective artists.
select distinct album, artist
from spotify;

-- 3. Get the total number of comments for tracks where licensed = TRUE.
select track, sum(comments) as total_comments
from spotify 
where licensed = true
group by track
order by 2 desc;

-- 4. Find all tracks that belong to the album type single.
select track
from spotify where album_type = 'single';

-- 5. Count the total number of tracks by each artist.
select artist, count(track) as total_no_of_tracks
from spotify
group by artist;

--6. Calculate the average danceability of tracks in each album.
select album, avg(danceability)
from spotify
group by album
order by 2 desc;

-- 7. Find the top 5 tracks with the highest energy values.
select track, energy
from spotify
order by energy desc
limit 5;

-- 8. List all tracks along with their views and likes where official_video = TRUE.
select track, views, likes
from spotify
where official_video = true;

-- 9. For each album, calculate the total views of all associated tracks.
select album, sum(views)
from spotify
group by album
order by 2 desc;

-- 10. Retrieve the track names that have been streamed on Spotify more than YouTube.
select track, streamed_on_youtube, streamed_on_spotify
from (
	select 
		track, 
		coalesce(sum(case when most_played_on = 'Youtube' then stream end), 0) as streamed_on_youtube,
		coalesce(sum(case when most_played_on = 'Spotify' then stream end), 0) as streamed_on_spotify	
	from spotify
	group by 1
)
where streamed_on_spotify > streamed_on_youtube 
		and
		streamed_on_youtube != 0;

-- 11. Find the top 3 most-viewed tracks for each artist using window functions.
with ranking_tracks_per_artist
as (
	select artist, track, sum(views) as total_views, dense_rank() over(partition by artist order by sum(views) desc) as rank
	from spotify
	group by artist, track
)
select * from ranking_tracks_per_artist
where rank <= 3;

-- 12. Write a query to find tracks where the liveness score is above the average.
select * 
from spotify 
where liveness > (
	select avg(liveness) from spotify
)

-- 13. Use a WITH clause to calculate the difference between the highest and lowest energy values for tracks in each album.
with cte
as (
	select 
		album,
		max(energy) as highest_energy,
		min(energy) as lowest_energy
	from spotify
	group by album
)

select 
	album,
	(highest_energy - lowest_energy) as energy_diff
from cte

-- 14. Find tracks where the energy-to-liveness ratio is greater than 1.2.
select track, energy, liveness, energy/liveness as ratio
from spotify
where energy/liveness > 1.2

-- 15. Calculate the cumulative sum of streams for tracks by 'Coldplay'
select
    track, 
    stream,
    sum(stream) over(order by stream desc) as cumulative_streams
from spotify
where artist = 'Coldplay';

-- 16. Top 10% danceability but bottom 10% energy
with decileranks as (
    select 
        artist,
        track,
        danceability,
        energy,
        ntile(10) over(order by danceability desc) as dance_decile,
        ntile(10) over(order by energy asc) as energy_decile
    from spotify
)

select 
    artist, 
    track, 
    danceability, 
    energy
from decileranks
where dance_decile = 1 and energy_decile = 1;

-- 17. Stream difference between an artist's #1 and #2 tracks
with rankedtracks as (
    select 
        artist, 
        track, 
        stream,
        row_number() over(partition by artist order by stream desc) as rnk
    from spotify
)
select 
    artist,
    max(case when rnk = 1 then track end) as top_track,
    max(case when rnk = 2 then track end) as second_track,
    max(case when rnk = 1 then stream end) - max(case when rnk = 2 then stream end) as stream_dropoff
from rankedtracks
where rnk in (1, 2)
group by artist
having count(rnk) = 2
order by stream_dropoff desc;

-- 18. Tracks outperforming their channel's average views
with channelaverages as (
    select 
        track, 
		artist,
        channel, 
        views, 
        avg(views) over(partition by channel) as avg_channel_views
    from spotify
)
select 
    track, 
	artist,
    channel, 
    views, 
    round(cast(avg_channel_views as numeric), 0) as avg_channel_views
from channelaverages
where views > avg_channel_views
order by channel, views desc;

-- Query Optimization

explain analyze  
select artist, track, views
from spotify
where artist = 'Gorillaz'
	and
	most_played_on = 'Spotify'
order by stream desc
limit 25

create index artist_index on spotify(artist);

-- before indexing, pt = 0.141 ms, et = 5.386 ms
-- after indexing, pt = 0.101 ms, et = 0.072 ms 
