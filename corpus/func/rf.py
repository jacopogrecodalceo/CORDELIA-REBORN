from fractions import Fraction
from corpus.func import *

def main(args):
	input_items = args.items
	value = 1
	freq = 1
	main_opcode = 'randomh'

	if len(input_items) == 1:
		value = input_items[0]

	elif len(input_items) == 2:
		value = input_items[0]
		freq = input_items[1]

	packed = [-float(value), value, freq, 3]

	return f"{main_opcode}({', '.join(map(str, packed))})"