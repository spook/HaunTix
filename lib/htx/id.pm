package htx::id;
use strict;
use warnings;
use Carp  qw(croak);
use POSIX qw(strftime);

# Mint the next readable, globally unique ID, e.g. A-20261010-0042
# Args: dbh, station letter, kind (sale, pay, scan, ...), optional epoch time
sub next_id {
    my ($class, $dbh, $station, $kind, $t) = @_;
    croak "bad station id '$station'"
        if ($station // q{}) !~ /^[A-Z]$/;
    my $day = strftime('%Y-%m-%d', localtime($t // time));
    $dbh->do(
        'insert into id_counter (station_id, kind, day, seq) values (?, ?, ?, last_insert_id(1))
         on duplicate key update seq = last_insert_id(seq + 1)', undef, $station, $kind, $day
    );
    my ($seq) = $dbh->selectrow_array('select last_insert_id()');
    return $class->format($station, $day, $seq);
}

# Format the ID parts (pure; used by next_id and tests)
sub format {
    my ($class, $station, $day, $seq) = @_;
    $day =~ tr/-//d;
    return sprintf '%s-%s-%04d', $station, $day, $seq;
}

1;

__END__

=head1 NAME

htx::id - station-owned, human-readable IDs

=head1 DESCRIPTION

IDs carry the station letter and date, so two stations can never mint the
same one, and staff can read them aloud. Each station only ever writes its
own rows in C<id_counter>, so the counter replicates without conflicts.

=cut
