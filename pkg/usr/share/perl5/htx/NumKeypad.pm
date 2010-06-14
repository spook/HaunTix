#=============================================================================
#
# Numeric Keypad
#
#-----------------------------------------------------------------------------

package Tk::NumKeypad;
use vars qw/$VERSION/;
$VERSION = '1.0';

use Tk::widgets qw/Button/;
use base qw/Tk::Frame/;
use strict;
use warnings;

Construct Tk::Widget 'NumKeypad';

sub ClassInit {
    my ($class, $mw) = @_;
    $class->SUPER::ClassInit($mw);
}

sub Populate {
    my ($this, $args) = @_;
    $this->SUPER::Populate($args);

    # Keypad
    my $i = 0;
    foreach my $n (qw{7 8 9 4 5 6 1 2 3 . 0 C}) {
        my $btn = $this->Button(
            -text => $n,
            -command => sub {$this->padpress($n);},
            -state   => 'disabled', # start disabled
            )->grid(-row    => int($i / 3),
                    -column => $i % 3,
                    -sticky => 'nsew');
        $this->Advertise  ("KP$n"    => $btn);
        $this->ConfigSpecs('DEFAULT' => [$b]);
        $this->Delegates  ('DEFAULT' =>  $b );
        ++$i;
    }

#    $this->integer_mode($this->{_o}->{integer});
#    $this->lit;
    return $this;
}

# Switch to using a different entry widget
sub use_entry {
    my ($this, $e) = @_;
    $this->{_o}->{entry} = $e;
    return $this;
}

sub padpress {
    my ($this, $n) = @_;
    my $e = $this->{_o}->{entry};
    return if !$e;
    if ($e->selectionPresent) {
        $e->delete('sel.first','sel.last');
    }
    if ($n eq 'C') {
        return $e->delete(0,'end');
    }
    $e->insert('insert', $n)
}
