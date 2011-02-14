//*****************
function  clearForms(form)
{
	var i;
	for (i=0; i<document.forms.length; i++)
	{
		document.forms[i].reset();
		
	}
}


//**********************
function confirm_block_nb_setup_session_info(form, nb_cs_num_onsetfiles_filter,nb_cs_num_datafiles_filter)
{
	
	nb_cs_save_setupsessioninfo.disabled="disabled";
	var flag="";

	document.getElementById('cbrain_task_params_nb_cs_DATA_FILES').value='';
	document.getElementById('cbrain_task_params_nb_cs_ONSET_FILES').value='';
	document.getElementById('nb_cs_BLOCK_LENGTHS').value='';
	document.getElementById('nb_cs_ONSETS').value='';
	document.getElementById('nb_cs_mRUN_RANK').value='';
	
	for (i=0; i< form.nb_cs_runs_input_type.length; i++)
	{
		if(form.nb_cs_runs_input_type[i].checked)
		{
			flag=form.nb_cs_runs_input_type[i].value;
		}
	}

	if(flag == "files")
	{
		//get values	
		nb_cs_update_rankDATA_FILES(nb_cs_num_onsetfiles_filter,'nb_cs_onsetrank','nb_cs_onsethrank','cbrain_task_params_nb_cs_ONSET_FILES');
		nb_cs_update_rankDATA_FILES(nb_cs_num_datafiles_filter,'nb_cs_runrank','nb_cs_runhrank','cbrain_task_params_nb_cs_DATA_FILES'); 
		// NEED TO CHECK if the num of datafiles same as number of onset files
		//nb_cs_order_blockmanual_input();
	}
	else if (flag == "manual")
	{
		
		nb_cs_update_DATA_FILES_manual(nb_cs_num_datafiles_filter,'nb_cs_run', 'cbrain_task_params_nb_cs_DATA_FILES','*' ); 
		nb_cs_update_RUN_RANK_manual(nb_cs_num_datafiles_filter,'nb_cs_mrunrank', 'nb_cs_mRUN_RANK','*');	
		nb_update_ONSETS_BLOCK_LENGTHS('div_nb_cs_conditions_name[]','nb_cs_run_lengths[]', 'nb_cs_BLOCK_LENGTHS');
		nb_update_ONSETS_BLOCK_LENGTHS('div_nb_cs_conditions_name[]','nb_cs_run_onsets[]', 'nb_cs_ONSETS');
		nb_cs_order_blockmanual_input();
		
	}

	nb_cs_generate_command(form, 'cbrain_task_params_nb_cs_commandline_chunk');
	return true;
	
}


//**********************
function confirm_ne_setup_session_info(form, ne_cs_num_onsetfiles_filter,ne_cs_num_datafiles_filter)
{
	
	ne_cs_save_setupsessioninfo.disabled="disabled";
	var flag="";

	document.getElementById('cbrain_task_params_ne_cs_DATA_FILES').value='';
	document.getElementById('cbrain_task_params_ne_cs_ONSET_FILES').value='';
	document.getElementById('ne_cs_BLOCK_LENGTHS').value='';
	document.getElementById('ne_cs_ONSETS').value='';
	document.getElementById('ne_cs_mRUN_RANK').value='';
	//alert(form.ne_cs_runs_input_type.length);
	
	for (i=0; i< form.ne_cs_runs_input_type.length; i++)
	{
		if(form.ne_cs_runs_input_type[i].checked)
		{
			flag=form.ne_cs_runs_input_type[i].value;
		}

	
	}
	//alert("77  " + flag);

	
	if(flag == "files")
	{
	//get values	
	nb_cs_update_rankDATA_FILES(ne_cs_num_onsetfiles_filter,'ne_cs_onsetrank','ne_cs_onsethrank','cbrain_task_params_ne_cs_ONSET_FILES');
	nb_cs_update_rankDATA_FILES(ne_cs_num_datafiles_filter,'ne_cs_runrank','ne_cs_runhrank','cbrain_task_params_ne_cs_DATA_FILES'); 
	// NEED TO CHECK if the num of datafiles same as number of onset files
	}
	else if (flag == "eventmanual")
	{
		nb_cs_update_RUN_RANK_manual(ne_cs_num_datafiles_filter,'ne_cs_merunrank', 'ne_cs_mRUN_RANK','*');
		//nb_cs_run_selected_status('nb_cs_run<%= i %>' , '<%= i %>', <%= nb_cs_num_datafiles_filter%>); 
		nb_cs_update_DATA_FILES_manual(ne_cs_num_datafiles_filter,'ne_cs_run', 'cbrain_task_params_ne_cs_DATA_FILES','*' ); 
		nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_run_onsets[]', 'ne_cs_ONSETS');
		
	
		//nb_cs_order_manual_input();
		ne_cs_order_eventmanual_input();
		
		//nb_cs_update_DATA_FILES('<%= ne_cs_num_files_filter %>','ne_cs_run<% i %>','cbrain_task_params_ne_cs_DATA_FILES',' ' );
		//ne_cs_run_selected_status('ne_cs_run<%= i %>' , '<%= i %>');
		
	
		
	}
	else if (flag == "blockmanual")
	{
		nb_cs_update_DATA_FILES_manual(ne_cs_num_datafiles_filter,'ne_cs_blockplsrun', 'cbrain_task_params_ne_cs_DATA_FILES','*' ); 
		nb_cs_update_RUN_RANK_manual(ne_cs_num_datafiles_filter,'ne_cs_mbrunrank', 'ne_cs_mRUN_RANK','*');	
		nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_blockplsrun_lengths[]', 'ne_cs_BLOCK_LENGTHS');
		nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_blockplsrun_onsets[]', 'ne_cs_ONSETS');
		ne_cs_order_blockmanual_input();
		//nb_cs_order_manual_input();
		//ne_cs_order_blockmanual_input();
	}

	ne_cs_generate_command(form, 'cbrain_task_params_ne_cs_commandline_chunk');
	return true;
	
}


//######################
// CREATE SESSION PROFILE NPAIRS BLOCK
//#####################3

