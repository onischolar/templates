#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let blind=meta.is_blind
  let review=blind or meta.at("review_copy",default:false)
  let venue=meta.at("venue",default:"icme")
  let part=meta.at("document_part",default:"complete")
  let supp=part=="supplement"
  let authors=if blind or supp{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let units(a)={let raw=authors.map(b=>b.at("affiliation_list",default:())).flatten();a.at("affiliation_list",default:()).map(u=>{let key=u.at("name",default:"");let v=raw.find(x=>x.at("name",default:"")==key and x.at("name_en",default:"") not in ("",none));if v!=none{v.name_en}else{key}}).filter(v=>v not in ("",none)).dedup()}
  let aff=authors.map(units).flatten().dedup()
  let emails=authors.map(a=>a.at("email",default:"")).filter(e=>e!="").dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:17.3mm,top:16.5mm,bottom:26.5mm),columns:2,header:none,footer:none)
  set columns(gutter:4.2mm)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:.76em,bottom-edge:.16em)
  set par(justify:true,leading:4.35pt,spacing:4.35pt,first-line-indent:(amount:1em,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-serif,size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))))):set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:7pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:9pt,below:6pt)
  show heading.where(level:3):it=>context{
    let n=counter(heading).at(it.location())
    set text(size:10pt,style:"italic",weight:"regular")
    if it.numbering!=none{[#numbering(it.numbering,..n) ]}
    it.body
    [: ]
  }
  set math.equation(numbering:"(1)")
  set footnote.entry(clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:8pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:8pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show table:set text(size:8pt)
  set table(inset:(x:3pt,y:2pt))
  let person(a)={
    let ids=units(a).map(u=>str(aff.position(x=>x==u)+1))
    [#emph(a.name)#if ids.len()>0{super(ids.join(","))}]
  }
  let front={
    set par(justify:false,leading:5pt,first-line-indent:0pt)
    set par.line(numbering:none)
    v(3.15mm)
    align(center,text(size:20pt,weight:"regular",top-edge:.85em,bottom-edge:.15em,meta.title))
    v(14pt)
    if supp {align(center,text(size:12pt,weight:"bold")[Supplementary Material])}
    else if blind and venue=="icme"{align(center,text(size:12pt,style:"italic")[Anonymous ICME Submission])}
    else if blind {}
    else{
      if authors.len()>0{align(center,text(size:12pt,authors.map(person).join([, ])))}
      if aff.len()>0{
        v(14pt)
        for group in aff.enumerate().chunks(2) {
          let entries=group.map(((i,u))=>[#super(str(i+1))#h(.25em)#u])
          context {
            let joined=entries.join(h(12pt))
            if measure(text(size:12pt,joined),width:1000pt).width < 181.4mm {
              align(center,text(size:12pt,joined))
            } else {
              align(center,text(size:12pt,entries.join(linebreak())))
            }
          }
        }
      }
      for a in authors{
        let contact=("department","location","address","present_address","note").map(k=>a.at(k,default:"")).filter(v=>v not in ("",none))
        if contact.len()>0{
          align(center,text(size:12pt,[#a.name: #contact.join(", ")]))
        }
      }
      if emails.len()>0{
        v(3pt)
        align(center,text(size:10pt,emails.map(e=>link("mailto:"+e,e)).join(", ")))
      }
    }
    v(15pt)
  }
  place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
  if not review and not supp and s("funding") not in (none,[]){footnote(numbering:n=>[],s("funding"));counter(footnote).update(0)}
  set par.line(numbering:n=>text(font:latin-sans,size:5pt,str(n)),numbering-scope:"document") if review
  show figure.caption:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  if not supp {
  if s("abstract") not in (none,[]){
    block(width:100%,sticky:true,below:6pt,align(center,text(size:14pt,weight:"bold")[Abstract]))
    block(width:100%,below:3pt,{set par(first-line-indent:(amount:10pt,all:true));slots.abstract})
  }
  if meta.keywords_list.len()>0{parbreak();[*Index Terms—* #meta.keywords_list.join(", ")]}
  oni-run-in-headings(slots.body,levels:(3,))
  if s("ethical-compliance") not in (none,[],[ ]) {heading(numbering:none,[Compliance with Ethical Standards]);s("ethical-compliance")}
  let anonymous-ack=s("anonymous-acknowledgements")
  let ai=s("ai-use")
  if (not review and (s("acknowledgements") not in (none,[],[ ]) or s("competing-interests") not in (none,[],[ ]))) or anonymous-ack not in (none,[],[ ]) or ai not in (none,[],[ ]) {
    heading(numbering:none,[Acknowledgments])
    if not review and s("acknowledgements") not in (none,[],[ ]){s("acknowledgements");parbreak()}
    if not review and s("competing-interests") not in (none,[],[ ]){s("competing-interests");parbreak()}
    if anonymous-ack not in (none,[],[ ]){anonymous-ack;parbreak()}
    if ai not in (none,[],[ ]){ai}
  }
  if part=="main" and s("appendix") not in (none,[],[ ]){block(width:100%,above:6pt,text(style:"italic")[Appendices are retained in the complete manuscript, or supplied separately where permitted.])}
  if s("supplementary-material") not in (none,[],[ ]){block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included here.])}
  } else {
    if s("supplementary-material") not in (none,[],[ ]){oni-run-in-headings(s("supplementary-material"),levels:(3,))}
  }
  let refs() = {
    if s("bibliography") not in (none,[],[ ]) {
      heading(numbering:none,[References])
      render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
    } else if s("bib_manual") not in (none,[],[ ]) {
      heading(numbering:none,[References]);s("bib_manual")
    }
  }
  if not supp {refs()}
  if part!="main" and s("appendix") not in (none,[],[ ]) {
    heading(numbering:none,[Appendix])
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(3,))
  }
  if supp {refs()}
}
