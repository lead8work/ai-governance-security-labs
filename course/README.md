# Course code: Snowflake AI Governance & Security (ADS-B01)

One file for each lesson that shows code. Every piece of code you see in the videos is here, including the setup that happens off camera.

## Start here

1. Use a Snowflake practice account of your own. Never practice in your employer's account.
2. Run [the file for lesson 0.2](0.2-build-the-northwind-bikes-practice-company.sql). It builds the practice company, Northwind Bikes.
3. Run [00-setup.sql](00-setup.sql) once. It makes the things that several lessons share.
4. Open the file for the lesson you're watching and run it from the top, one step at a time.

After steps 2 and 3, you can do the lessons in any order. Each file makes what it needs and cleans up at the end.

## Good to know

- **Some steps fail on purpose.** The file says "This step ends in an error on purpose" above each one. The error is the lesson.
- **Finish the file.** Lessons 2.1 and 2.3 take AI rights away from the whole account for a few minutes. The "Clean up" part gives them back.
- **Your answers will differ.** The AI writes its own words each time, and logs show your own account.
- **Some logs run late.** Lessons 4.4, 4.6 and 4.7 read logs that can be up to three hours behind. Run 00-setup.sql well before them.
- **Slide code is for reading.** Parts marked "From the slide" are comments, so they do nothing when you run the file.
- **It costs credit.** The AI calls and the warehouse use up your trial credit while they run.

The company, the people and all the data are made up.

## When you have finished the course

This deletes the practice company, the warehouse and the shared roles:

```sql
USE ROLE ACCOUNTADMIN;
DROP DATABASE IF EXISTS NORTHWIND_SHOTS;
DROP WAREHOUSE IF EXISTS AI_WH;
DROP ROLE IF EXISTS FINANCE_LEAD;
DROP ROLE IF EXISTS FINANCE;
DROP ROLE IF EXISTS POLICY_ADMIN;
```

## Using this code

The code is free to use, change and share under the [MIT License](../LICENSE). The license covers this code only, not the course.

This is an independent course. Snowflake did not make, approve or sponsor it. Snowflake is a trademark of its owner.
