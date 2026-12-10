import abjad
from decimal import Decimal
from corpus.qualities.color import *

def match(items: list) -> bool:
	if items[0] == 'ly':
		return True
	return False

@auto_config('color')
def main(args):
	items = args.quality.items[1:]

	pitches = []
	for item in items:
		pitch = abjad.NamedPitch(item.replace('.', ','))
		pitch += abjad.NumberedInterval(12)
		pitches.append(Decimal(pitch.hertz()))

	return pitches
