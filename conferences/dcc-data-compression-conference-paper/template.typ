#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let markers=("*","+","‡","§","¶")
  let mark(i)=markers.at(i,default:str(i+1))
  let names=authors.map(a=>a.name)
  let addresses=g("postal_addresses").split(regex(";\\s*"))
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(x:1.25in,y:1in),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(leading:1.8pt,spacing:6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:if g("section_numbering",d:true){"1."}else{none})
  show heading:set text(font:("Arial",)+latin-sans,size:12pt,weight:"bold")
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading:set align(if g("center_headings",d:false){center}else{left})
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:it=>context block(width:100%,sticky:it.position==top,below:if it.position==top{4pt}else{0pt},align(center,{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    if it.numbering!=none {strong([#it.supplement #it.counter.display(it.numbering): ])}
    it.body
  }))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  if has(meta.title){block(width:100%,below:4pt,sticky:true,align(center,par(justify: false, first-line-indent: 0pt, text(size:18pt,weight:"bold",meta.title))))}
  if authors.len()>0{
    block(width:100%,below:5pt,sticky:true,align(center,text(size:13pt,authors.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>mark(orgs.position(v=>v==u))).join(","))}
    ]).join(", ",last:" and "))))
    for row in orgs.enumerate().chunks(3){
      grid(columns:row.map(_=>1fr),column-gutter:12pt,align:center,..row.map(((i,u))=>block({
        set text(size:12pt,style:"italic")
        set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
        [#super(mark(i))#u]
        let people=authors.filter(a=>u in units(a))
        let postal=addresses.at(i,default:"")
        if has(postal){linebreak();postal}
        let locations=people.map(a=>a.at("location",default:"")).filter(has).dedup()
        if locations.len()>0{linebreak();locations.join("; ")}
        let mails=people.map(a=>a.at("email",default:"")).filter(has).dedup()
        if mails.len()>0{linebreak();text(size:11pt,mails.map(e=>link("mailto:"+e,e)).join(", "))}
      })))
    }
    for a in authors.filter(a=>units(a).len()==0 and has(a.at("email",default:""))){
      align(center,text(size:11pt,link("mailto:"+a.email,a.email)))
    }
  }
  if has(s("abstract")){
    block(width:100%,above:8pt,below:8pt, inset:(x:21.6pt),{
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      [#strong(emph[Abstract:]) #s("abstract")]
    })
  }
  if meta.keywords_list.len()>0 {block(inset:(x:21.6pt),below:5pt)[#strong[Keywords:] #meta.keywords_list.join(", ")]}
  s("body")
  if has(s("appendix")){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }
  if not blind and has(s("acknowledgements")){
    heading(numbering:none)[Acknowledgments]
    s("acknowledgements")
  }
  if has(s("ai-use")){
    heading(numbering:none)[AI Use]
    s("ai-use")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
}