function nb_cs_generate_command(form, outfield)
{
	nb_cs_commandline = '';
	nb_cs_file_basename = '';
	

	// validate
	SESSION_FILE_PREFIX=form.nb_cs_SESSION_FILE_PREFIX.value;
	DESCRIPTION = form.nb_cs_DESCRIPTION.value;
	BLOCK = true;
	CONDITION_INFO = form.nb_cs_CONDITION_INFO.value;
	ONSETS=form.nb_cs_ONSETS.value;
	BLOCK_LENGTHS=form.nb_cs_BLOCK_LENGTHS.value;
	
	
	if(!SESSION_FILE_PREFIX ==' ')
	{	nb_cs_commandline=nb_cs_commandline + '-BLOCK "true"' + ' -SESSION_FILE_PREFIX "' + SESSION_FILE_PREFIX + '"'; 
		nb_cs_file_basename = SESSION_FILE_PREFIX + '_NPAIRS_BfMRIsession.mat'; 
	}
	else{ alert('Please fill out the SESSION_FILE_PREFIX field.'); return form.ne_cs_SESSION_FILE_PREFIX.focus();}


	if(!DESCRIPTION ==' ')
	{nb_cs_commandline=nb_cs_commandline + ' -DESCRIPTION "' + DESCRIPTION + '"'; }

	if(!CONDITION_INFO ==' ')
	{nb_cs_commandline=nb_cs_commandline + ' -CONDITION_INFO ' + CONDITION_INFO ; }
	else{ alert('Please fill out the CONDITION_INFO.'); return form.nb_cs_CONDITION_INFO.focus();}

	
	if(!ONSETS ==' ')
	{nb_cs_commandline=nb_cs_commandline + ' -ONSETS ' + ONSETS; }

	if(!BLOCK_LENGTHS ==' ')
	{nb_cs_commandline=nb_cs_commandline + ' -BLOCK_LENGTHS ' +  BLOCK_LENGTHS; }
	
	
	// cbrain params
	var nb_cs_cbrain_params_commandline ;
	DATA_FILES=form.cbrain_task_params_nb_cs_DATA_FILES.value;
	nb_cs_cbrain_params_commandline = " -DATA_FILES_IDs  " + DATA_FILES
	ONSET_FILES=form.cbrain_task_params_nb_cs_ONSET_FILES.value;
	BRAIN_MASK_FILE=form.cbrain_task_params_nb_cs_BRAIN_MASK_FILE.value;
	
	
	BRAIN_MASK_FILE='';
	rbtn_nb_cs_BRAIN_MASK=form.cbrain_task_params_nb_cs_BRAIN_MASK_FILE;
	var cnt = -1;
	for(var i=cnt.length-1; i>-1; i--)
	{
		if (rbtn_nb_cs_BRAIN_MASK[i].checked) 
		{	cnt =i; i=-1;
		} 
	}
	if(cnt>-1)  
	{
		BRAIN_MASK_FILE=form.cbrain_task_params_nb_cs_BRAIN_MASK_FILE.value;
		nb_cs_cbrain_params_commandline = nb_cs_cbrain_params_commandline + "  -BRAIN_MASK_FILE_IDs  " + BRAIN_MASK_FILE;
		
	}			

	
	if(!ONSET_FILES==' ')
	{
		nb_cs_cbrain_params_commandline = nb_cs_cbrain_params_commandline + " -ONSET_FILES_IDs " + ONSET_FILES;	
	}
	
	
	


	form.cbrain_task_params_nb_cs_commandline_chunk.value=nb_cs_commandline;
	form.cbrain_task_params_nb_cs_FILE_BASENAME.value=nb_cs_file_basename;
	form.nb_cs_save_setupsessioninfo.disabled='disabled';
	
	alert("npairs_createSessionProfile  " + nb_cs_commandline + " " + nb_cs_cbrain_params_commandline);

	
}

//######################
// CREATE SESSION PROFILE NPAIRS EVENT
//#####################3

function ne_cs_generate_command(form, outfield)
{
	ne_cs_commandline = '';
	ne_cs_file_basename = '';
	ne_cd_datamat_basename = '';


	// validate
	SESSION_FILE_PREFIX=form.ne_cs_SESSION_FILE_PREFIX.value;
	DESCRIPTION = form.ne_cs_DESCRIPTION.value;
	DATAMAT_PREFIX = form.ne_cs_DATAMAT_PREFIX.value;
	BLOCK = form.ne_cs_BLOCK.value;
	// MERGE_DATA button
	CONDITION_INFO = form.ne_cs_CONDITION_INFO.value;
	ONSETS = form.ne_cs_ONSETS.value;	
	BLOCK_LENGTHS = form.ne_cs_BLOCK_LENGTHS.value;	
	

	if(!BLOCK ==' ')
	{ne_cs_commandline=ne_cs_commandline + ' -BLOCK ' + BLOCK; }

	if(!SESSION_FILE_PREFIX ==' ')
	{	ne_cs_commandline=ne_cs_commandline  +  ' -SESSION_FILE_PREFIX ' + SESSION_FILE_PREFIX; 
	
		if (BLOCK =='true') {
			ne_cs_file_basename = SESSION_FILE_PREFIX + '_BfMRIsession.mat'; 
		}
		else {
	
		ne_cs_file_basename = SESSION_FILE_PREFIX + '_fMRIsession.mat'; 
		}
	}
	else{ alert('Please fill out the SESSION_FILE_PREFIX field.'); return form.ne_cs_SESSION_FILE_PREFIX.focus();}

	if(!DATAMAT_PREFIX ==' ')
		{ne_cs_commandline=ne_cs_commandline + ' -DATAMAT_PREFIX ' + DATAMAT_PREFIX;
		ne_cd_datamat_basename = DATAMAT_PREFIX; 		}
		else{ alert('Please fill out the DATAMAT_PREFIX field.'); return form.ne_cs_DATAMAT_PREFIX.focus();}

	if(!DESCRIPTION ==' ')
	{ne_cs_commandline=ne_cs_commandline + ' -DESCRIPTION ' + DESCRIPTION; }


	// validate button
	btn=form.ne_cs_MERGE_DATA
	var cnt = -1;
	for(var i=btn.length-1; i>-1; i--)
		{if (btn[i].checked) {cnt =i; i=-1;} }
		
	if(cnt>-1)  ne_cs_commandline=ne_cs_commandline + ' -MERGE_DATA ' +  btn[cnt].value;


	if(!CONDITION_INFO ==' ')
	{ne_cs_commandline=ne_cs_commandline + ' -CONDITION_INFO ' + CONDITION_INFO; }
	else{ alert('Please fill out the CONDITION_INFO.'); return form.ne_cs_CONDITION_INFO.focus();}
	
	
	if(!ONSETS ==' ')
	{ne_cs_commandline=ne_cs_commandline + ' -ONSETS ' + ONSETS; }
	if(!BLOCK_LENGTHS ==' ')
	{ne_cs_commandline=ne_cs_commandline + ' -BLOCK_LENGTHS ' + BLOCK_LENGTHS; }


	form.cbrain_task_params_ne_cs_commandline_chunk.value=ne_cs_commandline;
	form.cbrain_task_params_ne_cs_FILE_BASENAME.value=ne_cs_file_basename;
	//alert(ne_cs_commandline);
	//#params[:ne_cs_commandline_chunk]
	//#params[:ne_cs_BRAIN_MASK_FILE]
	//#params[:ne_cs_DATA_FILES]
	//#params[:ne_cs_ONSET_FILES]
	//#params[:ne_cs_FILE_BASENAME]
	//#params[:ne_cs_ANALYSIS_TYPE]
	
	// cbrain params
	var ANALYSIS_TYPE;
	ANALYSIS_TYPE_field=form.cbrain_task_params_ne_cs_ANALYSIS_TYPE.value;
	
	if(ANALYSIS_TYPE='enpairs')
	{
		ANALYSIS_TYPE="Event Related NPairs_Analysis : npairs_createSessionProfile  ";
	}
	else if(ANALYSIS_TYPE=="epls")
	{
		ANALYSIS_TYPE="Event Related PLS_Analysis : pls_createSessionProfile  ";
	}
	else if(ANALYSIS_TYPE=="npls")
	{
		ANALYSIS_TYPE="Block PLS Analysis : pls_createSessionProfile  ";
	}
	
	var ne_cs_cbrain_params_commandline = ANALYSIS_TYPE;
	
	DATA_FILES=form.cbrain_task_params_ne_cs_DATA_FILES.value;
	ne_cs_cbrain_params_commandline = "  -DATA_FILES_IDs  " + DATA_FILES
	
	ONSET_FILES=form.cbrain_task_params_ne_cs_ONSET_FILES.value;
	
	
	
	BRAIN_MASK_FILE='';
	rbtn_ne_cs_BRAIN_MASK=form.cbrain_task_params_ne_cs_BRAIN_MASK_FILE;
	var cnt = -1;
	for(var i=cnt.length-1; i>-1; i--)
	{
		if (rbtn_ne_cs_BRAIN_MASK[i].checked) 
		{	cnt =i; i=-1;
		} 
	}
	if(cnt>-1)  
	{
		BRAIN_MASK_FILE=form.cbrain_task_params_ne_cs_BRAIN_MASK_FILE.value;
		ne_cs_cbrain_params_commandline = ne_cs_cbrain_params_commandline + "  -BRAIN_MASK_FILE_IDs  " + BRAIN_MASK_FILE;
		
	}			

	
	if(!ONSET_FILES==' ')
	{
		ne_cs_cbrain_params_commandline = ne_cs_cbrain_params_commandline + "  -ONSET_FILES_IDs " + ONSET_FILES;	
	}
	

	
	
	


	//--------------------------
	
	ne_cd_commandline = '';


	btn_memory=form.ne_cd_memory;
	var cnt = -1;
	for(var i=btn_memory.length-1; i>-1; i--)
		{if (btn_memory[i].checked) {cnt =i; i=-1;} }

	if(cnt>-1)  ne_cd_commandline=ne_cd_commandline + ' -' +  btn_memory[cnt].value;

	COORD_THRESH = form.ne_cd_coord_thresh.value;
	ne_cd_commandline=ne_cd_commandline + ' -COORD_THRESH ' + COORD_THRESH; 

	WINDOW_SIZE=form.ne_cd_window_size.value;
	ne_cd_commandline=ne_cd_commandline + ' -WINDOW_SIZE ' + WINDOW_SIZE; 

	btn_norm_mean_vol=form.ne_cd_norm_mean_vol;
	var cnt = -1;
	for(var i=btn_norm_mean_vol.length-1; i>-1; i--)
	{if (btn_norm_mean_vol[i].checked) {cnt =i; i=-1;} }
	if(cnt>-1)  ne_cd_commandline=ne_cd_commandline + ' -NORM_MEAN_VOL ' +  btn_norm_mean_vol[cnt].value;


	btn_norm_ref_scans=form.ne_cd_norm_ref_scans;
	var cnt = -1;
	for(var i=btn_norm_ref_scans.length-1; i>-1; i--)
	{if (btn_norm_ref_scans[i].checked) {cnt =i; i=-1;} }
	if(cnt>-1)  ne_cd_commandline=ne_cd_commandline + ' -NORM_REF_SCANS ' +  btn_norm_ref_scans[cnt].value;


	btn_single_subject=form.ne_cd_single_subject;
	var cnt = -1;
	for(var i=btn_single_subject.length-1; i>-1; i--)
	{if (btn_single_subject[i].checked) {cnt =i; i=-1;} }
	if(cnt>-1)  ne_cd_commandline=ne_cd_commandline + ' -SINGLE_SUBJECT ' +  btn_single_subject[cnt].value;

	SESSION_FILE = ne_cs_file_basename;
	ne_cd_commandline=ne_cd_commandline + ' -SESSION_FILE ' + SESSION_FILE;
	
	form.cbrain_task_params_ne_cd_commandline_chunk.value=ne_cd_commandline;
	form.cbrain_task_params_ne_cd_DATAMAT_BASENAME.value=ne_cd_datamat_basename;
	form.ne_cs_save_setupsessioninfo.disabled="disabled";

	
	//#params[:ne_cd_DATAMAT_BASENAME]
	var ne_cd_cbrain_params_commandline = "npairs_createDatamat -SESSION_FILE " + SESSION_FILE_PREFIX +".mat";
	alert("npairs_createSessionProfile  " + ne_cs_cbrain_params_commandline + " " + ne_cs_commandline + "\n" + ne_cd_cbrain_params_commandline + " " + ne_cd_commandline);
	return "";

}

