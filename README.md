# Hide a gift in my home 🎄

A cozy Christmas room where friends hide a gift, leave a hint and write a private message. Only the owner can log in and find the gifts.

**Live site:** https://beautiful-arithmetic-954f34.netlify.app/

## Built with
- HTML, CSS, JavaScript and SVG
- Supabase (PostgreSQL, authentication, Row Level Security)
- Netlify (hosting)

## Security
Anyone can add a gift, but only the owner's account can read them.

## Setup
1. Run `setup.sql` in Supabase, with your email.
2. Create a user with that email and turn off sign-ups.
3. Put your project URL and publishable key in `index.html`.
4. Deploy, then open `/#me` to find your gifts.

