*! version 1.4.1 23dec2026
program define sqldta, rclass
	version 16

	* sqldta settings [, server(name)] shows the settings and where each comes
	* from, and tries each connection template on the server
	gettoken first : 0, parse(" ,")
	if `"`first'"' == "settings" {
		gettoken first 0 : 0, parse(" ,")
		syntax [, SERver(string)]
		_sqldta_settings, server(`"`server'"') connect display
		return add
		exit
	}

	* The if qualifier is split off by Mata rather than by syntax [if],
	* because syntax checks the variables of an if expression against the
	* data in memory, and here they are columns on the server
	local ifexp
	gettoken first : 0
	if `"`first'"' == "if" {
		* Mata functions defined in an ado-file are private to it, so mata
		* which cannot see them; calling one is the test that they exist
		capture mata: _sqldta_present()
		if _rc {
			display as error "sqldta: its Mata functions are not in memory, which happens after clear mata;"
			display as error "type discard and run the command again"
			exit 3499
		}
		mata: _sqldta_splitif()
	}

	syntax , DATABase(string) DATASet(string) [ SERver(string) FRAme(string) ///
		CLEAR LOWercase noDECformat LABELS(string) ///
		SQLRand(numlist >0 max=1 integer) SQLSelect(string) SQLWhere(string) ///
		LABELTable(string) UNIcode(string) ]

	* Settings: the option if given, else the global of the setting, else the
	* line of the settings file sqldta_site.cfg, else the built-in default.
	* _sqldta_settings also chooses the connection to the server, which
	* _sqldta_odbc then uses for each query.
	_sqldta_settings, server(`"`server'"') database(`"`database'"') connect
	local settings `"`r(file)'"'
	local server `"`r(server)'"'
	local defschema `"`r(dataschema)'"'
	local deflabel `"`r(labeltable)'"'
	local fallback `"`r(labelfallback)'"'
	local dttextset `"`r(dttext)'"'
	if `"`server'"' == "" {
		display as error "server() is required because no server is set in SQLDTA_SERVERS, as a global"
		display as error "  or in a settings file sqldta_site.cfg"
		exit 198
	}

	* dataset() and labeltable() take table or schema.table. A table named
	* without a schema is in SQLDTA_DATASCHEMA, or dbo; a label table named
	* without one is in the schema of the default label table.
	if `"`defschema'"' == "" local defschema dbo
	_sqldta_split `"`dataset'"' `"`defschema'"' "dataset()"
	local dataschema `"`r(schema)'"'
	local dataset `"`r(table)'"'

	if `"`deflabel'"' == "" local deflabel ref.DataProperties
	_sqldta_split `"`deflabel'"' ref "SQLDTA_LABELTABLE"
	local deflschema `"`r(schema)'"'
	if `"`labeltable'"' == "" local labeltable `"`deflabel'"'
	_sqldta_split `"`labeltable'"' `"`deflschema'"' "labeltable()"
	local labelschema `"`r(schema)'"'
	local labeltable `"`r(table)'"'

	* SQLDTA_LABELFALLBACK: a label table of the predecessor's layout, read in
	* place of the label table when that is not found, for backward
	* compatibility. A table named without a schema is in the schema of the
	* default label table.
	if `"`fallback'"' != "" {
		_sqldta_split `"`fallback'"' `"`deflschema'"' "SQLDTA_LABELFALLBACK"
		local fbschema `"`r(schema)'"'
		local fbtable `"`r(table)'"'
	}

	* Date-times are sent as numbers of milliseconds, unless SQLDTA_DTTEXT,
	* set to anything other than 0, asks for the earlier method: text
	* converted with clock()
	local dttext = !inlist(`"`dttextset'"', "", "0")

	* labels(): the label types to apply; all of them by default
	_sqldta_labeltypes `"`labels'"'
	local labels `r(labels)'
	local types `r(types)'

	local source `database'.`dataschema'.`dataset'

	* Target frame; refuses with error 4 if it holds data and clear was not
	* given. A frame that does not exist is created just before the data load.
	_sqldta_target `"`frame'"' "`clear'"
	local target `r(frame)'
	local create = r(create)

	* Link rows in the label table, if the label table exists and has the
	* columns of its layout. A linked table named without a schema is in the
	* schema of the main table. When the label table is not found and
	* SQLDTA_LABELFALLBACK is set, the label table it names is read instead;
	* one query checks both.
	_sqldta_meta `"`server'"' `"`database'"' `"`labelschema'"' `"`labeltable'"' ///
		`"`dataset'"' `"`dataschema'"' `"`fbschema'"' `"`fbtable'"'
	local lblfound = r(found)
	local oldlayout = r(old)
	local nfmsg label table `database'.`labelschema'.`labeltable'
	if `oldlayout' {
		local labelschema `"`fbschema'"'
		local labeltable `"`fbtable'"'
	}
	else if !`lblfound' & `"`fallback'"' != "" {
		local nfmsg label tables `database'.`labelschema'.`labeltable' and `database'.`fbschema'.`fbtable'
	}
	local lblmissing `r(missing)'
	local nlinks = r(nlinks)
	local lkeys `r(keys)'
	local lschemas `r(schemas)'
	local ltables `r(tables)'
	if "`lblmissing'" != "" {
		display as text `"note: label table `database'.`labelschema'.`labeltable' lacks `lblmissing',"'
		display as text "  so no labels are applied and no Link rows are followed; a label table needs the"
		if `oldlayout' display as text "  columns Dataset, VarName, LabelType, DataCode and LabelName"
		else display as text "  columns TableSchema, TableName, ColumnName, PropertyType, PropertyCode and PropertyText"
	}

	* Columns of the main table and of each linked table
	_sqldta_qname `"`database'"' `"`dataschema'"' `"`dataset'"'
	local qmain `"`r(qname)'"'
	local lit : subinstr local qmain "'" "''", all
	local values (0, OBJECT_ID(N'`lit''))
	local links
	forvalues i = 1/`nlinks' {
		local s : word `i' of `lschemas'
		local t : word `i' of `ltables'
		local link`i' `s'.`t'
		local links `links' `s'.`t'
		_sqldta_qname `"`database'"' `"`s'"' `"`t'"'
		local qlink`i' `"`r(qname)'"'
		local lit : subinstr local qlink`i' "'" "''", all
		local values `values', (`i', OBJECT_ID(N'`lit''))
	}
	_sqldta_columns `"`server'"' `"`database'"' `"`values'"' "`lkeys'"
	if r(rc) {
		local rc = r(rc)
		exit `rc'
	}
	local cols `r(cols)'
	local kinds `r(kinds)'
	local sqltypes `r(sqltypes)'
	local maxlens `r(maxlens)'
	local precs `r(precs)'
	local scales `r(scales)'
	local owners `r(owners)'
	local lall `r(lall)'
	local invalid `"`r(invalid)'"'
	local dupcols `r(dupcols)'
	local dupowners `r(dupowners)'
	local mainall = r(mainall)
	local counts `r(counts)'
	local nokey `r(nokey)'
	local nokeymain `r(nokeymain)'

	if `: word 1 of `counts'' == 0 {
		display as error `"sqldta: table `source' not found or not readable"'
		exit 601
	}
	forvalues i = 1/`nlinks' {
		if `: word `=`i' + 1' of `counts'' == 0 {
			display as error `"sqldta: linked table `database'.`link`i'' not found or not readable"'
			exit 601
		}
	}
	foreach i of local nokeymain {
		display as error `"sqldta: key `: word `i' of `lkeys'' of linked table `link`i'' is not a column of `source'"'
		exit 459
	}
	foreach i of local nokey {
		display as error `"sqldta: key `: word `i' of `lkeys'' is not a column of linked table `link`i''"'
		exit 459
	}

	local dropped
	if `"`invalid'"' != "" {
		display as text `"note: columns left out because their names are not valid Stata names: `invalid'"'
		local dropped `"`invalid'"'
	}
	if "`dupcols'" != "" {
		local dups
		local sep
		local j 0
		foreach c of local dupcols {
			local ++j
			local o : word `j' of `dupowners'
			local dups `"`dups'`sep'`link`o''.`c'"'
			local sep ", "
		}
		display as text `"note: columns left out because an earlier table has a column of the same name: `dups'"'
		if `"`dropped'"' != "" local dropped `"`dropped', `dups'"'
		else local dropped `"`dups'"'
	}

	* A table none of whose columns has a valid Stata name cannot be loaded.
	* Said here, because otherwise sqlselect() would report that no column
	* matches *, although none was asked for (seen on 20 Oct 2026 on a table
	* whose column names all start with a digit and hold spaces)
	if `"`cols'"' == "" {
		display as error `"sqldta: no column of `source' has a valid Stata name, so none can be loaded."'
		display as error "  A valid name has letters, digits and underscores, does not start with a digit and"
		display as error "  has at most 32 characters. A view that renames the columns can be loaded instead."
		exit 111
	}

	* Column list. A column whose type odbc load mishandles is sent as an
	* expression, so the list then names every column instead of *. The char,
	* varchar and text columns named in unicode() are sent as Unicode.
	local spec `"`sqlselect'"'
	if `"`spec'"' == "" local spec *
	_sqldta_select `"`spec'"' "`cols'" `"`source'"' "sqlselect()"
	local positions `r(positions)'
	local names `r(names)'
	local upos
	if `"`unicode'"' != "" {
		_sqldta_select `"`unicode'"' "`cols'" `"`source'"' "unicode()"
		local upos `r(positions)'
	}
	* Sets the locals select, the column list, expr, which is 1 if any column is
	* sent as an expression, and unicols, the names of the columns sent as
	* Unicode
	mata: _sqldta_sellist(st_local("names"), st_local("positions"), st_local("upos"), ///
		st_local("cols"), st_local("sqltypes"), st_local("maxlens"), st_local("precs"), `dttext')
	if `"`sqlselect'"' == "" & !`expr' & (`nlinks' > 0 | `mainall') local select *

	* Linked tables are joined in SQL, inside a derived table, so that the
	* column list and the filter apply to the joined table
	local from `"`qmain'"'
	if `nlinks' > 0 {
		* Sets the locals inner, the column list of the derived table, and
		* mcols, the columns of the main table alone
		mata: _sqldta_joinlist(st_local("cols"), st_local("owners"), `mainall')
		local joins
		forvalues i = 1/`nlinks' {
			local k : word `i' of `lkeys'
			local joins `joins' LEFT JOIN `qlink`i'' AS l`i' ON l`i'.[`k'] = m.[`k']
		}
		* A local loses leading spaces, so the space before the joins is
		* written here
		local from (SELECT `inner' FROM `qmain' AS m `joins') AS t
	}

	* Filter: the if qualifier translated to T-SQL, then sqlwhere() as given
	local ifsql
	if `"`ifexp'"' != "" {
		mata: _sqldta_if(st_local("ifexp"), st_local("cols"), st_local("kinds"), st_local("sqltypes"), "ifsql")
	}
	local where
	if `"`ifsql'"' != "" local where `"(`ifsql')"'
	if `"`sqlwhere'"' != "" {
		if `"`where'"' != "" local where `"`where' AND (`sqlwhere')"'
		else local where `"(`sqlwhere')"'
	}

	* Only 1:1 links are supported, so a key that repeats in a linked table
	* stops the command before any data are loaded
	forvalues i = 1/`nlinks' {
		_sqldta_keycheck `"`server'"' `"`database'"' `"`qlink`i''"' "`link`i''" ///
			"`: word `i' of `lkeys''"
	}

	* sqlrand() on a split table. SQL Server sorts rows in a work table, whose
	* rows can have at most 8,094 bytes, and the joined rows of wide tables are
	* longer (test 232 in the log of ef9d92f), so the sample is drawn before the
	* linked tables are joined to it. A 1:1 link adds no rows and removes none,
	* so the sample is the same. If the key names each row of the main table,
	* the server sorts the values of the key alone and finds the rows by them;
	* otherwise it sorts the rows of the main table. A filter can use columns of
	* the linked tables, so with one the sample is drawn from the joined table,
	* of which the sort still holds only the key or the main table's columns.
	* A hash join can keep rows in a work table as well. With one linked table
	* those are rows of one table. With more, a row joined already could be
	* among them, so the linked rows are looked up for each row of the sample
	* with OUTER APPLY and TOP (1). SQL Server has no rule that turns that form
	* into another kind of join, so it uses nested loops, which keep no rows.
	local top `sqlrand'
	if `nlinks' > 0 & "`sqlrand'" != "" {
		local pool `"`qmain'"'
		if `"`where'"' != "" local pool `"`from'"'
		local k : word 1 of `lkeys'
		_sqldta_keyunique `"`server'"' `"`database'"' `"`qmain'"' `"`dataschema'.`dataset'"' "`k'"
		if r(unique) {
			_sqldta_sql `"`pool'"' "[`k']" `"`where'"' "`sqlrand'"
			local sample `"(`r(sql)') AS s INNER JOIN `qmain' AS m ON m.[`k'] = s.[`k']"'
		}
		else {
			_sqldta_sql `"`pool'"' "`mcols'" `"`where'"' "`sqlrand'"
			local sample `"(`r(sql)') AS m"'
		}
		if `nlinks' > 1 {
			local joins
			forvalues i = 1/`nlinks' {
				local k : word `i' of `lkeys'
				local joins `joins' OUTER APPLY (SELECT TOP (1) * FROM `qlink`i'' AS x WHERE x.[`k'] = m.[`k']) AS l`i'
			}
		}
		local from `"(SELECT `inner' FROM `sample' `joins') AS t"'
		local where
		local top
	}

	_sqldta_sql `"`from'"' `"`select'"' `"`where'"' "`top'"
	local sql `"`r(sql)'"'

	* Data. A frame that exists is cleared here, which clear allows if it holds
	* data, because odbc load ignores a clear written after a very long exec()
	* and stops with r(18), "you must start with an empty dataset" (clear
	* report of the log of archive 46d4e17, with a query of 43,055 characters). If the
	* query then fails, the frame is left empty.
	if `create' frame create `target'
	else frame `target': clear
	_sqldta_odbc `target' `"`server'"' `"`database'"' `"`dataschema'.`dataset'"' `"`sql'"'
	if r(rc) {
		local rc = r(rc)
		if `create' frame drop `target'
		exit `rc'
	}

	frame `target': local k = c(k)
	if "`lowercase'" != "" & `k' > 0 {
		* Quietly, because rename prints (all newnames==oldnames) when every
		* name is already in lower case (log of archive 2880551); an error is still
		* shown
		frame `target': quietly rename *, lower
		local unicols = ustrlower("`unicols'")
	}

	_sqldta_convert `target' "`cols'" "`sqltypes'" "`precs'" "`scales'" "`decformat'"
	local converted `r(converted)'

	* The default data label; a DatasetLabel row replaces it
	local dlabel = usubstr(`"`source'"', 1, 80)
	frame `target': label data `"`dlabel'"'

	* Labels
	local status none
	local description
	local desctable
	foreach s in vallabels varlabels formats varnotes dtanotes skipped {
		local n_`s' 0
	}
	if "`types'" != "" {
		* A missing label table is reported in the summary line below, and one
		* without the columns of the layout in the note above as well
		if !`lblfound' local status notfound
		else if "`lblmissing'" != "" local status failed
		else {
			_sqldta_labels `target' `"`server'"' `"`database'"' `"`labelschema'"' ///
				`"`labeltable'"' `"`dataschema'"' `"`dataset'"' "`lschemas'" "`ltables'" ///
				"`types'" "`lall'" `oldlayout'
			local status `r(status)'
			mata: st_local("description", st_global("r(description)"))
			local desctable `"`r(desctable)'"'
			if "`status'" == "applied" {
				foreach s in vallabels varlabels formats varnotes dtanotes skipped {
					local n_`s' = r(n_`s')
				}
			}
		}
	}

	* Summary
	frame `target': local N = c(N)
	frame `target': local k = c(k)
	local Nfmt = strtrim(string(`N', "%20.0fc"))
	local sN = cond(`N' == 1, "", "s")
	local sk = cond(`k' == 1, "", "s")
	local msg `Nfmt' observation`sN', `k' variable`sk' from `source'
	if `nlinks' == 1 local msg `msg' and 1 linked table
	if `nlinks' > 1 local msg `msg' and `nlinks' linked tables
	local msg `msg' into frame `target'
	if "`status'" == "notfound" {
		local msg `msg'; `nfmsg' not found or not readable, so no labels applied
	}
	else if "`status'" == "failed" & "`lblmissing'" != "" {
		local msg `msg'; label table `database'.`labelschema'.`labeltable' lacks columns of its layout, so no labels applied
	}
	else if "`status'" == "failed" {
		local msg `msg'; label query failed, so no labels applied
	}
	else if "`types'" != "" {
		local msg `msg'; value-label sets `n_vallabels', variable labels `n_varlabels', display formats `n_formats', variable notes `n_varnotes', dataset notes `n_dtanotes', label rows skipped `n_skipped'
		if `oldlayout' local msg `msg'; labels from `database'.`labelschema'.`labeltable'
	}
	display as text `"(`msg')"'

	return local settings `"`settings'"'
	return local desctable `"`desctable'"'
	return local description `"`macval(description)'"'
	return local datetimes = cond(`dttext', "text", "number")
	return local unicode `unicols'
	return local labels `labels'
	return local dropped `"`dropped'"'
	return local linkkeys `lkeys'
	return local links `links'
	return local converted `converted'
	return local labelstatus `status'
	return local sql `"`sql'"'
	return local table `"`source'"'
	return local database `"`database'"'
	return local server `"`server'"'
	return local frame `target'
	return scalar n_skipped = `n_skipped'
	return scalar n_dtanotes = `n_dtanotes'
	return scalar n_varnotes = `n_varnotes'
	return scalar n_formats = `n_formats'
	return scalar n_varlabels = `n_varlabels'
	return scalar n_vallabels = `n_vallabels'
	return scalar k = `k'
	return scalar N = `N'
end


* Resolves the target frame without creating it. Returns r(frame) and
* r(create), which is 1 if the frame does not exist yet.
program define _sqldta_target, rclass
	version 16
	args frame clear

	if `"`frame'"' == "" local frame `c(frame)'
	else confirm name `frame'

	local create 0
	capture frame `frame': local hasdata = c(N) > 0 | c(k) > 0
	if _rc {
		local create 1
		local hasdata 0
	}
	if `hasdata' & "`clear'" == "" {
		display as error "frame `frame' already holds data; specify clear to replace it"
		error 4
	}

	return local frame `frame'
	return scalar create = `create'
end


* Splits name, given as table or schema.table, into r(schema) and r(table).
* A name without a schema gets defschema. Stops with error 198, naming what
* in the message, if a part is empty or the name has more than one dot.
program define _sqldta_split, rclass
	version 16
	args name defschema what

	local dot = strpos(`"`name'"', ".")
	if `dot' {
		local schema = substr(`"`name'"', 1, `dot' - 1)
		local table = substr(`"`name'"', `dot' + 1, .)
	}
	else {
		local schema `"`defschema'"'
		local table `"`name'"'
	}
	if `"`schema'"' == "" | `"`table'"' == "" | strpos(`"`table'"', ".") {
		display as error `"`what' must be table or schema.table, without the database: `name'"'
		exit 198
	}
	return local schema `"`schema'"'
	return local table `"`table'"'
end


* Reads the argument of labels(): all (the default), none, or any of the
* keywords values, variables, formats, varnotes, dtanotes and datalabel, in
* any case. Returns r(labels), the keywords in a fixed order, and r(types),
* the PropertyType of each: ValueLabel, VariableLabel, VariableFormat,
* VariableNote, DatasetNote and DatasetLabel.
program define _sqldta_labeltypes, rclass
	version 16
	args spec

	local keys values variables formats varnotes dtanotes datalabel
	local ltypes ValueLabel VariableLabel VariableFormat VariableNote DatasetNote DatasetLabel
	local spec = ustrlower(`"`spec'"')
	local nw : word count `spec'
	if `nw' == 0 | `"`spec'"' == "all" local spec `keys'
	else if `"`spec'"' == "none" local spec
	else {
		foreach w of local spec {
			if inlist(`"`w'"', "all", "none") {
				display as error "labels(): `w' cannot be combined with other label types"
				exit 198
			}
			if !`: list w in keys' {
				display as error `"labels(): `w' is not a label type; use all, none, or any of `keys'"'
				exit 198
			}
		}
	}

	local labels
	local types
	forvalues i = 1/6 {
		local k : word `i' of `keys'
		if `: list k in spec' {
			local labels `labels' `k'
			local types `types' `: word `i' of `ltypes''
		}
	}
	return local labels `labels'
	return local types `types'
