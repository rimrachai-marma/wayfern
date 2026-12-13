// Supabase Edge Function: alerts a person's phone about something new for them:
// a private message sent to them, or a comment on their community post.
//
// The app calls it right after sending a message or comment, with either
// { message_id } or { comment_id }. It checks that the caller really wrote it,
// finds the right person's phones, and asks Firebase (FCM) to show a
// notification on each of them.
//
// Deploy it in the dashboard: Edge Functions > Deploy a new function > name it
// `push-message` > paste this file. Then add the secret it needs under
// Edge Functions > Secrets (see docs/push-notifications.md):
//   FIREBASE_SERVICE_ACCOUNT = the whole contents of the service account file.
import { createClient } from 'npm:@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type',
};

function reply(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: corsHeaders });
  try {
    const { message_id, comment_id } = await req.json();
    const url = Deno.env.get('SUPABASE_URL')!;

    // 1. Who is asking? Act as the caller, so the database applies its rules.
    const asCaller = createClient(url, Deno.env.get('SUPABASE_ANON_KEY')!, {
      global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } },
    });
    const { data: userData, error: userError } = await asCaller.auth.getUser();
    if (userError || !userData.user) return reply({ error: 'Not signed in' }, 401);

    // 2. Work out who to alert and what to say. Only the person who wrote the
    //    message or comment may ask for an alert about it.
    let alert: {
      recipientId: string;
      title: string;
      body: string;
      data: Record<string, string>;
    };
    if (message_id) {
      // A private message: alert the person it was sent to.
      const { data: message } = await asCaller
        .from('direct_messages')
        .select('id, sender_id, recipient_id, sender_name, body')
        .eq('id', message_id)
        .maybeSingle();
      if (!message || message.sender_id !== userData.user.id) {
        return reply({ error: 'Not your message' }, 403);
      }
      alert = {
        recipientId: message.recipient_id,
        title: message.sender_name,
        // A photo sent without text has an empty body.
        body: String(message.body) || 'Sent you a photo',
        data: {
          type: 'message',
          partner_id: message.sender_id,
          partner_name: message.sender_name,
        },
      };
    } else if (comment_id) {
      // A comment on a post: alert the post's author. A reply to a comment
      // alerts the author of that comment instead.
      const { data: comment } = await asCaller
        .from('post_comments')
        .select('id, user_id, post_id, parent_id, author, body')
        .eq('id', comment_id)
        .maybeSingle();
      if (!comment || comment.user_id !== userData.user.id) {
        return reply({ error: 'Not your comment' }, 403);
      }
      const { data: post } = await asCaller
        .from('posts')
        .select('user_id')
        .eq('id', comment.post_id)
        .maybeSingle();
      if (!post) return reply({ error: 'Post not found' }, 404);
      let recipientId = post.user_id;
      let title = `${comment.author} commented on your post`;
      if (comment.parent_id) {
        const { data: parent } = await asCaller
          .from('post_comments')
          .select('user_id')
          .eq('id', comment.parent_id)
          .maybeSingle();
        if (parent) {
          recipientId = parent.user_id;
          title = `${comment.author} replied to your comment`;
        }
      }
      // Answering yourself needs no alert.
      if (recipientId === userData.user.id) return reply({ sent: 0 });
      alert = {
        recipientId,
        title,
        body: String(comment.body),
        data: { type: 'comment', post_id: comment.post_id },
      };
    } else {
      return reply({ error: 'Nothing to alert about' }, 400);
    }

    // 3. Find the recipient's phones. Only this function can read that table.
    const admin = createClient(url, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);
    const { data: devices } = await admin
      .from('device_tokens')
      .select('token')
      .eq('user_id', alert.recipientId);
    console.log(`recipient has ${devices?.length ?? 0} phone(s) saved`);
    if (!devices || devices.length === 0) return reply({ sent: 0 });

    // 4. Ask Firebase to show the notification on each phone.
    const account = JSON.parse(Deno.env.get('FIREBASE_SERVICE_ACCOUNT')!);
    const accessToken = await googleAccessToken(account);
    let sent = 0;
    for (const { token } of devices) {
      const res = await fetch(
        `https://fcm.googleapis.com/v1/projects/${account.project_id}/messages:send`,
        {
          method: 'POST',
          headers: {
            Authorization: `Bearer ${accessToken}`,
            'Content-Type': 'application/json',
          },
          body: JSON.stringify({
            message: {
              token,
              notification: {
                title: alert.title,
                body: alert.body.slice(0, 120),
              },
              // Read by the app when the notification is tapped.
              data: alert.data,
              android: { priority: 'HIGH' },
            },
          }),
        },
      );
      console.log('Firebase answered', res.status);
      if (res.ok) {
        sent++;
      } else if (res.status === 404) {
        // The app was uninstalled: forget that phone.
        await admin.from('device_tokens').delete().eq('token', token);
      } else {
        console.error('FCM refused', res.status, await res.text());
      }
    }
    return reply({ sent });
  } catch (error) {
    console.error(error);
    return reply({ error: String(error) }, 500);
  }
});

// Google's APIs want a short-lived access token. It is made by signing a small
// JSON Web Token with the service account's private key and trading it in.
async function googleAccessToken(account: {
  client_email: string;
  private_key: string;
}): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const header = base64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = base64url(
    JSON.stringify({
      iss: account.client_email,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600,
    }),
  );
  const unsigned = `${header}.${claims}`;
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToBytes(account.private_key),
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsigned),
  );
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: `${unsigned}.${base64url(new Uint8Array(signature))}`,
    }),
  });
  const json = await res.json();
  if (!res.ok) throw new Error(`Google refused the sign-in: ${JSON.stringify(json)}`);
  return json.access_token as string;
}

function base64url(input: string | Uint8Array): string {
  const bytes = typeof input === 'string' ? new TextEncoder().encode(input) : input;
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');
}

function pemToBytes(pem: string): Uint8Array {
  const body = pem.replace(/-----[A-Z ]+-----/g, '').replace(/\s+/g, '');
  return Uint8Array.from(atob(body), (c) => c.charCodeAt(0));
}
