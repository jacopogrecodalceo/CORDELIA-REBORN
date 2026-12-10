from corpus.func import *

def main(args):
	items = args.items
	if len(items) == 2:
		amp = items[0]
		freq = items[1]
		values   = [amp, freq/2]
		waveform = 'giasine'
	elif len(items) == 3:
		amp = items[0]
		freq = items[1]
		values   = [amp, freq/2]
		waveform = items[2]
		if not waveform.isalpha():
			raise CorpusError(f'{__name__} {waveform} not a waveform')
	else:
		raise CorpusError(f'{__name__} error in parameters length')

	packed = values + [waveform]
	if len(packed) != 3:
		raise CorpusError(f'{__name__} {packed} not enough values')

	return f"oscil3:k({', '.join(packed)})"