end


* Returns r(qname), the bracketed name [database].[schema].[table].
program define _sqldta_qname, rclass
	version 16
	args database schema table

	foreach x in database schema table {
		local `x' : subinstr local `x' "]" "]]", all
	}
	return local qname `"[`database'].[`schema'].[`table']"'
end


* Checks for the label table and its columns, and reads its Link rows for the
* table dataset in the schema defschema. Stops on a failed query, because a
* missed link would load the data only in part. A linked table named without a
* schema is in defschema too. The linked tables are in the order of the
* PropertyCode of their Link rows, where it is a number; the others follow in
* the order of their PropertyText. fbschema and fbtable, when given, name a
* label table of the predecessor's layout, whose rows are filed by the table's
* name alone, which is read when the label table is not found; the same query
* checks both, so that the fallback costs no query of its own. Returns
* r(found), r(old) (1 when the fallback is read), r(missing) (the columns of
* the layout that the label table read lacks, separated by commas; no Link
* rows are read then), r(nlinks) and the lists r(keys), r(schemas) and
* r(tables).
program define _sqldta_meta, rclass
	version 16
	args server database schema table dataset defschema fbschema fbtable

	local dslit : subinstr local dataset "'" "''", all
	local sclit : subinstr local defschema "'" "''", all
	local qdb : subinstr local database "]" "]]", all

	* Whether each label table exists, and whether it has each column of its
	* layout, from sys.all_columns, which also covers views. The DataType
	* column of the predecessor's layout is not read.
	local layout1 TableSchema TableName ColumnName PropertyType PropertyCode PropertyText
	local layout2 Dataset VarName LabelType DataCode LabelName
	_sqldta_qname `"`database'"' `"`schema'"' `"`table'"'
	local qtable1 `"`r(qname)'"'
	local object1 `schema'.`table'
	local fb = `"`fbtable'"' != ""
	if `fb' {
		_sqldta_qname `"`database'"' `"`fbschema'"' `"`fbtable'"'
		local qtable2 `"`r(qname)'"'
		local object2 `fbschema'.`fbtable'
	}
	local sql SELECT
	local sep
	forvalues i = 1/`=1 + `fb'' {
		local qlit : subinstr local qtable`i' "'" "''", all
		local sql `sql'`sep' CASE WHEN OBJECT_ID(N'`qlit'') IS NULL THEN 0 ELSE 1 END AS found`i'
		local sep ,
		foreach c of local layout`i' {
			local sql `sql', (SELECT COUNT(*) FROM [`qdb'].sys.all_columns ///
				WHERE object_id = OBJECT_ID(N'`qlit'') AND name = N'`c'') AS has`i'`c'
		}
	}
	tempname f
	frame create `f'
	_sqldta_odbc `f' `"`server'"' `"`database'"' `"`object1'"' `"`sql'"'
	if r(rc) {
		local rc = r(rc)
		exit `rc'
	}
	local i 1
	frame `f': local found = found1[1]
	if !`found' & `fb' {
		frame `f': local found = found2[1]
		if `found' local i 2
	}
	local old = `i' == 2
	local qtable `"`qtable`i''"'
	local object `object`i''
	local missing
	local sep
	if `found' {
		foreach c of local layout`i' {
			frame `f': local has = has`i'`c'[1]
			if `has' == 0 {
				local missing `missing'`sep'`c'
				local sep ", "
			}
		}
	}
	return scalar found = `found'
	return scalar old = `old'
	return local missing `missing'
	return scalar nlinks = 0
	if `found' == 0 | "`missing'" != "" exit

	* Rows of the predecessor's layout are selected with plain literals, as
	* the predecessor did: its columns are varchar, and under a SQL collation
	* an index on a varchar column cannot serve a comparison with N'...'
	if `old' {
		local sql SELECT DISTINCT LTRIM(RTRIM(CAST(VarName AS nvarchar(128)))) AS ColumnName, ///
			LTRIM(RTRIM(CAST(DataCode AS nvarchar(50)))) AS PropertyCode, ///
			LTRIM(RTRIM(CAST(LabelName AS nvarchar(300)))) AS PropertyText ///
			FROM `qtable' WHERE Dataset = '`dslit'' AND LabelType = 'Link' ORDER BY PropertyText
	}
	else {
		local sql SELECT DISTINCT LTRIM(RTRIM(CAST(ColumnName AS nvarchar(128)))) AS ColumnName, ///
			LTRIM(RTRIM(CAST(PropertyCode AS nvarchar(50)))) AS PropertyCode, ///
			LTRIM(RTRIM(CAST(PropertyText AS nvarchar(300)))) AS PropertyText ///
			FROM `qtable' WHERE TableSchema = N'`sclit'' AND TableName = N'`dslit'' ///
			AND PropertyType = N'Link' ORDER BY PropertyText
	}
	_sqldta_odbc `f' `"`server'"' `"`database'"' `"`object'"' `"`sql'"'
	if r(rc) {
		local rc = r(rc)
		exit `rc'
	}

	* Missing codes sort last, so rows without a number keep the order of the
	* query after those with one
	frame `f' {
		local n = _N
		if `n' > 0 {
			tempvar row code
			quietly generate long `row' = _n
			quietly generate double `code' = real(PropertyCode)
			sort `code' `row'
		}
	}
	local nlinks 0
	local listed
	local keys
	local schemas
	local tables
	forvalues i = 1/`n' {
		frame `f' {
			local k = ColumnName[`i']
			local name = PropertyText[`i']
		}
		if !ustrregexm(`"`k'"', "^[\p{L}_][\p{L}\p{N}_]{0,31}$") {
			display as error `"sqldta: the Link row for `name' names the key "`k'", which is not a valid Stata name"'
			exit 459
		}
		local dot = strpos(`"`name'"', ".")
		if `dot' {
			local s = substr(`"`name'"', 1, `dot' - 1)
			local t = substr(`"`name'"', `dot' + 1, .)
		}
		else {
			local s `defschema'
			local t `name'
		}
		if `"`s'"' == "" | `"`t'"' == "" | strpos(`"`t'"', ".") | strpos(`"`s'`t'"', " ") {
			display as error `"sqldta: the Link row "`name'" must name the linked table as table or schema.table, without spaces"'
			exit 459
		}
		* A link given twice, under two numbers or with and without the schema,
		* is followed once, at the first of its places
		local id = ustrlower(`"`k'=`s'.`t'"')
		if `: list id in listed' continue
		local listed `listed' `id'
		local ++nlinks
		local keys `keys' `k'
		local schemas `schemas' `s'
		local tables `tables' `t'
	}
	return scalar nlinks = `nlinks'
	return local keys `keys'
	return local schemas `schemas'
	return local tables `tables'
end


* Lists the columns of the main table (order 0) and each linked table (order
* 1, 2 and so on) from sys.all_columns, which also covers views and system
* views. The argument values holds the (order, OBJECT_ID(...)) pairs and keys the key of
* each linked table. Columns whose names are not valid Stata names are left
* out, as is a linked table's key and any column that an earlier table already
* has. Returns r(rc), r(cols), r(kinds) (str, num, date, dt for date-times,
* time or other), r(sqltypes) (the SQL type of each column, in lower case),
* r(maxlens), r(precs) and r(scales) (its max_length in bytes, -1 for max,
* precision and scale), r(owners), r(lall) (every valid column name in lower
* case), r(invalid), r(dupcols), r(dupowners), r(mainall), r(counts), r(nokey)
* and r(nokeymain).
program define _sqldta_columns, rclass
	version 16
	args server database values keys

	* hierarchyid, geometry and geography share system_type_id 240, which has
	* no type name, so their name is taken from user_type_id. Other columns
	* use system_type_id, which gives the base type of an alias type and
	* names the same type in every database.
	local qdb : subinstr local database "]" "]]", all
	local sql SELECT x.ord AS tableorder, CAST(c.name AS nvarchar(128)) AS COLUMN_NAME, ///
		CAST(CASE WHEN c.system_type_id = 240 AND c.user_type_id IN (128, 129, 130) ///
		THEN TYPE_NAME(c.user_type_id) ELSE TYPE_NAME(c.system_type_id) END AS nvarchar(128)) AS DATA_TYPE, ///
		CAST(c.max_length AS int) AS MAX_LENGTH, CAST(c.[precision] AS int) AS PREC, ///
		CAST(c.scale AS int) AS SCALE ///
		FROM [`qdb'].sys.all_columns AS c ///
		JOIN (VALUES `values') AS x(ord, id) ON c.object_id = x.id ///
		ORDER BY x.ord, c.column_id

	tempname f
	frame create `f'
	_sqldta_odbc `f' `"`server'"' `"`database'"' "sys.all_columns" `"`sql'"'
	local rc = r(rc)
	return scalar rc = `rc'
	if `rc' exit

	* Reads the rows and sets the locals returned here
	frame `f': mata: _sqldta_colprep(st_local("keys"))

	return local cols `cols'
	return local kinds `kinds'
	return local sqltypes `sqltypes'
	return local maxlens `maxlens'
	return local precs `precs'
	return local scales `scales'
	return local owners `owners'
	return local lall `lall'
	return local invalid `"`invalid'"'
	return local dupcols `dupcols'
	return local dupowners `dupowners'
	return scalar mainall = `mainall'
	return local counts `counts'
	return local nokey `nokey'
	return local nokeymain `nokeymain'
end


* Resolves sqlselect(), and unicode() in the same way: names separated by
* spaces or commas, with the wildcards * and ?, matched without regard to
* case against the columns. A column matched by name is loaded under the name
* as typed; one matched by a wildcard keeps its own name. opt names the option
* in the messages. Returns r(names), the names loaded, and r(positions), the
* position of each in cols.
program define _sqldta_select, rclass
	version 16
	args spec cols object opt

	* Sets the locals names and positions, and fail: 1 or 2 if the element tok
	* of spec, with or without a wildcard, matches no column, otherwise 0
	mata: _sqldta_pick(st_local("spec"), st_local("cols"))
	if `fail' == 1 {
		display as error `"`opt': no column of `object' matches `tok'"'
		exit 111
	}
	if `fail' == 2 {
		display as error `"`opt': column `tok' not found in `object'"'
		exit 111
	}

	return local names `names'
	return local positions `positions'
