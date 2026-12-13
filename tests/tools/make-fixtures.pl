# EasyFood : fabrique tests/fixtures.lua (vraies infobulles WoW Forever) à partir des fichiers JSON de Wowhead.
#
# 1. Télécharger les infobulles (une par objet et par langue) dans un dossier, nommées <langue>-<id>.json :
#      https://nether.wowhead.com/forever/tooltip/item/<id>          -> en-<id>.json
#      https://nether.wowhead.com/forever/<fr|de|es|mx|pt|ru|ko|tw>/tooltip/item/<id> -> fr-<id>.json, ... (tw = chinois traditionnel)
#    (tests/tools/download-fixtures.ps1 le fait pour la liste ci-dessous)
# 2. perl tests/tools/make-fixtures.pl <dossier> tests/fixtures.lua
#
# Les lignes produites imitent l'infobulle du jeu : nom, niveau requis, ligne "Utiliser", prix de vente.
use strict; use warnings; use utf8;
binmode(STDOUT, ":utf8");

# Objets utilisés par les tests : id => sous-catégorie de consommable (GetItemInfo, 13e valeur)
# 1 potion, 5 nourriture & boisson, 7 bandage, 0 autre
our %ITEMS = (
  # nourritures à buff
  5527=>5, 6038=>5, 3728=>5, 1082=>5, 16971=>5, 13931=>5, 13928=>5, 13929=>5, 18254=>5, 21217=>5,
  12217=>5, 20452=>5, 12215=>5, 21023=>5, 17197=>5, 17198=>5, 13810=>5, 11950=>5,
  # nourritures simples (dont invoquées, et ration de champ de bataille)
  117=>5, 4599=>5, 8952=>5, 4540=>5, 2287=>5, 1113=>5, 8075=>5, 19060=>5, 19301=>5, 7228=>5,
  # boissons
  1179=>5, 1205=>5, 1645=>5, 8079=>5, 19318=>5, 13813=>5, 19300=>5,
  # potions
  118=>1, 858=>1, 929=>1, 1710=>1, 13446=>1, 2455=>1, 3385=>1, 6149=>1, 13444=>1, 18839=>1, 4596=>1,
  12190=>1, 20002=>1, 18253=>1, 2456=>1, 3823=>1, 5633=>1,
  # pierres de soins
  5512=>0, 5509=>0, 9421=>0,
  # bandages
  1251=>7, 6450=>7, 14530=>7, 19066=>7,
  # alcool
  2593=>5, 2894=>5, 17402=>5, 21114=>5,
  # divers
  11109=>0, 2633=>0,
);
our @LANGS = qw(fr en de es mx pt ru ko tw);
if (@ARGV && $ARGV[0] eq '--list') { print join(" ", sort { $a <=> $b } keys %ITEMS), "\n"; exit 0; }

my $dir = shift or die "usage: perl make-fixtures.pl <dossier des json> <fichier lua>\n";
my $outFile = shift or die "usage: perl make-fixtures.pl <dossier des json> <fichier lua>\n";
open(my $OUT, ">:raw:utf8", $outFile) or die "$outFile : $!\n";
select($OUT);

sub lua_str {
  my ($s) = @_;
  $s =~ s/\\/\\\\/g; $s =~ s/"/\\"/g; $s =~ s/\n/\\n/g;
  return "\"$s\"";
}

sub clean {
  my ($h) = @_;
  $h =~ s/<!--.*?-->//gs;
  $h =~ s/<br\s*\/?>/ /g;
  $h =~ s/<[^>]+>//g;
  $h =~ s/&nbsp;/\x{a0}/g; $h =~ s/&quot;/"/g; $h =~ s/&amp;/&/g; $h =~ s/&lt;/</g; $h =~ s/&gt;/>/g;
  $h =~ s/[ \t\r\n]+/ /g;
  $h =~ s/^ //; $h =~ s/ $//;
  return $h;
}

print "-- EasyFood : vraies infobulles WoW Forever (Wowhead), fabriquées par tests/tools/make-fixtures.pl.\n";
print "-- Ne pas modifier à la main : relancer le script.\n";
print "-- [langue] = { use = début de la ligne d'effet, items = { [id] = { name, sub, lines, spell } } }\n";
print "return {\n";
for my $lang (@LANGS) {
  my $use;
  my @out;
  for my $id (sort { $a <=> $b } keys %ITEMS) {
    my $f = "$dir/$lang-$id.json";
    next unless -f $f;
    open(my $fh, "<:raw", $f) or next; local $/; my $j = <$fh>; close $fh;
    my ($t) = $j =~ /"tooltip":"(.*)","spells"/s; next unless defined $t;
    $t =~ s/\\u([0-9a-fA-F]{4})/chr(hex($1))/ge; $t =~ s{\\"}{"}g; $t =~ s{\\/}{/}g;
    $t =~ s{\\[bf]}{}g; # caractères de contrôle échappés (ex. \b devant « 需要等級 » en chinois)
    utf8::decode($t);
    my ($name) = $t =~ /<b class="q\d">(.*?)<\/b>/s; next unless $name;
    $name = clean($name);
    my @lines = ($name);
    if ($t =~ /<td>([^<]*<!--rlvl-->[^<]*)/) { push @lines, clean($1); }
    my $spell;
    while ($t =~ /<span id="useText\d+"[^>]*>(.*?)<!--useText:\d+-->/gs) {
      my $u = clean($1);
      push @lines, $u;
      if (!defined $use && $u =~ /^([^:]+:)\s*/) { $use = $1; }
      (my $s = $u) =~ s/^[^:]+:\s*//;
      $spell = defined $spell ? "$spell $s" : $s;
    }
    if ($t =~ /<div class="whtt-sellprice">(.*?)<\/div>/s) { push @lines, clean($1); }
    push @out, sprintf("      [%d] = { name = %s, sub = %d, spell = %s,\n        lines = { %s } },\n",
      $id, lua_str($name), $ITEMS{$id}, defined $spell ? lua_str($spell) : "nil",
      join(", ", map { lua_str($_) } @lines));
  }
  next unless @out;
  print "  $lang = {\n    use = ", lua_str($use // "Use:"), ",\n    items = {\n", @out, "    },\n  },\n";
}
print "}\n";
