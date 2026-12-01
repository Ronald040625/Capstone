-- Esquema inicial generado desde los modelos SQLAlchemy de CoreStream.

-- Aplicar sobre una base PostgreSQL vacía.

BEGIN;

CREATE TABLE projects (
	id VARCHAR(40) NOT NULL,
	name VARCHAR(120) NOT NULL,
	PRIMARY KEY (id)
);

CREATE TABLE sla_records (
	id VARCHAR(90) NOT NULL,
	item_type VARCHAR(20) NOT NULL,
	item_id VARCHAR(40) NOT NULL,
	policy_key VARCHAR(20) NOT NULL,
	target_minutes INTEGER NOT NULL,
	started_at TIMESTAMP WITH TIME ZONE NOT NULL,
	due_at TIMESTAMP WITH TIME ZONE NOT NULL,
	escalated_at TIMESTAMP WITH TIME ZONE,
	PRIMARY KEY (id)
);

CREATE INDEX ix_sla_records_due_at ON sla_records (due_at);

CREATE INDEX ix_sla_records_item_id ON sla_records (item_id);

CREATE INDEX ix_sla_records_item_type ON sla_records (item_type);

CREATE TABLE users (
	id VARCHAR(40) NOT NULL,
	full_name VARCHAR(120) NOT NULL,
	email VARCHAR(160) NOT NULL,
	password_hash VARCHAR(180) NOT NULL,
	role VARCHAR(30) NOT NULL,
	specialty VARCHAR(120),
	is_active BOOLEAN NOT NULL,
	PRIMARY KEY (id)
);

CREATE UNIQUE INDEX ix_users_email ON users (email);

CREATE INDEX ix_users_role ON users (role);

CREATE TABLE epics (
	id VARCHAR(40) NOT NULL,
	project_id VARCHAR(40) NOT NULL,
	name VARCHAR(160) NOT NULL,
	order_index INTEGER NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(project_id) REFERENCES projects (id)
);

CREATE INDEX ix_epics_project_id ON epics (project_id);

CREATE TABLE incidents (
	id VARCHAR(40) NOT NULL,
	number INTEGER NOT NULL,
	project_id VARCHAR(40) NOT NULL,
	title VARCHAR(220) NOT NULL,
	description TEXT NOT NULL,
	category VARCHAR(40) NOT NULL,
	severity VARCHAR(20) NOT NULL,
	status VARCHAR(30) NOT NULL,
	reporter_id VARCHAR(40) NOT NULL,
	assignee_id VARCHAR(40),
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(project_id) REFERENCES projects (id),
	FOREIGN KEY(reporter_id) REFERENCES users (id),
	FOREIGN KEY(assignee_id) REFERENCES users (id)
);

CREATE UNIQUE INDEX ix_incidents_number ON incidents (number);

CREATE INDEX ix_incidents_project_id ON incidents (project_id);

CREATE INDEX ix_incidents_status ON incidents (status);

CREATE TABLE notifications (
	id VARCHAR(40) NOT NULL,
	user_id VARCHAR(40) NOT NULL,
	type VARCHAR(40) NOT NULL,
	message VARCHAR(300) NOT NULL,
	is_read BOOLEAN NOT NULL,
	ticket_id VARCHAR(40),
	incident_id VARCHAR(40),
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(user_id) REFERENCES users (id)
);

CREATE INDEX ix_notifications_user_id ON notifications (user_id);

CREATE TABLE push_devices (
	id VARCHAR(40) NOT NULL,
	user_id VARCHAR(40) NOT NULL,
	fcm_token VARCHAR(500) NOT NULL,
	platform VARCHAR(30) NOT NULL,
	is_active BOOLEAN NOT NULL,
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(user_id) REFERENCES users (id)
);

CREATE UNIQUE INDEX ix_push_devices_fcm_token ON push_devices (fcm_token);

CREATE INDEX ix_push_devices_user_id ON push_devices (user_id);

CREATE TABLE session_tokens (
	token VARCHAR(120) NOT NULL,
	user_id VARCHAR(40) NOT NULL,
	revoked BOOLEAN NOT NULL,
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (token),
	FOREIGN KEY(user_id) REFERENCES users (id)
);

CREATE INDEX ix_session_tokens_user_id ON session_tokens (user_id);

CREATE TABLE incident_comments (
	id VARCHAR(40) NOT NULL,
	incident_id VARCHAR(40) NOT NULL,
	user_id VARCHAR(40) NOT NULL,
	content TEXT NOT NULL,
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(incident_id) REFERENCES incidents (id),
	FOREIGN KEY(user_id) REFERENCES users (id)
);

CREATE INDEX ix_incident_comments_incident_id ON incident_comments (incident_id);

CREATE TABLE tickets (
	id VARCHAR(40) NOT NULL,
	number INTEGER NOT NULL,
	epic_id VARCHAR(40) NOT NULL,
	title VARCHAR(220) NOT NULL,
	description TEXT NOT NULL,
	status VARCHAR(30) NOT NULL,
	priority VARCHAR(20) NOT NULL,
	assignee_id VARCHAR(40),
	created_by_id VARCHAR(40) NOT NULL,
	due_date TIMESTAMP WITH TIME ZONE,
	completed_at TIMESTAMP WITH TIME ZONE,
	pr_link VARCHAR(500),
	client_name VARCHAR(160),
	client_contact VARCHAR(160),
	PRIMARY KEY (id),
	FOREIGN KEY(epic_id) REFERENCES epics (id),
	FOREIGN KEY(assignee_id) REFERENCES users (id),
	FOREIGN KEY(created_by_id) REFERENCES users (id)
);

CREATE INDEX ix_tickets_epic_id ON tickets (epic_id);

CREATE UNIQUE INDEX ix_tickets_number ON tickets (number);

CREATE INDEX ix_tickets_status ON tickets (status);

CREATE TABLE subtasks (
	id VARCHAR(40) NOT NULL,
	ticket_id VARCHAR(40) NOT NULL,
	title VARCHAR(220) NOT NULL,
	is_completed BOOLEAN NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(ticket_id) REFERENCES tickets (id)
);

CREATE INDEX ix_subtasks_ticket_id ON subtasks (ticket_id);

CREATE TABLE ticket_events (
	id VARCHAR(40) NOT NULL,
	ticket_id VARCHAR(40) NOT NULL,
	user_id VARCHAR(40) NOT NULL,
	event_type VARCHAR(40) NOT NULL,
	text TEXT,
	created_at TIMESTAMP WITH TIME ZONE NOT NULL,
	PRIMARY KEY (id),
	FOREIGN KEY(ticket_id) REFERENCES tickets (id),
	FOREIGN KEY(user_id) REFERENCES users (id)
);

CREATE INDEX ix_ticket_events_ticket_id ON ticket_events (ticket_id);

COMMIT;