end


* Builds the data query from the FROM clause, the column list, the WHERE
* condition and sqlrand(). Returns r(sql).
program define _sqldta_sql, rclass
	version 16
	args from select where rand

	local sql SELECT
	if "`rand'" != "" local sql `sql' TOP (`rand')
	local sql `"`sql' `select' FROM `from'"'
	if `"`where'"' != "" local sql `"`sql' WHERE `where'"'
	if "`rand'" != "" local sql `"`sql' ORDER BY NEWID()"'

	return local sql `"`sql'"'
end


* Stops with error 459 if the key repeats in a linked table, because only 1:1
* links are supported. Missing keys are ignored; they match no row.
program define _sqldta_keycheck
	version 16
	args server database qlink object key

	tempname f
	frame create `f'
	local sql SELECT COUNT(*) AS repeats FROM (SELECT TOP (1) [`key'] AS k FROM `qlink' ///
		WHERE [`key'] IS NOT NULL GROUP BY [`key'] HAVING COUNT(*) > 1) AS d
	_sqldta_odbc `f' `"`server'"' `"`database'"' `"`object'"' `"`sql'"'
	if r(rc) {
		local rc = r(rc)
		exit `rc'
	}
	frame `f': local repeats = repeats[1]
	if `repeats' > 0 {
		display as error "sqldta: key `key' repeats in linked table `object'; only 1:1 links are supported"
		exit 459
	}
end


* Looks whether the key of the main table names each of its rows, for sqlrand()
* on a split table. Returns r(unique), 1 if every row has a key and no key
* repeats.
program define _sqldta_keyunique, rclass
	version 16
	args server database qmain object key

	tempname f
	frame create `f'
	local sql SELECT COUNT(*) AS others FROM (SELECT TOP (1) [`key'] AS k FROM `qmain' ///
		GROUP BY [`key'] HAVING COUNT(*) > 1 OR [`key'] IS NULL) AS d
	_sqldta_odbc `f' `"`server'"' `"`database'"' `"`object'"' `"`sql'"'
	if r(rc) {
		local rc = r(rc)
		exit `rc'
	}
	frame `f': local others = others[1]
	return scalar unique = (`others' == 0)
end


* Every odbc load goes through _sqldta_odbc, which is in its own file,
* _sqldta_odbc.ado, because the dialog helper sqldta_dlg.ado uses it too.


* Converts columns that were loaded as strings and sets display formats. The
* SQL types, precisions and scales come from the column query.
*   - date columns, which the legacy "SQL Server" ODBC driver returns as
*     strings, become Stata dates with %td.
*   - Date-time columns, which _sqldta_colexpr sends as numbers of
*     milliseconds, get %tc; with the site global SQLDTA_DTTEXT they are sent
*     as text and become %tc through clock(), and values before 01jan0100,
*     Stata's earliest date, become missing. Either way they are listed in
*     r(converted).
*   - time columns, which arrive as milliseconds since midnight, get
*     %tcHH:MM:SS.sss.
*   - bigint columns, which odbc load returns as strings with every driver,
*     and decimal and numeric columns with scale 0 and precision over 15,
*     which _sqldta_colexpr sends as text, become numbers if every value
*     loaded can be held exactly in a double, which holds every integer up to
*     2^53; otherwise they stay strings, with a note.
*   - decimal and numeric columns with a scale above 0 and precision over 15,
*     which _sqldta_colexpr sends as text, become doubles with %10.0g.
*   - Other decimal and numeric columns get %(p+2).(s)f for precision p of 15
*     or less and scale s, unless decformat holds nodecformat.
* VariableFormat rows in the label table are applied later and so override
* these formats. Returns r(converted), the columns converted from strings, and
* the date-time columns.
program define _sqldta_convert, rclass
	version 16
	args target cols sqltypes precs scales decformat

	* Sets the formats of the columns that arrived as numbers, and the locals
	* converted, the variables that r(converted) lists, strvars, those of them
	* that arrived as strings, and kinds, what each of those becomes: date,
	* clock, integer or real
	frame `target': mata: _sqldta_fmtprep(st_local("cols"), st_local("sqltypes"), ///
		st_local("precs"), st_local("scales"), st_local("decformat") == "")

	local inexact
	local j 0
	foreach v of local strvars {
		local ++j
		local kind : word `j' of `kinds'
		tempvar d
		if "`kind'" == "date" {
			frame `target' {
				quietly generate long `d' = date(`v', "YMD")
				format `d' %td
			}
		}
		else if "`kind'" == "clock" {
			frame `target' {
				quietly generate double `d' = clock(`v', "YMDhms")
				format `d' %tc
			}
		}
		else if "`kind'" == "real" {
			frame `target' {
				quietly generate double `d' = real(`v')
				format `d' %10.0g
			}
		}
		else {
			frame `target' {
				quietly generate double `d' = real(`v')
				quietly count if `v' != "" & string(`d', "%21.0f") != `v'
				local bad = r(N)
			}
			if `bad' > 0 {
				frame `target': drop `d'
				local inexact `inexact' `v'
				continue
			}
		}
		frame `target' {
			order `d', before(`v')
			drop `v'
			rename `d' `v'
		}
		if "`kind'" == "integer" {
			* The smallest type that holds the values, and a format that shows
			* every digit
			frame `target' {
				quietly compress `v'
				local t : type `v'
				if "`t'" == "double" format `v' %20.0g
				else format `v' %12.0g
			}
		}
	}
	if "`inexact'" != "" {
		display as text "note: columns left as strings, because they hold whole numbers too large to be stored exactly as numbers: `inexact'"
		local converted : list converted - inexact
	}
	return local converted `converted'
end


* Fetches the label rows of the table dataset in the schema dschema and of its
* linked tables, the tables ltables in the schemas lschemas, each filed under
* its own schema and name, and applies them to the target frame. Where more
* than one of the tables has a row for the same thing, such as the data label,
* the first table's is kept: the main table's, then those of the linked tables
* in order. old is 1 for a label table of the predecessor's layout, whose rows
* are filed by the table's name alone. Returns r(status) (applied or failed),
* r(description), r(desctable) and, when applied, the counts from
* _sqldta_apply.
program define _sqldta_labels, rclass
	version 16
	args target server database schema table dschema dataset lschemas ltables types allcols old

	_sqldta_qname `"`database'"' `"`schema'"' `"`table'"'
	local qtable `"`r(qname)'"'
	local object `schema'.`table'

	* The rows of each table, by its schema and name, and the number of the
	* table: 0 for the main table, 1 for the first linked table, and so on
	local tables
	local order
	local nlinks : word count `ltables'
	forvalues i = 0/`nlinks' {
		if `i' == 0 {
			local s `"`dschema'"'
			local t `"`dataset'"'
		}
		else {
			local s : word `i' of `lschemas'
			local t : word `i' of `ltables'
		}
		local s : subinstr local s "'" "''", all
		local t : subinstr local t "'" "''", all
		if `old' local filed Dataset = '`t''
		else local filed (TableSchema = N'`s'' AND TableName = N'`t'')
		if `i' > 0 local tables `tables' OR
		local tables `tables' `filed'
		local order `order' WHEN `filed' THEN `i'
	}

	* One query for all requested label types, and for the DatasetDescription
	* rows, which are not applied to the data (below). Format and DataLabel,
	* the names of VariableFormat and DatasetLabel in sqldta 1.0.0, are read as
	* well, so that label tables made for it keep working. A label table of
	* the predecessor's layout may hold its types as well as these, and they
	* are read as these: Opt, Var, NoteVar, NoteDta and DtaLabel. Its rows are
	* selected with plain literals, for the reason given in _sqldta_meta.
	local alt_VariableFormat Format
	local alt_DatasetLabel DataLabel
	if `old' {
		local alt_ValueLabel Opt
		local alt_VariableLabel Var
		local alt_VariableNote NoteVar
		local alt_DatasetNote NoteDta
		local alt_DatasetLabel DataLabel DtaLabel
	}
	local where
	foreach t in `types' DatasetDescription {
		foreach w in `t' `alt_`t'' {
			if `"`where'"' != "" local where `where' OR
			if `old' local where `where' LabelType = '`w''
			else local where `where' PropertyType = N'`w''
		}
	}

	if `old' {
		local list LTRIM(RTRIM(CAST(VarName AS nvarchar(128)))) AS ColumnName, ///
			LTRIM(RTRIM(CAST(CASE LabelType WHEN N'Opt' THEN N'ValueLabel' ///
				WHEN N'Var' THEN N'VariableLabel' WHEN N'NoteVar' THEN N'VariableNote' ///
				WHEN N'NoteDta' THEN N'DatasetNote' WHEN N'DtaLabel' THEN N'DatasetLabel' ///
				ELSE LabelType END AS nvarchar(128)))) AS PropertyType, ///
			LTRIM(RTRIM(CAST(DataCode AS nvarchar(50)))) AS PropertyCode, ///
			CAST(LabelName AS nvarchar(max)) AS PropertyText
		local text LabelName
	}
	else {
		local list LTRIM(RTRIM(CAST(ColumnName AS nvarchar(128)))) AS ColumnName, ///
			LTRIM(RTRIM(CAST(PropertyType AS nvarchar(128)))) AS PropertyType, ///
			LTRIM(RTRIM(CAST(PropertyCode AS nvarchar(50)))) AS PropertyCode, ///
			CAST(PropertyText AS nvarchar(max)) AS PropertyText
		local text PropertyText
	}
	local from FROM `qtable' WHERE DATALENGTH(`text') > 0 AND (`tables') AND (`where')

	* A row that is the same under two of the tables, such as the label of the
	* key, comes once, as the first of them has it: the server's comparison
	* may ignore case, so the two can still differ in that
	if `nlinks' == 0 local sql SELECT DISTINCT `list', 0 AS TableOrder `from'
	else {
		local sql SELECT ColumnName, PropertyType, PropertyCode, PropertyText, TableOrder ///
			FROM (SELECT r.*, ROW_NUMBER() OVER (PARTITION BY ColumnName, PropertyType, ///
				PropertyCode, PropertyText ORDER BY TableOrder) AS n ///
				FROM (SELECT `list', CASE `order' END AS TableOrder `from') AS r) AS s WHERE n = 1
	}

	tempname f
	frame create `f'
	_sqldta_odbc `f' `"`server'"' `"`database'"' `"`object'"' `"`sql'"'
	if r(rc) {
		display as text "note: the label query failed; no labels applied"
		return local status failed
		exit
	}

	* The text of the DatasetDescription row whose PropertyCode is 1, of the
	* first table that has one, is returned in r(description), which the
	* dialog shows, and the table in r(desctable). These rows are not applied.
	local description
	local descorder
	frame `f': local n = _N
	if `n' > 0 {
		frame `f': mata: _sqldta_desc()
	}
	return local description `"`macval(description)'"'
	if "`descorder'" == "0" return local desctable `"`dschema'.`dataset'"'
	else if "`descorder'" != "" {
		return local desctable `: word `descorder' of `lschemas''.`: word `descorder' of `ltables''
	}

	if `n' > 0 {
		_sqldta_apply `f' `target' "`allcols'"
		return add
	}
	else {
		foreach s in vallabels varlabels formats varnotes dtanotes skipped {
			return scalar n_`s' = 0
		}
	}
	return local status applied
end


* Applies the label rows held in frame lbl to frame target. A row for a column
* that exists in the table but was not loaded is passed over, as is a
* ValueLabel row for a variable that is a string in Stata, which cannot take
* value labels; a row that names no column of the table, or whose application
* fails, counts as skipped.
* The time grows with the label rows alone, and nearly all of it is in Mata:
* _sqldta_lblprep puts the rows in order, matches each to its variable and sets
* the value labels, variable labels and notes. It leaves the few rows whose
* validity a command must decide, and any value label whose text Mata did not
* keep, which are applied here, in their order. A table with many label rows
* pays for this step twice when it is loaded from the dialog, in its
* description and in the load that waits for that, so the step was rewritten on
* 20 Oct 2026 and again for 1.4.1, without a change in what is applied, skipped
* and counted, but for one kind of text. A label in which compound double
* quotes do not pair cannot be given to a command: label variable refused one
* that held a double quote and a single quote together, and added those two
* characters to one that ended in a backquote (test log of ef9d92f). Variable
* labels and value labels are now set as they are stored.
* Returns r(n_vallabels), r(n_varlabels), r(n_formats), r(n_varnotes),
* r(n_dtanotes) and r(n_skipped).
program define _sqldta_apply, rclass
	version 16
	args lbl target allcols

	* Sets the locals _sqldta_nskip (rows skipped so far), _sqldta_vlsets (the
	* variables whose value labels it set) with _sqldta_nopt1, _sqldta_nopt2 and
	* so on (the ValueLabel rows of each), _sqldta_nvl, _sqldta_nvn and
	* _sqldta_ndn (the numbers of variable labels, variable notes and dataset
	* notes that it set), and _sqldta_k, the number of rows left to apply, with
	* the type, variable, code and text of each in _sqldta_t1, _sqldta_v1,
	* _sqldta_c1, _sqldta_x1 and so on
	frame `lbl': mata: _sqldta_lblprep("`target'", st_local("allcols"))

	local n_formats 0
	local n_skipped = `_sqldta_nskip'
	local vlsets `_sqldta_vlsets'

	forvalues j = 1/`_sqldta_k' {
		local type `_sqldta_t`j''
		local v `_sqldta_v`j''

		if "`type'" == "valuelabel" {
			capture frame `target': label define `v' `_sqldta_c`j'' `"`macval(_sqldta_x`j')'"', modify
			if _rc {
				local ++n_skipped
			}
			else {
				local m : list posof "`v'" in vlsets
				if `m' {
					local ++_sqldta_nopt`m'
				}
				else {
					local vlsets `vlsets' `v'
					local m : word count `vlsets'
					local _sqldta_nopt`m' 1
				}
			}
		}
		else if "`type'" == "variableformat" {
			* The text must be one valid format, so that it cannot name other
			* variables as well
			capture confirm format `macval(_sqldta_x`j')'
			if _rc {
				local ++n_skipped
				continue
			}
			capture frame `target': format `v' `macval(_sqldta_x`j')'
			if _rc local ++n_skipped
			else local ++n_formats
		}
		else if "`type'" == "datasetlabel" {
			mata: st_local("text", usubstr(st_local("_sqldta_x`j'"), 1, 80))
			capture frame `target': label data `"`macval(text)'"'
			if _rc local ++n_skipped
		}
	}

	* Attach each value-label set once; a set that cannot be attached is
	* dropped and its rows count as skipped. The command label values is used,
	* not st_varvaluelabel(), because it also widens the display format to the
	* length of the labels. The loop is in one frame block, so that the frame is
	* changed once and not for each variable.
	local n_vallabels 0
	local m 0
	frame `target' {
		foreach v of local vlsets {
			local ++m
			capture label values `v' `v'
			if _rc {
				local n_skipped = `n_skipped' + `_sqldta_nopt`m''
				label drop `v'
			}
			else local ++n_vallabels
		}
	}

	return scalar n_vallabels = `n_vallabels'
	return scalar n_varlabels = `_sqldta_nvl'
	return scalar n_formats = `n_formats'
	return scalar n_varnotes = `_sqldta_nvn'
	return scalar n_dtanotes = `_sqldta_ndn'
	return scalar n_skipped = `n_skipped'
