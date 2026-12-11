/* Caritas School portal authentication.
   Uses the public Supabase publishable key only. Authorization is enforced by
   the database's Row Level Security policies; this script is not a substitute.
*/
(function () {
  const config = window.CARITAS_CONFIG;
  if (!config || !config.supabaseUrl || !config.supabaseAnonKey) {
    window.CARITAS_AUTH_ERROR = 'Supabase configuration is missing. Check js/config.js.';
    return;
  }
  if (!window.supabase || !window.supabase.createClient) {
    window.CARITAS_AUTH_ERROR = 'Supabase client library did not load. Check your internet connection and refresh.';
    return;
  }

  const client = window.supabase.createClient(config.supabaseUrl, config.supabaseAnonKey, {
    auth: { persistSession: true, autoRefreshToken: true, detectSessionInUrl: true }
  });
  window.CARITAS_SUPABASE = client;

  async function getCurrentProfile() {
    const { data: { user }, error: authError } = await client.auth.getUser();
    if (authError) throw authError;
    if (!user) return null;
    const { data, error } = await client
      .from('profiles')
      .select('id, full_name, email, role')
      .eq('id', user.id)
      .single();
    if (error) throw error;
    return { user, profile: data };
  }

  function showStatus(message, isError) {
    const target = document.getElementById('login-status');
    if (target) {
      target.textContent = message;
      target.setAttribute('aria-live', 'polite');
      target.classList.toggle('error', !!isError);
    }
  }

  async function signIn(form) {
    const button = form.querySelector('button[type="submit"]');
    const email = String(form.elements.email.value || '').trim();
    const password = String(form.elements.password.value || '');
    if (!email || !password) return;
    if (button) { button.disabled = true; button.textContent = 'Signing in…'; }
    showStatus('Checking your account…', false);
    try {
      const { data, error } = await client.auth.signInWithPassword({ email, password });
      if (error) throw error;
      const { data: profile, error: profileError } = await client
        .from('profiles')
        .select('full_name, role')
        .eq('id', data.user.id)
        .single();
      if (profileError) throw new Error('Your account exists, but its school profile could not be loaded. Contact the school administrator.');
      if (!profile || !['admin', 'teacher', 'student'].includes(profile.role)) {
        await client.auth.signOut();
        throw new Error('This account does not have an enabled school portal role.');
      }
      const destinations = { admin: 'admin.html', teacher: 'teacher.html', student: 'student.html' };
      window.location.replace(destinations[profile.role]);
    } catch (error) {
      showStatus(error.message || 'Sign-in failed. Please try again.', true);
      if (button) { button.disabled = false; button.textContent = 'Sign in'; }
    }
  }

  async function protectPage(requiredRole) {
    try {
      const result = await getCurrentProfile();
      if (!result) {
        window.location.replace('login.html');
        return;
      }
      if (requiredRole && result.profile.role !== requiredRole && result.profile.role !== 'admin') {
        window.location.replace('login.html?access=denied');
        return;
      }
      const name = document.querySelector('[data-account-name]');
      if (name) name.textContent = result.profile.full_name || result.user.email;
      document.documentElement.dataset.authenticated = 'true';
    } catch (error) {
      console.error('Caritas portal access check failed:', error);
      window.location.replace('login.html?access=profile-error');
    }
  }

  document.addEventListener('DOMContentLoaded', function () {
    const loginForm = document.getElementById('login-form');
    if (loginForm) {
      if (window.CARITAS_AUTH_ERROR) showStatus(window.CARITAS_AUTH_ERROR, true);
      loginForm.addEventListener('submit', function (event) {
        event.preventDefault();
        signIn(loginForm);
      });
      const params = new URLSearchParams(window.location.search);
      if (params.get('access') === 'denied') showStatus('Your account does not have permission to open that portal.', true);
      if (params.get('access') === 'profile-error') showStatus('We could not verify your school profile. Please contact the administrator.', true);
    }

    const protectedRole = document.body.dataset.requiredRole;
    if (protectedRole) protectPage(protectedRole);

    document.querySelectorAll('[data-signout]').forEach(function (button) {
      button.addEventListener('click', async function () {
        button.disabled = true;
        const { error } = await client.auth.signOut();
        if (error) {
          console.error(error);
          button.disabled = false;
          alert('Sign-out could not be completed. Please try again.');
          return;
        }
        window.location.replace('login.html');
      });
    });
  });
})();