//******************************
function n_sa_generate_command(form, outfield)
{
	
	var n_sa_commandline = '';
	var n_sa_cbrain_params_commandline = "npairs_setupAnalysis";
	var n_sa_file_basename = '';
	

	//*****************
	//****************
	//**** DESIGN
		n_sa_block='true';
		btn_block_sa=form.n_sa_BLOCK;
		var cnt = -1;
		for(var i=btn_block_sa.length-1; i>-1; i--)
		{if (btn_block_sa[i].checked) {cnt =i; i=-1;} }
		if(cnt>-1)  
		{n_sa_commandline=n_sa_commandline + ' -BLOCK ' +  btn_block_sa[cnt].value;
			n_sa_block=btn_block_sa[cnt].value;
		}			
	
	
	//*****************
	//****************
	//**** SESSION PROFILES   - cbrain task params
	
		SESSION_FILES1=form.cbrain_task_params_n_sa_SESSION_FILES1.value;
		SESSION_FILES2=form.cbrain_task_params_n_sa_SESSION_FILES2.value;
		if(SESSION_FILES1 != '' && SESSION_FILES2 !='')
		{n_sa_cbrain_params_commandline = n_sa_cbrain_params_commandline + " " + "-SESSION_FILES_IDs " + SESSION_FILES1 + " " + SESSION_FILES2 + " ";}
	
	
	//*****************
	//****************
	//**** DATA REDUCTION OPTIONS ***//
	//DO_INIT_EVD= works only for truefor the moment
		n_sa_commandline=n_sa_commandline + ' -DO_INIT_EVD true ';
	
	//EVD_FILE_PREFIX - cbrain task params
		EVD_FILE = form.cbrain_task_params_n_sa_EVD_FILE_PREFIX.value;
		if(EVD_FILE != '')
		{
		n_sa_cbrain_params_commandline = n_sa_cbrain_params_commandline + " -EVD_FILE_PREFIX_IDs " + EVD_FILE; 	
		}
	
	//DRF
		DRF=form.n_sa_DRF.value;
		if(!DRF ==''){n_sa_commandline=n_sa_commandline + ' -DRF  ' + DRF;}	
	
	
	//*****************
	//****************
	//*** RUN PCS followed by CVA
	//SINGLE
		//split cva
		PCS_SPLIT=form.n_sa_PCS_SPLIT.value;
		if(!PCS_SPLIT ==''){n_sa_commandline=n_sa_commandline + ' -PCS_SPLIT  ' + PCS_SPLIT;}	
		//full cva
		PCS_ALL_DATA=form.n_sa_PCS_ALL_DATA.value;
		if(!PCS_ALL_DATA ==''){n_sa_commandline=n_sa_commandline + ' -PCS_ALL_DATA  ' + PCS_ALL_DATA;}	
	
	// MULTIPLE (aalready concatenaed Range, Step, CVA)
		SET_PC_RANGE = form.n_sa_SET_PC_RANGE.value;
		if(!SET_PC_RANGE ==''){n_sa_commandline=n_sa_commandline + ' -SET_PC_RANGE  ' + SET_PC_RANGE;}	
	
	// CLASS SELECTION 
	
		CLASS_SELECTION = form.n_sa_CLASS_SELECTION.value;
		if(!CLASS_SELECTION ==' ')
			{ne_cs_commandline=n_sa_commandline  +  ' -CLASS_SELECTION ' + CLASS_SELECTION; }
		//else{ alert('Please fill out the CLASS_SELECTION field.'); return form.n_sa_CLASS_SELECTION.focus();}

	//normalize PC 
		btn_norm_pcs=form.n_sa_NORM_PCS;
		var cnt = -1;
		for(var i=btn_norm_pcs.length-1; i>-1; i--)
		{if (btn_norm_pcs[i].checked) {cnt =i; i=-1;} }
		if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -NORM_PCS ' +  btn_norm_pcs[cnt].value;	

	//*****************
	//****************
	//*** RESAMPLING OPTIONS
	//split_type --- works only for SESSION	
		//btn_split_type=form.n_sa_SPLIT_TYPE;
		//var cnt = -1;
		//for(var i=btn_split_type.length-1; i>-1; i--)
		//{if (btn_split_type[i].checked) {cnt =i; i=-1;} }
		//if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -SPLIT_TYPE ' +  btn_split_type[cnt].value;
		n_sa_commandline=n_sa_commandline + ' -SPLIT_TYPE SESSION' ;		
	// num of splits 
		NUM_SPLITS = form.n_sa_NUM_SPLITS.value;
		n_sa_commandline=n_sa_commandline + ' -NUM_SPLITS ' + NUM_SPLITS ;	
	//split partition manual	
		SPLIT_PARTITION= form.n_sa_SPLIT_PARTITION.value;
		if(!SPLIT_PARTITION ==''){n_sa_commandline=n_sa_commandline + ' -SPLIT_PARTITION  ' + SPLIT_PARTITION;}	

	//SPLITS_INFO_FILENAME split partion from file - cbrain_params
		
		SPLITS_INFO_FILENAME=form.cbrain_task_params_n_sa_SPLITS_INFO_FILENAME.value;
		if(!SPLITS_INFO_FILENAME ==''){
		n_sa_cbrain_params_commandline = n_sa_cbrain_params_commandline + " " + "-SPLITS_INFO_FILENAME_IDs " + SPLITS_INFO_FILENAME ;}
	//*****************
	//****************
	// *** NPAIRS ANALYSIS MODELLING
	//DO_MSR= works only for true for the moment
		n_sa_commandline=n_sa_commandline + ' -DO_MSR  true';
		//btn_do_msr=form.n_sa_DO_MSR;
		//var cnt = -1;
		//for(var i=btn_do_msr.length-1; i>-1; i--)
		//{if (btn_do_msr[i].checked) {cnt =i; i=-1;} }
		//if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -DO_MSR ' +  btn_do_msr[cnt].value;		

	//*****************
	//****************
	// ********** RESULTS
		btn_save_lots=form.n_sa_SAVE_LOTS;
		var cnt = -1;
		for(var i=btn_save_lots.length-1; i>-1; i--)
		{if (btn_save_lots[i].checked) {cnt =i; i=-1;} }
		if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -SAVE_LOTS ' +  btn_save_lots[cnt].value;	

		btn_save_splits=form.n_sa_SAVE_SPLITS;
		var cnt = -1;
		for(var i=btn_save_splits.length-1; i>-1; i--)
		{if (btn_save_splits[i].checked) {cnt =i; i=-1;} }
		if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -SAVE_SPLITS ' +  btn_save_splits[cnt].value;	

	
		RESULTS_FILE_PREFIX = form.n_sa_RESULTS_FILE_PREFIX.value;
		if(!RESULTS_FILE_PREFIX ==''){n_sa_commandline=n_sa_commandline + ' -RESULTS_FILE_PREFIX  ' + RESULTS_FILE_PREFIX;}	



		SETUP_FILE_PREFIX = form.n_sa_SETUP_FILE_PREFIX.value;
		if(!SETUP_FILE_PREFIX =='')
		{	n_sa_commandline=n_sa_commandline + ' -SETUP_FILE_PREFIX  ' + SETUP_FILE_PREFIX;
			alert(n_sa_block);
			if(n_sa_block=='true')
				{n_sa_file_basename = SETUP_FILE_PREFIX + '_NPAIRSAnalysisSetup.mat';}
			else
				{n_sa_file_basename = SETUP_FILE_PREFIX + '_NPAIRSAnalysisSetupER.mat';}
		}		
		form.cbrain_task_params_n_sa_commandline_chunk.value = n_sa_commandline;
		form.cbrain_task_params_n_sa_FILE_BASENAME.value = n_sa_file_basename;	


	
	
	//#params[:n_sa_SESSION_FILES1]
	//	#params[:n_sa_SESSION_FILES2]
	//	#params[:n_sa_EVD_FILE_PREFIX]
	//	#params[:n_sa_SPLITS_INFO_FILENAME]
	
	
	
	
	alert(n_sa_cbrain_params_commandline + n_sa_commandline);
	return "";

}
//************************************