end


* ---------------------------------------------------------------------------
* Translation of the if qualifier to T-SQL
*
* The translation keeps Stata's meaning: the rows loaded are the rows that
* loading everything and then keep if would leave. Missing values are greater
* than every number, as in Stata, so x > 5 also selects rows where x is NULL.
* A NULL string is treated as "", which is how odbc load returns it, and
* strings compare case-sensitively, as in Stata. Supported: column names,
* numbers, "strings", ., the relational operators, & | ! ~, parentheses,
* missing(), inlist(), inrange(), substr(), the string case and trim
* functions, year(), month(), day(), td(), tc() and dofc(). Anything else
* stops with an error that points to sqlwhere().
*
* Date-time and time columns are compared as the values that sqldta loads:
* whole milliseconds, with digits below the millisecond dropped, datetime
* values in the steps of 1/300 of a second that SQL Server shows (.000, .003
* and .007 in each 10 milliseconds), and datetime2 values before 01jan0100
* missing. A comparison with a literal becomes a comparison of the column
* itself with the nearest bound that gives the same rows, so that SQL Server
* can use an index on the column.
* ---------------------------------------------------------------------------

version 16
mata:

struct _sqldta_tok {
	string colvector ty, va
	real scalar pos
	string rowvector cols, lcols, kinds, types
}

struct _sqldta_val {
	string scalar sql, kind, str, type
	real scalar nul, lit, num
}

// kind is num, str, date, dt (a date-time column or tc()), time (a time
// column) or bool. For numbers and dates, nul is 0 if the value is never
// missing, 1 if it may be and 2 if it is the literal missing value; for
// strings, 2 marks the literal "". lit is 1 for a literal. type is the SQL
// type of a dt or time column; a datetimeoffset column is compared as its
// clock time, CAST(... AS datetime2(7)), and has the type datetime2.

// Does nothing; sqldta calls it to check that these functions are in memory
void _sqldta_present()
{
}

// The columns of a load. Until 1.4.1 the lists of columns were built and read
// by loops in Stata's own language, which add one word at a time to long
// macros and search them for each column; describing the fixture table of
// 1,001 columns took 2.15 s, of which its data query took 0.11 (test log of
// 76a8f6f). These functions do the same in one pass.

// The first n elements of v, separated by sep, or "" if n is 0
string scalar _sqldta_join(string rowvector v, real scalar n, string scalar sep)
{
	if (n == 0) return("")
	return(invtokens(v[|1 \ n|], sep))
}

// Whether t, an SQL type in lower case, is one of the date-time types
real scalar _sqldta_isdt(string scalar t)
{
	return(anyof(("datetime", "datetime2", "smalldatetime", "datetimeoffset"), t))
}

// The kind of a column of SQL type t, for the if qualifier: str, num, date,
// dt for date-times, time or other. text and ntext are other, because SQL
// Server cannot compare them with = or pass them to LOWER(), which the if
// qualifier needs.
string scalar _sqldta_kind(string scalar t)
{
	if (anyof(("char", "varchar", "nchar", "nvarchar", "sysname"), t)) return("str")
	if (anyof(("tinyint", "smallint", "int", "bigint", "bit", "decimal", "numeric", "float", "real", "money", "smallmoney"), t)) return("num")
	if (t == "date" | t == "time") return(t)
	return(_sqldta_isdt(t) ? "dt" : "other")
}

