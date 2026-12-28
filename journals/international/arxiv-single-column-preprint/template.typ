#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let get(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-name(a)={let en=a.at("name_en",default:"");if en not in (none,""){en}else{a.name}}
  let unit-name(u)={let en=u.at("name_en",default:"");if en not in (none,""){en}else{u.name}}
  let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in (none,"")).dedup()
  set document(title:if meta.title == "" {"Untitled manuscript"} else {meta.title},author:authors.map(author-name))
  set text(font:latin-serif,size:10pt,top-edge:0.8em,bottom-edge:0pt,lang:"en")
  set page(paper:get("paper",default:"us-letter"),margin:1in,numbering:none,
    header:context if counter(page).get().first()>1 {
      set text(size:9pt)
      grid(columns:(1fr,auto),gutter:12pt,align:(left+top,right+top),
        get("running_title"),[A Preprint])
      v(4pt);line(length:100%,stroke:.45pt)
    },
    footer:context align(center,counter(page).display("1")))
  set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:14pt)
  set heading(numbering:"1.1")
  show heading:set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold")
  show heading.where(level:4):set text(size:10pt,weight:"bold")
  let major(b)=heading(level:1,numbering:none,b)
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    set figure.caption(position:top)
    show block:set block(breakable:true)
    block(width:100%,breakable:true,f)
  }
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:11pt,below:11pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:4pt,y:3pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:11pt,below:11pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3.5pt,spacing:3.5pt,first-line-indent:0pt)
  show footnote.entry:e=>block(breakable:true,inset:(bottom:8pt),e)
  set footnote.entry(clearance:11pt,gap:4pt)

  line(length:100%,stroke:.8pt)
  block(width:100%,above:11pt,below:11pt,align(center,text(size:17pt,weight:"regular",meta.title)))
  line(length:100%,stroke:.65pt)
  block(width:100%,above:12pt,below:12pt,align(center,text(size:10pt)[A Preprint]))
  if authors.len()>0{
    block(width:100%,below:7pt,align(center,{
      for (i,a) in authors.enumerate() {
        if i>0{[, ]}
        strong(author-name(a))
        let ns=a.affiliation_list.map(u=>units.position(s=>s==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
        if ns.len()>0 {super(ns.join(","))}
      }
    }))
    for (i,u) in units.enumerate(){block(width:100%,above:0pt,below:3pt,align(center,[#super(str(i+1)) #u]))}
    for a in authors {
      if a.at("email",default:"") not in (none,""){
        block(width:100%,above:0pt,below:3pt,align(center,[#author-name(a): #a.email]))
      }
    }
    let index=get("corresponding_index",default:none)
    if index!=none and index>=1 and index<=authors.len(){
      let a=authors.at(int(index)-1)
      block(width:100%,above:3pt,below:3pt,align(center,[*Corresponding author:* #author-name(a)]))
    }
  }
  if get("manuscript_date") not in ("",none){block(width:100%,above:8pt,below:8pt,align(center,get("manuscript_date")))}
  if has("abstract"){
    block(width:100%,above:12pt,below:11pt,inset:(x:.5in),{
      block(width:100%,below:5pt,align(center,text(size:11pt,weight:"bold")[Abstract]))
      slots.abstract
    })
  }
  if get("keywords") not in ("",none){[ _Keywords:_ #get("keywords")];parbreak()}
  slots.at("body",default:[])
  if has("ethics"){major[Ethics Statement];slots.ethics}
  if has("data-availability"){major[Data Availability];slots.at("data-availability")}
  if has("code-availability"){major[Code Availability];slots.at("code-availability")}
  if not meta.is_blind and has("funding"){major[Funding];slots.funding}
  if not meta.is_blind and has("competing-interests"){major[Declaration of Interest];slots.at("competing-interests")}
  if not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    major[References]
    render-bib(slots.at("bibliography",default:[]),size:10pt,hanging-indent:1em,leading:3pt,entry-spacing:3pt)
  }
  if has("appendix"){major[Appendix];slots.appendix}
}