function p_sa_generate_command(form, outfield)
{
	p_sa_commandline='';
	p_sa_file_basename = '';
	
	var p_sa_cbrain_params_commandline = "pls_setupAnalysis";
	
	
	btn_blockpls=form.p_sa_BLOCK;
	var cnt = -1;
	for(var i=btn_blockpls.length-1; i>-1; i--)
	{if (btn_blockpls[i].checked) {cnt =i; i=-1;} }
	if(cnt>-1)  p_sa_commandline=p_sa_commandline + ' -BLOCK ' +  btn_blockpls[cnt].value;



	btp_plstype=form.p_sa_PLSTYPE;
	var cnt2 = -1;
	for(var i=btp_plstype.length-1; i>-1; i--)
	{if (btp_plstype[i].checked) {cnt2 =i; i=-1;} }
	if(cnt2>-1)  p_sa_commandline=p_sa_commandline + ' -PLSTYPE ' +  btp_plstype[cnt2].value;



	CONDITION_SELECTION = form.p_sa_CONDITION_SELECTION.value;
	if(!CONDITION_SELECTION ==''){p_sa_commandline=p_sa_commandline + ' -CONDITION_SELECTION  ' + CONDITION_SELECTION;}

	NUM_PERMUTATIONS = form.p_sa_NUM_PERMUTATIONS.value;
	if(!NUM_PERMUTATIONS ==''){p_sa_commandline=p_sa_commandline + ' -NUM_PERMUTATIONS  ' + NUM_PERMUTATIONS;}

	NUM_BOOTSTRAPS = form.p_sa_NUM_BOOTSTRAPS.value;
	if(!NUM_BOOTSTRAPS ==''){p_sa_commandline=p_sa_commandline + ' -NUM_BOOTSTRAPS  ' + NUM_BOOTSTRAPS;}

	CONFIDENCE_LEVEL = form.p_sa_CONFIDENCE_LEVEL.value;
	if(!CONFIDENCE_LEVEL ==''){p_sa_commandline=p_sa_commandline + ' -CONFIDENCE_LEVEL  ' + CONFIDENCE_LEVEL;}

	SETUP_FILE_PREFIX = form.p_sa_SETUP_FILE_PREFIX.value;
	if(!SETUP_FILE_PREFIX ==''){
		p_sa_commandline=p_sa_commandline + ' -SETUP_FILE_PREFIX  ' + SETUP_FILE_PREFIX;
		if(btn_blockpls[cnt].value=='false'){
			p_sa_file_basename = SETUP_FILE_PREFIX + '_PLSAnalysisSetup.mat';}
		else{
			p_sa_file_basename = SETUP_FILE_PREFIX + '_PLSAnalysisSetup.mat';}	
	}

	RESULTS_FILE = form.p_sa_RESULTS_FILE.value;
	if(!RESULTS_FILE ==''){p_sa_commandline=p_sa_commandline + ' -RESULTS_FILE_PREFIX  ' + RESULTS_FILE;}
	
	/*
		#params[:p_sa_SESSION_FILES1]
		#params[:p_sa_SESSION_FILES2]
		#params[:p_sa_contrastdata]
		#params[:p_sa_behaviordata]
		#params[:p_sa_commandline_chunk]
		#params[:p_sa_FILE_BASENAME]	
	*/
	
	//**** SESSION PROFILES   - cbrain task params
	
	SESSION_FILES1=form.cbrain_task_params_p_sa_SESSION_FILES1.value;
	SESSION_FILES2=form.cbrain_task_params_p_sa_SESSION_FILES2.value;
	if(SESSION_FILES1 != '' && SESSION_FILES2 !='')
	{p_sa_cbrain_params_commandline = p_sa_cbrain_params_commandline + " " + "-SESSION_FILES_IDs " + SESSION_FILES1 + " " + SESSION_FILES2 + " ";}
	
	//contrast data & behavior data files
	CONTRAST_FILE_length= form.cbrain_task_params_p_sa_contrastdata.length;
	var CONTRAST_FILE;
	for(f=0; f<CONTRAST_FILE_length; f++)
	{
		if(form.cbrain_task_params_p_sa_contrastdata[f].checked == true)
		{
		CONTRAST_FILE= form.cbrain_task_params_p_sa_contrastdata[f].value;
		}
	}
	
	if(CONTRAST_FILE != '' )
	{p_sa_cbrain_params_commandline = p_sa_cbrain_params_commandline + " " + "-CONTRAST_FILE_IDs " + CONTRAST_FILE ;}
	
	BEHAVIOR_FILE_length= form.cbrain_task_params_p_sa_behaviordata.length;
	var BEHAVIOR_FILE;
	for(f=0; f<BEHAVIOR_FILE_length; f++)
	{
		if(form.cbrain_task_params_p_sa_behaviordata[f].checked == true)
		{
		BEHAVIOR_FILE= form.cbrain_task_params_p_sa_behaviordata[f].value;
		}
	}
	if(BEHAVIOR_FILE != '' )
	{p_sa_cbrain_params_commandline = p_sa_cbrain_params_commandline + " " + "-BEHAVIOR_FILE_IDs " + BEHAVIOR_FILE ;}
	
	alert(p_sa_cbrain_params_commandline + "" + p_sa_commandline);
	
	form.cbrain_task_params_p_sa_commandline_chunk.value = p_sa_commandline;	
	form.cbrain_task_params_p_sa_FILE_BASENAME.value = p_sa_file_basename;
	form.p_sa_save_setupsessioninfo.disabled=true;
}
//***************************
function nb_cs_add_row_conditions(tableID,field_name, outfield_name){
	
	tableID = 'div_nb_cs_conditions_table';

	field_name = 'div_nb_cs_conditions_name[]';
	outfield_name = 'nb_cs_command_CONDITION_INFO'; 
	
	document.getElementById('nb_cs_save_setupsessioninfo').disabled=false;
	
	
	if(!document.createElement) return;
	var table = document.getElementById(tableID);
	var rowCount = table.rows.length;
	var row = table.insertRow(rowCount);
	
	var cell1 = row.insertCell(0);
	var element1 = document.createElement('input');
	element1.type = 'checkbox';
	element1.name='nb_cs_conditions_cond_checkbox';
	cell1.appendChild(element1);
	
	
	var cell2 = row.insertCell(1);
	var element1 = document.createElement('input');
	element1.type = 'text';
	element1.name = field_name;
	element1.onchange = function (evt1){ nb_cs_update_CONDITION_INFO(); document.getElementById('nb_cs_save_setupsessioninfo').disabled=false;
	
	}
	cell2.appendChild(element1);	
	nb_cs_update_CONDITION_INFO();
	
	
	return element1;
}
//*******
function remove_wholetable(tableID)
{
	try {
	
	var table = document.getElementById(tableID);
	var rowCount = table.rows.length;
	
	for(var i=0; i<rowCount; i++)
	{
		var row = table.rows[i];
		var chkbox = row.cells[0].childNodes[0];

			table.deleteRow(i);
			rowCount--;
			i--;
	}
	
	}catch(e) {alert(e);}
	
}
//*************
function nb_cs_remove_row_conditions()
{
	document.getElementById('nb_cs_save_setupsessioninfo').disabled=false;
	for (i=0; (i<document.forms.length); i++)
	{
		remove_wholetable('nb_cs_run'+i+'_cond_onset_table');
		remove_wholetable('ne_cs_run'+i+'_cond_onset_table');
		remove_wholetable('ne_cs_blockplsrun'+i+'_cond_onset_table');
	}
	
	tableID = 'div_nb_cs_conditions_table';
	
	
	try {
	
	var table = document.getElementById(tableID);
	var rowCount = table.rows.length;
	
	for(var i=0; i<rowCount; i++)
	{
		var row = table.rows[i];
		var chkbox = row.cells[0].childNodes[0];
		if(null != chkbox && true == chkbox.checked)
		{
			table.deleteRow(i);
			rowCount--;
			i--;
		}
	}
	
	}catch(e) {alert(e);}
	nb_cs_update_CONDITION_INFO();
}
//**********************
function nb_cs_update_CONDITION_INFO()
{
	
	array_namecond = 'div_nb_cs_conditions_name[]';
	outfield = 'nb_cs_CONDITION_INFO';

	var x = document.getElementsByName(array_namecond);

	//alert(array_namecond);
	//alert(x[0].value);
	//div_np_cs_namecond', 'np_csp_CONDITION_INFO

	outfield_elem_value = '';

	for(j=0; j< x.length; j++)
	{

		if (x[j].value != '')
		{
			//alert(x[j].value);
			outfield_elem_value = outfield_elem_value  + '"' +  x[j].value + '" ';
		}


	}
	//alert(outfield_elem_value);
	str_outfield_elem_value = outfield_elem_value.toString();

	document.getElementById(outfield).value = str_outfield_elem_value.slice(0, str_outfield_elem_value.length - 1);
}

