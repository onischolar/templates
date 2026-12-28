#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"), ("ethics", "anonymous-ethics")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let get(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-name(a)={let en=a.at("name_en",default:"");if en not in ("",none){en}else{a.name}}
  let unit-name(u)={let en=u.at("name_en",default:"");if en not in ("",none){en}else{u.name}}
  let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in ("",none)).dedup()
  let toc=get("include_toc",default:false)
  let separate=get("title_page",default:"separate")=="separate" or toc
  let hasmain=has("body") or has("bibliography") or slots.at("bib_entries",default:()).len()>0 or has("appendix")
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:authors.map(author-name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:none,
    footer:context{
      let start=query(<ssrn-main>)
      if not separate or (start.len()>0 and here().page()>=start.first().location().page()){
        align(center,counter(page).display("1"))
      }
    })
  set text(font:latin-serif,size:12pt,top-edge:.8em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:.25in,justify:false,leading:11.1pt,spacing:11.1pt)
  set heading(numbering:"1.1")
  show heading:set block(above:11.1pt,below:11.1pt,sticky:true)
  show heading:set text(weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  let major(b)=heading(level:1,numbering:none,b)
  show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
  set figure(numbering:"1",gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    set figure.caption(position:top)
    show block:set block(breakable:true)
    block(width:100%,breakable:true,f)
  }
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:20.7pt,below:20.7pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:20.7pt,below:20.7pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
  set footnote.entry(clearance:20.7pt,gap:4pt)

  {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    if separate {v(20pt)}
    block(width:100%,below:12pt,align(center,text(size:18pt,weight:"bold",meta.title)))
    if authors.len()>0{
      block(width:100%,below:8pt,align(center,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          author-name(a)
          let ns=a.affiliation_list.map(u=>units.position(s=>s==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
          if ns.len()>0{super(ns.join(","))}
        }
      }))
      for (i,u) in units.enumerate(){block(width:100%,above:0pt,below:4pt,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        if a.at("email",default:"") not in (none,""){block(width:100%,above:0pt,below:4pt,align(center,[#author-name(a): #a.email]))}
      }
      let idx=get("corresponding_index",default:none)
      if idx!=none and idx>=1 and idx<=authors.len(){
        block(width:100%,above:3pt,below:3pt,align(center,[*Corresponding author:* #author-name(authors.at(int(idx)-1))]))
      }
    }
    if get("manuscript_date") not in ("",none){block(width:100%,above:7pt,below:10pt,align(center,get("manuscript_date")))}
    if has("abstract"){
      block(width:100%,above:12pt,below:10pt,inset:(x:.4in),{
        block(width:100%,below:6pt,align(center,text(weight:"bold")[Abstract]))
        set par(first-line-indent:0pt,leading:11.1pt,spacing:11.1pt,justify:false)
        slots.abstract
      })
    }
    if get("keywords") not in ("",none){[*Keywords:* #get("keywords")];parbreak()}
    if get("jel_codes") not in ("",none){[*JEL Classification:* #get("jel_codes")];parbreak()}
  }
  if separate and hasmain{
    pagebreak(weak:true)
    if toc and has("body"){
      outline(title:[Contents],depth:3,indent:auto)
      pagebreak(weak:true)
    }
    counter(page).update(1)
    [#metadata(none) <ssrn-main>]
  }
  slots.at("body",default:[])
  if has("ethics"){major[Ethics Statement];slots.ethics}
  if has("data-availability"){major[Data Availability];slots.at("data-availability")}
  if has("code-availability"){major[Code Availability];slots.at("code-availability")}
  if not meta.is_blind and has("funding"){major[Funding];slots.funding}
  if not meta.is_blind and has("competing-interests"){major[Declaration of Interest];slots.at("competing-interests")}
  if not meta.is_blind and has("acknowledgements"){major[Acknowledgments];slots.acknowledgements}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    major[References]
    render-bib(slots.at("bibliography",default:[]),size:12pt,hanging-indent:1.5em,leading:5pt,entry-spacing:6pt)
  }
  if has("appendix"){major[Appendix];slots.appendix}
}
