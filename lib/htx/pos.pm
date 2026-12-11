package htx::pos;
use strict;
use warnings;
use Gtk3 '-init';
use htx::cart;
use htx::log;

my $CSS = <<'CSS';
window          { background: #1e1e1e; color: #eeeeee; }
button          { font-size: 20px; font-weight: bold; min-height: 90px; border-radius: 8px; }
button.product  { color: #ffffff; background-image: none; }
button.tender   { background: #37474f; color: #ffffff; background-image: none; min-height: 70px; }
button.card     { background: #6a1b9a; }
button.clear    { background: #b71c1c; }
label.total     { font-size: 44px; font-weight: bold; color: #ffeb3b; }
label.status    { font-size: 18px; color: #90caf9; }
label.scan      { font-size: 30px; font-weight: bold; padding: 10px; border-radius: 8px; }
label.scan-ok   { background: #2e7d32; color: #ffffff; }
label.scan-bad  { background: #b71c1c; color: #ffffff; }
label.line      { font-size: 20px; font-family: monospace; }
button.cartline  { min-height: 40px; padding: 2px 8px; background: none; border: none; }
button.cartline label { color: #eeeeee; }
CSS

# Format integer cents as dollars
sub money {
    my ($c) = @_;
    my $neg = $c < 0 ? '-' : q{};
    $c = abs $c;
    return sprintf '%s$%d.%02d', $neg, int($c / 100), $c % 100;
}

# Build the main window
# Args: products (array of hashes), on_sale (callback given the settled cart),
#       on_card (callback given the amount due; returns [ok, ref, message]), fullscreen
sub new {
    my ($class, %a) = @_;
    my $self = bless {
        cart     => htx::cart->new,
        products => $a{products},
        on_sale  => $a{on_sale} || sub { },
        on_card  => $a{on_card} || sub {[0, undef, 'card reader not configured']},
        on_scan  => $a{on_scan} || sub {{result => 'unknown'}},
        keybuf   => q{},
    }, $class;

    my $css = Gtk3::CssProvider->new;
    $css->load_from_data($CSS);
    Gtk3::StyleContext::add_provider_for_screen(Gtk3::Gdk::Screen::get_default(), $css, 600);

    my $w = $self->{win} = Gtk3::Window->new('toplevel');
    $w->set_title('HTX POS');
    $w->set_default_size(1366, 768);
    $w->signal_connect(destroy         => sub {Gtk3::main_quit()});
    $w->signal_connect(key_press_event => sub {$self->_key($_[1])});
    $w->fullscreen if $a{fullscreen};

    my $top = Gtk3::Box->new('horizontal', 12);
    $top->set_border_width(12);
    $w->add($top);

    $top->pack_start($self->_product_grid, 1, 1, 0);
    $top->pack_start($self->_cart_panel,   0, 1, 0);
    $self->refresh;
    return $self;
}

# Product buttons, four across
sub _product_grid {
    my ($self) = @_;
    my $g = Gtk3::Grid->new;
    $g->set_row_spacing(10);
    $g->set_column_spacing(10);
    $g->set_column_homogeneous(1);
    my $i = 0;
    for my $p (@{$self->{products}}) {
        my $b = Gtk3::Button->new_with_label($p->{name} . "\n" . money($p->{price_cents}));
        $b->get_style_context->add_class('product');
        my $prov = Gtk3::CssProvider->new;
        $prov->load_from_data("button { background: $p->{color}; }")
            if $p->{color};
        $b->get_style_context->add_provider($prov, 700) if $p->{color};
        $b->signal_connect(clicked => sub {$self->{cart}->add($p); $self->refresh});
        $g->attach($b, $i % 4, int($i / 4), 1, 1);
        $i++;
    }
    return $g;
}

# Right-hand panel: lines, total, tenders
sub _cart_panel {
    my ($self) = @_;
    my $v = Gtk3::Box->new('vertical', 8);
    $v->set_size_request(480, -1);

    my $lines = $self->{lines} = Gtk3::Box->new('vertical', 2);
    my $sc    = Gtk3::ScrolledWindow->new;
    $sc->set_policy('never', 'automatic');
    $sc->add($lines);
    $v->pack_start($sc, 1, 1, 0);

    $self->{total} = Gtk3::Label->new;
    $self->{total}->get_style_context->add_class('total');
    $self->{total}->set_xalign(1);
    $v->pack_start($self->{total}, 0, 0, 0);

    $self->{scanbar} = Gtk3::Label->new(q{});
    $self->{scanbar}->get_style_context->add_class('scan');
    $self->{scanbar}->set_no_show_all(1);
    $v->pack_start($self->{scanbar}, 0, 0, 0);

    $self->{status} = Gtk3::Label->new(q{});
    $self->{status}->get_style_context->add_class('status');
    $v->pack_start($self->{status}, 0, 0, 0);

    my $cash = $self->{cash} = Gtk3::Grid->new;
    $cash->set_column_spacing(8);
    $cash->set_column_homogeneous(1);
    $v->pack_start($cash, 0, 0, 0);

    my $row = Gtk3::Box->new('horizontal', 8);
    $row->set_homogeneous(1);
    my $card = Gtk3::Button->new_with_label('Card');
    $card->get_style_context->add_class($_) for qw(tender card);
    $card->signal_connect(clicked => sub {$self->_card});
    my $clr = Gtk3::Button->new_with_label('Clear');
    $clr->get_style_context->add_class($_) for qw(tender clear);
    $clr->signal_connect(clicked => sub {$self->{cart}->clear; $self->_say(q{}); $self->refresh});
    $row->pack_start($_, 1, 1, 0) for $card, $clr;
    $v->pack_start($row, 0, 0, 0);
    return $v;
}

# Redraw lines, total and the quick-cash buttons from the cart
sub refresh {
    my ($self) = @_;
    my $c = $self->{cart};
    $_->destroy for $self->{lines}->get_children;
    my $i = 0;
    for my $l ($c->lines) {
        my $idx = $i++;
        my $b   = Gtk3::Button->new_with_label(
            sprintf '%2d  %-18s %9s',
            $l->{qty},
            $l->{name} =~ s/\n/ /gr,
            money($l->{ext_cents})
        );
        $b->get_child->get_style_context->add_class('line');
        $b->get_child->set_xalign(0);
        $b->get_style_context->add_class('cartline');
        $b->signal_connect(
            clicked =>
                sub {$self->{cart}->add({%$l, price_cents => $l->{unit_cents}}, -1); $self->refresh}
        );
        $self->{lines}->pack_start($b, 0, 0, 0);
    }
    $self->{total}
        ->set_text($c->count ? sprintf('%d items   %s', $c->count, money($c->due)) : money(0));
    $_->destroy for $self->{cash}->get_children;
    my $col = 0;
    for my $amt ($c->quick_cash) {
        my $b = Gtk3::Button->new_with_label(money($amt));
        $b->get_style_context->add_class('tender');
        $b->signal_connect(clicked => sub {$self->_cash($amt)});
        $self->{cash}->attach($b, $col++, 0, 1, 1);
    }
    $self->{lines}->show_all;
    $self->{cash}->show_all;
    return;
}

# Collect scanner keystrokes; Enter ends a code. Returns true to swallow the key.
sub _key {
    my ($self, $ev) = @_;
    my $name = Gtk3::Gdk::keyval_name($ev->keyval) // q{};
    if ($name eq 'Return' || $name eq 'KP_Enter') {
        my $code = $self->{keybuf};
        $self->{keybuf} = q{};
        return 0
            if length($code) < 4;
        $self->scanned($code);
        return 1;
    }
    my $ch = Gtk3::Gdk::keyval_to_unicode($ev->keyval);
    $self->{keybuf} .= chr $ch if $ch >= 32 && $ch < 127;
    return 1;
}

# Judge a scanned code and show the verdict in a big colored banner
sub scanned {
    my ($self, $code) = @_;
    my $v = $self->{on_scan}->($code);
    my $t = $v->{ticket} || {};
    #<<<
    my %say = (ok        => 'ADMIT',
               used      => 'ALREADY USED',
               void      => 'VOID TICKET',
               wrong_day => 'WRONG DAY',
               unknown   => 'NOT FOUND');
    #>>>
    my $msg = ($say{$v->{result}} // uc $v->{result})
        . join(q{}, map {$_ ? "   $_" : q{}} $t->{ticket_type}, $t->{holder});
    my $sc = $self->{scanbar}->get_style_context;
    $sc->remove_class($_) for qw(scan-ok scan-bad);
    $sc->add_class($v->{result} eq 'ok' ? 'scan-ok' : 'scan-bad');
    $self->{scanbar}->set_text($msg);
    $self->{scanbar}->show;
    htx::log->info('scan %s: %s', $code, $v->{result});
    return $v;
}

# Show a status line
sub _say {$_[0]{status}->set_text($_[1])}

# Take cash and finish if settled
sub _cash {
    my ($self, $amt) = @_;
    my $change = $self->{cart}->pay('cash', $amt);
    $self->_finish($change ? 'Change due ' . money($change) : 'Paid, exact cash');
    return;
}

# Run a card payment through the configured callback
sub _card {
    my ($self) = @_;
    my $due = $self->{cart}->due;
    return
        if $due <= 0;
    $self->_say('Card: waiting for terminal...');
    my ($ok, $ref, $msg) = @{$self->{on_card}->($due)};
    if (!$ok) {
        $self->_say("Card failed: $msg");
        return;
    }
    $self->{cart}->pay('card', $due, $ref);
    $self->_finish('Card approved');
    return;
}

# Hand a settled cart to the store, then reset for the next customer
sub _finish {
    my ($self, $msg) = @_;
    my $c = $self->{cart};
    return $self->refresh
        if !$c->settled;
    my $id = $self->{on_sale}->($c);
    htx::log->info('sale %s total %s', $id // '-', money($c->total));
    $self->_say($msg . ($id ? "   ($id)" : q{}));
    $c->clear;
    $self->refresh;
    return;
}

# Run the GTK main loop
sub run {
    my ($self) = @_;
    $self->{win}->show_all;
    Gtk3::main();
    return;
}

1;

__END__

=head1 NAME

htx::pos - the GTK3 point-of-sale screen

=head1 DESCRIPTION

A product grid on the left; on the right, the cart (tap a line to take one
off), the amount due, quick-cash buttons for exact and the next round bills,
and Card and Clear. All sale rules live in L<htx::cart>; this module only
draws and routes taps. Saving and card processing come in as callbacks, so
the screen runs with no database or terminal attached.

=cut
