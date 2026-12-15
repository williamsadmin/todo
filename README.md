# To Do

Every task from every category in one list, in priority order. Tasks with a deadline
move up in priority as the deadline gets closer.
Live at https://todo.williamsadmin.co.uk

- `index.html`: the whole app (plain HTML/CSS/JS, no build step).
- `db-setup.sql`: run once in the Supabase SQL editor to create the `todo_` tables.
- `sw.js`, `manifest.webmanifest`, icons: let it install to a phone's home screen.

Priority runs 0 to 5: 0 is "whenever", 1 to 5 low to highest, 5 is ASAP. A task's
shown priority is the higher of the one you set and the one its deadline has reached.
By default it reaches 5 two days before the deadline, 4 two days before that, and so
on down to 1 ten days before. Those days can be changed on the Settings page.