//*****************8

function nb_cs_update_DATA_FILES_manual(col_size, field_col,  out_field,  separator) 
{
	
	//alert("422 " + "--" + col_size +"--" + field_col +"--" +  out_field +"--" +  separator);
	var val_out_field = '';
	
	var gn,   elem; 
	
	for(w=0; w<col_size; w++)
	{ 
	 gn= field_col + w;
		
	 elem = document.getElementById(gn);
		
	  if(elem.checked == true)
	  {
		val_out_field =  val_out_field  + elem.value + separator ;
	 
	  }

	}

	document.getElementById(out_field).value ='';
	field_val=val_out_field.toString();
	field_val = field_val.replace(/\s/g,'');
	field_val = field_val.replace(/^\s+|\s+$/,'');
	field_val = field_val.replace(/^\*+|\*+$/,'');
	document.getElementById(out_field).value = field_val;
	
}

//****************
function nb_cs_update_RUN_RANK_manual(col_size, field_col,  out_field,  separator) 
{
	document.getElementById(out_field).value ='';
	
	var val_out_field = '';
	var arr = new Array();
	var gn,   elem; 
	
	for(w=0; w<col_size; w++)
	{ 
	 gn= field_col + w;
		
	 elem = document.getElementById(gn);
		if(elem.value >0)
		{
		arr[w] = elem.value;
		val_out_field =  val_out_field  + elem.value + separator ;
		}
	}
	//check if there are no duplicates in the array and also is incremental
	//to be done
	

	field_val=val_out_field.toString();
	field_val = field_val.replace(/\s/g,'');
	field_val = field_val.replace(/^\s+|\s+$/,'');
	field_val = field_val.replace(/^\*+|\*+$/,'');
	//alert("603 " + field_val);
	return document.getElementById(out_field).value = field_val;

}

