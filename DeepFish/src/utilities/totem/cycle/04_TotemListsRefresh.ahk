
TotemListsRefresh() {
	global TotemSel1, TotemSel2, TotemSel3, TotemLblH
	if (!IsObject(TotemLblH))
		return
	tlSel := [TotemSel1, TotemSel2, TotemSel3]
	for tlK, tlCur in tlSel
		{
		tlList := ""
		tlPos := 1
		tlN := 0
		for tlI, tlOpt in StrSplit("None|Day|Night|Clearcast|Aurora|Starfall|Eclipse|Tempest|Windset|Smokescreen|Shiny|Sparkling|Mutation", "|")
			{
			tlBad := false
			for tlJ, tlOther in tlSel
				{
				if (tlJ != tlK and TotemPickClash(tlOpt, tlOther))
					tlBad := true
				}
			if (tlBad)
				continue
			tlN++
			tlList .= "|" . tlOpt
			if (tlOpt = tlCur)
				tlPos := tlN
			}
		GuiControl, 1:, TotemSel%tlK%, %tlList%
		GuiControl, 1:Choose, TotemSel%tlK%, %tlPos%
		}
}
