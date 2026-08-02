# FitZone Gym Management System - PL/pgSQL

This repository is a continuation of the previous FitZone Gym Database project.

In this phase, advanced PostgreSQL and PL/pgSQL concepts were implemented, including:
- Anonymous DO Blocks
- Variables and SELECT INTO
- Control Flow (IF, ELSIF, ELSE)
- FOR and WHILE Loops
- Functions
- Procedures
- Exception Handling
- RECORD Variables
- Cursors
- Validation Triggers
- Business Rule Triggers
- Audit Logging

## Technologies Used
- PostgreSQL
- PL/pgSQL
- SQL

## Project Description
The project extends the FitZone Gym Management System by adding database programming logic and automation directly inside PostgreSQL.
The goal is to improve database functionality by implementing reusable functions, procedures, triggers, and business rules.

## Database Structure
Core tables:
- members
- trainers
- categories
- classes
- sessions
- bookings

Additional table:
- audit_log (for tracking booking changes)
