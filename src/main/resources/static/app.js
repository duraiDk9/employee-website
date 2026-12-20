const form = document.querySelector('#employee-form');
const message = document.querySelector('#form-message');
const list = document.querySelector('#employee-list');
const count = document.querySelector('#employee-count');

function initials(name) {
  return name.trim().split(/\s+/).slice(0, 2).map(part => part[0]).join('').toUpperCase();
}

function renderEmployees(employees) {
  count.textContent = `${employees.length} ${employees.length === 1 ? 'person' : 'people'}`;
  if (!employees.length) {
    list.innerHTML = '<p class="empty">No employees yet. Add the first teammate above.</p>';
    return;
  }
  list.replaceChildren(...employees.map(employee => {
    const card = document.createElement('article');
    card.className = 'employee';
    const avatar = document.createElement('span');
    avatar.className = 'avatar'; avatar.textContent = initials(employee.name);
    const info = document.createElement('div'); info.className = 'employee-info';
    const name = document.createElement('div'); name.className = 'employee-name'; name.textContent = employee.name;
    const meta = document.createElement('div'); meta.className = 'employee-meta';
    meta.textContent = `${employee.jobTitle} · ${employee.department} · ${employee.email}`;
    info.append(name, meta); card.append(avatar, info); return card;
  }));
}

async function loadEmployees() {
  try {
    const response = await fetch('/api/employees');
    if (!response.ok) throw new Error('Could not load employee records.');
    renderEmployees(await response.json());
  } catch (error) {
    count.textContent = 'Unavailable';
    list.innerHTML = '<p class="empty">Employee records could not be loaded. Check the database connection.</p>';
  }
}

form.addEventListener('submit', async event => {
  event.preventDefault();
  const button = form.querySelector('button');
  button.disabled = true; message.className = 'form-message'; message.textContent = 'Saving employee…';
  const payload = Object.fromEntries(new FormData(form).entries());
  try {
    const response = await fetch('/api/employees', {
      method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(payload)
    });
    const result = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(result.detail || result.message || 'Could not save employee. Please check the details and try again.');
    form.reset(); message.textContent = `${result.name} was added to the directory.`;
    await loadEmployees();
  } catch (error) {
    message.className = 'form-message error'; message.textContent = error.message;
  } finally { button.disabled = false; }
});

loadEmployees();
