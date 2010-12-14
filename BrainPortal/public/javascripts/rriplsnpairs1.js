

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
	


form.cbrain_task_params_nb_cs_commandline_chunk.value=nb_cs_commandline;
form.cbrain_task_params_nb_cs_FILE_BASENAME.value=nb_cs_file_basename;
form.nb_cs_save_setupsessioninfo.disabled=true;

	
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
form.ne_cs_save_setupsessioninfo.disabled=true;
}

//******************************
function n_sa_generate_command(form, outfield)
{
	
n_sa_commandline = '';
n_sa_file_basename = '';
	
CLASS_SELECTION = form.n_sa_CLASS_SELECTION.value;
if(!CLASS_SELECTION ==' ')
	{ne_cs_commandline=n_sa_commandline  +  ' -CLASS_SELECTION ' + CLASS_SELECTION; }
else{ alert('Please fill out the CLASS_SELECTION field.'); return form.n_sa_CLASS_SELECTION.focus();}	
	
DRF=form.n_sa_DRF.value;
if(!DRF ==''){n_sa_commandline=n_sa_commandline + ' -DRF  ' + DRF}	
	
SET_PC_RANGE = form.n_sa_SET_PC_RANGE.value;
if(!SET_PC_RANGE ==''){n_sa_commandline=n_sa_commandline + ' -SET_PC_RANGE  ' + SET_PC_RANGE}	

PCS_SPLIT=form.n_sa_PCS_SPLIT.value;
if(!PCS_SPLIT ==''){n_sa_commandline=n_sa_commandline + ' -PCS_SPLIT  ' + PCS_SPLIT}	

PCS_ALL_DATA=form.n_sa_PCS_ALL_DATA.value;
if(!PCS_ALL_DATA ==''){n_sa_commandline=n_sa_commandline + ' -PCS_ALL_DATA  ' + PCS_ALL_DATA}	

btn_block_sa=form.n_sa_BLOCK;
var cnt = -1;
for(var i=btn_block_sa.length-1; i>-1; i--)
{if (btn_block_sa[i].checked) {cnt =i; i=-1;} }
if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -BLOCK ' +  btn_block_sa[cnt].value;	

btn_split_type=form.n_sa_SPLIT_TYPE;
var cnt = -1;
for(var i=btn_split_type.length-1; i>-1; i--)
{if (btn_split_type[i].checked) {cnt =i; i=-1;} }
if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -SPLIT_TYPE ' +  btn_split_type[cnt].value;	

SPLIT_PARTITION= form.n_sa_SPLIT_PARTITION.value;
if(!SPLIT_PARTITION ==''){n_sa_commandline=n_sa_commandline + ' -SPLIT_PARTITION  ' + SPLIT_PARTITION}	

btn_do_msr=form.n_sa_DO_MSR;
var cnt = -1;
for(var i=btn_do_msr.length-1; i>-1; i--)
{if (btn_do_msr[i].checked) {cnt =i; i=-1;} }
if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -DO_MSR ' +  btn_do_msr[cnt].value;	

btn_norm_pcs=form.n_sa_NORM_PCS;
var cnt = -1;
for(var i=btn_norm_pcs.length-1; i>-1; i--)
{if (btn_norm_pcs[i].checked) {cnt =i; i=-1;} }
if(cnt>-1)  n_sa_commandline=n_sa_commandline + ' -NORM_PCS ' +  btn_norm_pcs[cnt].value;	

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
	if(btn_block_sa[cnt].value=='false')
	{n_sa_file_basename = SETUP_FILE_PREFIX + '_NPAIRSAnalysisSetup.mat';}
	else
	{n_sa_file_basename = SETUP_FILE_PREFIX + '_NPAIRSAnalysisSetupER.mat';}
}	
form.cbrain_task_params_n_sa_commandline_chunk.value = n_sa_commandline;
form.cbrain_task_params_n_sa_FILE_BASENAME.value = n_sa_file_basename;	

form.n_sa_save_setupsessioninfo.disabled=true;

}
//************************************

