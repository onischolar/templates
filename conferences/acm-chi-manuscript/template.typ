#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let venue=meta.at("venue",default:"chi")
  let tei=venue=="tei"
  let cui=venue=="cui"
  let poster=venue=="chi-poster"
  let demo=venue=="chi-demo"
  let separate-appendix=cui or poster or demo
  let eics=venue=="eics"
  let cui-part=if separate-appendix{meta.at("cui_document",default:"main")}else{"proof"}
  let supplementary=separate-appendix and cui-part=="supplement"
  let journal=venue not in ("chi","chi-poster","chi-demo","tei","cc","mum","imx","hypertext")
  let facct=venue=="facct"
  let has(x)=x not in (none,[],[ ],"")
  let slot(k)=slots.at(k,default:none)
  let review=true
  let line-pref=meta.at("line_numbers",default:"default")
  let show-lines=if supplementary{false}else if line-pref=="off"{false}else if line-pref=="on"{true}else{not journal or b}
  let authors=if b or supplementary{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let aif=if b{if tei{[]}else{[Anonymous Author(s)]}}else if g("running_authors")!=""{g("running_authors")}else if names.len()>2{[#names.first() et al.]}else{names.join(", ")}
  let tif=if g("running_title")==""{meta.title}else{g("running_title")}
  let hline=context if here().page()>1{
    set text(font:("Linux Biolinum O",)+latin-sans,size:7pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:14pt,
      if calc.odd(here().page()){tif}else{g("meeting_line")},
      if calc.odd(here().page()){g("meeting_line")}else{aif})
  }
  let fol=context if review{align(center,text(counter(page).display("1"),size:7pt))}
  let journal-head=context if here().page()>1 {
    set text(font:("Linux Biolinum O",)+latin-sans,size:7pt)
    let n=here().page()
    if calc.odd(n) { grid(columns:(1fr,auto),tif,str(n)) }
    else { grid(columns:(auto,1fr),column-gutter:12pt,str(n),align(right,aif)) }
  }
  let journal-foot=context {
    set text(size:7pt)
    let n=here().page()
    if n==1 {grid(columns:(1fr,auto),[Manuscript submitted to ACM],str(n))}
    else if calc.odd(n) {align(right,[Manuscript submitted to ACM])}
    else {align(left,[Manuscript submitted to ACM])}
  }
  let face=("Linux Libertine O",)+latin-serif.slice(3)
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(inside:73.5pt,outside:110pt,top:94.4pt,bottom:100.5pt),binding:left,
    header:if journal{journal-head}else{hline},header-ascent:16pt,footer:if journal{journal-foot}else{fol},footer-descent:10pt,numbering:none)
  set text(font:face,size:9pt,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:4.7pt,spacing:4.7pt,justify:true)
  set par.line(numbering:if show-lines{n=>text(str(n),size:6pt,fill:red)}else{none},number-clearance:15pt,numbering-scope:"document")
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  text(meta.title,size:12pt,font:("Linux Biolinum O",)+latin-sans,weight:"bold")
  if not supplementary and g("subtitle")!=""{linebreak();text(g("subtitle"),size:11pt,font:("Linux Biolinum O",)+latin-sans)}
  if not supplementary {
  v(15pt)
  if b{if not tei{text([ANONYMOUS AUTHOR(S)],size:11pt,font:("Linux Biolinum O",)+latin-sans)}}
  else{
    for a in authors{
      block({
        text(size:11pt,font:("Linux Biolinum O",)+latin-sans,upper(a.name))
        let u=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
        if u not in ("",none){[, #u]}
        if a.at("email",default:"")!="" {[, #a.email]}
        let extra=(a.at("address",default:""),a.at("present_address",default:""),a.at("orcid",default:""),a.at("note",default:"")).filter(v=>v not in ("",none))
        if extra.len()>0{linebreak();extra.join("; ")}
      })
    }
  }
  v(11pt)
  }
  if not supplementary and not b and "teaser" in slots{slots.at("teaser")}
  if not supplementary and b and "teaser-blind" in slots{slots.at("teaser-blind")}
  set par(first-line-indent:10pt,leading:4.7pt,spacing:4.7pt,justify:true)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:set text(font:("Linux Biolinum O",)+latin-sans)
  show heading:x=>context{
    let l=x.level
    let n=9pt
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      [#text([#lead#x.body. ],style:"italic",weight:"regular")]
    }else{
      block(above:10pt,below:5pt,sticky:true,{
        set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt,justify:false)
        text(size:n,weight:"bold",[#lead#x.body])
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);x}
  if not supplementary and "abstract" in slots{block(above:7pt,below:6pt,{set text(size:8pt);set par(first-line-indent:0pt,leading:4.45pt,spacing:4.45pt);slots.abstract})}
  if not supplementary and g("ccs_concepts")!=""{section([CCS Concepts],g("ccs_concepts"))}
  if not supplementary and meta.keywords_list.len()>0{section([Keywords],meta.keywords_list.join(", "))}
  if g("reference_format")!="" and not b and not journal{section([ACM Reference Format:],g("reference_format"))}
  if not b and not journal and g("publication_footer")!=""{
    block(above:6pt,below:4pt,width:100%,{
      set text(size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      line(length:36pt,stroke:.4pt)
      g("publication_footer")
    })
  }
  show figure.caption:set text(font:("Linux Biolinum O",)+latin-sans,size:8pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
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
  if not supplementary{run(slots.body)}
  let endmatter()={
    let ai=slot("ai-use")
    let ack=slot("acknowledgements")
    let anon-ack=if (eics or tei or venue=="compass") and b{none}else{slot("anonymous-acknowledgements")}
    let contributions=slot("author-contributions")
    let interests=slot("competing-interests")
    let ethics=slot(if b{"ethics-considerations-blind"}else{"ethics-considerations"})
    let positioning=slot("positionality-statement")
    let anon-position=slot("anonymous-positionality")
    let visible=has(ai) or has(anon-ack) or has(ethics) or has(anon-position) or (not b and (has(ack) or has(contributions) or has(interests) or has(positioning)))
    if visible {
      if facct { pagebreak(weak:true) }
      if has(ai) and (not tei or b) { section([Generative AI Usage Statement],ai) }
      if not b and has(contributions) { section([Author Contributions],contributions) }
      if (not b and (has(ack) or (tei and has(ai)))) or has(anon-ack) {
        heading(numbering:none)[Acknowledgments]
        if not b and has(ack) { ack;parbreak() }
        if has(anon-ack) { anon-ack }
        if tei and not b and has(ai) { parbreak();ai }
      }
      if not b and has(interests) { section([Competing Interests],interests) }
      if has(ethics) { section([Ethical Considerations Statement],ethics) }
      if (not b and has(positioning)) or has(anon-position) {
        heading(numbering:none)[Positionality Statement]
        if not b and has(positioning) { positioning;parbreak() }
        if has(anon-position) { anon-position }
      }
    }
  }
  if not supplementary and not facct { endmatter() }
  if separate-appendix and cui-part=="main" and has(slot("appendix")) {
    let zh=meta.lang_code=="zh"
    let tw=g("lang") in ("zh-TW","zh-HK","zh-Hant")
    let message=if cui {[Appendices are supplied separately with the supplementary materials.]}
      else if zh {if tw{[附錄另作補充資料。]}else{[附录另作补充材料。]}}
      else if poster {[CHI Posters require a separate appendix file.]}
      else {[The CHI Demo publication does not include appendices. Appendices are supplied as supplementary material.]}
    block(width:100%,above:5pt,text(style:"italic",message))
  }
  let print-refs()={
  if slots.bibliography not in (none,[],[ ]){section([References],render-bib(slots.bibliography,size:8pt,leading:4.45pt,entry-spacing:4.45pt,hanging-indent:14pt))}
  else if has(slot("bib_manual")) { section([References],slot("bib_manual")) }
  }
  if not supplementary {print-refs()}
  if facct { endmatter() }
  if "appendix" in slots and (not separate-appendix or cui-part in ("proof","supplement")){
    if facct {pagebreak(weak:true)}
    set heading(numbering:"A.1", supplement: [Appendix]);counter(heading).update(0)
    slots.appendix
  }
  if supplementary {print-refs()}
}
