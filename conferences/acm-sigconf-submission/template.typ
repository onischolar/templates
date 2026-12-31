#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let b=meta.is_blind
  let venue=meta.at("venue",default:"standard")
  let cidr-final=venue=="cidr" and meta.at("cidr_stage",default:"review")=="final"
  let sigmobile=venue=="sigmobile"
  let hpdc=venue=="hpdc"
  let sigcse=venue=="sigcse"
  let sac=venue=="sac"
  let sigmod=venue=="sigmod"
  let asiaccs=venue=="asiaccs"
  let chiir=venue=="chiir"
  let hri=venue=="hri"
  let pact=venue=="pact"
  let hotnets=venue=="hotnets"
  let nime=venue=="nime"
  let codaspy=venue=="codaspy"
  let secdev=venue=="secdev"
  let spaa=venue=="spaa"
  let hscc=venue=="hscc"
  let spaa-brief=spaa and meta.at("spaa_kind",default:"regular")=="brief"
  let spaa-cover=spaa and not spaa-brief
  let export-file=meta.at("export_file",default:"standard")
  let supplement=export-file=="supplement"
  let include-appendix=export-file=="complete" or (venue=="icpe" and b) or (pact and not b) or (venue=="ictir" and b) or (nime and meta.at("nime_separate_appendix",default:false)!=true) or (not spaa-brief and venue not in ("sigmod","multimedia","mmasia","ics","icmr","icpe","hri","pact","hotnets","nime","ictir","iswc","las","vrst"))
  let category=meta.at("sigmod_type",default:"regular")
  let suffix=if not sigmod {""}else if category=="experiments"{": [Experiments & Analysis]"}else if category=="applications"{": [Data-Intensive & Data Science Application]"}else{""}
  let paper-title=if spaa-brief and not meta.title.contains("Brief Announcement"){"Brief Announcement: "+meta.title}else if spaa and meta.at("spaa_kind",default:"regular")=="full-only" and not meta.title.contains("full paper only"){meta.title+" (full paper only)"}else if ((asiaccs and meta.at("asiaccs_sok",default:false)==true) or (secdev and meta.at("secdev_sok",default:false)==true)) and not meta.title.starts-with("SoK:"){ "SoK: "+meta.title } else if suffix!="" and not meta.title.ends-with(suffix){meta.title+suffix}else if pact and meta.at("pact_tpe",default:false)==true and not meta.title.starts-with("TPE:"){ "TPE: "+meta.title }else{meta.title}
  let ewsn-prefix=if (venue=="ewsn") {("vision":"Vision Paper:","position":"Position Paper:","wip":"WiP Paper:").at(meta.at("ewsn_track",default:"full"),default:"")}else{""}
  let paper-title=if ewsn-prefix!="" and not paper-title.starts-with(ewsn-prefix){ewsn-prefix+" "+paper-title}else{paper-title}
  let g(k)=meta.at(k,default:"")
  let isca=if b and not sigmobile{g("isca_paper_id")}else{""}
  let isca-mode=venue=="isca" or isca!=""
  let isca-label=if g("isca_year")==""{[ISCA]}else{[ISCA #g("isca_year")]}
  let review=b or g("review_copy")==true
  let ruled=review and g("no_review_lines")!=true and not sigmobile and not hri and not hotnets and not spaa and venue not in ("ewsn","hotos","icail","iswc","iva","chiir","iticse","las")
  let pts=if not spaa and (sigmobile or hotnets or sac or venue=="hotos" or ((venue=="ewsn") and b) or (not (venue=="ewsn") and g("body_10pt")==true)){10pt}else{9pt}
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")).dedup()
  let aif=if b{[Anonymous Author(s)]}else if g("running_authors")!=""{g("running_authors")}else if names.len()>2{[#names.first() et al.]}else{names.join(", ")}
  let hline=context if here().page()>1{
    set text(font:if nime{("Linux Biolinum O",)+latin-sans}else if isca-mode{("Linux Libertine O",)+latin-serif}else{latin-sans},size:7pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let meeting=if g("meeting_line")!=""{g("meeting_line")}else if isca!=""{isca-label}else{""}
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:14pt,
      if calc.odd(here().page()){if g("running_title")==""{paper-title}else{g("running_title")}}else{meeting},
      if calc.odd(here().page()){meeting}else if isca!=""{[#isca-label Submission \##isca]}else{aif})
  }
  let fol=context if (review and not hri and venue not in ("iswc","iva","iticse")) or sigmobile or hotnets or spaa or venue in ("ewsn","hotos"){align(center,text(counter(page).display("1"),size:if sigmobile{10pt}else if hotnets{8pt}else{7pt}))}
  let face=if sac {("Times New Roman",)+latin-serif} else if venue in ("cidr","gecco","icail","hotos") or sigmobile or sigcse or asiaccs or chiir or venue in ("icer","iticse") or hotnets or nime or codaspy or secdev or spaa or hscc or (venue=="ewsn") or isca-mode {("Linux Libertine O",)+latin-serif} else {latin-serif.slice(3)}
  set document(title:paper-title,author:if supplement{()}else{names})
  set page(paper:if nime{"a4"}else{"us-letter"},margin:if nime{(x:53.8pt,top:82pt,bottom:76pt)}else if hotnets{(x:53.8pt,top:56.8pt,bottom:72.7pt)}else if sigmobile{(x:54pt,top:63pt,bottom:63pt)}else if venue=="hotos"{(x:54pt,top:54pt,bottom:54pt)}else if sac or (venue=="ewsn") {(x:54pt,top:72pt,bottom:72pt)}else{(x:54pt,top:82pt,bottom:74pt)},columns:2,header:if sigmobile or hotnets or venue=="hotos" or supplement{none}else{hline},header-ascent:15pt,footer:fol,footer-descent:if hotnets{-12pt}else{6pt},background:if venue=="icdcn" and b and not supplement{pdf.artifact(align(center+horizon,rotate(-45deg,text(size:36pt,fill:luma(90%),align(center,[Unpublished working draft. #linebreak() Not for distribution.])))))}else{none},numbering:none)
  set columns(gutter:if (venue=="ewsn"){18pt}else if venue=="hotos"{.33in}else if hotnets or nime{23.9pt}else{24pt})
  set text(font:face,size:pts,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:if (venue=="ewsn") and b{1pt}else{2pt},spacing:if (venue=="ewsn") and b{1pt}else{2pt},justify:true)
  show footnote.entry:set text(size:10pt) if sigmobile
  let front={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    if hotnets {v(23pt)}
    align(center,text(paper-title,size:if hotnets{20.66pt}else{17.2pt},font:if sac{face}else if venue in ("cidr","icail","hotos") or sigmobile or sigcse or asiaccs or venue=="icer" or hotnets or nime or codaspy or secdev or spaa or hscc or (venue=="ewsn") or isca-mode{("Linux Biolinum O",)+latin-sans}else{latin-sans},weight:"bold",hyphenate:venue!="ewsn"))
    if hpdc {
      align(center,text(size:17.2pt,font:latin-sans,weight:"bold",if g("hpdc_paper_type")=="tools"{[Paper Type: Tools, Data, and Operational Experience Paper]}else{[Paper Type: Regular]}))
    }
    let subtitle=if codaspy{("dataset":"Data/Toolset paper","bluesky":"Bluesky","sok":"Systematization of Knowledge").at(g("codaspy_type"),default:g("subtitle"))}else{g("subtitle")}
    if subtitle!=""{v(5pt);align(center,text(subtitle,size:12pt,font:latin-sans))}
    if b and isca-mode{
      v(6pt)
      align(center,text([#isca-label Submission #if isca!=""{strong([\##isca])} – Confidential Draft – Do NOT Distribute‼],size:12pt))
    }
    if not (b and isca-mode){v(12pt)}
    if b and sigcse {
      for row in range(1, calc.max(1, int(meta.at("anonymous_author_count", default: 1))) + 1).chunks(3) {
        grid(columns: row.map(_ => 1fr), column-gutter: 11pt,
          ..row.map(i => align(center, {
            text(size: 12pt, [Anonymous Author #i])
            linebreak()
            [Institution #i]
            linebreak()
            [Anonymous Location]
            linebreak()
            [anon#i\@example.org]
          })))
        v(8pt)
      }
    } else if b and (hpdc or venue=="icail") {
      let pid=if hpdc{g("hpdc_paper_id")}else{g("submission_id")}
      if pid!="" {align(center,text([Paper \##pid],size:12pt))}
    } else if b and not isca-mode and not hri and venue!="hotos" {
      align(center, text(if venue=="las"{[XXXX #linebreak() XXXX]}else{[Anonymous Author(s)]}, size: if hotnets{14.35pt}else{12pt}))
    } else if (sigcse or sac or nime or (venue=="ewsn")) and authors.len()>0 {
      for row in authors.chunks(3) {
        grid(columns: row.map(_ => 1fr), column-gutter: 11pt,
          ..row.map(a => align(center, {
            set text(size: 10pt)
            text(size: 12pt, a.name)
            if nime or (venue=="ewsn") {let mail=a.at("email",default:"");if mail!=""{linebreak();link("mailto:"+mail,mail)}}
            let unit = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" {u.name_en} else {u.name}).filter(u => u != "").join("; ")
            if unit != "" { linebreak(); unit } else if sigcse { linebreak() }
            let location = a.at("location", default: "")
            if location != "" { linebreak(); location }
            else if a.at("country", default: "") != "" { linebreak(); a.country }
            else if sigcse { linebreak() }
            let mail = a.at("email", default: "")
            if mail != "" and not nime and not (venue=="ewsn") { linebreak(); link("mailto:" + mail, mail) } else if sigcse { linebreak() }
          })))
        v(8pt)
      }
    } else if units.len()>0{
      let cards=units.map(u=>align(center,block({
        set text(size:10pt)
        let people=authors.filter(a=>a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")==u)
        for a in people{text(a.name,size:12pt);linebreak()}
        if u!=""{u}
        for a in people{
          let mail=a.at("email",default:"")
          if mail!=""{linebreak();link("mailto:"+mail,mail)}
        }
      })))
      for row in cards.chunks(3){grid(columns:row.map(_=>1fr),column-gutter:11pt,..row);v(8pt)}
    }
    if not b{for a in authors{let extra=(a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(v=>v not in ("",none));if extra.len()>0{align(center,text(size:9pt,[#a.name: #extra.join("; ")]))}}}
    if not b and "teaser" in slots{slots.at("teaser")}
    if b and "teaser-blind" in slots{slots.at("teaser-blind")}
  }
  if spaa-cover and not supplement{
    page(paper:"us-letter",margin:(x:54pt,top:82pt,bottom:74pt),columns:1,footer:fol,numbering:none,{
      front
      if slots.at("abstract",default:[])!=[]{block(above:12pt,below:6pt,text(weight:"bold",size:11pt)[Abstract]);slots.abstract}
      if slots.at("self-assessment",default:[])!=[]{block(above:12pt,below:6pt,text(weight:"bold",size:11pt)[Self-Assessment of Relevance]);slots.at("self-assessment")}
    })
  }else if not supplement{place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,front))}
  set par.line(numbering:if ruled{n=>text(str(n),size:6pt,fill:red)}else{none},number-clearance:16pt,numbering-scope:"document")
  show selector(table).or(footnote.entry).or(figure.caption):set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:x=>context{
    let l=x.level
    let n=if hotnets{if l==1{11.95pt}else{10pt}}else if nime{if l==1{11pt}else if l==2{10pt}else{9pt}}else if l<=2{11pt}else if sigmobile or sac{10pt}else{9pt}
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      [#text([#lead#x.body. ],style:"italic",weight:"regular")]
    }else{
      block(above:7.5pt,below:3pt,sticky:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        text(size:n,weight:"bold",[#lead#if hotnets and l==1{upper(x.body)}else{x.body}])
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);x}
  if not supplement{
  if not spaa-cover and "abstract" in slots{section([Abstract],slots.abstract)}
  if not spaa-cover and slots.at("self-assessment",default:[])!=[]{if spaa-brief and export-file!="complete"{block(text(style:"italic")[Self-assessment is not included in a brief announcement. Select a regular paper to include it.])}else{section([Self-Assessment of Relevance],slots.at("self-assessment"))}}
  if not (hotnets or nime) and (g("ccs_concepts")!="" or chiir){section([CCS Concepts],g("ccs_concepts"))}
  if meta.keywords_list.len()>0 or chiir{section([Keywords],meta.keywords_list.join(", "))}
  if b and (sigcse or venue=="icdcn") {
    section([ACM Reference Format:], [#text(size: 9pt)[Anonymous authors. #meta.title. ACM citation and DOI to be added in the final version.]])
    place(bottom + left, scope: "column", float: true, clearance: 4pt, block(width: 100%, {
      set text(size: 7pt)
      line(length: 36pt, stroke: .4pt)
      if venue=="icdcn"{text(fill:luma(45%),[Unpublished working draft. Not for distribution.])}else{[ACM copyright and DOI placeholder]}
      v(7 * 8pt)
    }))
  } else if (asiaccs or chiir) and b {
    section([ACM Reference Format:],text(size:9pt)[Anonymous authors. #paper-title. ACM publication details to be assigned.])
    place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
      set text(size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      line(length:36pt,stroke:.4pt)
      [ACM publication rights information.]
      linebreak()
      [ISBN and DOI: assigned by the publisher.]
    }))
  } else if g("reference_format")!="" and not b and not hotnets and not nime and not (venue=="ewsn") {section([ACM Reference Format:],g("reference_format"))}
  else if chiir and not b {section([ACM Reference Format:],text(size:9pt)[#if names.len()>0 { [#names.join(", "). ] }#paper-title. ACM publication details to be supplied.])}
  if not b and not hotnets and not (venue=="ewsn") and (venue!="cidr" or cidr-final) and (g("publication_footer")!="" or asiaccs or nime or chiir){
    place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
      set text(size:if sigmobile{10pt}else{7pt})
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      line(length:36pt,stroke:.4pt)
      if g("publication_footer")!=""{g("publication_footer")}else if nime{[This work is licensed under a Creative Commons Attribution 4.0 International License.];linebreak();if g("meeting_line")!=""{emph(g("meeting_line"));linebreak()};[© Copyright held by the owner/author(s).];v(12pt)}else{[ACM publication rights information. ISBN and DOI: assigned by the publisher.]}
    }))
  }
  show figure.caption:set text(size:if sigmobile or hotnets or venue=="hotos"{10pt}else{9pt},weight:"bold")
  show table:set text(size:10pt) if sigmobile
  show raw:set text(size:10pt) if sigmobile
  show raw:set text(font:("Inconsolata",)+mono-stack,size:9pt) if nime
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show link:x=>{show regex("\S{45,}"):x=>x.text.clusters().chunks(10).map(c=>c.join()).join(sym.zws);x}
  let run(c)={
    let h=false
    for x in c.at("children",default:(c,)){
      if x.func()==heading and x.depth in (3,4){parbreak();x;h=true}
      else if not h or x.func() not in (parbreak,linebreak){x;h=false}
    }
  }
  run(slots.body)
  let ethics=slots.at(if b{"ethics-considerations-blind"}else{"ethics-considerations"},default:[])
  let ai=slots.at(if meta.is_blind {"ai-use-blind"} else {"ai-use"},default:[])
  if nime {heading[Ethical Standards];ethics;if ai!=[]{if ethics!=[]{parbreak()};ai}}else if not (asiaccs or codaspy) and ethics!=[]{section([Ethical Considerations],ethics)}
  if not (secdev or spaa or nime or venue=="cf") and ai != [] { section([AI Use],ai) }
  let data=slots.at(if b {"data-availability-blind"}else{"data-availability"},default:[])
  if not asiaccs and data != [] { section([Data Availability],data) }
  if b and sigcse and meta.at("acknowledgment_lines", default: 0)>0 {
    heading(numbering: none)[Acknowledgments]
    v(calc.max(0, int(meta.at("acknowledgment_lines", default: 0))) * (pts + 2pt))
  } else {
    let anon-ack=if (hscc or nime or venue in ("pads","websci","icail","hotos","iswc","las","vrst")) and b{none}else{slots.at("anonymous-acknowledgements",default:none)}
    if (not b and "acknowledgements" in slots) or anon-ack not in (none,[],[ ]) or ((secdev or spaa or venue=="cf") and ai != []) {
      heading(numbering:none)[Acknowledgments]
      if not b and "acknowledgements" in slots {slots.acknowledgements;parbreak()}
      if anon-ack not in (none,[],[ ]) {anon-ack}
      if (secdev or spaa or venue=="cf") and ai != [] {parbreak();ai}
    }
  }
  let science=slots.at("open-science",default:[])
  if venue in ("icer","iticse") and science not in (none,[],[ ]) {section([Open Science],science)}
  if (sigcse or sac or venue in ("icer","iticse")) and "appendix" in slots {
    set heading(numbering: "A.1", supplement: [Appendix])
    counter(heading).update(0)
    slots.appendix
  }
  if slots.bibliography not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:if sigmobile{10pt}else{8pt},leading:2pt,entry-spacing:2pt,hanging-indent:14pt))}
  if asiaccs {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    if science not in (none,[],[ ]) or data!=[]{heading[Open Science]}
    if science not in (none,[],[ ]){science}
    if data != []{data}
    if slots.at(if b{"ethics-considerations-blind"}else{"ethics-considerations"},default:[])!=[]{heading[Ethical Considerations];slots.at(if b{"ethics-considerations-blind"}else{"ethics-considerations"})}
    if "appendix" in slots{slots.appendix}
  }
  else if codaspy {
    if slots.at(if b{"ethics-considerations-blind"}else{"ethics-considerations"},default:[])!=[]{section([Ethics Statement],slots.at(if b{"ethics-considerations-blind"}else{"ethics-considerations"}))}
    if science not in (none,[],[ ]) {section([Open Science Statement],science)}
  }
  else if venue not in ("icer","iticse") and science not in (none,[],[ ]) {section([Open Science],science)}
  if include-appendix and "appendix" in slots and not (sigcse or sac or asiaccs or venue in ("icer","iticse")){
    if sigmobile or hscc {pagebreak(weak:true)}
    if hscc {heading(numbering:none)[Appendix]}
    set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
    slots.appendix
  }
  if not include-appendix and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic",if spaa-brief{[Brief announcements do not allow appendices. Select Complete reading copy to inspect this material.]}else if nime{[Supplementary material omitted from this NIME main paper. Select Separate appendix to export it, or Complete reading copy to inspect everything.]}else if venue=="iswc"{[ISWC Notes and Briefs do not allow appendices. Select Complete reading copy to inspect this material before preparing your submission.]}else if venue=="ictir"{[ICTIR does not publish appendices. Select Complete reading copy to inspect the material, or Separate appendix for your records.]}else if hotnets{[HotNets submissions do not allow appendices. Select Complete reading copy to inspect the material before preparing your submission.]}else if venue=="mmasia"{[ACM Multimedia Asia requires a separate supplementary file. Select Separate appendix to export it for upload.]}else if venue=="las"{[Appendices and supporting materials are hosted separately in an online repository.]}else if venue=="vrst"{[Appendices are supplied as separate supplementary material.]}else if hri{[Appendix not included in the HRI main paper. Select Separate appendix to export it for upload.]}else if pact{[Supplementary material is not included in this PACT review paper. Select Separate appendix to export it.]}else{[Appendix not included in this venue submission. Select Complete reading copy to inspect it, or Separate appendix where permitted.]})) }
  }else{
    if venue=="iswc"{block(above:5pt,text(style:"italic")[ISWC Notes and Briefs do not accept appendices. This separate file is for your records only.])}
    place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,{set par(justify:false,first-line-indent:0pt);align(center,text(size:17.2pt,font:latin-sans,weight:"bold",hyphenate:false,paper-title))}))
    if "appendix" in slots{
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      slots.appendix
    }
    if slots.bibliography not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt))}
  }
}