//*****************
function nb_cs_order_blockmanual_input()
{
	//get the onset input

	onsets_array=nb_cs_ONSETS.value.split("*");
	count_onsets = onsets_array.length;
	//alert("497 " + count_onsets);
	//get block_lenth
	block_lengths_array=nb_cs_BLOCK_LENGTHS.value.split("*");
	count_block_lengths = block_lengths_array.length;
	//get datafiles
	datafiles_array = cbrain_task_params_nb_cs_DATA_FILES.value.split("*");
	count = datafiles_array.length;
	//get the rank
	rank_array = nb_cs_mRUN_RANK.value.split("*");
	count_rank = rank_array.length;
	
	//alert(count +"----"+ count_onsets +"----"+  count_block_lengths+"----"+  count_rank);
	
	// check if the above arrays have the same length
	if (count_onsets !=  count ||  count_block_lengths  != count  || count_rank != count  ) 
	{
		//alert("643 Runs,  onsets , block_lengths do not match");
		return false;
	}
	else
	{
		//reorder arrays based on the checkbox selected
		order_onsets_array = new Array();
		order_block_lengths_array = new Array();	
		order_datafiles_array = new Array();
		
		for (var o=0; o<count; o++)
		{
			i = rank_array[o];
			order_onsets_array[i]=  onsets_array[o];
			order_block_lengths_array[i] =  block_lengths_array[o];
			order_datafiles_array[i] = datafiles_array[o];
		
		}
	
		//for (var o=0; o<count-1; o++)
		//{
		//alert(order_onsets_array[o] + "**" + order_block_lengths_array[o]+ "**" +order_datafiles_array[o] );
		//}

		//update fields	
	
		nb_cs_ONSETS.value = order_onsets_array.join(" ");
		nb_cs_BLOCK_LENGTHS.value =  order_block_lengths_array.join(" ");
		cbrain_task_params_nb_cs_DATA_FILES.value = order_datafiles_array.join(" ");
	
	}
}





//*****************
function ne_cs_order_eventmanual_input()
{
	//get the onset input

	onsets_array=ne_cs_ONSETS.value.split("*");
	count_onsets = onsets_array.length;
	//get datafiles
	datafiles_array = cbrain_task_params_ne_cs_DATA_FILES.value.split("*");
	count = datafiles_array.length;
	//get the rank
	rank_array = ne_cs_mRUN_RANK.value.split("*");
	count_rank = rank_array.length;
	
	//alert("695" + count +"----"+ count_onsets +"----"+  "----"+  count_rank);
	
	// check if the above arrays have the same length
	if (count_onsets !=  count ||  count_rank != count  ) 
	{
		//alert("699 Runs,  onsets  do not match");
		return false;
	}
	else
	{
		//reorder arrays based on the checkbox selected
		order_onsets_array = new Array();
		order_datafiles_array = new Array();
		
		for (var o=0; o<count; o++)
		{
			i = rank_array[o]-1;
			order_onsets_array[i]=  onsets_array[o];
			order_datafiles_array[i] = datafiles_array[o];
		
		}
		//for (var o=0; o<count-1; o++)
		//{
		//alert(order_onsets_array[o] + "**" + "**" +order_datafiles_array[o] );
		//}

		//update fields	
	
		ne_cs_ONSETS.value = order_onsets_array.join(" ");
		cbrain_task_params_ne_cs_DATA_FILES.value = order_datafiles_array.join(" ");
	
	}
}

//*****************
function ne_cs_order_blockmanual_input()
{
	//get the onset input

	onsets_array=ne_cs_ONSETS.value.split("*");
	count_onsets = onsets_array.length;
	//get block_lenth
	block_lengths_array=ne_cs_BLOCK_LENGTHS.value.split("*");
	count_block_lengths = block_lengths_array.length;
	//get datafiles
	datafiles_array = cbrain_task_params_ne_cs_DATA_FILES.value.split("*");
	count = datafiles_array.length;
	//get the rank
	rank_array = ne_cs_mRUN_RANK.value.split("*");
	count_rank = rank_array.length;
	
	//alert(count +"----"+ count_onsets +"----"+  count_block_lengths+"----"+  count_rank);
	
	// check if the above arrays have the same length
	if (count_onsets !=  count ||  count_block_lengths  != count  || count_rank != count  ) 
	{
		//alert("643 Runs,  onsets , block_lengths do not match");
		return false;
	}
	else
	{
		//reorder arrays based on the checkbox selected
		order_onsets_array = new Array();
		order_block_lengths_array = new Array();	
		order_datafiles_array = new Array();
		
		for (var o=0; o<count; o++)
		{
			i = rank_array[o];
			order_onsets_array[i]=  onsets_array[o];
			order_block_lengths_array[i] =  block_lengths_array[o];
			order_datafiles_array[i] = datafiles_array[o];
		
		}
	
		//for (var o=0; o<count-1; o++)
		//{
		//alert(order_onsets_array[o] + "**" + order_block_lengths_array[o]+ "**" +order_datafiles_array[o] );
		//}

		//update fields	
	
		ne_cs_ONSETS.value = order_onsets_array.join(" ");
		ne_cs_BLOCK_LENGTHS.value =  order_block_lengths_array.join(" ");
		cbrain_task_params_ne_cs_DATA_FILES.value = order_datafiles_array.join(" ");
	
	}
}

	

//*****************8
function nb_cs_update_rankDATA_FILES(col_size, field_rfcol, field_hrfcol, out_field) 
{	
//	alert(col_size+"-----"+ field_rfcol+"-----"+ field_hrfcol+"-----"+ out_field+"-----"+ separator+"-----"+ radioselection);
	
	var val_out_field = '';
	var val_out_hfield = '';
	var rf, hrf, elem; 
	var rf_array = new Array();
	var hrf_array = new Array();
	var val_array = new Array();
	
	for(w=0; w<col_size; w++)
	{ 

		rf = field_rfcol + w;
		hrf = field_hrfcol + w;
		var elem_rf, elem_hrf;
		
		if(document.getElementById(rf).value)
		{
		elem_rf = document.getElementById(rf).value;
		elem_hrf = document.getElementById(hrf).value;
		}
		
		if(elem_rf>0 && elem_hrf>0)
		{	
	val_array[elem_rf]=elem_hrf;
	
		}
	}

	document.getElementById(out_field).value ='';

	var field_val = val_array.join(" ");
	field_val= val_array.join(" ");
	field_val = field_val.replace(/^\s+|\s+$/,'');
	document.getElementById(out_field).value = field_val;
}


