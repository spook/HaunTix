use strict;
use warnings;
use Test::More;
use lib 'lib';

BEGIN {
    plan skip_all => 'no DISPLAY (run under xvfb-run)'
        if !$ENV{DISPLAY};
}
use htx::pos;
use htx::card;
use Time::HiRes qw(sleep);
use JSON::PP;

open my $fh, '<', 'share/demo/products.json' or die $!;
my $products = JSON::PP->new->decode(do {local $/; <$fh>});
my @sold;
my @paid;
#<<<
my $pos = htx::pos->new(
    products => $products,
    on_sale  => sub {push @sold, $_[0]->total; push @paid, $_[0]->payments; 'A-20261010-0001'},
    card     => htx::card->load('demo', undef),
    poll_ms  => 50,
    on_scan  => sub {+{result => $_[0] eq '1111' ? 'ok' : 'used', ticket => {holder => 'Pat'}}},
);
#>>>
$pos->{win}->show_all;

# Find a button whose label starts with the given text
sub button {
    my ($w, $text) = @_;
    return $w
        if $w->isa('Gtk3::Button') && ($w->get_label // q{}) =~ /^\Q$text/;
    return undef
        if !$w->isa('Gtk3::Container');
    for my $k ($w->get_children) {
        my $b = button($k, $text);
        return $b
            if $b;
    }
    return undef;
}

# Let GTK process pending events
sub pump {Gtk3::main_iteration_do(0) while Gtk3::events_pending()}

# Pump events until a condition holds (max 5 s)
sub wait_for {
    my ($cond) = @_;
    for (1 .. 100) {
        pump();
        return 1
            if $cond->();
        sleep 0.05;
    }
    return 0;
}

pump();
button($pos->{win}, "Admission\nAdult")->clicked for 1 .. 2;
button($pos->{win}, "Add-on\nOne")->clicked;
pump();
is($pos->{total}->get_text, '3 items   $33.00', 'total shown');
ok(button($pos->{win}, '$40.00'), 'quick cash $40 offered');
system("import -window root $ENV{HTX_SHOT}") if $ENV{HTX_SHOT};
button($pos->{win}, '$40.00')->clicked;
pump();
is_deeply(\@sold, [3300], 'sale handed to store');
like($pos->{status}->get_text, qr/Change due \$7\.00.*A-20261010-0001/, 'change and id shown');
is($pos->{total}->get_text, '$0.00', 'cart reset');

button($pos->{win}, "Retail\nItem")->clicked;
button($pos->{win}, 'Card')->clicked;
pump();
ok(button($pos->{win}, 'Cancel card'), 'Card button becomes Cancel while charging');
button($pos->{win}, 'Clear')->clicked;
like($pos->{status}->get_text, qr/Cancel the card/, 'Clear refused during a charge');
wait_for(sub {@sold == 2});
is_deeply(\@sold, [3300, 1000], 'card approved and sale stored, screen never blocked');
is((grep {$_->{method} eq 'card'} @paid)[0]{card_via}, 'demo', 'payment records the card plug-in');
ok(button($pos->{win}, 'Card'), 'button restored');

# Cancel a charge in progress
button($pos->{win}, "Retail\nItem")->clicked;
button($pos->{win}, 'Card')->clicked;
button($pos->{win}, 'Cancel card')->clicked;
wait_for(sub {$pos->{status}->get_text =~ /canceled/});
like($pos->{status}->get_text, qr/^Card canceled/, 'cancel reported');
is(scalar @sold, 2, 'nothing sold');
button($pos->{win}, 'Clear')->clicked;

# Scanner: keystrokes then Enter, as a keyboard-wedge scanner sends them
package FakeKey {

    # Args: key name as GDK knows it
    sub new {bless {v => Gtk3::Gdk::keyval_from_name($_[1])}, $_[0]}

    # The keyval
    sub keyval {$_[0]{v}}
}
ok($pos->_key(FakeKey->new($_)),       "key $_ swallowed") for qw(1 1 1 1);
ok($pos->_key(FakeKey->new('Return')), 'Enter ends the code');
pump();
is($pos->{scanbar}->get_text, 'ADMIT   Pat', 'admit banner');
ok($pos->{scanbar}->get_style_context->has_class('scan-ok'), 'green');
$pos->_key(FakeKey->new($_)) for qw(2 2 2 2 Return);
like($pos->{scanbar}->get_text, qr/^ALREADY USED/, 'used banner');
ok($pos->{scanbar}->get_style_context->has_class('scan-bad'), 'red');
ok(!$pos->_key(FakeKey->new('Return')),                       'bare Enter is not a scan');
done_testing;
