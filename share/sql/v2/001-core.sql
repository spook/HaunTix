-- HaunTix v2 core schema.
-- Keys are globally unique text IDs minted by the station that owns the row
-- (see htx::id), so stations can replicate to each other without conflicts.
-- Rows are insert-mostly: corrections are new rows (voids, adjustments).

create table venue (
    venue_id     varchar(32)   not null primary key,
    name         varchar(100)  not null,
    addr1        varchar(100),
    addr2        varchar(100),
    phone        varchar(32),
    website      varchar(100),
    receipt_foot text,
    tz           varchar(64)   not null default 'America/Denver'
);

create table station (
    station_id   char(1)       not null primary key comment 'A-Z, one per POS',
    name         varchar(64)   not null,
    venue_id     varchar(32)   not null,
    created_at   timestamp(3)  not null default current_timestamp(3)
);

-- Per-station ID counter. Each station writes only its own row.
create table id_counter (
    station_id   char(1)       not null,
    kind         varchar(16)   not null,
    day          date          not null,
    seq          int unsigned  not null,
    primary key (station_id, kind, day)
);

create table event (
    event_id     varchar(32)   not null primary key,
    venue_id     varchar(32)   not null,
    name         varchar(100)  not null,
    active       tinyint(1)    not null default 1
);

-- One sellable occurrence: a day or a timed slot
create table session (
    session_id   varchar(32)   not null primary key,
    event_id     varchar(32)   not null,
    starts_at    datetime      not null,
    ends_at      datetime,
    capacity     int unsigned  comment 'null = unlimited',
    key (event_id, starts_at)
);

create table product (
    product_id   varchar(32)   not null primary key,
    code         varchar(16)   not null unique comment 'farm code, e.g. ADV',
    name         varchar(64)   not null,
    kind         enum('admission','addon','retail','discount','fee') not null,
    price_cents  int           not null,
    tax_class    varchar(16)   not null default 'none',
    needs_session tinyint(1)   not null default 0,
    prints       enum('none','ticket','wristband') not null default 'none',
    sort_order   int           not null default 0,
    color        varchar(16)   comment 'button color on the POS grid',
    active       tinyint(1)    not null default 1
);

create table sale (
    sale_id      varchar(20)   not null primary key comment 'e.g. A-20261010-0042',
    station_id   char(1)       not null,
    shift_id     varchar(20),
    created_at   timestamp(3)  not null default current_timestamp(3),
    clerk        varchar(32),
    total_cents  int           not null,
    tax_cents    int           not null default 0,
    status       enum('open','paid','voided') not null default 'open',
    voids_sale_id varchar(20)  comment 'set on a reversing sale',
    note         varchar(255),
    key (created_at),
    key (station_id, created_at)
);

create table sale_line (
    sale_id      varchar(20)   not null,
    line_no      smallint      not null,
    product_id   varchar(32)   not null,
    session_id   varchar(32),
    qty          int           not null,
    unit_cents   int           not null,
    ext_cents    int           not null,
    primary key (sale_id, line_no)
);

create table payment (
    payment_id   varchar(20)   not null primary key,
    sale_id      varchar(20)   not null,
    method       enum('cash','card','check','comp','online') not null,
    amount_cents int           not null comment 'negative for change or refund',
    gateway      varchar(16)   comment 'card gateway plug-in, e.g. square',
    ext_ref      varchar(64)   comment 'gateway payment id, check number, ...',
    created_at   timestamp(3)  not null default current_timestamp(3),
    key (sale_id)
);

-- Printed or banded admissions issued at the booth
create table ticket (
    ticket_id    varchar(24)   not null primary key,
    sale_id      varchar(20)   not null,
    line_no      smallint      not null,
    session_id   varchar(32),
    barcode      varchar(64)   not null unique,
    created_at   timestamp(3)  not null default current_timestamp(3)
);

create table drawer_shift (
    shift_id     varchar(20)   not null primary key,
    station_id   char(1)       not null,
    clerk        varchar(32),
    opened_at    timestamp(3)  not null default current_timestamp(3),
    open_cents   int           not null,
    closed_at    timestamp(3)  null,
    count_cents  int           comment 'counted at close'
);

-- Links between local rows and an online service's IDs (event, session,
-- product); one row per link, so any number of services can be attached
create table online_link (
    kind         enum('event','session','product') not null,
    local_id     varchar(32)   not null,
    source       varchar(16)   not null comment 'plug-in name, e.g. tt',
    ext_id       varchar(64)   not null,
    primary key (kind, local_id, source),
    key (source, ext_id)
);

-- Local copy of tickets sold by online services, for offline scan checks
create table online_ticket (
    source       varchar(16)   not null comment 'plug-in name, e.g. tt',
    ext_id       varchar(64)   not null comment 'the service''s ticket id',
    barcode      varchar(64)   not null,
    ext_order_id varchar(64),
    ext_event_id varchar(64),
    ticket_type  varchar(100),
    holder       varchar(100),
    starts_at    datetime,
    status       varchar(16)   not null comment 'valid, void, ...',
    checked_in   tinyint(1)    not null default 0,
    synced_at    timestamp(3)  not null default current_timestamp(3),
    primary key (source, ext_id),
    key (barcode)
);

create table scan (
    scan_id      varchar(20)   not null primary key,
    station_id   char(1)       not null,
    barcode      varchar(64)   not null,
    result       varchar(16)   not null comment 'ok, used, wrong_day, unknown, void',
    source       varchar(16)   comment 'online plug-in, when the code matched one',
    ext_id       varchar(64),
    ticket_id    varchar(24),
    created_at   timestamp(3)  not null default current_timestamp(3),
    key (barcode)
);

-- Outbound calls waiting for the network (online check-ins, etc.)
create table outbox (
    outbox_id    varchar(20)   not null primary key,
    station_id   char(1)       not null,
    service      varchar(16)   not null comment 'plug-in name',
    method       varchar(8)    not null,
    path         varchar(255)  not null,
    body         text,
    created_at   timestamp(3)  not null default current_timestamp(3),
    tries        int           not null default 0,
    done_at      timestamp(3)  null,
    last_error   varchar(255),
    key (station_id, done_at)
);
