#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("ethics-considerations", "ethics-considerations-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let b=meta.is_blind
  let venue=meta.at("venue",default:"standard")
  let export-file=meta.at("export_file",default:"standard")
  let supplement=export-file=="supplement"
  let include-appendix=export-file=="complete" or venue not in ("ppopp","cgo","cc","eurosys","ismm")
  let paper-type=meta.at("paper_type",default:"standard")
  let title-prefix=if venue in ("cgo","cc") and b { if paper-type=="tool" {"Tool: "} else if paper-type=="practical" {if venue=="cc" {"Practice: "} else {"Practical: "}} else {""} } else {""}
  let paper-title=if meta.title!="" {if venue=="lctes" and paper-type=="wip" and not meta.title.ends-with("(WIP)") {meta.title+" (WIP)"} else if title-prefix!="" and not meta.title.starts-with(title-prefix) {title-prefix+meta.title} else {meta.title}} else {""}
  let g(k)=meta.at(k,default:"")
  let review=b or g("review_copy")==true
  let a4=g("a4")==true and venue!="sigcomm"
  let pid=g("sigcomm_paper_id")
  let sigcomm=venue=="sigcomm" or pid!="" or g("sigcomm_experience")==true
  let title=if g("sigcomm_experience")==true and not meta.title.starts-with("Experience:"){[Experience: #meta.title]}else{paper-title}
  let width=if a4 and not sigcomm{210mm}else{8.5in}
  let height=if a4 and not sigcomm{297mm}else{11in}
  let body-height=if sigcomm{9.25in}else{9in}
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let units=authors.map(a=>a.at("affiliation",default:"")).dedup()
  let aif=if b{[Anonymous Author(s)]}else if g("running_authors")!=""{g("running_authors")}else if names.len()>2{[#names.first() et al.]}else{names.join(", ")}
  let tif=if g("running_title")==""{meta.title}else{g("running_title")}
  let hline=context if here().page()>1{
    set text(font:latin-sans,size:7pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),column-gutter:14pt,
      if calc.odd(here().page()){tif}else{g("meeting_line")},
      if calc.odd(here().page()){g("meeting_line")}else{aif})
  }
  let fol=context if review or not b{align(center,text(counter(page).display("1"),size:7pt))}
  let face=if venue=="atc"{latin-serif}else if venue=="systor"{("Linux Libertine O",)+latin-serif}else{latin-serif.slice(3)}
  set document(title:title,author:names)
  set page(width:width,height:height,margin:(x:(width - 7in)/2,y:(height - body-height)/2),columns:2,header:if venue in ("atc","systor"){none}else{hline},header-ascent:15pt,footer:fol,footer-descent:8pt,numbering:none)
  set columns(gutter:.33in)
  set text(font:face,size:10pt,lang:"en",hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:10pt,leading:2pt,spacing:2pt,justify:true)
  let front={
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    align(center,text(title,size:17.2pt,font:latin-sans,weight:"bold"))
    if g("subtitle")!=""{v(5pt);align(center,text(g("subtitle"),size:12pt,font:latin-sans))}
    v(12pt)
    if b{
      if venue=="atc" {
        if g("atc_paper_id")!="" { align(center,text([Paper \##g("atc_paper_id")],size:12pt)) }
      } else if pid!=""{align(center,text(size:11pt,context {
        let end=query(<sigcomm-main-end>).first().location().page()
        let total=counter(page).final().first()
        [Paper \##pid, #end pages body, #total pages total]
      }))}
      else if venue!="systor"{align(center,text([Anonymous Author(s)],size:12pt))}
    }
    else if units.len()>0{
      let cards=units.map(u=>align(center,block({
        set text(size:10pt)
        let people=authors.filter(a=>a.at("affiliation",default:"")==u)
        for a in people{text(a.name,size:12pt);linebreak()}
        if u!=""{u}
        for a in people{
          let mail=a.at("email",default:"")
          if mail!=""{linebreak();link("mailto:"+mail,mail)}
        }
      })))
      for row in cards.chunks(3){grid(columns:row.map(_=>1fr),column-gutter:11pt,..row);v(8pt)}
    }
    if not b and "teaser" in slots{slots.at("teaser")}
    if b and "teaser-blind" in slots{slots.at("teaser-blind")}
  }
  if not supplement { place(top+left,scope:"parent",float:true,clearance:6pt,block(width:100%,front)) }
  let line-pref=meta.at("line_numbers",default:"default")
  let line-numbers=if line-pref=="off"{false}else if line-pref=="on"{true}else{g("review_copy")==true or (sigcomm and b) or (b and venue in ("asplos","cgo","cc","lctes","sle","ismm"))}
  set par.line(numbering:if line-numbers and not supplement{n=>text(str(n),size:6pt,fill:red)}else{none},number-clearance:16pt,numbering-scope:"document")
  show table:set text(size:10pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.caption:set par.line(numbering:none)
  set heading(numbering:"1.1")
  show heading:x=>context{
    let l=x.level
    let n=if l<=2{11pt}else{9pt}
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    if l>=3{
      [#text([#lead#x.body. ],style:"italic",weight:"regular")]
    }else{
      block(above:7.5pt,below:3pt,sticky:true,{
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        text(size:n,weight:"bold",[#lead#x.body])
      })
    }
  }
  let section(t,x)={heading(t,numbering:none);x}
  if not supplement {
  if "abstract" in slots{section([Abstract],slots.abstract)}
  if g("ccs_concepts")!=""{section([CCS Concepts],g("ccs_concepts"))}
  if meta.keywords_list.len()>0{section([Keywords],meta.keywords_list.join(", "))}
  if g("reference_format")!="" and not b{section([ACM Reference Format:],g("reference_format"))}
  if not b and g("publication_footer")!=""{
    place(bottom+left,scope:"column",float:true,clearance:4pt,block(width:100%,{
      set text(size:7pt)
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      line(length:36pt,stroke:.4pt)
      g("publication_footer")
    }))
  }
  }
  show figure.caption:set text(size:10pt,weight:"bold")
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
  if supplement {
    if paper-title!="" { align(center,text(paper-title,size:14pt,weight:"bold")) }
    if slots.at("appendix",default:[])!=[] {
      set heading(numbering:"A.1", supplement: [Appendix])
      counter(heading).update(0)
      slots.appendix
    }
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {section([References],render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt))}
    else if slots.at("bib_manual",default:none) not in (none,[],[ ]) {section([References],slots.bib_manual)}
  } else {
  run(slots.body)
  if slots.at("ethics-considerations",default:[])!=[] { section([Ethical Considerations],slots.at("ethics-considerations")) }
  if "ai-use" in slots{section([AI Use],slots.at("ai-use"))}
  if not b and "acknowledgements" in slots{section([Acknowledgments],slots.acknowledgements)}
  [#metadata(none)<sigcomm-main-end>]
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section([References],render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt))}
  if include-appendix and "appendix" in slots{
    set heading(numbering:"A.1", supplement: [Appendix]);counter(heading).update(0)
    slots.appendix
  }
  if not include-appendix and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic",if venue=="ismm"{[ISMM requires appendices as separate supplementary material.]}else{[Appendix not included in this venue submission. Select Complete reading copy to inspect it, or Separate appendix where permitted.]})) }
  }
}
