use strict;
use warnings;
use Test::More;
use lib 'lib';

BEGIN {
    plan skip_all => 'no DISPLAY (run under xvfb-run)'
        if !$ENV{DISPLAY};
}
use htx::pos;
use JSON::PP;

open my $fh, '<', 'share/demo/products.json' or die $!;
my $products = JSON::PP->new->decode(do {local $/; <$fh>});
my @sold;
#<<<
my $pos = htx::pos->new(
    products => $products,
    on_sale  => sub {push @sold, $_[0]->total; 'A-20261010-0001'},
    on_card  => sub {[1, 'test-ref', 'ok']},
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
is_deeply(\@sold, [3300, 1000], 'card sale stored');
done_testing;