function p_sa_generate_command(form, outfield)
{
p_sa_commandline='';
p_sa_file_basename = '';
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


form.cbrain_task_params_p_sa_commandline_chunk.value = p_sa_commandline;	
form.cbrain_task_params_p_sa_FILE_BASENAME.value = p_sa_file_basename;
form.p_sa_save_setupsessioninfo.disabled=true;
}
//***************************
function nb_cs_add_row_conditions(tableID,field_name, outfield_name){
	
tableID = 'div_nb_cs_conditions_table';

field_name = 'div_nb_cs_conditions_name[]';
outfield_name = 'nb_cs_command_CONDITION_INFO'; 

	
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
	element1.onchange = function (evt1){ nb_cs_update_CONDITION_INFO();}
	cell2.appendChild(element1);	
	nb_cs_update_CONDITION_INFO();
	return element1;
}
//*************
function nb_cs_remove_row_conditions()
{
	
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
function nb_cs_update_DATA_FILES(col_size, field_col, out_field, separator) 
{

	var val_out_field = '';
  var gn, elem; 
  
	
for(w=0; w<col_size; w++)
	{ 
		gn= field_col + w;
	  elem = document.getElementById(gn);
	  if(elem.checked == true)
	  {
		val_out_field =  val_out_field  + elem.value + separator ;
		
		
	  }
	}

	document.getElementById(out_field).value = val_out_field.toString();
	
	
	
	
}

//************************

//************************
function change_div_display(field_id)
{
		if(document.getElementById(field_id).style.display=='none')
		{document.getElementById(field_id).style.display='inline';}
			else
		{document.getElementById(field_id).style.display='none';}
			 end;
}
//***********************
function nb_cs_run_selected_status(run_selected, i)
{
	
	status=document.getElementById(run_selected).checked;
	alert(status);
	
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
			
			
			element2.onchange = function (evt3) {
				
				if(outfield_name1=='ne_cs_ONSETS')
				{document.getElementById('ne_cs_BLOCK').value=true;
					nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_blockplsrun_onsets[]', 'ne_cs_ONSETS');}
				
			
			
			else{
			nb_update_ONSETS_BLOCK_LENGTHS('div_nb_cs_conditions_name[]','nb_cs_run_onsets[]', 'nb_cs_ONSETS');}}
	
		//element3.value = 'el3val'
		cell2.appendChild(element2);
	
		var cell3 = row.insertCell(2);
		var element3 = document.createElement('input');
		element3.type = 'text';
		element3.name = field_name3;
		element3.size=40;
		//element4.value = 'el4val';
		cell3.appendChild(element3);
			
			element3.onchange = function (evt4) {
				
				if(outfield_name1=='ne_cs_ONSETS')
				{nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_blockplsrun_lengths[]', 'ne_cs_BLOCK_LENGTHS');}
				else
			{
			nb_update_ONSETS_BLOCK_LENGTHS('div_nb_cs_conditions_name[]','nb_cs_run_lengths[]', 'nb_cs_BLOCK_LENGTHS');}}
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
			outfield_elem_value = outfield_elem_value  + y[j].value + '  ';
			//alert('LIne 400 - is num of cond: j' + j + outfield_elem_value);
			z=num_cond+j+1;
			//alert('LIne 349' + z);
			}
		}
		
	}

	//alert(outfield_elem_value.toString());
	
	document.getElementById(outfield).value = outfield_elem_value.toString();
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
	{ne_cs_update_CONDITION_INFO();}
	
	var cell3 = row.insertCell(2);
	var element3 = document.createElement('input');
	element3.type = 'text';
	element3.name = field_name2;
	cell3.appendChild(element3);
	element3.onchange=function (evt3)
	{ne_cs_update_CONDITION_INFO();}
	
	var cell4 = row.insertCell(3);
	var element4 = document.createElement('input');element4.type = 'text';
	element4.name = field_name3;
	element4.value=1;
	element4.disabled=true;
	cell4.appendChild(element4);
	element4.onchange= function (evt4)
	{ne_cs_update_CONDITION_INFO();}
	
	
	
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
			'many'); 
	}
	else
	{
		
	remove_table('ne_cs_run'+i+'_cond_onset_table', 'ne_cs_ONSETS' ,'ne_cs_ONSETS','div_ne_cs_run'+i+'_cond_onset' );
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
			
			element2.onchange= function (evt3){nb_update_ONSETS_BLOCK_LENGTHS('div_ne_cs_conditions_name[]','ne_cs_run_onsets[]', 'ne_cs_ONSETS');}
	
	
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
function n_sa_update_onsetfiles_selection(col_size, field_col, out_field, separator) 
{

  var val_out_field = '';
  var val_datapath_field = '';
  var gn, elem; 
  for(j=0; j < col_size; j++)
	{ gn= field_col + j;
	
	  elem = document.getElementById(gn);
	
	  if(elem.checked == true)
	  {
		
		  val_out_field =  val_out_field  + elem.value + separator ;
		
	  }	
	}

	document.getElementById(out_field).value = val_out_field.toString();
	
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

document.getElementById(outfield).value = str_outfield_elem_value
}