//************************
function change_div_display(field_id)
{
	if(document.getElementById(field_id).style.display=='none')
		{document.getElementById(field_id).style.display='inline';}
	else
		{document.getElementById(field_id).style.display='none';}
}
//***********************
function nb_cs_run_selected_status(run_selected, i)
{
	
	status=document.getElementById(run_selected).checked;
	
	if(status.toString()=='true')
	{

		nb_cs_generate_onset_table(
			'div_nb_cs_run'+i+'_cond_onset',
			'nb_cs_run'+i+'_cond_onset_table',
			'nb_cs_run'+i+'_cond_name',
			'nb_cs_run_onsets[]' ,
			'nb_cs_run_lengths[]', 
			'div_nb_cs_conditions_name[]', 
			'nb_cs_ONSETS', 
			'nb_cs_BLOCK_LENGTHS', 
			'many'); 
	
	}
	else
	{
		remove_table('nb_cs_run'+i+'_cond_onset_table', 'nb_cs_ONSETS' ,'nb_cs_BLOCK_LENGTHS','div_nb_cs_run'+i+'_cond_onset' );
		nb_cs_mrunrank_field= "nb_cs_mrunrank"+i;
		document.getElementById(nb_cs_mrunrank_field).value='';
	}
}




//*******************************
		//nb_cs_generate_onset_table(
		//	'div_ne_cs_blockplsrun'+i+'_cond_onset',
		//	'ne_cs_blockplsrun'+i+'_cond_onset_table',
		//	'ne_cs_blockplsrun'+i+'_cond_name',
		//	'ne_cs_blockplsrun_onsets[]' ,
		//	'ne_cs_blockplsrun_lengths[]', 
		//	'div_ne_cs_conditions_name[]', 
		//	'ne_cs_ONSETS', 
		//	'ne_cs_BLOCK_LENGTHS', 
		//	'many'); 
function nb_cs_generate_onset_table(div_enable,tableID,field_name1, field_name2,field_name3, conditioname_fieldname, outfield_name1, outfield_name2, iterations)
{

	document.getElementById(div_enable).style.display='inline';
	

	condition_name='';
	var table = document.getElementById(tableID);
	

	var x = document.getElementsByName(conditioname_fieldname);


	if(!document.createElement) return;
	
	var rowCount ='';
	j = x.length;
	

	if(iterations=='one')
	{
		j = 0;
	}
	for( i=0; i < j;  i++)
	{
		var rowCount = table.rows.length;
		//alert(rowCount);

		if (x[i].value != '')
		{

			condition_name=x[i].value;
		}
		if (iterations=='one')
		{
			condition_name='';
		}
		

		var row = table.insertRow(rowCount);
	
		
	
		var cell1 = row.insertCell(0);
		var element1 = document.createElement('input');
		element1.type = 'text';
		element1.size=20;
		element1.name = field_name1;
		
		element1.value = condition_name ;
		element1.disabled = true;
		if (iterations =='one')
			{element1.disabled = false;}

			cell1.appendChild(element1);	
			var cell2 = row.insertCell(1);
			var element2 = document.createElement('input');
			element2.type = 'text';
			element2.name = field_name2;
			element2.size=40;
			
		cell2.appendChild(element2);
	
		var cell3 = row.insertCell(2);
		var element3 = document.createElement('input');
		element3.type = 'text';
		element3.name = field_name3;
		element3.size=40;
		cell3.appendChild(element3);
			
	}
	

}

//***********************
function nb_update_ONSETS_BLOCK_LENGTHS(array_conditions, array_infield, outfield)
{
	var x = document.getElementsByName(array_conditions);
	var y = document.getElementsByName(array_infield);
	
	var num_cond = x.length;
	var num_infield = y.length;
	z=num_cond;
	//alert('NUM cond' + num_cond);
	//alert('num inputonset' + num_infield);
	outfield_elem_value = '';

	for(j=0; j< num_infield ; j++)
	{
		
		//alert('LIne 333 : j is' + j + 'z' +z);
		if (y[j].value != '')
		{
			if (j!=z-1)
			{
			//alert(y[j].value);
			outfield_elem_value = outfield_elem_value  + y[j].value + ':';
			//alert('LIne 338 - not num of cond: j' + j);
			}else if (j == z-1)
			{
			outfield_elem_value = outfield_elem_value  + y[j].value + '*';
			//alert('LIne 400 - is num of cond: j' + j + outfield_elem_value);
			z=num_cond+j+1;
			//alert('LIne 349' + z);
			}
		}
		
	}

	//alert(outfield_elem_value.toString());
	
	field_val=outfield_elem_value.toString();
	field_val = field_val.replace(/,:/g,':');
	field_val = field_val.replace(/:,/g,':');
	field_val = field_val.replace(/\s/g,'');
	field_val = field_val.replace(/\*{2,}/g,'*');
	field_val = field_val.replace(/^\s+|\s+$/,'');
	field_val = field_val.replace(/^,+/,'');
	field_val = field_val.replace(/,+$/,'');
	field_val = field_val.replace(/^\*+|\*+$/,'');
	field_val = field_val.replace(/\*,/g,'*');
	document.getElementById(outfield).value = field_val;
	//document.getElementById(outfield).value = outfield_elem_value.toString();
	//alert(document.getElementById(outfield).value );
}


//**********************************
function ne_cs_add_row_conditions()
{

	tableID = 'div_ne_cs_conditions_table';
	field_name1 = 'div_ne_cs_conditions_name[]';
	field_name2 = 'div_ne_cs_conditions_rso[]';
	field_name3 = 'div_ne_cs_conditions_nrs[]';
	outfield_name = 'ne_cs_command_CONDITION_INFO'; 	
	document.getElementById('ne_cs_save_setupsessioninfo').disabled=false;
	

	if(!document.createElement) return;
		var table = document.getElementById(tableID);
		var rowCount = table.rows.length;
		var row = table.insertRow(rowCount);
	
		var cell1 = row.insertCell(0);
	
		var element1 = document.createElement('input');
		element1.type = 'checkbox';
		cell1.appendChild(element1);
	
	
	
		var cell2 = row.insertCell(1);
		var element2 = document.createElement('input');
		element2.type = 'text';
		element2.name = field_name1;
		cell2.appendChild(element2);
		element2.onchange=function (evt2)
		{ne_cs_update_CONDITION_INFO(); document.getElementById('ne_cs_save_setupsessioninfo').disabled=false;}
	
		var cell3 = row.insertCell(2);
		var element3 = document.createElement('input');
		element3.type = 'text';
		element3.name = field_name2;
		cell3.appendChild(element3);
		element3.onchange=function (evt3)
		{ne_cs_update_CONDITION_INFO(); document.getElementById('ne_cs_save_setupsessioninfo').disabled=false;}
	
		var cell4 = row.insertCell(3);
		var element4 = document.createElement('input');element4.type = 'text';
		element4.name = field_name3;
		element4.value=1;
		element4.disabled=true;
		cell4.appendChild(element4);
		element4.onchange= function (evt4)
		{ne_cs_update_CONDITION_INFO(); document.getElementById('ne_cs_save_setupsessioninfo').disabled=false;}
	
	
	
		element4.onmousedown= function (evt) {
		if(document.getElementById(button_enable).disabled = true)
		{
			document.getElementById(button_enable).disabled = false;
			document.getElementById(outfield_name).value='';
		}
	};
	
	ne_cs_update_CONDITION_INFO();
	
	return element4;
	
}


