{ config, pkgs, ...}:

{
	# for my i5-10400F
	hardware.cpu.intel.updateMicrocode = true;
	
	hardware.graphics.enable = true;

	hardware.enableRedistributableFirmware = true;

	services.xserver.videoDrivers = [ "nvidia" ];
	hardware.nvidia = {
		open = true;
		modesetting.enable = true;
	};
}
