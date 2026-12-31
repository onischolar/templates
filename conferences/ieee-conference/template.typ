#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let fmt=meta.at("conference_format",default:"standard")
  let infocom=fmt=="infocom-review"
  let csf=fmt in ("csf-review","csf-final")
  let isit=fmt in ("isit-review","isit-final")
  let blind=meta.is_blind
  let export-file=if infocom or csf or isit or fmt in ("fie-review","fie-final","itw") {"complete"} else if meta.at("export_file",default:"complete") in ("complete","main","supplement"){meta.at("export_file",default:"complete")}else{"complete"}
  let supplement=export-file=="supplement"
  let authors=if blind{()}else{meta.authors}
  let compsoc=fmt=="compsoc"
  let post-bib=fmt in ("isc","noms","dsaa","csf-review","csf-final")
  let re=fmt=="re"
  let saner=fmt=="saner"
  let services=fmt=="services"
  let haptics=fmt=="haptics"
  let edge=fmt=="sec"
  let wiopt=fmt=="wiopt"
  let whc=fmt=="whc"
  let pes=fmt=="pes"
  let wptce=fmt=="wptce"
  let biocas=fmt=="biocas"
  let a4=biocas or fmt in ("word-a4","ddecs","fie-review","fie-final","icce-asia","tale") or (not (infocom or re or services or fmt in ("models","oceans","itw","word-letter") or haptics or edge or pes or fmt in ("dsaa","dyspan","cluster")) and meta.at("a4",default:false)==true)
  let anonymous-label=not (infocom or fmt=="fie-review") and meta.at("anonymous_label",default:"empty")=="anonymous"
  let funding-at-end=wptce or (not (haptics or pes) and meta.at("funding_location",default:"first-page")=="end")
  let sheet-width=if a4{210mm}else{8.5in}
  let sheet-height=if a4{297mm}else{11in}
  let width=if fmt=="cluster"{522pt}else if pes{509.9pt}else if edge {6.5in}else if fmt in ("word-a4","word-letter") or biocas{sheet-width - 90.7pt}else if compsoc { sheet-width - 1.5in } else {43*12*72/72.27*1pt}
  let gutter=if fmt=="cluster"{18pt}else if pes{12.4pt}else if edge {18pt}else if fmt in ("word-a4","word-letter") or biocas{18pt}else if compsoc { .25in } else {12*72/72.27*1pt}
  let height=if fmt=="cluster"{sheet-height - 126pt}else if pes{674pt}else if edge {9in}else if fmt in ("word-a4","word-letter"){sheet-height - 126pt}else if biocas{sheet-height - 99pt}else if compsoc { sheet-height - 2in } else {56*12*72/72.27*1pt}
  let top-margin=if fmt=="cluster"{54pt}else if pes{54pt}else if edge {1in}else if fmt in ("word-a4","word-letter"){54pt}else if biocas{27pt}else if compsoc {1in} else {54pt+(9.25in - height)/2}
  let margins=(x:(sheet-width - width)/2,top:top-margin,bottom:sheet-height - height - top-margin)
  let setup=(width:sheet-width,height:sheet-height,margin:margins,header:none,footer:if fmt in ("standard","host","word-a4","word-letter") and not blind and not supplement and meta.at("conference_copyright",default:"")!="" {
    context if counter(page).get().first()==1 {align(left,text(font:latin-serif,size:8pt,meta.conference_copyright))}
  }else if edge or (fmt=="cluster" and blind) {context align(center,text(size:9pt,counter(page).display("1")))}else{none},numbering:none)
  let title=if fmt in ("fie-review","fie-final") and meta.at("fie_track",default:"full")=="wip" and meta.title!="" and not meta.title.starts-with("WIP:"){"WIP: "+meta.title}else if csf and meta.at("csf_sok",default:false) and meta.title!="" and not meta.title.starts-with("SoK:"){ "SoK: "+meta.title }else if fmt=="vnc" and meta.at("vnc_kind",default:"regular") in ("poster","demo") and not meta.title.starts-with(if meta.at("vnc_kind")=="poster"{"Poster:"}else{"Demo:"}){(if meta.at("vnc_kind")=="poster"{"Poster: "}else{"Demo: "})+meta.title}else{meta.title}
  set document(title:title,author:if supplement{()}else{authors.map(a=>a.name)})
  set page(..setup,columns:2)
  set columns(gutter:gutter)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set text(overhang:false) if edge
  set par(justify:true,leading:if fmt in ("word-a4","word-letter"){1pt}else if edge or wiopt or pes {1pt}else if biocas{1pt}else if compsoc{1.2pt}else{2pt},spacing:if fmt in ("word-a4","word-letter"){6pt}else if edge or wiopt{1pt}else if biocas{7pt}else if compsoc{1.2pt}else{2pt},first-line-indent:(amount:if fmt in ("word-a4","word-letter") or biocas or pes{14.4pt}else{10pt},all:true))
  let nums=(..a)=>{
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:if compsoc{"1.1."}else{nums})
  set heading(outlined:false) if wiopt
  let caps(c)={show regex("[a-z]+"):x=>text(size:if wiopt{1em}else{.8em},upper(x.text));c}
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(depth:1):h=>block(width:100%,sticky:true,above:if fmt in ("word-a4","word-letter") or biocas{8pt}else if compsoc{11.2pt}else{7pt},below:if fmt in ("word-a4","word-letter") or biocas{4pt}else if compsoc{11.2pt}else{3pt},{
    set par(first-line-indent:0pt)
    if compsoc { align(left,text(size:12pt,weight:"bold",titled(h))) } else { align(center,text(size:10pt,weight:"regular",caps(titled(h)))) }
  })
  show heading.where(depth:2):h=>block(sticky:true,above:if fmt in ("word-a4","word-letter") or biocas{6pt}else if compsoc{11.2pt}else{7pt},below:if fmt in ("word-a4","word-letter") or biocas{3pt}else if compsoc{11.2pt}else{3pt},{
    set par(first-line-indent:0pt)
    if compsoc { text(size:11pt,weight:"bold",titled(h)) } else { text(size:10pt,style:"italic",weight:"regular",titled(h)) }
  })
  show heading.where(depth:3):h=>context{
    let n=counter(heading).at(h.location())
    if compsoc { text(size:10pt,weight:"bold",[#numbering(h.numbering,..n) #h.body. ]) } else { text(size:10pt,weight:"regular",style:"italic",[#numbering(h.numbering,..n) #h.body: ]) }
  }
  show heading.where(depth:4):set heading(numbering:none) if compsoc
  show heading.where(depth:4):it=>context{
    let n=counter(heading).at(it.location())
    if compsoc { text(size:10pt,weight:"regular",[#it.body. ]) } else { text(size:10pt,weight:"regular",style:"italic",[#numbering(it.numbering,..n) #it.body: ]) }
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:if fmt in ("word-a4","word-letter"){[. ]}else if pes{[. #h(.25em)]}else if compsoc{[. ]}else{h(.45em)})
  show figure.where(kind:image):set figure(supplement:if compsoc{[Figure]}else{[Fig.]})
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:if compsoc{"1"}else{"I"})
  show figure.where(kind:table):set figure.caption(position:top)
  show selector(figure.caption).or(table).or(footnote.entry):set text(size:if wiopt or isit or fmt=="host"{10pt}else{8pt})
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    if compsoc or pes or fmt in ("word-a4","word-letter") { [#it.supplement #it.counter.display(it.numbering). #if pes or fmt in ("word-a4","word-letter"){h(1.5em)}#caps(it.body)] } else { [#it.supplement #it.counter.display(it.numbering)];linebreak();caps(it.body) }
  }))
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set par(first-line-indent:0pt)
  show footnote.entry:item=>if compsoc {
    set text(size:8pt)
    [#counter(footnote).at(item.note.location()).first(). #item.note.body]
  } else {item}
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    if wiopt{l.body}else{l}
  }
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}).join("; ")
  let memberships=meta.at("haptics_memberships",default:"").split(regex("\\s*;\\s*"))
  let author-block(a)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:if fmt in ("word-a4","word-letter") or biocas{1.35pt}else{2pt},spacing:2pt)
    set text(size:9pt) if fmt in ("word-a4","word-letter") or biocas
    text(size:if fmt in ("word-a4","word-letter") or biocas{9pt}else{11pt},a.name + (if meta.at("mark_corresponding",default:false) and a.at("corresponding",default:false){"*"}else{""}) + if fmt=="models" and a.at("orcid",default:"")!="" { [ #link("https://orcid.org/"+a.orcid.replace("https://orcid.org/",""),a.orcid)] } else { [] })
    for key in (("department","affiliation","location","email","orcid") + (if fmt in ("standard","word-a4","word-letter"){("address","present_address","note")}else{()})).filter(x=>fmt!="models" or x!="orcid"){
      let v=if key=="affiliation"{a.at("affiliation_list",default:()).map(u=>{let n=u.at("name_en",default:"");if n in (none,""){u.name}else{n}}).join("; ")}else{a.at(key,default:"")}
      if v!=""{
        linebreak()
        if key=="department" or key=="affiliation"{if fmt in ("word-a4","word-letter") or biocas{emph(v)}else{v}}
        else if key=="email"{link("mailto:"+v,v)}
        else{v}
      }
    }
    if meta.at("mark_corresponding",default:false) and a.at("corresponding",default:false){linebreak();text("*Corresponding author")}
  }))
  let pes-card(group)=align(center,block({
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    group.map(a=>text(size:11pt,a.name)).join(linebreak())
    linebreak()
    let deps=group.map(a=>a.at("department",default:"")).filter(x=>x not in ("",none)).dedup()
    let unit=affiliations(group.first())
    let locations=group.map(a=>a.at("location",default:a.at("country",default:""))).filter(x=>x not in ("",none)).dedup()
    let emails=group.map(a=>a.at("email",default:"")).filter(x=>x not in ("",none)).dedup()
    if deps.len()>0{deps.join("; ");linebreak()}
    if unit!=""{unit;linebreak()}
    if locations.len()>0{locations.join("; ");linebreak()}
    if emails.len()>0{emails.map(e=>link("mailto:"+e,e)).join([, ])}
  }))
  let front={
    set par(first-line-indent:0pt,leading:if biocas{1.35pt}else if pes{3.6pt}else{4pt},justify:false)
    if compsoc {v(22.4pt)}
    if biocas{v(5pt)}
    align(center,block(below:if pes{21pt}else{10pt},text(size:if compsoc{14pt}else{24pt},weight:if compsoc{"bold"}else{"regular"},title)))
    if blind and haptics {
      align(center,text(size:11pt)[Anonymous Authors])
      v(3pt)
    } else if blind and whc {
      align(center,block({text(size:11pt)[Anonymous Authors];linebreak();text(size:10pt)[Anonymous Affiliations]}))
      v(3pt)
    }
    else if blind and (re or fmt=="icalt") {v(if re {42pt} else {66pt * int(meta.at("icalt_author_rows",default:"1"))})}
    else if blind and anonymous-label { align(center,text(size:11pt,[Anonymous Authors])) }
    if haptics and authors.len()>0 {
      let people=authors.enumerate().map(((i,a))=>{
        let member=a.at("membership",default:memberships.at(i,default:""))
        [#a.name#if member not in ("","-",none){[, #emph(member)]}]
      })
      align(center,text(size:11pt,people.join([, ],last:[ and ])))
      v(3pt)
    } else if pes and authors.len()>0{
      let groups=authors.map(affiliations).dedup().map(u=>authors.filter(a=>affiliations(a)==u))
      for row in groups.chunks(2){
        grid(columns:row.map(_=>1fr),column-gutter:36pt,..row.map(pes-card))
        v(6pt)
      }
    } else if authors.len()>0{
      let limit=calc.min(if fmt=="word-letter"{4}else{3},authors.len())
      for group in authors.chunks(limit){
        let layout-cols=group.map(_=>1fr)
        grid(columns:layout-cols,column-gutter:if fmt=="word-letter"{10.8pt}else if fmt=="word-a4"{36pt}else{8pt},row-gutter:5pt,..group.map(author-block))
        v(3pt)
      }
    }
  }
  let appendix-content()={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if compsoc {
      show heading.where(depth:1):item=>context block(width:100%,sticky:true,above:11.2pt,below:11.2pt,{
        set par(first-line-indent:0pt)
        text(size:12pt,weight:"bold",[Appendix #numbering("A.",counter(heading).at(item.location()).first())])
        linebreak()
        text(size:12pt,weight:"bold",item.body)
      })
      oni-run-in-headings(slots.appendix,levels:(3,4))
    }
    else {oni-run-in-headings(slots.appendix,levels:(3,4))}
  }
  if not supplement{
  context{
    if measure(front,width:width).height>height - 36pt{
      set page(..setup,columns:1)
      front
    }else{
      place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    }
  }
  let fund=if blind{""}else{meta.at("funding",default:"")}
  if haptics {
    let contact-note = if blind {[Anonymous Affiliations]} else {
      authors.map(a=>{
        let fields=(a.at("department",default:""),affiliations(a),a.at("location",default:""),a.at("email",default:"")).filter(v=>v not in ("",none))
        if fields.len()>0 {[#a.name: #fields.join(", ").]}
      }).filter(x=>x!=none and x!=[]).join(parbreak())
    }
    if contact-note not in (none,[],[ ]) or (fund!="" and not funding-at-end) {
      footnote(numbering:n=>none,{
        contact-note
        if fund!="" and not funding-at-end {parbreak();fund}
      })
      counter(footnote).update(0)
    }
  } else if fund!="" and not funding-at-end{footnote(numbering:n=>none,fund);counter(footnote).update(0)}
  set par.line(numbering:"1",number-clearance:5pt,numbering-scope:"document") if fmt=="csf-review"
  show figure:set par.line(numbering:none) if fmt=="csf-review"
  show table:set par.line(numbering:none) if fmt=="csf-review"
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  if abstracts.len()>0{
    block({set text(size:if wiopt or isit or fmt=="host"{10pt}else{9pt},weight:"bold");set par(first-line-indent:0pt,leading:if fmt in ("word-a4","word-letter") or biocas or pes{1.35pt}else if compsoc{2.5pt}else{2pt})
      if fmt in ("word-a4","word-letter") or biocas{h(13.6pt)}
      [#emph[Abstract]—#if fmt=="isit-review" and meta.at("isit_student_award",default:false){[THIS PAPER IS ELIGIBLE FOR THE STUDENT PAPER AWARD. ];linebreak()}#abstracts.join(parbreak())]})
  }
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  if terms.len()>0{
    if compsoc and abstracts.len()>0 {v(5.6pt)}
    block({set text(size:if wiopt or isit or fmt=="host"{10pt}else{9pt},weight:"bold");set text(style:"italic") if fmt in ("word-a4","word-letter");set par(first-line-indent:0pt,leading:if fmt in ("word-a4","word-letter") or biocas or pes{1.35pt}else if compsoc{2.5pt}else{2pt})
      if fmt in ("word-a4","word-letter") or biocas{h(13.6pt)}
    [#if fmt in ("word-a4","word-letter"){[Keywords]}else{emph[Index Terms]}—#terms.sorted(key:x=>lower(x)).join(", ")]})}
  oni-run-in-headings(slots.body,levels:(3,4))
  let data=slots.at(if blind {"anonymous-data-availability"} else {"data-availability"},default:none)
  if saner and data not in (none,[],[ ]){heading(numbering:none)[Data Availability];data}
  if not post-bib and export-file=="complete" and "appendix" in slots{
    if not compsoc{heading(numbering:none)[Appendix]}
    else if not slots.appendix.at("children",default:(slots.appendix,)).any(x=>x.func()==heading and x.depth==1) {heading(numbering:none)[Appendix]}
    appendix-content()
  }
  if export-file=="main" and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic",if fmt=="pcs"{[PCS does not accept separate supplementary material. Select Complete manuscript to include permitted appendix content within the five-page limit, or Separate appendix for your own records only.]}else if whc{[Supplementary appendix is not included in this main paper. Select Separate appendix for the supplementary file.]}else{[Appendix not included in the main paper. Select Complete manuscript to inspect it, or Separate appendix if your conference accepts it.]})) }
  if not saner and not re and data not in (none,[],[ ]){heading(numbering:none)[Data Availability];data}
  if slots.at(if blind {"anonymous-ethics-approval"} else {"ethics-approval"},default:none) not in (none,[],[ ]) {heading(numbering:none)[Ethics Approval];slots.at(if blind {"anonymous-ethics-approval"} else {"ethics-approval"})}
  if re {heading(numbering:none)[Data Availability Statement];if data not in (none,[],[ ]){data}}
  let ai=slots.at(if meta.is_blind {"ai-use-blind"} else {"ai-use"},default:none)
  let ai-in-ack=(fmt in ("standard","word-a4","word-letter","oceans","fie-final","icce-asia","tale","dsaa","vnc","dyspan","cluster","models","host","ddecs","pcs","vlsi-dat") or (fmt in ("ifip","secon") and not blind) or re or saner or services or whc or haptics or pes or wptce or csf or isit) and ai not in (none,[],[ ])
  let anonymous-ack=if fmt in ("isc","ifip","secon","vlsi-dat","ijcb","avss","rfid-review","fie-review") and blind{none}else{slots.at("anonymous-acknowledgements",default:none)}
  if (not blind and ("acknowledgements" in slots or (funding-at-end and fund!=""))) or anonymous-ack not in (none,[],[ ]) or ai-in-ack{
    heading(numbering:none)[Acknowledgment]
    if not blind {
      if funding-at-end and fund!=""{fund;parbreak()}
      if "acknowledgements" in slots{slots.acknowledgements;parbreak()}
    }
    if anonymous-ack not in (none,[],[ ]){anonymous-ack}
    if ai-in-ack{parbreak();ai}
  }
  if re and blind {v(24pt)}
  if fmt=="itw" or ((infocom or fmt=="isc" or fmt in ("noms","rfid-review","fie-review") or (fmt in ("ifip","secon") and blind)) and ai not in (none,[],[ ])) {heading(numbering:none,if fmt=="itw"{[AI Statement]}else if infocom or fmt=="noms"{[Use of AI Disclosure]}else{[AI Use]});if ai not in (none,[],[ ]){ai}}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:if wiopt or isit or fmt=="host"{10pt}else{8pt},leading:if fmt in ("word-a4","word-letter") or biocas{1pt}else{2pt},entry-spacing:if fmt in ("word-a4","word-letter"){2.5pt}else if compsoc{4.5pt}else{0pt})}
  else if slots.at("bib_manual",default:none)!=none{heading(numbering:none)[References];if fmt in ("word-a4","word-letter"){block({set text(size:8pt);set par(first-line-indent:0pt,leading:1pt,spacing:2.5pt);slots.bib_manual})}else{slots.at("bib_manual")}}
  if not (infocom or fmt=="isc" or fmt in ("noms","rfid-review","fie-review","itw") or (fmt in ("ifip","secon") and blind)) and not ai-in-ack and ai not in (none,[],[ ]) {heading(numbering:none)[#if compsoc{[LLM Usage Statement]}else{[AI Use]}];ai}
  if post-bib and export-file=="complete" and slots.at("appendix",default:none) not in (none,[],[ ]) {
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(slots.appendix,levels:(3,4))
  }
  }else{
    place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,align(center,text(size:if compsoc{14pt}else{24pt},weight:if compsoc{"bold"}else{"regular"},title))))
    if "appendix" in slots{
      appendix-content()
    }
    if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:if wiopt or isit or fmt=="host"{10pt}else{8pt},leading:if biocas{1pt}else{2pt},entry-spacing:0pt)}
    else if slots.at("bib_manual",default:none)!=none{heading(numbering:none)[References];if fmt in ("word-a4","word-letter"){block({set text(size:8pt);set par(first-line-indent:0pt,leading:1pt,spacing:2.5pt);slots.bib_manual})}else{slots.at("bib_manual")}}
  }
}