//**********************
function ne_cs_update_CONDITION_INFO()
{
	
	array_namecond = 'div_ne_cs_conditions_name[]';
	array_refscan= 'div_ne_cs_conditions_rso[]';
	array_noref= 'div_ne_cs_conditions_nrs[]';
	outfield = 'ne_cs_CONDITION_INFO';

	var x = document.getElementsByName(array_namecond);
	var y = document.getElementsByName(array_refscan);	
	var z = document.getElementsByName(array_noref);
	
	outfield_elem_value = '';

	for(j=0; j< x.length; j++)
	{

		if (x[j].value != '')
		{
			outfield_elem_value = outfield_elem_value  + x[j].value + ',' + y[j].value + ',' + z[j].value + ' ';
		}

	}
	str_outfield_elem_value = outfield_elem_value.toString();

	document.getElementById(outfield).value = str_outfield_elem_value.slice(0, str_outfield_elem_value.length - 1);
}


//*************
function ne_cs_remove_row_conditions()
{
	
	tableID = 'div_ne_cs_conditions_table';
	document.getElementById('ne_cs_save_setupsessioninfo').disabled=false;
	try {
	
	var table = document.getElementById(tableID);
	var rowCount = table.rows.length;
	
	for(var i=0; i<rowCount; i++)
	{
		var row = table.rows[i];
		var chkbox = row.cells[0].childNodes[0];
		if(null != chkbox && true == chkbox.checked)
		{
			table.deleteRow(i);
			rowCount--;
			i--;
		}
	}
	
	}catch(e) {alert(e);}
	
	ne_cs_update_CONDITION_INFO();

}


//***********************
function ne_cs_run_selected_status(run_selected, i)
{
	
	status=document.getElementById(run_selected).checked;
	
	if(status.toString()=="true")
	{	
		ne_cs_generate_onset_table(
			'div_ne_cs_run'+i+'_cond_onset',
			'ne_cs_run'+i+'_cond_onset_table',
			'ne_cs_run'+i+'_cond_name',
			'ne_cs_run_onsets[]' ,
			'div_ne_cs_conditions_name[]', 
			'ne_cs_ONSETS', 
			'many'
		); 
	}
	else
	{
		remove_table('ne_cs_run'+i+'_cond_onset_table', 'ne_cs_ONSETS' ,'ne_cs_ONSETS','div_ne_cs_run'+i+'_cond_onset' );
		ne_cs_mrunrank_field= "ne_cs_mrunrank"+i;
		document.getElementById(ne_cs_mrunrank_field).value='';
	}
}

//***********************
function ne_cs_blockplsrun_selected_status(run_selected, i)
{
	
	status=document.getElementById(run_selected).checked;
	//alert(status);
	
	if(status.toString()=='true')
	{	
		
		nb_cs_generate_onset_table(
			'div_ne_cs_blockplsrun'+i+'_cond_onset',
			'ne_cs_blockplsrun'+i+'_cond_onset_table',
			'ne_cs_blockplsrun'+i+'_cond_name',
			'ne_cs_blockplsrun_onsets[]' ,
			'ne_cs_blockplsrun_lengths[]', 
			'div_ne_cs_conditions_name[]', 
			'ne_cs_ONSETS', 
			'ne_cs_BLOCK_LENGTHS', 
			'many'); 
		
	}
	else
	{
			
		remove_table('ne_cs_blockplsrun'+i+'_cond_onset_table', 'ne_cs_ONSETS' ,'ne_cs_BLOCK_LENGTHS','div_ne_cs_blockplsrun'+i+'_cond_onset' );
		ne_cs_mrunrank_field= "ne_cs_mrunrank"+i;
		document.getElementById(ne_cs_mrunrank_field).value='';
	}
}

//######################
function ne_cs_generate_onset_table(div_enable, tableID,field_name1, field_name2, conditioname_fieldname,  outfield_name1,  iterations)
{
	document.getElementById(div_enable).style.display='inline';
	
	condition_name='';
	var table = document.getElementById(tableID);
	var x = document.getElementsByName(conditioname_fieldname);
	

	if(!document.createElement) return;
	
	var rowCount ='';
	j = x.length

	if(iterations=='one')
	{
		j = 0;
	}

	for( i=0; i < j;  i++)
	{
		var rowCount = table.rows.length;
		//alert(rowCount);
		if (x[i].value != '')
		{
			condition_name=x[i].value;
			
		}
		
		if (iterations=='one')
		{
			condition_name='';
		}
		//alert(condition_name);

		var row = table.insertRow(rowCount);
	
			
	
		var cell1 = row.insertCell(0);
		var element1 = document.createElement('input');
		element1.type = 'text';
		element1.size=20;
		element1.name = field_name1;
		element1.value = condition_name ;
		element1.disabled = true;
		if (iterations =='one')
		{	element1.disabled = false;
		}

		cell1.appendChild(element1);	
		var cell2 = row.insertCell(1);
		var element2 = document.createElement('input');
		element2.type = 'text';
		element2.name = field_name2;
		element2.size=40;
			
		//element2.onchange= function (evt3){nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_run_onsets[]', 'ne_cs_ONSETS');}
	
		cell2.appendChild(element2);
	
	}


}


//*****************************
function remove_table(tableID,  outfield_name1, outfield_name2,div_enable)
{
	document.getElementById(outfield_name1).value='';
	document.getElementById(outfield_name2).value='';
	try {
	
	var table = document.getElementById(tableID);
		
	var rowCount = table.rows.length;
	
	for(var i=0; i<rowCount; i++)
	{
		
			table.deleteRow(i);
			rowCount--;
			i--;
		
	}
	
	}catch(e) {alert(e);}
	
	document.getElementById(div_enable).style.display='none';
		
}


//######################
function n_ra_update_groupfiles_selection(field_col_length, field_col, field_out, formname) 
{	
	no_of_analysis=0;
	field_col_value='';	
	for (j=0; j<field_col_length ; j++)
		{
			checkboxname=field_col + j;
			if(document.getElementById(checkboxname).checked==true)
			{
				field_col_value=field_col_value + " " + document.getElementById(checkboxname).value;
				no_of_analysis=no_of_analysis+1;
			}
		}
	document.getElementById(field_out).value = field_col_value.toString();
		if(no_of_analysis > 1)
		{
			alert("There is " + no_of_analysis + " analysis set to run");
		}
		else
		{
			alert("There are " + no_of_analysis + " analysis set to run");
		}
}
//######################
function n_sa_update_rankgroupfiles_selection(col_size, rankfield_col, field_col, out_field, separator) 
{

	document.getElementById(out_field).value='';
	
	var gn,   elem; 
	rank_array = new Array();
	field_array = new Array();
	sorted_field_array = new Array();
		q=0;
	for(m=0; m<col_size; m++)
	{ 

		rankgn= rankfield_col + m;
		gn=field_col + m;
		rankelem = document.getElementById(rankgn);
		elem = document.getElementById(gn);
		

		if(rankelem.value )
		{
			rank_array[q] = rankelem.value ;
			field_array[q] = elem.value;
			q++;
			
		}
		
	}
	
	// sort the field array based on the rank array
	for (k=0; k<rank_array.length; k++)
	{
		i= rank_array[k]-1;
		sorted_field_array[k] =  field_array[i];
	}


	document.getElementById(out_field).value = sorted_field_array.join(",");	
	return;
}

//**********************************
function n_sa_update_pcrange(range, step, proportion,  outfield)
{
	document.getElementById(outfield).value = '';
	var x= document.getElementById(range);
	var y= document.getElementById(step);
	var z= document.getElementById(proportion);
	
	outfield_elem_value = x.value + ' ' + y.value + ' ' + z.value;
	str_outfield_elem_value = outfield_elem_value.toString();

	document.getElementById(outfield).value = str_outfield_elem_value;
}




