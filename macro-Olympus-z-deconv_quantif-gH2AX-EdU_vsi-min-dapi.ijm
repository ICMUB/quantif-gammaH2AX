///////////////////////////// Entry of quantification features /////////////////////////////
Dialog.create("!!!Warning!!!");
Dialog.addMessage("Please, make sure : \n- There are no spaces in the folder or file name!\n- \"Bio-formats\", \"Adjustable Watershed\" and \"3D object counter\" plugins are installed!\n- 8-bit Images are calibrated (in µm)");
Dialog.show();

Dialog.create("!!!Before using macro!!!");
Dialog.addMessage("You have to set several parameters before using the macro:");
Dialog.addMessage("");
Dialog.addMessage("- z-sliced DAPI threshold (with Minimum),");//segmentation of nuclei with Minimum threshold
Dialog.addMessage("- gaussian blur for ROI selection with AVG z-projected DAPI,");//segmentation of nuclei with Yen threshold
Dialog.addMessage("- AVG z-projected DAPI threshold (with Yen) for ROI selection,");//segmentation of nuclei with Yen threshold
Dialog.addMessage("- AVG z-projected DAPI adjustable watershed to separate nuclei,");//Adjustable watershed is able to separate badly segmented nuclei
Dialog.addMessage("- min size of nucleus,");//minimal size of nucleus to analyze
Dialog.addMessage("- max size of nucleus,");//minimal size of nucleus to analyze
Dialog.addMessage("");
Dialog.addMessage("- gH2AX threshold (with Otsu),");//segmentation of gH2AX foci
Dialog.addMessage("- min size of gH2AX foci (in voxels),");//minimal size of nucleus to analyze
Dialog.addMessage("- max size of gH2AX foci (in voxels),");//minimal size of nucleus to analyze
Dialog.addMessage("");
Dialog.addMessage("- If you want to remove gH2AX background with debluring function, \nset a value (in µm) just a bit bigger than the size of gH2AX foci (µm)");//segmentation of gH2AX foci
Dialog.show();



///////// Background removal checkbox
Dialog.create("Background removal checkbox");
Dialog.addMessage("Do you want to remove background noise from gH2AX images? \n(This step will be done with 3D gaussian blur)");
Dialog.addCheckbox("Check the box if you want to do background removal:", false);
Dialog.addNumber("Value for background removal (in µm):", 0);
Dialog.show();

deblur=Dialog.getCheckbox();
d=Dialog.getNumber();



///////// Intensity determination checkbox
Dialog.create("Intensity checkbox");
Dialog.addMessage("Do you want to analyze click staining intensity?");
Dialog.addCheckbox("Check the box if you want to:", false);
Dialog.show();

Int=Dialog.getCheckbox();



///////// Selection of channel parameters
Dialog.create("Enter channels parameters");
Dialog.addNumber("DAPI channel number", 1);///value assignment for DAPI channel number
Dialog.addNumber("gH2AX channel number", 3);///value assignment for click channel number
if(Int){
	Dialog.addNumber("click channel number", 2);///value assignment for click channel number
}
Dialog.show();

Cdapi=Dialog.getNumber();///value assignment for DAPI channel number
CgH2AX=Dialog.getNumber();///value assignment for gH2AX channel number
if(Int){
	Cclick=Dialog.getNumber();///value assignment for click channel number
}



///////// Entry of quantification parameters 
Dialog.create("Enter quantification parameters");
Dialog.addNumber("max Threshold for z-DAPI (with min method)", 10);///value assignment for zts
Dialog.addNumber("gaussian blur AVG-DAPI", 5);///value assignment for gb
Dialog.addNumber("AVG-DAPI Yen threshold", 12);///value assignment for dts
Dialog.addNumber("AVG-DAPI watershed", 2);///value assignment for ws
Dialog.addNumber("nucleus min size (µm)", 30);///value assignment for click foci min size
Dialog.addNumber("nucleus max size (µm)", 400);///value assignment for click foci max size
Dialog.addNumber("gH2AX threshold", 10);///value assignment for gts
Dialog.addNumber("gH2AX foci min size (voxel)", 3);///value assignment for click foci min size
Dialog.addNumber("gH2AX foci max size (voxel)", 400);///value assignment for click foci max size
Dialog.show();

