{
	arr Even4{4};
	arr Odd4{4};
	arr Enumerate8{8};
	arr Values8{8};
	scl i;

	Even4 = [1, 2, 3, 4];
	Even4 = Even4 * 2;
	Odd4 = Even4 - 1;
	Enumerate8 = Even4 # Odd4;
	$Enumerate8;
	Values8 = Enumerate8 * 10;
	~Enumerate8;
	print "Values": Values8;
	i = 0;
	loop !Enumerate8
	{
		if Enumerate8:i - 4 {
			print "", Values8:(Enumerate8:i - 1);
		}
		else {
			print "Mid Value": Enumerate8:i;
		}
		i = i + 1;
	}
}