// Whether c can be the name of a variable, but for the reserved words, which
// _sqldta_colprep looks up: letters, digits and underscores, at most 32
// characters, not beginning with a digit, and not str followed by digits
// alone. A name in ASCII is decided byte by byte, and only one with other
// characters by a pattern, because a pattern is compiled each time it is used:
// with the classes of Unicode letters and digits that took 0.3 to 0.6 ms in
// versions 52 to 63 of ICU, the Unicode library that Stata's manual names,
// timed outside Stata, and each column took 0.5 ms in the test log of ef9d92f.
real scalar _sqldta_isvarname(string scalar c)
{
	string scalar digits

	digits = "0123456789"
	if (indexnot(c, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_" + digits)) {
		if (strlen(c) == ustrlen(c)) return(0)
		return(ustrregexm(c, "^[\p{L}_][\p{L}\p{N}_]{0,31}" + char(36)))
	}
	if (strlen(c) == 0 | strlen(c) > 32) return(0)
	if (strpos(digits, substr(c, 1, 1))) return(0)
	if (strlen(c) > 3 & substr(c, 1, 3) == "str") return(indexnot(substr(c, 4, .), digits) != 0)
	return(1)
}

// Reads the rows of the column query, in the current frame and in their order,
// and sets the locals that _sqldta_columns returns. keys holds the key of each
// linked table. Passed over are the key in a linked table, a column whose name
// is not a valid Stata name, and one whose name, without regard to case, an
// earlier table has.
void _sqldta_colprep(string scalar keys)
{
	string matrix L
	string colvector nm, ty
	string rowvector K, R, out, low, bad, dupc, dupo
	string scalar c, lc, t, nokey, nokeymain
	real colvector tab, len, prec, scale
	real rowvector cnt, keyin
	real scalar i, n, o, nl, k, nlow, nbad, ndup, mainall
	transmorphic scalar taken, inmain

	K = tokens(ustrlower(keys))
	nl = cols(K)
	R = tokens("_all _b byte _coef _cons double float if in int long _n _N _pi _pred _rc _skip strL using with")

	n = st_nobs()
	if (n > 0) {
		tab = st_data(., "tableorder")
		nm = st_sdata(., "COLUMN_NAME")
		ty = ustrlower(st_sdata(., "DATA_TYPE"))
		len = st_data(., "MAX_LENGTH")
		prec = st_data(., "PREC")
		scale = st_data(., "SCALE")
	}

	// L holds the columns to load: name, kind, SQL type, length, precision,
	// scale and the number of the table. taken holds their names in lower case,
	// inmain the valid names of the main table and low those of every table.
	L = J(7, n, "")
	low = J(1, n, "")
	bad = J(1, n, "")
	dupc = J(1, n, "")
	dupo = J(1, n, "")
	k = 0
	nlow = 0
	nbad = 0
	ndup = 0
	cnt = J(1, nl + 1, 0)
	keyin = J(1, nl, 0)
	mainall = 1
	taken = asarray_create()
	inmain = asarray_create()
	for (i = 1; i <= n; i++) {
		o = tab[i]
		c = nm[i]
		lc = ustrlower(c)
		cnt[o + 1] = cnt[o + 1] + 1
		if (o > 0) {
			if (lc == K[o]) {
				keyin[o] = 1
				continue
			}
		}
		if (!_sqldta_isvarname(c) | anyof(R, c)) {
			nbad++
			bad[nbad] = c
			if (o == 0) mainall = 0
			continue
		}
		nlow++
		low[nlow] = lc
		if (o == 0) asarray(inmain, lc, 1)
		if (asarray_contains(taken, lc)) {
			if (o > 0) {
				ndup++
				dupc[ndup] = c
				dupo[ndup] = strofreal(o)
			}
			continue
		}
		asarray(taken, lc, 1)
		t = (ty[i] == "" ? "unknown" : ty[i])
		k++
		L[., k] = (c \ _sqldta_kind(t) \ t \ strofreal(len[i]) \ strofreal(prec[i]) \ strofreal(scale[i]) \ strofreal(o))
	}

	// The linked tables without the key, and those whose key the main table
	// does not have
	nokey = ""
	nokeymain = ""
	for (o = 1; o <= nl; o++) {
		if (!keyin[o]) nokey = nokey + " " + strofreal(o)
		if (!asarray_contains(inmain, K[o])) nokeymain = nokeymain + " " + strofreal(o)
	}

	out = ("cols", "kinds", "sqltypes", "maxlens", "precs", "scales", "owners")
	for (i = 1; i <= 7; i++) st_local(out[i], _sqldta_join(L[i, .], k, " "))
	st_local("lall", _sqldta_join(low, nlow, " "))
	st_local("invalid", _sqldta_join(bad, nbad, ", "))
	st_local("dupcols", _sqldta_join(dupc, ndup, " "))
	st_local("dupowners", _sqldta_join(dupo, ndup, " "))
	st_local("mainall", strofreal(mainall))
	st_local("counts", invtokens(strofreal(cnt)))
	st_local("nokey", strtrim(nokey))
	st_local("nokeymain", strtrim(nokeymain))
}

// Finds the columns of clist that spec, the argument of sqlselect() or
// unicode(), names, by the rules given with _sqldta_select. Sets the locals
// names and positions, and fail, which is 0, or 1 or 2 if an element of spec
// matches no column, 1 if it has a wildcard; tok is then that element.
void _sqldta_pick(string scalar spec, string scalar clist)
{
	string rowvector T, C, LC, names, pos
	string scalar lt
	real rowvector used
	real scalar i, j, k, found
	transmorphic scalar at

	// tokens() splits at blanks only, and a list that goes on over several
	// lines of a do-file can hold tabs
	T = tokens(subinstr(subinstr(spec, ",", " "), char(9), " "))
	C = tokens(clist)
	LC = tokens(ustrlower(clist))
	at = asarray_create()
	for (j = 1; j <= cols(C); j++) asarray(at, LC[j], j)
	names = J(1, cols(C), "")
	pos = J(1, cols(C), "")
	used = J(1, cols(C), 0)
	k = 0
	st_local("fail", "0")
	for (i = 1; i <= cols(T); i++) {
		lt = ustrlower(T[i])
		if (strpos(lt, "*") | strpos(lt, "?")) {
			found = 0
			for (j = 1; j <= cols(C); j++) {
				if (!strmatch(LC[j], lt)) continue
				found = 1
				if (used[j]) continue
				used[j] = 1
				k++
				names[k] = C[j]
				pos[k] = strofreal(j)
			}
			if (!found) {
				st_local("fail", "1")
				st_local("tok", T[i])
				return
			}
		}
		else {
			if (!asarray_contains(at, lt)) {
				st_local("fail", "2")
				st_local("tok", T[i])
				return
			}
			j = asarray(at, lt)
			if (used[j]) continue
			used[j] = 1
			k++
			names[k] = T[i]
			pos[k] = strofreal(j)
		}
	}
	st_local("names", _sqldta_join(names, k, " "))
	st_local("positions", _sqldta_join(pos, k, " "))
}

// The expression that sends a column of SQL type t, with max_length len and
// precision prec, in a form that odbc load reads correctly, or "" if the
// column can be sent as it is. ref is the bracketed column name; uni is 1 when
// the column is named in unicode(), and dttext is 1 when the site global
// SQLDTA_DTTEXT asks for date-times as text.
//   - Date-times as a number of milliseconds since 01jan1960, which odbc load
//     reads as a double and _sqldta_convert formats as %tc. The number is the
//     value of the earlier method, the text of 23 characters that
//     CONVERT(..., 121) gives: datetime in its steps of 1/300 of a second
//     (.000, .003, .007), digits below the millisecond cut, not rounded, and
//     datetime2 and datetimeoffset values before 01jan0100 missing. It is
//     computed without that text, which cost more than the load itself on
//     tables with several date-time columns (profile of 20 Oct 2026, at
//     archive fb4b871). For datetime2, and datetimeoffset as its clock time
//     as stored, DATEDIFF by millisecond counts the millisecond boundaries
//     passed since midnight, which cuts the digits below the millisecond. A
//     datetime is stored as two 4-byte integers, the days since 01jan1900 and
//     the ticks of 1/300 of a second since midnight; (ticks * 10 + 1) / 3, in
//     integers, rounds each tick to the nearest millisecond, as SQL Server
//     shows it, whatever the compatibility level (DATEDIFF by millisecond
//     would count .00667 s as 6 from level 130). Every value is a whole number
//     below 2^53, which a double holds exactly. With dttext, the text itself
//     is sent and _sqldta_convert converts it with clock(). odbc load drops
//     the milliseconds itself.
//   - time as milliseconds since midnight; odbc load skips time columns.
//   - uniqueidentifier, xml, hierarchyid, geography, geometry and sql_variant
//     as text, and the binary types as hexadecimal text, 0x...
//   - char, varchar and text as they are, so that characters outside ASCII
//     arrive as the bytes of the column's code page; char without its
//     trailing padding. Those named in unicode() as Unicode, so that such
//     characters arrive as valid UTF-8, which costs time (benchmark of 19 Oct
//     2026). nchar without its trailing padding.
//   - decimal and numeric with precision over 15 as text, which
//     _sqldta_convert converts itself: the legacy "SQL Server" driver rounds
//     them to about 15 significant digits, where ODBC Driver 18 gives the
//     nearest double.
string scalar _sqldta_colexpr(string scalar t, real scalar len, real scalar prec, string scalar ref, real scalar uni, real scalar dttext)
{
	string scalar x, e, days

	if (_sqldta_isdt(t)) {
		x = ref
		if (t == "datetimeoffset") x = "CAST(" + ref + " AS datetime2(7))"
		if (dttext) return("CONVERT(varchar(23), " + x + ", 121)")
		days = "CAST(DATEDIFF(day, CAST('19600101' AS "
		if (t == "datetime") {
			e = days + "datetime), " + x + ") AS float) * 86400000"
			return(e + " + (CAST(SUBSTRING(CAST(" + x + " AS binary(8)), 5, 4) AS int) * 10 + 1) / 3")
		}
		if (t == "smalldatetime") x = "CAST(" + ref + " AS datetime2(7))"
		e = days + "datetime2(7)), " + x + ") AS float) * 86400000"
		e = e + " + DATEDIFF(millisecond, CAST(CAST(" + x + " AS date) AS datetime2(7)), " + x + ")"
		if (t == "smalldatetime") return(e)
		return("CASE WHEN " + x + " >= CAST(N'0100-01-01' AS datetime2) THEN " + e + " END")
	}
	if (t == "time") return("DATEDIFF(millisecond, CAST('00:00:00' AS time), " + ref + ")")
	if (t == "char" | t == "varchar") {
		e = ref
		if (uni) e = "CONVERT(nvarchar(" + (len > 0 & len <= 4000 ? strofreal(len) : "max") + "), " + ref + ")"
		if (t == "char") return("RTRIM(" + e + ")")
		return(uni ? e : "")
	}
	if (t == "nchar") return("RTRIM(" + ref + ")")
	if (t == "text") return(uni ? "CONVERT(nvarchar(max), " + ref + ")" : "")
	if (t == "xml") return("CONVERT(nvarchar(max), " + ref + ")")
	if (t == "uniqueidentifier") return("CONVERT(char(36), " + ref + ")")
	if (t == "hierarchyid") return(ref + ".ToString()")
	if (t == "geography" | t == "geometry") return(ref + ".STAsText()")
	if (t == "sql_variant") return("CONVERT(nvarchar(4000), " + ref + ")")
	if (t == "binary" | t == "varbinary") {
		if (len > 0 & 2 * len + 2 <= 8000) return("CONVERT(varchar(" + strofreal(2 * len + 2) + "), " + ref + ", 1)")
	}
	if (t == "binary" | t == "varbinary" | t == "image") return("CONVERT(varchar(max), CAST(" + ref + " AS varbinary(max)), 1)")
	if (t == "timestamp") return("CONVERT(varchar(18), CAST(" + ref + " AS binary(8)), 1)")
	if ((t == "decimal" | t == "numeric") & prec > 15) return("CONVERT(varchar(41), " + ref + ")")
	return("")
}

// The SQL column list for the columns of clist at positions, loaded under
// names. Each column is bracketed, and aliased when its name is loaded in
// another case; a column whose type odbc load mishandles is sent as the
// expression from _sqldta_colexpr, aliased to its name. The char, varchar and
// text columns at positions upos are sent as Unicode, and dttext is 1 when
// date-times are sent as text. types, lens and precs hold the SQL type,
// max_length and precision of each column of clist. Sets the locals select,
// expr, which is 1 if any column is sent as an expression, and unicols, the
// names of the columns sent as Unicode.
void _sqldta_sellist(string scalar names, string scalar positions, string scalar upos, string scalar clist, string scalar types, string scalar lens, string scalar precs, real scalar dttext)
{
	string rowvector N, P, U, C, T, LN, PR, out, uni
	string scalar c, e
	real rowvector inuni
	real scalar i, j, k, expr

	N = tokens(names)
	P = tokens(positions)
	U = tokens(upos)
	C = tokens(clist)
	T = tokens(types)
	LN = tokens(lens)
	PR = tokens(precs)
	inuni = J(1, cols(C), 0)
	for (i = 1; i <= cols(U); i++) inuni[strtoreal(U[i])] = 1
	out = J(1, cols(N), "")
	uni = J(1, cols(N), "")
	k = 0
	expr = 0
	for (i = 1; i <= cols(N); i++) {
		j = strtoreal(P[i])
		c = "[" + C[j] + "]"
		e = _sqldta_colexpr(T[j], strtoreal(LN[j]), strtoreal(PR[j]), c, inuni[j], dttext)
		if (e != "") {
			out[i] = e + " AS [" + N[i] + "]"
			expr = 1
		}
		else if (C[j] == N[i]) out[i] = c
		else out[i] = c + " AS [" + N[i] + "]"
		if (inuni[j] & anyof(("char", "varchar", "text"), T[j])) {
			k++
			uni[k] = N[i]
		}
	}
	st_local("select", _sqldta_join(out, cols(N), ", "))
	st_local("expr", strofreal(expr))
	st_local("unicols", _sqldta_join(uni, k, " "))
}

// The column list of the derived table that joins the linked tables: the
// columns of clist, each from the table of its number in owners, m for the
// main table (0) and l1, l2 and so on for the linked ones. If mainall is not
// 0, every column of the main table can be loaded, so m.* stands for them.
// Sets the locals inner and mcols, the main table's columns of clist alone.
void _sqldta_joinlist(string scalar clist, string scalar owners, real scalar mainall)
{
	string rowvector C, O, out, own
	real scalar i, k, n

	C = tokens(clist)
	O = tokens(owners)
	out = J(1, cols(C) + 1, "")
	own = J(1, cols(C), "")
	k = 0
	n = 0
	if (mainall) {
		k++
		out[k] = "m.*"
	}
	for (i = 1; i <= cols(C); i++) {
		if (O[i] == "0") {
			n++
			own[n] = "[" + C[i] + "]"
			if (mainall) continue
		}
		k++
		out[k] = (O[i] == "0" ? "m" : "l" + O[i]) + ".[" + C[i] + "]"
	}
	st_local("inner", _sqldta_join(out, k, ", "))
	st_local("mcols", _sqldta_join(own, n, ", "))
}

// Sets the display formats of the variables of the current frame that arrived
// as numbers, by the rules given with _sqldta_convert: those of time, of
// date-times and, if decformat is not 0, of decimal and numeric with a
// precision of 15 or less. types, precs and scales hold the SQL type,
// precision and scale of each column of clist. Sets the locals converted, the
// date-times and the variables that _sqldta_convert converts from strings, in
// the order of the variables, strvars, the latter alone, and kinds, what each
// of strvars becomes: date, clock, integer or real.
void _sqldta_fmtprep(string scalar clist, string scalar types, string scalar precs, string scalar scales, real scalar decformat)
{
	string rowvector C, T, PR, SC, conv, sv, sk
	string scalar v, lv, t, kind
	real scalar i, j, n, nc, ns, dec, p, s
	transmorphic scalar at

	C = tokens(ustrlower(clist))
	T = tokens(types)
	PR = tokens(precs)
	SC = tokens(scales)
	at = asarray_create()
	for (i = 1; i <= cols(C); i++) asarray(at, C[i], i)
	n = st_nvar()
	conv = J(1, n, "")
	sv = J(1, n, "")
	sk = J(1, n, "")
	nc = 0
	ns = 0
	for (j = 1; j <= n; j++) {
		v = st_varname(j)
		lv = ustrlower(v)
		if (!asarray_contains(at, lv)) continue
		i = asarray(at, lv)
		t = T[i]
		p = strtoreal(PR[i])
		s = strtoreal(SC[i])
		dec = (t == "decimal" | t == "numeric")
		kind = ""
		if (t == "date") kind = "date"
		else if (_sqldta_isdt(t)) kind = "clock"
		else if (t == "bigint" | (dec & p > 15 & s == 0)) kind = "integer"
		else if (dec & p > 15) kind = "real"

		if (st_isstrvar(j)) {
			if (kind == "") continue
			ns++
			sv[ns] = v
			sk[ns] = kind
		}
		else {
			if (t == "time") st_varformat(j, "%tcHH:MM:SS.sss")
			else if (dec & p <= 15 & decformat) st_varformat(j, "%" + strofreal(p + 2) + "." + strofreal(s) + "f")
			if (kind != "clock") continue
			st_varformat(j, "%tc")
		}
		nc++
		conv[nc] = v
	}
	st_local("converted", _sqldta_join(conv, nc, " "))
	st_local("strvars", _sqldta_join(sv, ns, " "))
	st_local("kinds", _sqldta_join(sk, ns, " "))
}

// Of the DatasetDescription rows of the current frame whose PropertyCode is
// the number 1, takes the first of the lowest TableOrder, and sets the local
// description to its text and descorder to its TableOrder; both are "" if
// there is none
void _sqldta_desc()
{
	string colvector ty
	real scalar i, o, first

	st_local("description", "")
	st_local("descorder", "")
	ty = strlower(st_sdata(., "PropertyType"))
	first = .
	for (i = 1; i <= rows(ty); i++) {
		if (ty[i] != "datasetdescription") continue
		if (strtoreal(st_sdata(i, "PropertyCode")) != 1) continue
		o = st_data(i, "TableOrder")
		if (o < first) {
			first = o
			st_local("description", st_sdata(i, "PropertyText"))
			st_local("descorder", strofreal(first))
		}
	}
}

// The first n bytes of x, or fewer if the n-th is inside a character
string scalar _sqldta_cutbytes(string scalar x, real scalar n)
{
	real scalar b, k

	if (strlen(x) <= n) return(x)
	// In UTF-8 the second and later bytes of a character are 128 to 191
	k = n
	while (k > 0) {
		b = ascii(substr(x, k + 1, 1))
		if (b < 128 | b > 191) break
		k--
	}
	return(substr(x, 1, k))
}

// Prepares the label rows of the current frame for _sqldta_apply: puts them in
// the order in which they are applied, matches each to a variable of frame
// target without regard to case, and sets there every label and note that
// needs no command. allcols holds every column of the table in lower case. The
// types Format and DataLabel, the names in sqldta 1.0.0, are read as
// VariableFormat and DatasetLabel.
//
// The order: first the rows that are not notes, from the last linked table to
// the main table, because each replaces an earlier one for the same thing;
// then the notes of the dataset and those of each variable, the main table's
// first. Within each of these groups, the rows that have a PropertyCode come
// first, in its order: as a number if every code of the group is one, and
// otherwise as text. Those without follow in the order in which SQL Server
// returned them.
//
// What counts: dataset notes and the data label go to _dta. A row whose
// ColumnName is empty or names no column counts as skipped, and one for a
// column not loaded is passed over. A ValueLabel row for a string variable is
// passed over, and one whose PropertyCode is not a whole number counts as
// skipped, as does a row of another type.
//
// The value labels of a variable are set with one st_vlmodify(), the later of
// two rows with the same code winning, as with label define, modify. Left to
// that command are the rows whose code is outside the range of a long,
// -2,147,483,647 to 2,147,483,620 (the codes above it are those of the missing
// values of a long, and the test log of archive 717d9c3 showed st_vlmodify()
// accepting 2,147,483,647 without the label being found under that code), and
// those whose text is longer than the 32,000 bytes of a value label. The
// commands run after the rows set here, so a row that follows one of these for
// the same variable and code is left as well. st_vlmodify() reports nothing,
// and one of the 27 texts that test 231 gave it was not read back as it was
// given (test log of 8ffa432), so each text is read back here, and a row whose
// text is not there as it was given is left to the command too.
//
// The variable labels are set with st_varlabel(), cut to the 80 characters
// that a label holds, a later row for the same variable replacing an earlier
// one.
//
// The notes are set as the characteristics that the notes command itself uses:
// the text in [note1], [note2] and so on, and the count in [note0]. The notes
// command is not used, because it turns a standalone TS into a time stamp and
// fails on some text that contains backquotes. A text longer than a
// characteristic holds, c(charlen) bytes, is cut to that, because st_global()
// stores nothing of it (test log of 76a8f6f).
//
// A text that holds a binary zero ends there, as in the macro that carries it
// to a command. The display formats and the data label are left to
// _sqldta_apply, with the rows of value labels named above, in locals.
void _sqldta_lblprep(string scalar target, string scalar allcols)
{
	string colvector ty, vn, dc, ln, kept
	string rowvector names, AC, sets
	string scalar t, x, cur, prev, head
	real colvector tab, num, key, zero, vj, g, astext, p, q, sj, sc, sr, codes, last, back, rest
	real rowvector isstr
	real scalar i, j, k, m, n, r, nv, nt, code, left, lo, hi, maxlen
	real scalar nset, nback, nleft, nu, nskip, nvl, nvn, ndn, nopt, jnote
	transmorphic scalar A, U

	ty = strlower(st_sdata(., "PropertyType"))
	vn = st_sdata(., "ColumnName")
	dc = st_sdata(., "PropertyCode")
	ln = st_sdata(., "PropertyText")
	tab = st_data(., "TableOrder")
	num = strtoreal(dc)
	zero = strpos(ln, char(0))
	n = rows(ty)

	// From here on the current frame is target. A holds the number of each of
	// its variables by name in lower case; names and isstr hold its name and
	// whether it is a string.
	cur = st_framecurrent()
	st_framecurrent(target)
	nv = st_nvar()
	names = J(1, nv, "")
	isstr = J(1, nv, 0)
	A = asarray_create()
	for (j = 1; j <= nv; j++) {
		names[j] = st_varname(j)
		isstr[j] = st_isstrvar(j)
		asarray(A, ustrlower(names[j]), j)
	}
	AC = tokens(allcols)

	// vj is the number of the variable of each row, 0 for a column not loaded
	// and -1 if ColumnName names no column, looked up once for each run of rows
	// with the same name. g is the number of the group of each row, in the order
	// given above, or 0 for a row that is not applied and needs no place in it.
	// astext marks the groups with a code that is not a number.
	nt = max(tab) + 1
	vj = J(n, 1, -1)
	g = J(n, 1, 0)
	astext = J((nv + 2) * nt, 1, 0)
	prev = ""
	j = -1
	for (i = 1; i <= n; i++) {
		if (zero[i]) ln[i] = substr(ln[i], 1, zero[i] - 1)
		t = ty[i]
		if (t == "datasetdescription") continue
		if (t == "format") ty[i] = "variableformat"
		else if (t == "datalabel") ty[i] = "datasetlabel"
		if (vn[i] != prev) {
			prev = vn[i]
			x = ustrlower(prev)
			if (asarray_contains(A, x)) j = asarray(A, x)
			else j = (x != "" & anyof(AC, x) ? 0 : -1)
		}
		vj[i] = j
		if (t == "variablenote") {
			if (j < 1) continue
			g[i] = (j + 1) * nt + tab[i] + 1
		}
		else if (t == "datasetnote") g[i] = nt + tab[i] + 1
		else g[i] = nt - tab[i]
		if (num[i] >= . & dc[i] != "") astext[g[i]] = 1
	}

	// The order of the rows. In a group with a code that is not a number, the
	// place of each code among all of them, sorted as text, stands for its
	// number.
	key = num
	if (any(astext)) {
		q = order(dc, 1)
		m = 0
		for (r = 1; r <= n; r++) {
			i = q[r]
			if (r == 1) m = 1
			else if (dc[i] != dc[q[r - 1]]) m++
			if (g[i] == 0) continue
			if (astext[g[i]]) key[i] = (dc[i] == "" ? . : m)
		}
	}
	p = order((g, key, (1::n)), (1, 2, 3))

	// sj, sc and sr hold the variable, code and row of each value label to set
	// here, rest the rows left to the commands, and U the variable and code of
	// each value label among those; jnote is the variable whose notes are being
	// set, or 0 for the dataset, and m the number of its notes
	lo = c("minlong")
	hi = c("maxlong")
	maxlen = c("charlen")
	sj = J(n, 1, .)
	sc = J(n, 1, .)
	sr = J(n, 1, .)
	rest = J(n, 1, .)
	U = asarray_create()
	nset = 0
	nleft = 0
	nu = 0
	nskip = 0
	nvl = 0
	nvn = 0
	ndn = 0
	jnote = .
	head = ""
	m = 0
	for (r = 1; r <= n; r++) {
		i = p[r]
		t = ty[i]
		if (t == "datasetdescription") continue
		if (t == "datasetnote" | t == "datasetlabel") j = 0
		else {
			j = vj[i]
			if (j < 1) {
				if (j < 0) nskip++
				continue
			}
		}
		if (t == "valuelabel") {
			if (isstr[j]) continue
			code = num[i]
			if (code >= . | code != floor(code)) {
				nskip++
				continue
			}
			left = (code < lo | code > hi | strlen(ln[i]) > 32000)
			if (!left & nu) left = asarray_contains(U, strofreal(j) + " " + strofreal(code, "%21.0g"))
			if (!left) {
				nset++
				sj[nset] = j
				sc[nset] = code
				sr[nset] = i
				continue
			}
			asarray(U, strofreal(j) + " " + strofreal(code, "%21.0g"), 1)
			nu++
		}
		else if (t == "variablelabel") {
			st_varlabel(j, usubstr(ln[i], 1, 80))
			nvl++
			continue
		}
		else if (t == "variablenote" | t == "datasetnote") {
			if (j != jnote) {
				// The numbers go on from the notes that are there already
				if (jnote < .) st_global(head + "0]", strofreal(m))
				jnote = j
				head = (j ? names[j] : "_dta") + "[note"
				m = strtoreal(st_global(head + "0]"))
				if (m >= .) m = 0
			}
			m++
			st_global(head + strofreal(m) + "]", _sqldta_cutbytes(ln[i], maxlen))
			if (j) nvn++
			else ndn++
			continue
		}
		else if (t != "variableformat" & t != "datasetlabel") {
			nskip++
			continue
		}
		nleft++
		rest[nleft] = i
	}
	if (jnote < .) st_global(head + "0]", strofreal(m))

	// The value labels, one st_vlmodify() for each variable, with the last of
	// the rows for the same code, whose number is in last. back holds the rows
	// whose text is not there afterwards as it was given.
	k = 0
	nback = 0
	back = J(nset, 1, .)
	sets = J(1, nv, "")
	if (nset) {
		sj = sj[|1 \ nset|]
		sc = sc[|1 \ nset|]
		q = order((sj, sc, (1::nset)), (1, 2, 3))
		codes = J(nset, 1, .)
		last = J(nset, 1, .)
		r = 1
		while (r <= nset) {
			j = sj[q[r]]
			m = 0
			for (i = r; i <= nset; i++) {
				if (sj[q[i]] != j) break
				if (m == 0) m = 1
				else if (sc[q[i]] != codes[m]) m++
				codes[m] = sc[q[i]]
				last[m] = sr[q[i]]
			}
			nopt = i - r
			r = i
			st_vlmodify(names[j], codes[|1 \ m|], ln[last[|1 \ m|]])
			kept = st_vlmap(names[j], codes[|1 \ m|])
			for (i = 1; i <= m; i++) {
				if (kept[i] == ln[last[i]]) continue
				nback++
				back[nback] = last[i]
				nopt--
			}
			if (nopt) {
				k++
				sets[k] = names[j]
				st_local("_sqldta_nopt" + strofreal(k), strofreal(nopt))
			}
		}
	}
	st_framecurrent(cur)

	// The rows left to the commands. Those of back come first, because a row of
	// rest may be a later one for the same variable and code.
	for (r = 1; r <= nback + nleft; r++) {
		if (r <= nback) i = back[r]
		else i = rest[r - nback]
		x = strofreal(r)
		st_local("_sqldta_t" + x, ty[i])
		st_local("_sqldta_v" + x, (ty[i] == "datasetlabel" ? "_dta" : names[vj[i]]))
		st_local("_sqldta_c" + x, (ty[i] == "valuelabel" ? strofreal(num[i], "%21.0g") : ""))
		st_local("_sqldta_x" + x, ln[i])
	}

	st_local("_sqldta_vlsets", _sqldta_join(sets, k, " "))
	st_local("_sqldta_nskip", strofreal(nskip))
	st_local("_sqldta_nvl", strofreal(nvl))
	st_local("_sqldta_nvn", strofreal(nvn))
	st_local("_sqldta_ndn", strofreal(ndn))
	st_local("_sqldta_k", strofreal(nback + nleft))
}

void _sqldta_fail(string scalar msg)
{
	errprintf("if: %s\n", msg)
	errprintf("the if qualifier of sqldta supports part of Stata's expression syntax;\n")
	errprintf("see help sqldta, or give T-SQL in sqlwhere()\n")
	exit(198)
}

real scalar _sqldta_isdigit(string scalar c)
{
	return(strlen(c) == 1 && c >= "0" && c <= "9")
}

real scalar _sqldta_islower(string scalar c)
{
	return(strlen(c) == 1 && c >= "a" && c <= "z")
}

real scalar _sqldta_isname1(string scalar c)
{
	if (strlen(c) != 1) return(0)
	return((c >= "a" && c <= "z") || (c >= "A" && c <= "Z") || c == "_" || ascii(c) >= 128)
}

real scalar _sqldta_isname(string scalar c)
{
	return(_sqldta_isname1(c) || _sqldta_isdigit(c))
}

void _sqldta_push(struct _sqldta_tok scalar t, string scalar ty, string scalar va)
{
	t.ty = t.ty \ ty
	t.va = t.va \ va
}

void _sqldta_lex(string scalar e, struct _sqldta_tok scalar t)
{
	real scalar i, j, k, n
	string scalar c, c2, w, q

	q = char(34)
	t.ty = J(0, 1, "")
	t.va = J(0, 1, "")
	n = strlen(e)
	i = 1
	while (i <= n) {
		c = substr(e, i, 1)
		c2 = substr(e, i, 2)
		if (c == " " || c == char(9) || c == char(10) || c == char(13)) {
			i++
			continue
		}
		if (c == q) {
			j = strpos(substr(e, i + 1, .), q)
			if (j == 0) _sqldta_fail("a string has no closing quote")
			_sqldta_push(t, "str", substr(e, i + 1, j - 1))
			i = i + j + 1
			continue
		}
		if (_sqldta_isdigit(c) || (c == "." && _sqldta_isdigit(substr(e, i + 1, 1)))) {
			j = i
			while (j <= n && (_sqldta_isdigit(substr(e, j, 1)) || substr(e, j, 1) == ".")) j++
			if (j <= n && (substr(e, j, 1) == "e" || substr(e, j, 1) == "E")) {
				if ((substr(e, j + 1, 1) == "+" || substr(e, j + 1, 1) == "-") && _sqldta_isdigit(substr(e, j + 2, 1))) j = j + 2
				else if (_sqldta_isdigit(substr(e, j + 1, 1))) j++
				while (j <= n && _sqldta_isdigit(substr(e, j, 1))) j++
			}
			w = substr(e, i, j - i)
			if (strtoreal(w) >= .) _sqldta_fail(w + " is not a number")
			_sqldta_push(t, "num", w)
			i = j
			continue
		}
		if (c == ".") {
			// the missing value, or one of .a to .z, which are treated alike
			if (_sqldta_islower(substr(e, i + 1, 1)) && !_sqldta_isname(substr(e, i + 2, 1))) i = i + 2
			else i++
			_sqldta_push(t, "miss", ".")
			continue
		}
		if (_sqldta_isname1(c)) {
			j = i
			while (j <= n && _sqldta_isname(substr(e, j, 1))) j++
			w = substr(e, i, j - i)
			i = j
			if (w == "td" || w == "tc" || w == "tC") {
				j = i
				while (j <= n && substr(e, j, 1) == " ") j++
				if (substr(e, j, 1) == "(") {
					if (w == "tC") _sqldta_fail("tC() is not supported; sqldta loads date-times as %tc, so use tc()")
					k = strpos(substr(e, j + 1, .), ")")
					if (k == 0) _sqldta_fail(w + "( has no closing parenthesis")
					_sqldta_push(t, w, strtrim(substr(e, j + 1, k - 1)))
					i = j + k + 1
					continue
				}
			}
			_sqldta_push(t, "name", w)
			continue
		}
		if (c2 == "==" || c2 == "!=" || c2 == "~=" || c2 == "<=" || c2 == ">=") {
			_sqldta_push(t, "op", c2)
			i = i + 2
			continue
		}
		if (c == "=") _sqldta_fail("= assigns in Stata; use == to compare")
		if (c == "+" || c == "*" || c == "/" || c == "^") _sqldta_fail("arithmetic (" + c + ") is not supported")
		if (strpos("<>&|!~(),-", c)) {
			_sqldta_push(t, "op", c)
			i++
			continue
		}
		_sqldta_fail(c + " is not supported")
	}
	_sqldta_push(t, "eof", "")
}

string scalar _sqldta_T()
{
	return("(1 = 1)")
}

string scalar _sqldta_F()
{
	return("(1 = 0)")
}

struct _sqldta_val scalar _sqldta_mk(string scalar sql, string scalar kind, real scalar nul, real scalar lit)
{
	struct _sqldta_val scalar v

	v.sql = sql
	v.kind = kind
	v.nul = nul
	v.lit = lit
	v.num = .
	v.str = ""
	v.type = ""
	return(v)
}

struct _sqldta_val scalar _sqldta_mkbool(string scalar sql)
{
	return(_sqldta_mk(sql, "bool", 0, 0))
}

struct _sqldta_val scalar _sqldta_strlit(string scalar s)
{
	struct _sqldta_val scalar v

	v = _sqldta_mk("N" + char(39) + subinstr(s, char(39), char(39) + char(39), .) + char(39), "str", (s == "" ? 2 : 0), 1)
	v.str = s
	return(v)
}

struct _sqldta_val scalar _sqldta_numlit(real scalar x)
{
	struct _sqldta_val scalar v

	if (x >= .) return(_sqldta_mk("NULL", "num", 2, 1))
	v = _sqldta_mk(strtrim(strofreal(x, "%21.0g")), "num", 0, 1)
	v.num = x
	return(v)
}

// A number compared with a date column is a Stata daily date
struct _sqldta_val scalar _sqldta_num2date(struct _sqldta_val scalar v)
{
	struct _sqldta_val scalar r

	if (v.lit && v.nul == 2) return(_sqldta_mk("NULL", "date", 2, 1))
	if (!v.lit) _sqldta_fail("a date column can be compared only with td() or a number of days")
	if (v.num != floor(v.num)) _sqldta_fail("a date must be a whole number of days")
	if (year(v.num) >= .) _sqldta_fail("a date must lie between 01jan0100 and 31dec9999")
	r = _sqldta_mk("CAST(N" + char(39) + sprintf("%04.0f-%02.0f-%02.0f", year(v.num), month(v.num), day(v.num)) + char(39) + " AS date)", "date", 0, 1)
	r.num = v.num
	return(r)
}

// The literal text s read by SQL Server as type typ
string scalar _sqldta_cast(string scalar s, string scalar typ)
{
	return("CAST(N" + char(39) + s + char(39) + " AS " + typ + ")")
}

// 01jan0100, Stata's earliest date; an earlier datetime2 value is loaded as
// missing
string scalar _sqldta_y100()
{
	return(_sqldta_cast("0100-01-01", "datetime2"))
}

real scalar _sqldta_istime(struct _sqldta_val scalar v)
{
	return(v.kind == "dt" || v.kind == "time")
}

// The Stata %tc value of the text of tc(), which may leave out the seconds,
// or give a time of day alone
real scalar _sqldta_clock(string scalar s)
{
	real scalar x, i
	string rowvector m

	m = ("DMYhms", "DMYhm", "DMYh", "DMY", "hms", "hm")
	for (i = 1; i <= length(m); i++) {
		x = clock(s, m[i])
		if (x < .) return(x)
	}
	return(.)
}

// The range of the values that a column of SQL type typ loads: milliseconds
// since midnight for time, otherwise Stata %tc values
real rowvector _sqldta_dtrange(string scalar typ)
{
	real scalar d

	d = 86400000
	if (typ == "time") return((0, d - 1))
	if (typ == "datetime") return((mdy(1, 1, 1753) * d, mdy(12, 31, 9999) * d + d - 3))
	if (typ == "smalldatetime") return((mdy(1, 1, 1900) * d, mdy(6, 6, 2079) * d + d - 60000))
	return((mdy(1, 1, 100) * d, mdy(12, 31, 9999) * d + d - 1))
}

// The smallest value at or above x that a column of SQL type typ loads.
// Loaded values are whole milliseconds; a datetime column loads only .000,
// .003 and .007 in each 10 milliseconds.
real scalar _sqldta_dtceil(real scalar x, string scalar typ)
{
	real scalar m, r

	m = ceil(x)
	if (typ != "datetime") return(m)
	r = m - 10 * floor(m / 10)
	if (r == 0) return(m)
	if (r <= 3) return(m - r + 3)
	if (r <= 7) return(m - r + 7)
	return(m - r + 10)
}

// The SQL literal of b, a value that a column of SQL type typ loads. A
// datetime column is compared with a datetime literal, which holds the same
// step of 1/300 of a second, so that the result does not depend on the
// compatibility level of the database.
string scalar _sqldta_dtlit(real scalar b, string scalar typ)
{
	real scalar d, r, h, mi, sec, ms
	string scalar s

	d = floor(b / 86400000)
	r = b - d * 86400000
	h = floor(r / 3600000)
	mi = floor((r - h * 3600000) / 60000)
	sec = floor((r - h * 3600000 - mi * 60000) / 1000)
	ms = r - h * 3600000 - mi * 60000 - sec * 1000
	s = sprintf("%02.0f:%02.0f:%02.0f.%03.0f", h, mi, sec, ms)
	if (typ == "time") return(_sqldta_cast(s, "time(3)"))
	s = sprintf("%04.0f-%02.0f-%02.0fT", year(d), month(d), day(d)) + s
	if (typ == "datetime") return(_sqldta_cast(s, "datetime"))
	return(_sqldta_cast(s, "datetime2(3)"))
}

// True where the loaded value of a dt or time column is missing
string scalar _sqldta_dtmiss(struct _sqldta_val scalar v)
{
	if (v.type == "datetime2") return("(" + v.sql + " IS NULL OR " + v.sql + " < " + _sqldta_y100() + ")")
	return("(" + v.sql + " IS NULL)")
}

// True where it is not missing
string scalar _sqldta_dtnmiss(struct _sqldta_val scalar v)
{
	if (v.type == "datetime2") return("(" + v.sql + " >= " + _sqldta_y100() + ")")
	return("(" + v.sql + " IS NOT NULL)")
}

// True where it is not missing and is below b, a value the column loads
string scalar _sqldta_dtlt(struct _sqldta_val scalar v, real scalar b)
{
	real rowvector r
	string scalar s

	r = _sqldta_dtrange(v.type)
	if (b <= r[1]) return(_sqldta_F())
	if (b > r[2]) return(_sqldta_dtnmiss(v))
	s = v.sql + " < " + _sqldta_dtlit(b, v.type)
	if (v.type == "datetime2") return("(" + _sqldta_dtnmiss(v) + " AND " + s + ")")
	return("(" + s + ")")
}

// True where it is not missing and is b or above
string scalar _sqldta_dtge(struct _sqldta_val scalar v, real scalar b)
{
	real rowvector r

	r = _sqldta_dtrange(v.type)
	if (b <= r[1]) return(_sqldta_dtnmiss(v))
	if (b > r[2]) return(_sqldta_F())
	return("(" + v.sql + " >= " + _sqldta_dtlit(b, v.type) + ")")
}

string scalar _sqldta_sqland(string scalar a, string scalar b)
{
	if (a == _sqldta_F() || b == _sqldta_F()) return(_sqldta_F())
	if (a == _sqldta_T()) return(b)
	if (b == _sqldta_T()) return(a)
	return("(" + a + " AND " + b + ")")
}

string scalar _sqldta_sqlor(string scalar a, string scalar b)
{
	if (a == _sqldta_T() || b == _sqldta_T()) return(_sqldta_T())
	if (a == _sqldta_F()) return(b)
	if (b == _sqldta_F()) return(a)
	return("(" + a + " OR " + b + ")")
}

// A dt or time column compared with x, a number of milliseconds or missing.
// The loaded value m is a whole number of milliseconds, so m <= x is
// m < floor(x) + 1, and m == x is b1 <= m < b2.
string scalar _sqldta_cmpdtlit(string scalar op, struct _sqldta_val scalar a, real scalar x)
{
	real scalar b1, b2
	string scalar M

	M = _sqldta_dtmiss(a)
	if (x >= .) {
		if (op == "==" || op == ">=") return(M)
		if (op == "!=" || op == "<") return(_sqldta_dtnmiss(a))
		if (op == ">") return(_sqldta_F())
		return(_sqldta_T())
	}
	if (op == "<") return(_sqldta_dtlt(a, _sqldta_dtceil(x, a.type)))
	if (op == ">=") return(_sqldta_sqlor(M, _sqldta_dtge(a, _sqldta_dtceil(x, a.type))))
	if (op == "<=") return(_sqldta_dtlt(a, _sqldta_dtceil(floor(x) + 1, a.type)))
	if (op == ">") return(_sqldta_sqlor(M, _sqldta_dtge(a, _sqldta_dtceil(floor(x) + 1, a.type))))
	b1 = _sqldta_dtceil(x, a.type)
	b2 = _sqldta_dtceil(floor(x) + 1, a.type)
	if (x != floor(x) || b1 >= b2) return(op == "==" ? _sqldta_F() : _sqldta_T())
	if (op == "==") return(_sqldta_sqland(_sqldta_dtge(a, b1), _sqldta_dtlt(a, b2)))
	return(_sqldta_sqlor(M, _sqldta_sqlor(_sqldta_dtlt(a, b1), _sqldta_dtge(a, b2))))
}

// The loaded value of a dt or time column as SQL, NULL where it is missing,
// for comparisons of one column with another; SQL Server cannot use an index
// for these
string scalar _sqldta_dtval(struct _sqldta_val scalar v)
{
	if (v.type == "time") return("DATEDIFF(millisecond, " + _sqldta_cast("00:00:00", "time") + ", " + v.sql + ")")
	if (v.type == "smalldatetime") return("CAST(" + v.sql + " AS datetime2(3))")
	if (v.type == "datetime") return("CAST(CONVERT(varchar(23), " + v.sql + ", 121) AS datetime2(3))")
	return("CASE WHEN " + v.sql + " >= " + _sqldta_y100() + " THEN CAST(CONVERT(varchar(23), " + v.sql + ", 121) AS datetime2(3)) END")
}

// dofc() of a date-time column, of tc() or of a number: the date, missing
// where the date-time is missing
struct _sqldta_val scalar _sqldta_dofc(struct _sqldta_val scalar v)
{
	if (v.lit && (v.kind == "num" || v.kind == "dt")) {
		if (v.nul == 2) return(_sqldta_mk("NULL", "date", 2, 1))
		return(_sqldta_num2date(_sqldta_numlit(floor(v.num / 86400000))))
	}
	if (v.kind != "dt" || v.lit) _sqldta_fail("dofc() needs a date-time column or tc()")
	if (v.type == "datetime2") return(_sqldta_mk("CASE WHEN " + v.sql + " >= " + _sqldta_y100() + " THEN CAST(" + v.sql + " AS date) END", "date", 1, 0))
	return(_sqldta_mk("CAST(" + v.sql + " AS date)", "date", 1, 0))
}

// A value used as a condition: a number is true unless it is 0, and missing
// is true, as in Stata
string scalar _sqldta_bool(struct _sqldta_val scalar v)
{
	if (v.kind == "bool") return(v.sql)
	if (_sqldta_istime(v)) {
		if (v.lit) return(v.num != 0 ? _sqldta_T() : _sqldta_F())
		return(_sqldta_cmpdtlit("!=", v, 0))
	}
	if (v.kind == "num") {
		if (v.lit) return(v.nul == 2 || v.num != 0 ? _sqldta_T() : _sqldta_F())
		return("(" + v.sql + " <> 0 OR " + v.sql + " IS NULL)")
	}
	_sqldta_fail("a string or a date on its own is not a condition; compare it with ==, < or >")
	return("")
}

// The CASE expression makes the negation of an unknown comparison true, as
// the negation of a false one is in Stata
struct _sqldta_val scalar _sqldta_not(struct _sqldta_val scalar v)
{
	if (v.kind == "bool") return(_sqldta_mkbool("(CASE WHEN " + v.sql + " THEN 1 ELSE 0 END = 0)"))
	if (_sqldta_istime(v)) {
		if (v.lit) return(_sqldta_mkbool(v.num == 0 ? _sqldta_T() : _sqldta_F()))
		return(_sqldta_mkbool(_sqldta_cmpdtlit("==", v, 0)))
	}
	if (v.kind == "num") {
		if (v.lit) return(_sqldta_mkbool(v.nul != 2 && v.num == 0 ? _sqldta_T() : _sqldta_F()))
		return(_sqldta_mkbool("(" + v.sql + " = 0)"))
	}
	_sqldta_fail("! applies only to a condition or a number")
	return(v)
}

string scalar _sqldta_ismiss(struct _sqldta_val scalar v)
{
	if (v.kind == "bool") _sqldta_fail("missing() needs a column or a value, not a condition")
	if (v.lit) return(v.nul == 2 ? _sqldta_T() : _sqldta_F())
	if (_sqldta_istime(v)) return(_sqldta_dtmiss(v))
	if (v.kind == "str") return("(" + v.sql + " IS NULL OR " + v.sql + " = N" + char(39) + char(39) + ")")
	return("(" + v.sql + " IS NULL)")
}

string scalar _sqldta_mirror(string scalar op)
{
	if (op == "<") return(">")
	if (op == ">") return("<")
	if (op == "<=") return(">=")
	if (op == ">=") return("<=")
	return(op)
}

string scalar _sqldta_sqlop(string scalar op)
{
	if (op == "==") return("=")
	if (op == "!=") return("<>")
	return(op)
}

// Numbers and dates, with Stata's rule that a missing value is greater than
// every number and equal to another missing value
string scalar _sqldta_cmpnum(string scalar op0, struct _sqldta_val scalar a0, struct _sqldta_val scalar b0)
{
	struct _sqldta_val scalar a, b
	string scalar op, A, B, base
	real scalar na, nb, x, y, r

	op = op0
	a = a0
	b = b0
	if (a.lit && b.lit) {
		x = (a.nul == 2 ? . : a.num)
		y = (b.nul == 2 ? . : b.num)
		if (op == "==") r = (x == y)
		else if (op == "!=") r = (x != y)
		else if (op == "<") r = (x < y)
		else if (op == ">") r = (x > y)
		else if (op == "<=") r = (x <= y)
		else r = (x >= y)
		return(r ? _sqldta_T() : _sqldta_F())
	}
	if (a.lit) {
		a = b0
		b = a0
		op = _sqldta_mirror(op)
	}
	A = a.sql
	B = b.sql
	na = (a.nul > 0)
	if (b.nul == 2) {
		if (op == "==" || op == ">=") return(na ? "(" + A + " IS NULL)" : _sqldta_F())
		if (op == "!=" || op == "<") return(na ? "(" + A + " IS NOT NULL)" : _sqldta_T())
		if (op == ">") return(_sqldta_F())
		return(_sqldta_T())
	}
	nb = (b.nul > 0)
	base = A + " " + _sqldta_sqlop(op) + " " + B
	if (op == "==") return(na && nb ? "(" + base + " OR (" + A + " IS NULL AND " + B + " IS NULL))" : "(" + base + ")")
	if (op == "!=") {
		if (!na && !nb) return("(" + base + ")")
		if (!nb) return("(" + base + " OR " + A + " IS NULL)")
		if (!na) return("(" + base + " OR " + B + " IS NULL)")
		return("(" + base + " OR (" + A + " IS NULL AND " + B + " IS NOT NULL) OR (" + A + " IS NOT NULL AND " + B + " IS NULL))")
	}
	if (op == ">") {
		if (!na) return("(" + base + ")")
		if (!nb) return("(" + base + " OR " + A + " IS NULL)")
		return("(" + base + " OR (" + A + " IS NULL AND " + B + " IS NOT NULL))")
	}
	if (op == ">=") return(na ? "(" + base + " OR " + A + " IS NULL)" : "(" + base + ")")
	if (op == "<") {
		if (!nb) return("(" + base + ")")
		if (!na) return("(" + base + " OR " + B + " IS NULL)")
		return("(" + base + " OR (" + B + " IS NULL AND " + A + " IS NOT NULL))")
	}
	return(nb ? "(" + base + " OR " + B + " IS NULL)" : "(" + base + ")")
}

// Strings, with NULL treated as "" and a binary collation, so that the
// comparison is case-sensitive and follows character codes, as in Stata
string scalar _sqldta_cmpstr(string scalar op0, struct _sqldta_val scalar a0, struct _sqldta_val scalar b0)
{
	struct _sqldta_val scalar a, b
	string scalar op, A, B, C, E
	real scalar r

	op = op0
	a = a0
	b = b0
	C = " COLLATE Latin1_General_BIN2 "
	E = "N" + char(39) + char(39)
	if (a.lit && b.lit) {
		if (op == "==") r = (a.str == b.str)
		else if (op == "!=") r = (a.str != b.str)
		else if (op == "<") r = (a.str < b.str)
		else if (op == ">") r = (a.str > b.str)
		else if (op == "<=") r = (a.str <= b.str)
		else r = (a.str >= b.str)
		return(r ? _sqldta_T() : _sqldta_F())
	}
	if (a.lit) {
		a = b0
		b = a0
		op = _sqldta_mirror(op)
	}
	A = a.sql
	if (b.lit) {
		if (b.nul == 2) {
			if (op == "==" || op == "<=") return("(" + A + " IS NULL OR " + A + " = " + E + ")")
			if (op == "!=" || op == ">") return("(" + A + " IS NOT NULL AND " + A + " <> " + E + ")")
			if (op == ">=") return(_sqldta_T())
			return(_sqldta_F())
		}
		B = A + C + _sqldta_sqlop(op) + " " + b.sql
		if (op == "==" || op == ">" || op == ">=") return("(" + B + ")")
		return("(" + B + " OR " + A + " IS NULL)")
	}
	return("(ISNULL(" + A + ", " + E + ")" + C + _sqldta_sqlop(op) + " ISNULL(" + b.sql + ", " + E + "))")
}

// A dt or time column a compared with b, which is a literal or a column of
// the same kind
string scalar _sqldta_cmpdt(string scalar op, struct _sqldta_val scalar a, struct _sqldta_val scalar b)
{
	string scalar msg

	msg = "a date-time or time column can be compared only with a number, tc() or another column of the same kind"
	if (b.lit) {
		if (b.kind != "num" && b.kind != "dt") _sqldta_fail(msg)
		return(_sqldta_cmpdtlit(op, a, (b.nul == 2 ? . : b.num)))
	}
	if (b.kind != a.kind) _sqldta_fail(msg)
	return(_sqldta_cmpnum(op, _sqldta_mk(_sqldta_dtval(a), "num", 1, 0), _sqldta_mk(_sqldta_dtval(b), "num", 1, 0)))
}

// A date compared with a date-time is refused: Stata would compare days with
// milliseconds, which is almost never meant
void _sqldta_datedt(struct _sqldta_val scalar a, struct _sqldta_val scalar b)
{
	struct _sqldta_val scalar d, c

	if (a.kind == "date") {
		d = a
		c = b
	}
	else {
		d = b
		c = a
	}
	if (d.lit && !c.lit) _sqldta_fail("td() gives a date in days, but a date-time column holds milliseconds; use tc(), as in x >= tc(01jan2020 00:00), or compare dofc(x) with td()")
	if (c.lit && !d.lit) _sqldta_fail("tc() gives a date-time in milliseconds, but a date column holds days; use td()")
	_sqldta_fail("a date cannot be compared with a date-time; use dofc() to take the date of a date-time column")
}

struct _sqldta_val scalar _sqldta_cmp(string scalar op0, struct _sqldta_val scalar a0, struct _sqldta_val scalar b0)
{
	struct _sqldta_val scalar a, b
	string scalar op

	op = (op0 == "~=" ? "!=" : op0)
	a = a0
	b = b0
	if (a.kind == "bool" || b.kind == "bool") _sqldta_fail("a condition cannot be compared with a value; combine conditions with & or |")
	if ((a.kind == "date" && b.kind == "dt") || (a.kind == "dt" && b.kind == "date")) _sqldta_datedt(a, b)
	if (_sqldta_istime(a) && !a.lit) return(_sqldta_mkbool(_sqldta_cmpdt(op, a, b)))
	if (_sqldta_istime(b) && !b.lit) return(_sqldta_mkbool(_sqldta_cmpdt(_sqldta_mirror(op), b, a)))
	// What remains of tc() is a literal number of milliseconds
	if (a.kind == "dt") a.kind = "num"
	if (b.kind == "dt") b.kind = "num"
	if (a.kind == "date" && b.kind == "num") b = _sqldta_num2date(b)
	if (b.kind == "date" && a.kind == "num") a = _sqldta_num2date(a)
	if (a.kind != b.kind) _sqldta_fail("type mismatch: a string is compared with a number or a date")
	if (a.kind == "str") return(_sqldta_mkbool(_sqldta_cmpstr(op, a, b)))
	return(_sqldta_mkbool(_sqldta_cmpnum(op, a, b)))
}

// inrange() is true only when the value is known to lie between the bounds,
// so a missing value never matches
struct _sqldta_val scalar _sqldta_inrange(struct _sqldta_val scalar z0, struct _sqldta_val scalar lo0, struct _sqldta_val scalar hi0)
{
	struct _sqldta_val scalar z, lo, hi
	string scalar Z
	real scalar r

	z = z0
	lo = lo0
	hi = hi0
	if (_sqldta_istime(z) && !z.lit) {
		if (!lo.lit || !hi.lit || lo.nul != 0 || hi.nul != 0 || !anyof(("num", "dt"), lo.kind) || !anyof(("num", "dt"), hi.kind)) _sqldta_fail("inrange() of a date-time or time column needs two bounds that are numbers or tc() date-times")
		return(_sqldta_mkbool(_sqldta_sqland(_sqldta_dtge(z, _sqldta_dtceil(lo.num, z.type)), _sqldta_dtlt(z, _sqldta_dtceil(floor(hi.num) + 1, z.type)))))
	}
	if (z.kind == "date" && (lo.kind == "dt" || hi.kind == "dt")) _sqldta_fail("tc() gives a date-time in milliseconds, but a date column holds days; use td()")
	if (z.kind == "dt") z.kind = "num"
	if (lo.kind == "dt") lo.kind = "num"
	if (hi.kind == "dt") hi.kind = "num"
	if (z.kind == "date") {
		if (lo.kind == "num") lo = _sqldta_num2date(lo)
		if (hi.kind == "num") hi = _sqldta_num2date(hi)
	}
	if (!lo.lit || !hi.lit || lo.nul != 0 || hi.nul != 0) _sqldta_fail("inrange() needs two bounds that are numbers, td() dates or strings other than " + char(34) + char(34))
	if (z.kind == "bool" || z.kind != lo.kind || z.kind != hi.kind) _sqldta_fail("type mismatch in inrange()")
	if (z.lit) {
		if (z.kind == "str") r = (z.str != "" && z.str >= lo.str && z.str <= hi.str)
		else r = (z.nul != 2 && z.num >= lo.num && z.num <= hi.num)
		return(_sqldta_mkbool(r ? _sqldta_T() : _sqldta_F()))
	}
	Z = z.sql + (z.kind == "str" ? " COLLATE Latin1_General_BIN2" : "")
	return(_sqldta_mkbool("(" + Z + " >= " + lo.sql + " AND " + Z + " <= " + hi.sql + ")"))
}

struct _sqldta_val scalar _sqldta_substr(struct _sqldta_val scalar s, struct _sqldta_val scalar n1, struct _sqldta_val scalar n2)
{
	real scalar len

	len = .
	if (s.kind != "str") _sqldta_fail("substr() needs a string")
	if (!(n1.lit && n1.kind == "num" && n1.nul == 0 && n1.num >= 1 && n1.num == floor(n1.num))) _sqldta_fail("substr() needs a whole-number start position of 1 or more")
	if (n2.lit && n2.kind == "num" && n2.nul == 2) len = .
	else if (n2.lit && n2.kind == "num" && n2.nul == 0 && n2.num >= 0 && n2.num == floor(n2.num)) len = n2.num
	else _sqldta_fail("substr() needs a whole-number length of 0 or more, or .")
	if (s.lit) return(_sqldta_strlit(substr(s.str, n1.num, len)))
	return(_sqldta_mk("SUBSTRING(" + s.sql + ", " + strtrim(strofreal(n1.num, "%12.0f")) + ", " + strtrim(strofreal(len < . ? len : 2147483647, "%12.0f")) + ")", "str", 1, 0))
}

struct _sqldta_val scalar _sqldta_strfn(string scalar fn, struct _sqldta_val scalar v)
{
	string scalar f, s

	if (v.kind != "str") _sqldta_fail(fn + "() needs a string")
	if (anyof(("strlower", "lower", "ustrlower"), fn)) f = "LOWER"
	else if (anyof(("strupper", "upper", "ustrupper"), fn)) f = "UPPER"
	else if (anyof(("strltrim", "ltrim", "ustrltrim"), fn)) f = "LTRIM"
	else if (anyof(("strrtrim", "rtrim", "ustrrtrim"), fn)) f = "RTRIM"
	else f = "TRIM"
	if (v.lit) {
		if (f == "LOWER") s = ustrlower(v.str)
		else if (f == "UPPER") s = ustrupper(v.str)
		else if (f == "LTRIM") s = strltrim(v.str)
		else if (f == "RTRIM") s = strrtrim(v.str)
		else s = strtrim(v.str)
		return(_sqldta_strlit(s))
	}
	if (f == "TRIM") return(_sqldta_mk("LTRIM(RTRIM(" + v.sql + "))", "str", 1, 0))
	return(_sqldta_mk(f + "(" + v.sql + ")", "str", 1, 0))
}

struct _sqldta_val scalar _sqldta_datefn(string scalar fn, struct _sqldta_val scalar v)
{
	real scalar x

	if (_sqldta_istime(v)) _sqldta_fail(fn + "() needs a date; for a date-time column x, write " + fn + "(dofc(x))")
	if (v.kind != "date") _sqldta_fail(fn + "() needs a date column or td()")
	if (v.lit) {
		if (v.nul == 2) return(_sqldta_mk("NULL", "num", 2, 1))
		if (fn == "year") x = year(v.num)
		else if (fn == "month") x = month(v.num)
		else x = day(v.num)
		return(_sqldta_numlit(x))
	}
	return(_sqldta_mk(strupper(fn) + "(" + v.sql + ")", "num", 1, 0))
}

real scalar _sqldta_isop(struct _sqldta_tok scalar t, string scalar op)
{
	return(t.ty[t.pos] == "op" && t.va[t.pos] == op)
}

real scalar _sqldta_isrelop(struct _sqldta_tok scalar t)
{
	return(t.ty[t.pos] == "op" && anyof(("==", "!=", "~=", "<", ">", "<=", ">="), t.va[t.pos]))
}

void _sqldta_unexpected(struct _sqldta_tok scalar t)
{
	if (t.ty[t.pos] == "eof") _sqldta_fail("the expression ends too early")
	if (t.ty[t.pos] == "op" && t.va[t.pos] == "-") _sqldta_fail("arithmetic (-) is not supported")
	_sqldta_fail("unexpected " + t.va[t.pos])
}

// The parser functions below write their result into r. _sqldta_func and
// _sqldta_primary call _sqldta_or, which is defined after them.

void _sqldta_func(struct _sqldta_tok scalar t, string scalar f, struct _sqldta_val scalar r)
{
	struct _sqldta_val rowvector a
	struct _sqldta_val scalar v
	real scalar n, i
	string scalar fn, s

	a = _sqldta_val(1, 256)
	n = 0
	t.pos = t.pos + 1
	if (!_sqldta_isop(t, ")")) {
		while (1) {
			n++
			if (n > 256) _sqldta_fail(f + "() has too many arguments")
			_sqldta_or(t, v)
			a[n] = v
			if (!_sqldta_isop(t, ",")) break
			t.pos = t.pos + 1
		}
	}
	if (!_sqldta_isop(t, ")")) _sqldta_fail("a parenthesis is not closed after " + f + "(")
	t.pos = t.pos + 1

	fn = strlower(f)
	if (fn == "missing") {
		if (n < 1) _sqldta_fail("missing() needs at least one argument")
		s = _sqldta_ismiss(a[1])
		for (i = 2; i <= n; i++) s = s + " OR " + _sqldta_ismiss(a[i])
		r = _sqldta_mkbool("(" + s + ")")
		return
	}
	if (fn == "inlist") {
		if (n < 2) _sqldta_fail("inlist() needs at least two arguments")
		v = _sqldta_cmp("==", a[1], a[2])
		s = _sqldta_bool(v)
		for (i = 3; i <= n; i++) {
			v = _sqldta_cmp("==", a[1], a[i])
			s = s + " OR " + _sqldta_bool(v)
		}
		r = _sqldta_mkbool("(" + s + ")")
		return
	}
	if (fn == "inrange") {
		if (n != 3) _sqldta_fail("inrange() needs three arguments")
		r = _sqldta_inrange(a[1], a[2], a[3])
		return
	}
	if (fn == "substr" || fn == "usubstr") {
		if (n != 3) _sqldta_fail(f + "() needs three arguments")
		r = _sqldta_substr(a[1], a[2], a[3])
		return
	}
	if (anyof(("strlower", "lower", "ustrlower", "strupper", "upper", "ustrupper", "strtrim", "trim", "ustrtrim", "strltrim", "ltrim", "ustrltrim", "strrtrim", "rtrim", "ustrrtrim"), fn)) {
		if (n != 1) _sqldta_fail(f + "() needs one argument")
		r = _sqldta_strfn(fn, a[1])
		return
	}
	if (fn == "year" || fn == "month" || fn == "day") {
		if (n != 1) _sqldta_fail(f + "() needs one argument")
		r = _sqldta_datefn(fn, a[1])
		return
	}
	if (fn == "dofc") {
		if (n != 1) _sqldta_fail(f + "() needs one argument")
		r = _sqldta_dofc(a[1])
		return
	}
	_sqldta_fail(f + "() is not supported")
}

void _sqldta_primary(struct _sqldta_tok scalar t, struct _sqldta_val scalar r)
{
	struct _sqldta_val scalar v
	string scalar ty, va
	real matrix p
	real scalar x

	ty = t.ty[t.pos]
	va = t.va[t.pos]
	if (ty == "num") {
		t.pos = t.pos + 1
		r = _sqldta_mk(va, "num", 0, 1)
		r.num = strtoreal(va)
		return
	}
	if (ty == "miss") {
		t.pos = t.pos + 1
		r = _sqldta_mk("NULL", "num", 2, 1)
		return
	}
	if (ty == "str") {
		t.pos = t.pos + 1
		r = _sqldta_strlit(va)
		return
	}
	if (ty == "td") {
		t.pos = t.pos + 1
		v = _sqldta_mk("", "num", 0, 1)
		v.num = date(va, "DMY")
		if (v.num >= .) _sqldta_fail("td(" + va + ") is not a date; write it as, for example, td(01jan2020)")
		r = _sqldta_num2date(v)
		return
	}
	if (ty == "tc") {
		t.pos = t.pos + 1
		x = _sqldta_clock(va)
		if (x >= .) _sqldta_fail("tc(" + va + ") is not a date and time; write it as, for example, tc(01jan2020 13:45:30.123)")
		r = _sqldta_numlit(x)
		r.kind = "dt"
		return
	}
	if (ty == "name") {
		t.pos = t.pos + 1
		if (_sqldta_isop(t, "(")) {
			_sqldta_func(t, va, r)
			return
		}
		p = selectindex(t.lcols :== ustrlower(va))
		if (length(p) == 0) _sqldta_fail("column " + va + " not found")
		if (t.kinds[p[1]] == "other") _sqldta_fail("column " + va + " has a SQL data type that the if qualifier does not support")
		r = _sqldta_mk("[" + t.cols[p[1]] + "]", t.kinds[p[1]], 1, 0)
		if (_sqldta_istime(r)) {
			r.type = t.types[p[1]]
			if (r.type == "datetimeoffset") {
				r.sql = "CAST(" + r.sql + " AS datetime2(7))"
				r.type = "datetime2"
			}
		}
		return
	}
	if (_sqldta_isop(t, "(")) {
		t.pos = t.pos + 1
		_sqldta_or(t, r)
		if (!_sqldta_isop(t, ")")) _sqldta_fail("a parenthesis is not closed")
		t.pos = t.pos + 1
		if (!r.lit && r.kind != "bool") r.sql = "(" + r.sql + ")"
		return
	}
	_sqldta_unexpected(t)
}

void _sqldta_unary(struct _sqldta_tok scalar t, struct _sqldta_val scalar r)
{
	struct _sqldta_val scalar v

	if (_sqldta_isop(t, "!") || _sqldta_isop(t, "~")) {
		t.pos = t.pos + 1
		_sqldta_unary(t, v)
		r = _sqldta_not(v)
		return
	}
	if (_sqldta_isop(t, "-")) {
		t.pos = t.pos + 1
		_sqldta_unary(t, v)
		if (v.kind != "num") _sqldta_fail("a minus sign applies only to numbers")
		if (v.lit && v.nul == 2) {
			r = v
			return
		}
		if (v.lit) {
			r = _sqldta_numlit(-v.num)
			return
		}
		r = v
		r.sql = "(-" + v.sql + ")"
		return
	}
	_sqldta_primary(t, r)
}

void _sqldta_rel(struct _sqldta_tok scalar t, struct _sqldta_val scalar r)
{
	struct _sqldta_val scalar a, b
	string scalar op

	_sqldta_unary(t, a)
	if (_sqldta_isrelop(t)) {
		op = t.va[t.pos]
		t.pos = t.pos + 1
		_sqldta_unary(t, b)
		if (_sqldta_isrelop(t)) _sqldta_fail("chained comparisons such as a < b < c are not supported")
		r = _sqldta_cmp(op, a, b)
		return
	}
	r = a
}

void _sqldta_and(struct _sqldta_tok scalar t, struct _sqldta_val scalar r)
{
	struct _sqldta_val scalar b

	_sqldta_rel(t, r)
	while (_sqldta_isop(t, "&")) {
		t.pos = t.pos + 1
		_sqldta_rel(t, b)
		r = _sqldta_mkbool("(" + _sqldta_bool(r) + " AND " + _sqldta_bool(b) + ")")
	}
}

void _sqldta_or(struct _sqldta_tok scalar t, struct _sqldta_val scalar r)
{
	struct _sqldta_val scalar b

	_sqldta_and(t, r)
	while (_sqldta_isop(t, "|")) {
		t.pos = t.pos + 1
		_sqldta_and(t, b)
		r = _sqldta_mkbool("(" + _sqldta_bool(r) + " OR " + _sqldta_bool(b) + ")")
	}
}

// Splits the local macro 0 of sqldta, which starts with if, into the
// expression, put in the local ifexp, and the options, put back in 0. The
// expression ends at the first comma outside parentheses and double quotes.
void _sqldta_splitif()
{
	string scalar s, c
	real scalar i, n, depth, inq

	s = strtrim(st_local("0"))
	if (substr(s, 1, 2) == "if") s = substr(s, 3, .)
	n = strlen(s)
	depth = 0
	inq = 0
	for (i = 1; i <= n; i++) {
		c = substr(s, i, 1)
		if (c == char(34)) inq = !inq
		else if (!inq) {
			if (c == "(") depth++
			else if (c == ")") depth--
			else if (c == "," && depth == 0) break
		}
	}
	st_local("ifexp", strtrim(substr(s, 1, i - 1)))
	st_local("0", (i <= n ? substr(s, i, .) : ""))
}

// Translates the if qualifier expr0, using the column names in cols, their
// kinds in kinds and their SQL types in types, and puts the T-SQL condition in
// the local macro named by out
void _sqldta_if(string scalar expr0, string scalar cols, string scalar kinds, string scalar types, string scalar out)
{
	struct _sqldta_tok scalar t
	struct _sqldta_val scalar v
	string scalar expr

	expr = strtrim(expr0)
	if (substr(expr, 1, 3) == "if " || expr == "if") expr = strtrim(substr(expr, 3, .))
	if (expr == "") _sqldta_fail("the expression is empty")
	t.cols = tokens(cols)
	t.lcols = ustrlower(t.cols)
	t.kinds = tokens(kinds)
	t.types = tokens(types)
	_sqldta_lex(expr, t)
	t.pos = 1
	_sqldta_or(t, v)
	if (t.ty[t.pos] != "eof") _sqldta_unexpected(t)
	st_local(out, _sqldta_bool(v))
}

end
