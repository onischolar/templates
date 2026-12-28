#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("ethics-considerations", "anonymous-ethics-considerations"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let b=meta.is_blind
  let venue=meta.at("venue",default:"standard")
  let export-file=meta.at("export_file",default:"standard")
  let supplement=export-file=="supplement"
  let inline-appendix=export-file=="complete" or venue!="fast"
  let kind=meta.at("paper_type",default:"standard")
  let track=meta.at("nsdi_track",default:"standard")
  let track-name=if venue=="nsdi" { ("traditional":"Traditional Research Track","frontiers":"Frontiers Track","operational":"Operational Systems Track").at(track,default:"") } else {""}
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let cam=meta.at("camera_ready",default:false)==true and not b
  let prefix=if venue=="fast" and not cam {
    ("short":"Short Paper: ", "deployed":"Deployed System: ", "short-deployed":"Short Paper: Deployed System: ").at(kind,default:"")
  } else if venue in ("soups","woot","security") and kind=="sok" {"SoK: "}
  else if venue=="soups" and kind=="replication" {"Replication: "}
  else {""}
  let paper-title=if meta.title!="" {if prefix!="" and not meta.title.starts-with(prefix){prefix+meta.title}else{meta.title}}else{""}
  let footer=if cam{none}else{context align(center,text(counter(page).display("1"),size:10pt))}
  set document(title:paper-title,author:names)
  set page(paper:"us-letter",margin:(x:.75in,y:1in),columns:2,header:none,footer:footer,footer-descent:24pt,numbering:none)
  set columns(gutter:.33in)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:true,lang:"en")
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:15pt)
  let front=align(center,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    text(paper-title,size:14pt,weight:"bold")
    if track-name!="" { v(3pt); text(track-name,size:10pt) }
    if authors.len()>0{
      v(.375in)
      let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).join("; ")
      let units=authors.map(unit).dedup()
      let cards=units.map(u=>block({
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        let people=authors.filter(a=>unit(a)==u)
        align(center,{
          people.map(a=>a.name).join([, ])
          if u!=""{linebreak();emph(u)}
        })
      }))
      for row in cards.chunks(2){grid(columns:row.map(_=>1fr),column-gutter:12pt,..row);v(7pt)}
    }
  })
  if not supplement { context{
    let hgt=calc.max(2.5in,measure(front,width:7in).height + 30pt)
    place(top+left,scope:"parent",float:true,block(width:100%,height:hgt,align(horizon,front)))
  } }
  if venue=="soups" and not supplement {
    let details=meta.at("soups_meeting_details",default:"")
    place(bottom+left,float:true,clearance:6pt,block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1pt,spacing:1pt,justify:false)
      [Copyright is held by the author/owner. Permission to make digital or hard copies of all or part of this work for personal or classroom use is granted without fee.]
      parbreak()
      [#emph[USENIX Symposium on Usable Privacy and Security (SOUPS)] #details]
    }))
  }
  set heading(numbering:"1.1")
  show heading:x=>context{
    let n=if x.level==1{12pt}else{10pt}
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    block(sticky:true,above:8pt,below:5pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      text(size:n,weight:"bold",[#lead#x.body])
    })
  }
  if not supplement and "abstract" in slots{
    align(center,block(above:9pt,below:5pt,sticky:true,text([Abstract],size:12pt,weight:"bold")))
    slots.abstract
  }
  set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show link:x=>{show regex("\S{45,}"):x=>x.text.clusters().chunks(10).map(c=>c.join()).join(sym.zws);x}
  let print-appendix() = {
    if slots.at("appendix",default:[])!=[] {
      set heading(numbering:"A.1",supplement:[Appendix])
      counter(heading).update(0)
      let app-num(n) = [#numbering("A",counter(heading).get().first()).#n]
      show heading.where(level:1): it => {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#app-num(n))])
      slots.appendix
    }
  }
  if supplement {
    if paper-title!="" { align(center,text(paper-title,size:14pt,weight:"bold")) }
    heading(numbering:none)[Supplementary material]
    print-appendix()
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:16pt)
    } else if slots.at("bib_manual",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[References]
      slots.bib_manual
    }
  } else {
  slots.body
  let section(t,x)={heading(t,numbering:none);x}
  if not b and "acknowledgements" in slots{section([Acknowledgments],slots.acknowledgements)}
  let avail=slots.at(if b{"availability-blind"}else{"availability"},default:none)
  if avail not in (none,[],[ ]){section([Availability],avail)}
  if "ethics-considerations" in slots{section([Ethical Considerations],slots.at("ethics-considerations"))}
  let open=slots.at(if b {"open-science-blind"}else{"open-science"},default:[])
  if open != [] {section([Open Science],open)}
  if inline-appendix and venue not in ("nsdi","security") and "appendix" in slots{ print-appendix() }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section([References],render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:16pt))}
  if inline-appendix and venue in ("nsdi","security") and "appendix" in slots{print-appendix()}
  if not inline-appendix and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Appendix not included in this venue submission. Select Complete reading copy to inspect it, or Separate appendix where permitted.]) }
  }
}