zts=Dialog.getNumber();///value for z-dapi
gb=Dialog.getNumber();///value for gaussian blur
dts=Dialog.getNumber();///value of DAPI threshold
ws=Dialog.getNumber();///value of DAPI watershed
nmin=Dialog.getNumber();///min size value nucleus
nmax=Dialog.getNumber();///max size value nucleus
gts=Dialog.getNumber();///value of gH2AX threshold
gmin=Dialog.getNumber();///min size value gH2AX foci
gmax=Dialog.getNumber();///max size value gH2AX foci




function sameParameters() { 
// allow to repeat over and over with same parameters

///////// Define directories
Dialog.create("Define directory to open images");
Dialog.addMessage("Choose directory to open images");
Dialog.show();
open_directory=getDirectory("Choose directory to open images");

Dialog.create("Define save directory");
Dialog.addMessage("Choose save directory");
Dialog.show();
save_directory=getDirectory("Choose save directory");


///////// Selection of images to process
name="name";
Dialog.create("Enter the name of images and the number of images to process");
Dialog.addMessage("Enter the name of images,");
Dialog.addString("without incremental numbers: ", name);//images from the same condition should have the same name 
Dialog.addMessage("the number of images to process,");
Dialog.addNumber("number: ", 2);//number of images with the same name
Dialog.show();

name= Dialog.getString();
i=Dialog.getNumber();



///////// Print of all parameters 
print("Name:", name);
print("Number of images analyzed:", i);
print("Channels of cells:", "Channel DAPI: "+Cdapi+", Channel gH2AX: "+CgH2AX);
if(Int){
print("Channels of cells:", "Channel click: "+Cclick);
}
print("DAPI minimum threshold:", zts);
print("gaussian blur for AVG-z-proj DAPI:", gb);
print("AVG-z-proj DAPI Triangle threshold:", dts);
print("AVG-z-proj DAPI adjustable watershed:", ws);
print("Size of nuclei (µm):", nmin+"-"+nmax);
print("gH2AX Yen threshold:", gts);
print("Size of foci (voxels):", gmin+"-"+gmax);


//Closing just in case...
if (isOpen("ROI Manager")) {
     selectWindow("ROI Manager");
     run("Close");
  }//close ROI Manager if open from previous session
if (isOpen("Results")) {
     selectWindow("Results");
     run("Close");
  }//close ROI Manager if open from previous session




///////////////////////////// Loop generation for quantification /////////////////////////////
for (k=1; k<=i; k++){
number=k;
img=name+number+".vsi";//image name and number
path_img=open_directory+img;//path to open images
path_DAPI_save=save_directory+name+"mask-DAPI_"+number+".TIF";//save path for quantified image of DAPI
path_gH2AX_save=save_directory+name+"gH2AX_"+number+".TIF";//save path for quantified image of DAPI

table=name+number+"_quantif";
Table.create(table);

///////// Renaming images
run("Bio-Formats Importer", "open="+path_img+" color_mode=Composite rois_import=[ROI manager] view=Hyperstack stack_order=XYCZT series_1");
rename(img);
Stack.setPosition(Cdapi,11,1);
run("Channels Tool...");
run("Brightness/Contrast...");
run("Enhance Contrast", "saturated=0.35");
beep();
    title = "You can select z-stacks without blurring";
    msg = "Keep in mind lowest and highest z-values in focal plane, \nafter clicking \"OK\" a new box to enter these values will appear.\n(You can open \"Channels tool\" to see only DAPI staining)";
    waitForUser(title, msg);
//Selection of slices
s=getSliceNumber();
Dialog.create("Enter z-min and z-max for this image");
Dialog.addNumber("z min", 1);
Dialog.addNumber("z max: ", s);
Dialog.show();
zmin=Dialog.getNumber();
zmax=Dialog.getNumber();

print("lowest z for img #"+number+":", zmin);
print("highest z for img #"+number+":", zmax);


///////// Splitting of channel in between determined slices
selectImage(img);
run("Duplicate...", "title=DAPI_"+number+".TIF duplicate channels="+Cdapi+"");
selectImage(img);
run("Duplicate...", "title=gH2AX_"+number+".TIF duplicate channels="+CgH2AX+"");
if(Int){
	selectImage(img);
	run("Duplicate...", "title=click_"+number+".TIF duplicate channels="+Cclick+"");
}
selectImage(img);
close(img);


///////// Thresholding of nuclei with DAPI image
selectWindow("DAPI_"+number+".TIF");
run("Duplicate...", "title=z-proj-DAPI_"+number+".TIF duplicate range="+zmin+"-"+zmax);
run("Gaussian Blur...", "sigma="+gb+" stack");
resetMinAndMax;
run("Z Project...", "projection=[Average Intensity]");
run("Smooth");

	
	///Thresholding and converting to mask
	setAutoThreshold("Yen dark");
	setThreshold(dts, 255);
	setOption("BlackBackground", false);
	run("Convert to Mask");
	run("Fill Holes");
	run("Adjustable Watershed", "tolerance="+ws);
	run("Analyze Particles...", "size="+nmin+"-"+nmax+" show=Masks exclude");
	selectImage("Mask of AVG_z-proj-DAPI_"+number+".TIF");
	run("Dilate");
	run("Close-");
	run("Fill Holes");
	run("Adjustable Watershed", "tolerance="+ws);
	run("Analyze Particles...", "size="+nmin+"-"+nmax+" show=Nothing clear add");
	
		///Closing images
		selectWindow("Mask of AVG_z-proj-DAPI_"+number+".TIF");
		rename("Mask-z-proj-DAPI_"+number+".TIF");
		selectWindow("AVG_z-proj-DAPI_"+number+".TIF");
		close();
		selectWindow("z-proj-DAPI_"+number+".TIF");
		close();
	
		// Save of ROI determination images	
		selectWindow("Mask-z-proj-DAPI_"+number+".TIF");
		saveAs("Tiff", save_directory+name+"DAPI-zproj_"+number+".tif");
		close();


///////// Thresholding of gH2AX foci
selectWindow("gH2AX_"+number+".TIF");
if(deblur){
	run("Duplicate...", "title=blurred-gH2AX_"+number+".TIF duplicate");
	run("Gaussian Blur 3D...", "x="+d+" y="+d+" z="+d);
	imageCalculator("Subtract stack", "gH2AX_"+number+".TIF","blurred-gH2AX_"+number+".TIF");
	close("blurred-gH2AX_"+number+".TIF");
}
selectWindow("gH2AX_"+number+".TIF");
run("Duplicate...", "title=ts-gH2AX_"+number+".TIF duplicate");
setAutoThreshold("Otsu dark");
setOption("BlackBackground", false);//detection of coloured element over a dark background
setThreshold(gts, 255);//gts is value determined to select gH2AX signal
run("Convert to Mask", "method=Otsu background=Dark");


///////// Loop to quantify number of gH2AX foci per nucleus
setBatchMode(true);
	for(c=0;c<roiManager("count");c++){
		//DAPI images duplication
		selectWindow("DAPI_"+number+".TIF");
		roiManager("Select",c);//selection of nucleus from ROI manager
		run("Duplicate...", "title=DAPI_"+c+1+"/"+number+" duplicate range=stack");//duplication of ROI and renaming for quantification of nuclear gH2AX foci
		run("Duplicate...", "title=Int-DAPI_"+c+1+"/"+number+" duplicate range=stack");//duplication of ROI and renaming for quantification of nuclear gH2AX foci
		
		//Thresholding DAPI
		selectWindow("DAPI_"+c+1+"/"+number);
		setForegroundColor(255, 255, 255);//white
		setBackgroundColor(0, 0, 0);//black
		run("Clear Outside", "stack");//clear outside the ROI
		setSlice(1);
		run("Smooth", "stack");
		setAutoThreshold("Minimum dark");
		getThreshold(lower, upper);
		if (lower>=3*zts) {
		setOption("BlackBackground", false);//detection of coloured element over a dark background
		setThreshold(zts, 255);//gts is value determined to select gH2AX signal
		}
		run("Convert to Mask", "method=Minimum background=Dark");
		run("Dilate", "stack");
		run("Close-", "stack");
		run("Fill Holes", "stack");

		
		//Quantification of DAPI Intensity
		run("Clear Results");
		run("3D OC Options", "volume integrated_density mean_gray_value dots_size=5 font_size=10 redirect_to=Int-DAPI_"+c+1+"/"+number+"");
		selectWindow("DAPI_"+c+1+"/"+number);
		run("3D Objects Counter", "threshold=0 slice=1 min.="+2*nmax+" max.=1000000 objects statistics");
		selectWindow("Results");
		if(nResults>1){
			run("Summarize");
		}
		selectWindow("Results");
		dn=nResults();
			//Getting mean and sd results
			if(dn==0){
				d=dn;
				meandFI="0";
				meandVol="0";
				sddFI="0";
    			sddVol="0";
			}//end of loop for results n=0
			if(dn==1){
				d=dn;
				meandFI=getResult("IntDen", 0);
				meandVol=getResult("Volume (micron^3)", 0);
				sddFI="0";
    			sddVol="0";
			}//end of loop for results n=1
			if(dn>1) {
			for(j=0; j<dn; j++) {
    		Label=getResultString("Label", j);
    			if(Label=="Mean"){
    			meandFI=getResult("IntDen", j);
    			meandVol=getResult("Volume (micron^3)", j);
    			}//end of loop for mean results
    			if(Label=="SD"){
    			sddFI=getResult("IntDen", j);
    			sddVol=getResult("Volume (micron^3)", j);
    			}//end of loop for sd results
    			}//end of loop to get results
    		d=dn-4;
			}//end of loop for n results
	
	//Update table with DAPI results
	Table.set("img", c, number, table);
	Table.set("cell", c, c+1, table);
	Table.set("number of nuclei", c, d, table);
	Table.set("mean volume nuclei (um^3)", c, meandVol, table);
	Table.set("sd volume nuclei (um^3)", c, sddVol, table);
	Table.set("IntDen DAPI", c, meandFI, table);
	Table.set("sd IntDen DAPI", c, sddFI, table);
	Table.update(table);
	
		selectWindow("Results");
		run("Clear Results");
		close("Objects map of DAPI_"+c+1+"/"+number+" redirect to Int-DAPI_"+c+1+"/"+number);
		close("Int-DAPI_"+c+1+"/"+number);
		
		//Quantification of click Intensity
		if(Int){
		selectWindow("click_"+number+".TIF");
		roiManager("Select",c);//selection of nucleus from ROI manager
		run("Duplicate...", "title=click_"+c+1+"/"+number+" duplicate range=stack");//duplication of ROI and renaming for quantification of nuclear gH2AX foci

		run("Clear Results");
		run("3D OC Options", "volume integrated_density mean_gray_value dots_size=5 font_size=10 redirect_to=click_"+c+1+"/"+number+"");
		selectWindow("DAPI_"+c+1+"/"+number);
		run("3D Objects Counter", "threshold=0 slice=1 min.="+2*nmax+" max.=1000000 objects statistics");
		selectWindow("Results");
		if(nResults>1){
			run("Summarize");
		}
		selectWindow("Results");
		cn=nResults();
			//Getting mean and sd results
			if(cn==0){
				meancFI="0";
				sdcFI="0";
				}//end of loop for results n=1
			if(cn==1){
				meancFI=getResult("Mean", 0);
				sdcFI="0";
				}//end of loop for results n=1
			if(cn>1) {
			for(l=0; l<cn; l++) {
    		Label=getResultString("Label", l);
    			if(Label=="Mean"){
    			meancFI=getResult("Mean", l);
    			}//end of loop for mean results
    			if(Label=="SD"){
    			sdcFI=getResult("Mean", l);
    			}//end of loop for sd results
    			}//end of loop to get results
			}//end of loop for n results
		
		//Update table with click results
		Table.set("mean FI click", c, meancFI, table);
		Table.set("sd FI click", c, sdcFI, table);
		Table.update(table);
		
		selectWindow("Results");
		run("Clear Results");
		close("Objects map of DAPI_"+c+1+"/"+number+" redirect to click_"+c+1+"/"+number);
		close("click_"+c+1+"/"+number);
		}
		
		
		//Quantification of  foci and intensity of gH2AX staining
		selectWindow("gH2AX_"+number+".TIF");
		roiManager("Select",c);//selection of nucleus from ROI manager
		run("Duplicate...", "title=Int-gH2AX_"+c+1+"/"+number+" duplicate range=stack");//duplication of ROI and renaming for quantification of nuclear gH2AX foci
		selectWindow("ts-gH2AX_"+number+".TIF");
		roiManager("Select",c);//selection of nucleus from ROI manager
		run("Duplicate...", "title=ts-gH2AX_"+c+1+"/"+number+" duplicate range=stack");//duplication of ROI and renaming for quantification of nuclear gH2AX foci
		
		//Thresholding DAPI
		selectWindow("ts-gH2AX_"+c+1+"/"+number);
		setForegroundColor(0, 0, 0);//black
		setBackgroundColor(255, 255, 255);//white
		run("Clear Outside", "stack");//clear outside the ROI
		imageCalculator("AND stack", "ts-gH2AX_"+c+1+"/"+number+"","DAPI_"+c+1+"/"+number+"");

		//Quantification of gH2AX Intensity and foci
		run("Clear Results");
		run("3D OC Options", "volume integrated_density mean_gray_value dots_size=5 font_size=10 redirect_to=Int-gH2AX_"+c+1+"/"+number+"");
		selectWindow("ts-gH2AX_"+c+1+"/"+number);
		run("3D Objects Counter", "threshold=0 slice=1 min.="+gmin+" max.="+gmax+" objects statistics");
		selectWindow("Results");
		if(nResults>1){
			run("Summarize");
		}
		selectWindow("Results");
		n=nResults();
			//Getting mean and sd results
			if(n==0){
				meanFI="0";
				meanVol="0";
				sdFI="0";
    			sdVol="0";
    			g=n;
			}//end of loop for results n=1
			if(n==1){
				meanFI=getResult("Mean", 0);
				meanVol=getResult("Volume (micron^3)", 0);
				sdFI="0";
    			sdVol="0";
    			g=n;
			}//end of loop for results n=1
			if(n>1) {
			for(m=0; m<n; m++) {
    		Label=getResultString("Label", m);
    			if(Label=="Mean"){
    			meanFI=getResult("Mean", m);
    			meanVol=getResult("Volume (micron^3)", m);
    			}//end of loop for mean results
    			if(Label=="SD"){
    			sdFI=getResult("Mean", m);
    			sdVol=getResult("Volume (micron^3)", m);
    			}//end of loop for sd results
    			}//end of loop to get results
    			g=n-4;
			}//end of loop for n results
		run("Clear Results");
		close("Objects map of ts-gH2AX_"+c+1+"/"+number+" redirect to Int-gH2AX_"+c+1+"/"+number);
		close("Int-gH2AX_"+c+1+"/"+number);
		close("ts-gH2AX_"+c+1+"/"+number);
		close("DAPI_"+c+1+"/"+number+"");
	
	//Update table with gH2AX results
	Table.set("number of gH2AX foci", c, g, table);
	Table.set("mean volume foci (um^3)", c, meanVol, table);
	Table.set("sd volume foci (um^3)", c, sdVol, table);
	Table.set("mean FI gH2AX foci", c, meanFI, table);
	Table.set("sd FI gH2AX foci", c, sdFI, table);
	Table.update(table);
	}


///////// Save of images and results gH2AX foci and colocalized foci per images
//Save and close gH2AX images
selectWindow("ts-gH2AX_"+number+".TIF");
saveAs("Tiff", path_gH2AX_save);
close(name+"gH2AX_"+number+".TIF");
if (Int){
	selectWindow("click_"+number+".TIF");
	close();
}
selectWindow("gH2AX_"+number+".TIF");
close();
selectWindow("DAPI_"+number+".TIF");
close();

selectWindow(table);
saveAs("results", save_directory+table+".csv");
run("Clear Results");
run("Close");

setBatchMode(false);
}



///////////////////////////// Save all quantification /////////////////////////////
selectWindow("Log");
saveAs("text",save_directory+"recap-of_"+name+".txt");//Save all types of quantification for all images
run("Clear Results");
run("Close");
close("*");
}


sameParameters();


///////////////////////////// Message box for macro restarting /////////////////////////////
messa= getBoolean("Do you have other images to analyze?");
Dialog.addMessage("!!!Macro should be save in macro file from ImageJ!!!");
if (messa==1){
//run function
sameParameters();
}
else if (messa==0) {
exit;
}





