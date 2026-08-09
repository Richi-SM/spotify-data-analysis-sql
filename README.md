# Spotify Data Analysis using Advanced SQL

## Summary
This project analyzes a comprehensive Spotify dataset to uncover trends in track performance, audio features, and audience engagement. It leverages advanced SQL querying techniques to process and extract insights from complex music data.

## Key SQL Techniques Applied
* **Window Functions:** `DENSE_RANK()`, `NTILE()`, `ROW_NUMBER()`, etc. for sequential and percentile analysis.
* **Common Table Expressions (CTEs):** Used for breaking down complex logic and multi-step metric calculations.
* **Conditional Aggregation:** Dynamic pivoting of categorical data using `CASE WHEN` statements.
* **Query Optimization:** Implemented database indexing to reduce query execution time.

## Query Optimization
Performance tuning was conducted using `EXPLAIN ANALYZE`. By creating an index on the `artist` column, the execution time for filtering and sorting tracks by specific artists was reduced significantly (from **5.386 ms** to **0.072 ms**).

## Questions Addressed
This repository contains a `.sql` script answering 19 analytical questions, highlighting advanced queries such as:
* What is the stream difference between an artist's #1 and #2 most-streamed tracks?
* Which tracks sit in the top 10% for danceability but the bottom 10% for energy?
* How do tracks perform compared to their channel's overall average views?
* What are the top-performing tracks per artist based on moving aggregates?

## Dataset Overview
The data for this project is sourced from the [Spotify Dataset on Kaggle](https://www.kaggle.com/datasets/sanjanchaudhari/spotify-dataset). It includes both categorical and continuous variables:
* **Audio Features:** Danceability, Energy, Acousticness, Liveness, Valence.
* **Engagement Metrics:** Streams, Views, Likes, Comments.
* **Track Metadata:** Artist, Album, Title, Channel, Duration.

## Environment
 **Database:** PostgreSQL

## Author
Richi Sundar Maiti
