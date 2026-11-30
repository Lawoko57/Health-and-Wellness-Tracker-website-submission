import { useCallback, useEffect, useState } from 'react';
import { appUrl, request } from './api.js';

function formatValue(value, digits = 1) {
  if (value === null || value === undefined || value === '') return '—';
  const number = Number(value);
  return Number.isFinite(number) ? number.toFixed(digits) : String(value);
}

function formatDate(value) {
  if (!value) return '—';
  const date = new Date(`${value}T00:00:00`);
  return Number.isNaN(date.getTime())
    ? value
    : new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' }).format(date);
}

function Registration({ csrfToken, onRegister, onBack }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  async function submit(event) {
    event.preventDefault();
    setBusy(true);
    setError('');
    const form = new FormData(event.currentTarget);
    const values = Object.fromEntries(form.entries());
    if (values.password !== values.password_confirmation) {
      setError('Passwords do not match.');
      setBusy(false);
      return;
    }
    try {
      await onRegister(values, csrfToken);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <main className="login-wrap">
      <section className="card login-card register-card">
        <div className="brand-mark" aria-hidden="true">🌿</div>
        <p className="eyebrow">WELLNEST</p>
        <h1>Create student account</h1>
        <p className="muted">Register to start tracking your wellbeing. This form creates a student account only.</p>
        {error && <div className="alert alert-error" role="alert">{error}</div>}
        <form className="form" onSubmit={submit}>
          <label>
            Full name
            <input name="full_name" autoComplete="name" maxLength="100" required autoFocus />
          </label>
          <label>
            Email
            <input name="email" type="email" autoComplete="email" maxLength="120" required />
          </label>
          <div className="grid grid-2 form-row">
            <label>
              Gender
              <select name="gender" defaultValue="" required>
                <option value="" disabled>Select gender</option>
                <option value="Female">Female</option>
                <option value="Male">Male</option>
                <option value="Other">Other</option>
              </select>
            </label>
            <label>
              School level
              <select name="school_level" defaultValue="" required>
                <option value="" disabled>Select level</option>
                <option value="Nursery">Nursery</option>
                <option value="Primary">Primary</option>
                <option value="Secondary">Secondary</option>
                <option value="Tertiary">Tertiary</option>
              </select>
            </label>
          </div>
          <label>
            Date of birth <span className="muted">(optional)</span>
            <input name="date_of_birth" type="date" max={new Date().toISOString().slice(0, 10)} />
          </label>
          <label>
            Username
            <input name="username" autoComplete="username" minLength="3" maxLength="50" pattern={'[A-Za-z0-9._\\-]+'} required />
            <small className="muted">3–50 characters: letters, numbers, dots, underscores or hyphens.</small>
          </label>
          <label>
            Password
            <input name="password" type="password" autoComplete="new-password" minLength="12" required />
            <small className="muted">Use at least 12 characters.</small>
          </label>
          <label>
            Confirm password
            <input name="password_confirmation" type="password" autoComplete="new-password" minLength="12" required />
          </label>
          <button className="btn full-width" type="submit" disabled={busy}>
            {busy ? 'Creating account…' : 'Create student account'}
          </button>
        </form>
        <p className="auth-switch">
          Already registered? <button className="text-button" type="button" onClick={onBack}>Sign in</button>
        </p>
      </section>
    </main>
  );
}

function Login({ csrfToken, onLogin, onRegister }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [registering, setRegistering] = useState(false);

  async function submit(event) {
    event.preventDefault();
    setBusy(true);
    setError('');
    const form = new FormData(event.currentTarget);
    try {
      await onLogin({
        username: String(form.get('username') || '').trim(),
        password: String(form.get('password') || ''),
      }, csrfToken);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  if (registering) {
    return (
      <Registration
        csrfToken={csrfToken}
        onRegister={onRegister}
        onBack={() => { setError(''); setRegistering(false); }}
      />
    );
  }

  return (
    <main className="login-wrap">
      <section className="card login-card">
        <div className="brand-mark" aria-hidden="true">🌿</div>
        <p className="eyebrow">WELLNEST</p>
        <h1>Welcome back</h1>
        <p className="muted">Sign in to your wellbeing tracker.</p>
        {error && <div className="alert alert-error" role="alert">{error}</div>}
        <form className="form" onSubmit={submit}>
          <label>
            Username
            <input name="username" autoComplete="username" required autoFocus />
          </label>
          <label>
            Password
            <input name="password" type="password" autoComplete="current-password" required />
          </label>
          <button className="btn full-width" type="submit" disabled={busy}>
            {busy ? 'Signing in…' : 'Sign in'}
          </button>
        </form>
        <p className="auth-switch">
          New student? <button className="text-button" type="button" onClick={() => { setError(''); setRegistering(true); }}>Create an account</button>
        </p>
      </section>
    </main>
  );
}

function Stat({ label, value, note }) {
  return (
    <article className="card stat">
      <div className="label">{label}</div>
      <div className="value">{value ?? '—'}</div>
      {note && <div className="sub">{note}</div>}
    </article>
  );
}

function Empty({ children }) {
  return <p className="empty-state">{children}</p>;
}

function TrendChart({ entries }) {
  const dates = [...new Set(entries.map((entry) => entry.period_label))];
  if (!dates.length) return <Empty>No data yet — log a check-in to see your trend.</Empty>;

  const series = [
    { code: 'MOOD', label: 'Mood', color: '#2f855a' },
    { code: 'STRESS', label: 'Stress', color: '#c53030' },
  ];
  const pointsFor = (code) => entries
    .filter((entry) => entry.indicator_code === code)
    .map((entry) => {
      const x = dates.length === 1 ? 380 : 28 + (dates.indexOf(entry.period_label) / (dates.length - 1)) * 704;
      const y = 204 - (Number(entry.value) / 10) * 176;
      return { x, y };
    });

  return (
    <div className="trend-chart">
      <svg viewBox="0 0 760 230" role="img" aria-label="Mood and stress scores for the last 30 days">
        <title>Mood and stress trend</title>
        {[0, 5, 10].map((score) => {
          const y = 204 - score / 10 * 176;
          return <g key={score}><line x1="28" x2="732" y1={y} y2={y} className="chart-gridline" /><text x="3" y={y + 4} className="chart-label">{score}</text></g>;
        })}
        {series.map((item) => {
          const points = pointsFor(item.code);
          if (!points.length) return null;
          const path = points.map((point, index) => `${index ? 'L' : 'M'} ${point.x} ${point.y}`).join(' ');
          return (
            <g key={item.code}>
              <path d={path} fill="none" stroke={item.color} strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
              {points.map((point, index) => <circle key={`${item.code}-${index}`} cx={point.x} cy={point.y} r="4" fill={item.color} />)}
            </g>
          );
        })}
      </svg>
      <div className="chart-legend">
        {series.map((item) => <span key={item.code}><i style={{ backgroundColor: item.color }} />{item.label}</span>)}
        <small>{formatDate(dates[0])} – {formatDate(dates[dates.length - 1])}</small>
      </div>
    </div>
  );
}

function DataTable({ headings, rows, emptyMessage }) {
  if (!rows?.length) return <Empty>{emptyMessage}</Empty>;
  return (
    <div className="table-scroll">
      <table>
        <thead><tr>{headings.map((heading) => <th key={heading}>{heading}</th>)}</tr></thead>
        <tbody>{rows}</tbody>
      </table>
    </div>
  );
}

function StudentDashboard({ data, onCheckin }) {
  const alerts = (data.alerts || []).filter((alert) => !Number(alert.is_acknowledged));
  const recent = data.values || [];
  const summaries = data.summaries || {};
  return (
    <>
      <div className="page-heading">
        <div>
          <p className="eyebrow">YOUR WELLBEING</p>
          <h1>Hello, {data.user.full_name}</h1>
          <p className="muted">
            {data.term
              ? `${data.term.academic_year} · ${data.term.term_name} (${formatDate(data.term.start_date)} – ${formatDate(data.term.end_date)})`
              : 'Your personal wellness dashboard'}
          </p>
        </div>
        <button className="btn" onClick={onCheckin} disabled={data.checked_in_today}>
          {data.checked_in_today ? 'Check-in complete today' : '+ New check-in'}
        </button>
      </div>
      <section className="grid grid-3">
        <Stat label="Check-in today" value={data.checked_in_today ? 'Complete' : 'Not yet'} />
        <Stat label="Recent entries" value={recent.length} note="Latest records shown below" />
        <Stat label="Support contacts" value={data.counsellors?.length ?? 0} note="Available counsellors" />
      </section>
      {data.term && (
        <>
          <section className="grid grid-3">
            <Stat label="Mood average" value={formatValue(summaries.mood?.average_mood_score)} note={`${summaries.mood?.dominant_mood || ''} · ${summaries.mood?.trend || ''}`} />
            <Stat label="Sleep (avg hours)" value={formatValue(summaries.sleep?.average_sleep_hours)} note={`${summaries.sleep?.nights_below_target ?? 0} nights below target`} />
            <Stat label="Active minutes" value={summaries.fitness?.total_active_minutes ?? 0} note={`${summaries.fitness?.workouts_logged ?? 0} workouts`} />
            <Stat label="Nutrition entries" value={summaries.nutrition?.meals_logged ?? 0} note={`${summaries.nutrition?.junk_food_days ?? 0} low-quality days`} />
            <Stat label="Stress average" value={formatValue(summaries.stress?.average_stress_level)} note={`Risk: ${summaries.stress?.risk_flag || 'None'}`} />
            <Stat label="Check-ins logged" value={summaries.mood?.entries_count ?? 0} note="This term" />
          </section>
          <section className="card">
            <h2>Mood &amp; stress trend</h2>
            <TrendChart entries={data.trend || []} />
          </section>
        </>
      )}
      {alerts.map((alert) => (
        <div className="alert alert-warning" role="status" key={alert.alert_id}>
          <strong>{alert.severity}:</strong> {alert.message}
          <span className="alert-detail">{alert.indicator_name} · {formatDate(String(alert.raised_at).slice(0, 10))}</span>
        </div>
      ))}
      <section className="card">
        <h2>Recent check-ins</h2>
        <DataTable
          headings={['Date', 'Wellness area', 'Value', 'Recorded']}
          emptyMessage="Your check-in history will appear here."
          rows={recent.map((item, index) => (
            <tr key={`${item.indicator_code}-${item.period_label}-${index}`}>
              <td>{formatDate(item.period_label)}</td>
              <td>{item.indicator_name}</td>
              <td>{formatValue(item.value)} {item.unit || ''}</td>
              <td>{item.captured_at || '—'}</td>
            </tr>
          ))}
        />
      </section>
      {data.counsellors?.length > 0 && (
        <section className="card">
          <h2>Support contacts</h2>
          <div className="contact-grid">
            {data.counsellors.map((person) => (
              <div className="contact-card" key={person.full_name}>
                <strong>{person.full_name}</strong>
                <span>{person.speciality || 'Wellbeing support'}</span>
                {person.phone && <a className="contact-phone" href={`tel:${person.phone.replace(/[^\d+]/g, '')}`}>{person.phone}</a>}
              </div>
            ))}
          </div>
        </section>
      )}
    </>
  );
}

function StaffDashboard({ data, onAcknowledge, busyAlert }) {
  const stats = data.stats || {};
  const staffSummary = data.staff_summary;
  const role = data.user.role;
  const aggregateOnly = ['Head Teacher', 'Board Member'].includes(role);
  const counsellor = role === 'Counsellor';

  if (counsellor) {
    const caseload = data.caseload || [];
    return (
      <>
        <div className="page-heading">
          <div><p className="eyebrow">COUNSELLING</p><h1>My students</h1></div>
          <span className="badge badge-neutral">{caseload.length} record(s)</span>
        </div>
        <section className="card">
          <h2>Consented counselling summaries</h2>
          <DataTable
            headings={['Student', 'Level', 'Term', 'Attended', 'Missed', 'Outcome', 'Stress risk']}
            emptyMessage="You have no assigned, consented counselling summaries yet."
            rows={caseload.map((item, index) => (
              <tr key={`${item.full_name}-${item.term_name}-${index}`}>
                <td>{item.full_name}</td>
                <td>{item.school_level}</td>
                <td>{[item.academic_year, item.term_name].filter(Boolean).join(' ') || '—'}</td>
                <td>{item.sessions_attended}</td>
                <td>{item.sessions_missed}</td>
                <td>{item.outcome || '—'}</td>
                <td><span className={`badge ${item.risk_flag === 'High' ? 'badge-bad' : item.risk_flag === 'Moderate' ? 'badge-warn' : 'badge-neutral'}`}>{item.risk_flag || '—'}</span></td>
              </tr>
            ))}
          />
        </section>
      </>
    );
  }

  const alerts = data.alerts || [];
  const records = data.values || [];
  const canManageAlerts = ['Administrator', 'Wellness Officer'].includes(role);
  return (
    <>
      <div className="page-heading">
        <div>
          <p className="eyebrow">{aggregateOnly ? 'INSTITUTIONAL TRENDS' : 'WELLNESS MANAGEMENT'}</p>
          <h1>Wellness overview</h1>
          <p className="muted">
            {aggregateOnly
              ? 'Institution-level trends; student identities and individual records are kept private.'
              : data.term ? `${data.term.academic_year} · ${data.term.term_name}` : 'Current institution activity'}
          </p>
        </div>
      </div>
      <section className="grid grid-4">
        <Stat label="Active students" value={stats.students} />
        <Stat label={staffSummary ? 'Check-ins today' : 'Check-ins this week'} value={staffSummary ? staffSummary.checkins_today : stats.checkins} />
        <Stat label={staffSummary ? 'Average mood' : 'Open alerts'} value={staffSummary ? formatValue(staffSummary.average_mood) : stats.open_alerts} />
        <Stat label={staffSummary ? 'Average stress' : 'Active counsellors'} value={staffSummary ? formatValue(staffSummary.average_stress) : stats.counsellors} />
      </section>
      {staffSummary?.term && (
        <p className="muted term-caption">{staffSummary.term.academic_year} · {staffSummary.term.term_name}</p>
      )}
      {canManageAlerts && (
        <section className="card">
          <h2>Open alerts</h2>
          <DataTable
            headings={['When', 'Student', 'Indicator', 'Message', 'Severity', '']}
            emptyMessage="No open alerts."
            rows={alerts.filter((alert) => !Number(alert.is_acknowledged)).map((alert) => (
              <tr key={alert.alert_id}>
                <td>{alert.raised_at}</td>
                <td>{alert.full_name || 'All students'}</td>
                <td>{alert.indicator_name}</td>
                <td>{alert.message}</td>
                <td><span className="badge badge-bad">{alert.severity}</span></td>
                <td>
                  <button className="btn btn-sm" disabled={busyAlert === alert.alert_id} onClick={() => onAcknowledge(alert.alert_id)}>
                    {busyAlert === alert.alert_id ? 'Saving…' : 'Acknowledge'}
                  </button>
                </td>
              </tr>
            ))}
          />
        </section>
      )}
      {staffSummary && (
        <section className="card">
          <h2>Students flagged by stress</h2>
          <DataTable
            headings={['Student', 'Average stress', 'High-stress days', 'Risk']}
            emptyMessage="No students with Moderate/High risk this term."
            rows={staffSummary.at_risk.map((item) => (
              <tr key={item.full_name}>
                <td>{item.full_name}</td>
                <td>{formatValue(item.average_stress_level)}</td>
                <td>{item.high_stress_days}</td>
                <td><span className={`badge ${item.risk_flag === 'High' ? 'badge-bad' : 'badge-warn'}`}>{item.risk_flag}</span></td>
              </tr>
            ))}
          />
        </section>
      )}
      <section className="card">
        <h2>{aggregateOnly ? 'Wellness activity by domain' : 'Recent wellness records'}</h2>
        <DataTable
          headings={aggregateOnly ? ['Domain', 'Period', 'Records', 'Students represented'] : ['Date', 'Student', 'Wellness area', 'Value']}
          emptyMessage={aggregateOnly ? 'Aggregated activity will appear after students submit check-ins.' : 'No wellness records have been submitted yet.'}
          rows={records.map((item, index) => (
            <tr key={`${item.domain || item.indicator_code}-${item.period_label}-${index}`}>
              {aggregateOnly ? (
                <>
                  <td>{item.domain}</td><td>{formatDate(item.period_label)}</td>
                  <td>{item.records}</td><td>{item.students}</td>
                </>
              ) : (
                <>
                  <td>{formatDate(item.period_label)}</td>
                  <td>{item.full_name || '—'}</td><td>{item.indicator_name}</td>
                  <td>{formatValue(item.value)}</td>
                </>
              )}
            </tr>
          ))}
        />
      </section>
    </>
  );
}

function Dashboard(props) {
  return props.data.user.role === 'Student'
    ? <StudentDashboard {...props} />
    : <StaffDashboard {...props} />;
}

function Checkin({ csrfToken, onSaved, onCancel }) {
  const [period, setPeriod] = useState('');
  const [maxPeriod, setMaxPeriod] = useState('');
  const [term, setTerm] = useState(null);
  const [indicators, setIndicators] = useState([]);
  const [values, setValues] = useState({});
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    request('checkin-data')
      .then((data) => {
        setPeriod(data.period);
        setMaxPeriod(data.period);
        setTerm(data.term);
        setIndicators(data.indicators);
        setValues(Object.fromEntries(
          Object.entries(data.values).map(([id, value]) => [id, String(value)]),
        ));
      })
      .catch((requestError) => setError(requestError.message))
      .finally(() => setLoading(false));
  }, []);

  async function loadPeriod(nextPeriod) {
    setPeriod(nextPeriod);
    setError('');
    setLoading(true);
    try {
      const data = await request('checkin-data', { query: { period: nextPeriod } });
      setTerm(data.term);
      setIndicators(data.indicators);
      setValues(Object.fromEntries(
        Object.entries(data.values).map(([id, value]) => [id, String(value)]),
      ));
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setLoading(false);
    }
  }

  async function submit(event) {
    event.preventDefault();
    setBusy(true);
    setError('');
    const submittedValues = Object.fromEntries(
      indicators
        .filter((indicator) => values[indicator.indicator_id] !== undefined && values[indicator.indicator_id] !== '')
        .map((indicator) => [indicator.indicator_id, Number(values[indicator.indicator_id])]),
    );
    if (!Object.keys(submittedValues).length) {
      setError('Enter at least one wellness value before saving.');
      setBusy(false);
      return;
    }
    try {
      const result = await request('checkin', {
        method: 'POST',
        body: { period, values: submittedValues },
        csrfToken,
      });
      await onSaved(result.message);
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="card checkin-card">
      <div className="page-heading">
        <div>
          <p className="eyebrow">DAILY REFLECTION</p>
          <h1>Daily check-in</h1>
          <p className="muted">{term ? `${term.academic_year} · ${term.term_name}` : 'No current term'}</p>
        </div>
      </div>
      <p className="muted">Log today's wellness values. Re-submitting the same date updates the entry.</p>
      {error && <div className="alert alert-error" role="alert">{error}</div>}
      {loading ? <p className="muted">Loading check-in fields…</p> : (
        <form className="form" onSubmit={submit}>
          <label>
            Date
            <input
              type="date"
              name="period"
              value={period}
              max={maxPeriod}
              onChange={(event) => loadPeriod(event.target.value)}
              required
            />
          </label>
          <div className="grid grid-2">
            {indicators.map((indicator) => {
              const minimum = ['MOOD', 'STRESS'].includes(indicator.indicator_code) ? 1 : 0;
              const maximum = indicator.indicator_code === 'SLEEP' ? 14 : indicator.indicator_code === 'ACTIVITY' ? 300 : 10;
              const step = indicator.indicator_code === 'SLEEP' ? 0.5 : indicator.indicator_code === 'ACTIVITY' ? 1 : 0.1;
              return (
                <label key={indicator.indicator_id}>
                  {indicator.indicator_name}
                  <small className="muted input-hint">
                    {indicator.unit || ''}
                    {indicator.target_value !== null ? ` · target ${formatValue(indicator.target_value, 0)}` : ''}
                    {` · ${minimum} to ${maximum}`}
                  </small>
                  <input
                    type="number"
                    name={`value-${indicator.indicator_id}`}
                    min={minimum}
                    max={maximum}
                    step={step}
                    value={values[indicator.indicator_id] ?? ''}
                    onChange={(event) => setValues((current) => ({ ...current, [indicator.indicator_id]: event.target.value }))}
                  />
                </label>
              );
            })}
          </div>
          <div className="form-actions">
            <button className="btn" type="submit" disabled={busy || !indicators.length}>{busy ? 'Saving…' : 'Save check-in'}</button>
            <button className="btn-outline" type="button" onClick={onCancel}>Cancel</button>
          </div>
        </form>
      )}
    </section>
  );
}

export default function App() {
  const [csrfToken, setCsrfToken] = useState('');
  const [user, setUser] = useState(null);
  const [dashboard, setDashboard] = useState(null);
  const [view, setView] = useState('dashboard');
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [busyAlert, setBusyAlert] = useState(null);

  const refreshDashboard = useCallback(async () => {
    const data = await request('dashboard');
    setDashboard(data);
    setUser(data.user);
    return data;
  }, []);

  useEffect(() => {
    let active = true;
    request('bootstrap')
      .then((data) => {
        if (!active) return;
        setCsrfToken(data.csrf_token);
        setUser(data.user);
        if (data.user) return request('dashboard');
        return null;
      })
      .then((data) => {
        if (active && data) setDashboard(data);
      })
      .catch((requestError) => {
        if (active) setError(requestError.message);
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => { active = false; };
  }, []);

  async function login(credentials, token) {
    const result = await request('login', {
      method: 'POST',
      body: credentials,
      csrfToken: token,
    });
    setUser(result.user);
    setCsrfToken(result.csrf_token);
    setDashboard(await request('dashboard'));
    setView('dashboard');
    setError('');
  }

  async function register(details, token) {
    const result = await request('register', {
      method: 'POST',
      body: details,
      csrfToken: token,
    });
    setUser(result.user);
    setCsrfToken(result.csrf_token);
    setDashboard(await request('dashboard'));
    setView('dashboard');
    setError('');
  }

  async function logout() {
    try {
      await request('logout', { method: 'POST', csrfToken });
      const bootstrap = await request('bootstrap');
      setCsrfToken(bootstrap.csrf_token);
      setUser(null);
      setDashboard(null);
      setView('dashboard');
      setNotice('');
      setError('');
    } catch (requestError) {
      setError(requestError.message);
    }
  }

  async function acknowledge(alertId) {
    setBusyAlert(alertId);
    setError('');
    try {
      await request('acknowledge', {
        method: 'POST',
        body: { alert_id: alertId },
        csrfToken,
      });
      await refreshDashboard();
    } catch (requestError) {
      setError(requestError.message);
    } finally {
      setBusyAlert(null);
    }
  }

  async function savedCheckin(message) {
    await refreshDashboard();
    setView('dashboard');
    setNotice(message || 'Your check-in has been saved.');
  }

  const canExport = user && ['Administrator', 'Wellness Officer', 'Head Teacher', 'Board Member'].includes(user.role);

  if (loading) {
    return <main className="loading-screen"><span className="spinner" />Loading Wellnest…</main>;
  }
  if (error && !user) {
    return <main className="login-wrap"><div className="alert alert-error" role="alert">{error}</div></main>;
  }
  if (!user) return <Login csrfToken={csrfToken} onLogin={login} onRegister={register} />;

  return (
    <div className="app-shell">
      <header className="topbar">
        <a className="brand" href={appUrl('index.php')} onClick={(event) => { event.preventDefault(); setView('dashboard'); }}>🌿 Wellnest</a>
        <nav className="main-nav" aria-label="Main navigation">
          <button className={view === 'dashboard' ? 'nav-link active' : 'nav-link'} onClick={() => setView('dashboard')}>Overview</button>
          {user.role === 'Student' && (
            <button className={view === 'checkin' ? 'nav-link active' : 'nav-link'} onClick={() => { setNotice(''); setView('checkin'); }}>Daily check-in</button>
          )}
          {canExport && (
            <button className={view === 'reports' ? 'nav-link active' : 'nav-link'} onClick={() => setView('reports')}>Reports</button>
          )}
        </nav>
        <div className="account">
          <span className="account-name">{user.full_name}<small>{user.role}</small></span>
          <button className="btn-outline logout-button" onClick={logout}>Log out</button>
        </div>
      </header>
      <main className="container">
        {error && <div className="alert alert-error" role="alert">{error}</div>}
        {notice && <div className="alert alert-success" role="status">{notice}<button className="dismiss" onClick={() => setNotice('')} aria-label="Dismiss">×</button></div>}
        {view === 'checkin' && user.role === 'Student' ? (
          <Checkin
            csrfToken={csrfToken}
            onSaved={savedCheckin}
            onCancel={() => setView('dashboard')}
          />
        ) : view === 'reports' && canExport ? (
          <section className="card report-card">
            <p className="eyebrow">REPORTING</p>
            <h1>Wellness reports</h1>
            <p className="muted">
              {['Head Teacher', 'Board Member'].includes(user.role)
                ? 'Your download contains aggregate counts only. Student names and individual measurements are excluded.'
                : 'This download contains student-level wellness data. Share it only with authorized staff.'}
            </p>
            <a className="btn" href={appUrl('reports.php?download=1')}>Download CSV report</a>
          </section>
        ) : dashboard ? (
          <Dashboard
            data={dashboard}
            onCheckin={() => { setNotice(''); setView('checkin'); }}
            onAcknowledge={acknowledge}
            busyAlert={busyAlert}
          />
        ) : (
          <div className="alert alert-error" role="alert">Dashboard data is not available. Reload the page to try again.</div>
        )}
      </main>
      <footer className="footer"><small>© {new Date().getFullYear()} Wellnest. Wellness data is confidential.</small></footer>
    </div>
  );
}
