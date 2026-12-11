package htx::schema;
use strict;
use warnings;
use Carp           qw(croak);
use File::Basename qw(basename);

# List migration files in apply order as [version, path] pairs
# Args: directory holding NNN-name.sql files
sub migrations {
    my ($class, $dir) = @_;
    croak "no migration directory $dir"
        if !-d $dir;
    my @m;
    for my $f (glob "$dir/*.sql") {
        my ($v) = basename($f) =~ /^(\d+)-[\w.-]+\.sql$/
            or croak "badly named migration $f";
        push @m, [$v + 0, $f];
    }
    my %seen;
    for (@m) {
        croak "duplicate migration version $_->[0]"
            if $seen{$_->[0]}++;
    }
    return sort {$a->[0] <=> $b->[0]} @m;
}

# Split a SQL file into statements (semicolon at end of line; -- comments dropped)
sub statements {
    my ($class, $sql) = @_;
    $sql =~ s/^\s*--.*$//mg;
    return grep {/\S/} map {s/^\s+|\s+$//gr} split /;\s*$/m, $sql;
}

# Apply pending migrations; returns the list of versions applied
# Args: dbh, dir, local_only (don't write DDL to the binlog, so each station migrates itself)
sub migrate {
    my ($class, $dbh, $dir, %opt) = @_;
    $dbh->do('set session sql_log_bin = 0') if $opt{local_only};
    $dbh->do(
        'create table if not exists schema_version (
            version int not null primary key,
            name varchar(128) not null,
            applied_at timestamp not null default current_timestamp)'
    );
    my %have = map {$_->[0] => 1} @{$dbh->selectall_arrayref('select version from schema_version')};
    my @done;
    for my $m ($class->migrations($dir)) {
        my ($v, $f) = @$m;
        next if $have{$v};
        open my $fh, '<', $f or croak "$f: $!";
        my $sql = do {local $/; <$fh>};
        close $fh;
        $dbh->do($_) for $class->statements($sql);
        $dbh->do('insert into schema_version (version, name) values (?, ?)',
            undef, $v, basename($f));
        push @done, $v;
    }
    $dbh->do('set session sql_log_bin = 1') if $opt{local_only};
    return @done;
}

1;

__END__

=head1 NAME

htx::schema - create and version the v2 database (share/sql/v2)

=head1 DESCRIPTION

This is not a v1 data migration: v2 starts with an empty database on fresh
installs. On a new station every file is applied, which builds the schema.
Later files are schema changes made after go-live (a column added next
season), applied the same way on every station and the off-site copy.

Schema files are files named C<NNN-description.sql>, applied in numeric order
and recorded in C<schema_version>. MariaDB commits DDL implicitly, so a
failed migration stops where it failed; fix forward with a new file.

With C<local_only>, DDL stays out of the binary log. Every station runs its
own migrations, and replication carries only data.

=cut
